#!/usr/bin/env bash
# Author: Juan Medina
# Description: Prepare the Fedora Server control node ("control") for the Automation with Ansible course.
set -o pipefail

# --- Configuration ---
# Override to test a fork or branch: sudo LAB_REF=my-branch bash control-node-init.sh
LAB_REPO="${LAB_REPO:-jmedinar/automation-labs}"
LAB_REF="${LAB_REF:-main}"
PLAYBOOK_URL="${PLAYBOOK_URL:-https://raw.githubusercontent.com/${LAB_REPO}/refs/heads/${LAB_REF}/control-node-setup.yml}"
export ANSIBLE_INTERPRETER_PYTHON=auto_silent

# --- End Configuration ---

if [[ ${UID} -ne 0 ]]; then
    echo "Error: This script must be executed with sudo." >&2
    exit 1
fi

if [[ -z "${SUDO_USER:-}" || "${SUDO_USER}" == "root" ]]; then
    echo "Error: run this script with sudo from your regular user account, not as root." >&2
    exit 1
fi

if ! grep -q '^ID=fedora$' /etc/os-release || ! command -v dnf &>/dev/null; then
    echo "Error: This script is designed to run on Fedora Server only." >&2
    exit 1
fi

if ! curl -fsS --connect-timeout 10 -o /dev/null https://fedoraproject.org; then
    echo "Error: Internet connection required." >&2
    exit 2
fi

echo "Installing bootstrap packages..."
dnf install -yq ansible-core git curl

PLAYBOOK="$(mktemp /tmp/control-node-setup.XXXXXX.yml)"
trap 'rm -f "${PLAYBOOK}"' EXIT
if ! curl -fL --connect-timeout 15 --max-time 60 -o "${PLAYBOOK}" "${PLAYBOOK_URL}"; then
    echo "Error: Failed to download playbook from ${PLAYBOOK_URL}" >&2
    exit 3
fi

# Every collection the playbook uses must exist before it loads.
ansible-galaxy collection install -U ansible.posix community.general community.crypto >/dev/null
if ! ANSIBLE_INTERPRETER_PYTHON=auto_silent ansible-playbook -i 'localhost,' -e "lab_repo=${LAB_REPO}" -e "lab_ref=${LAB_REF}" "${PLAYBOOK}"; then
    echo "Error: the setup playbook failed; fix the error above and run this script again." >&2
    exit 4
fi

echo "Setup completed! The system will reboot in 20 seconds (Ctrl+C to cancel)."
sleep 20
reboot
