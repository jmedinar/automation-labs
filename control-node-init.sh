#!/usr/bin/env bash
# Author: Juan Medina
# Description: Prepare the Fedora Server control node ("control") for the Automation with Ansible course.
# Usage (on the AutomationLab VM console, as your regular user): sudo bash control-node-init.sh
set -o pipefail

# --- Configuration ---
PLAYBOOK_URL="${PLAYBOOK_URL:-https://raw.githubusercontent.com/<COURSE_ORG>/ansible-labs/refs/heads/main/lab/control-node-setup.yml}"
PLAYBOOK_TAGS="${PLAYBOOK_TAGS:-network,storage,packages,devtools,codeserver,cockpit,security,final}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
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

ansible-galaxy collection install -U ansible.posix community.general >/dev/null
ansible-playbook "${PLAYBOOK}" --tags "${PLAYBOOK_TAGS}"

echo "Setup completed! The system will reboot in 20 seconds (Ctrl+C to cancel)."
sleep 20
reboot
