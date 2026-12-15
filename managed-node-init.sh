#!/usr/bin/env bash
# Author: Juan Medina
# Description: Prepare a small Fedora Server managed node (node1, node2, ...)
#              for the Automation with Ansible course. Ansible is NOT installed here.
# Usage (on the AutomationNode1 VM console, as root):
#   bash managed-node-init.sh <hostname> <ip>
#   bash managed-node-init.sh node1 192.168.100.11
# Environment overrides:
#   LAB_PREFIX=24 LAB_GW=192.168.100.1 LAB_DNS="192.168.100.1 1.1.1.1"
#   LAB_USER=student   (automation account Ansible connects with)
#   SKIP_NETWORK=true  (keep DHCP)

set -o pipefail

NODE_NAME="${1:-}"
NODE_IP="${2:-}"
LAB_PREFIX="${LAB_PREFIX:-24}"
LAB_GW="${LAB_GW:-192.168.100.1}"
LAB_DNS="${LAB_DNS:-192.168.100.1 1.1.1.1}"
LAB_USER="${LAB_USER:-student}"

if [[ ${UID} -ne 0 ]]; then
    echo "Error: run this script as root." >&2
    exit 1
fi
if [[ -z "${NODE_NAME}" || -z "${NODE_IP}" ]]; then
    echo "Usage: $0 <hostname> <ip>   (example: $0 node1 192.168.100.11)" >&2
    exit 1
fi
if ! command -v dnf &>/dev/null; then
    echo "Error: this script supports Fedora/RHEL-family nodes only." >&2
    # TODO: add an apt branch for an optional Debian/Ubuntu node2.
    exit 1
fi

echo "==> Hostname"
hostnamectl set-hostname "${NODE_NAME}"

echo "==> Grow root filesystem (best effort)"
lvextend -r -l +100%FREE /dev/mapper/fedora-root 2>/dev/null || true

echo "==> Packages"
dnf install -yq python3 openssh-server sudo firewalld || exit 2

echo "==> Automation account '${LAB_USER}'"
if ! id "${LAB_USER}" &>/dev/null; then
    useradd -m -c "Ansible automation account" -s /bin/bash "${LAB_USER}"
fi
usermod -aG wheel "${LAB_USER}"
echo "Set a password for ${LAB_USER} (needed once for ssh-copy-id):"
until passwd "${LAB_USER}"; do echo "Try again."; done
echo "${LAB_USER} ALL=(ALL) NOPASSWD: ALL" > "/etc/sudoers.d/${LAB_USER}"
chmod 0440 "/etc/sudoers.d/${LAB_USER}"

echo "==> SSH and firewall"
systemctl enable --now sshd firewalld
firewall-cmd --permanent --add-service=ssh >/dev/null
firewall-cmd --reload >/dev/null

echo "==> /etc/hosts"
sed -i '/# BEGIN automation-lab/,/# END automation-lab/d' /etc/hosts
cat >> /etc/hosts <<HOSTS
# BEGIN automation-lab
192.168.100.10 control
192.168.100.11 node1
192.168.100.12 node2
# END automation-lab
HOSTS

if [[ "${SKIP_NETWORK:-false}" != "true" ]]; then
    echo "==> Static IP ${NODE_IP}/${LAB_PREFIX}"
    CON="$(nmcli -g NAME,TYPE connection show --active | awk -F: '$2 ~ /ethernet/ {print $1; exit}')"
    if [[ -n "${CON}" ]]; then
        nmcli connection modify "${CON}" ipv4.method manual \
            ipv4.addresses "${NODE_IP}/${LAB_PREFIX}" ipv4.gateway "${LAB_GW}" \
            ipv4.dns "${LAB_DNS}" ipv6.method disabled
        nmcli connection up "${CON}" >/dev/null
    else
        echo "WARNING: no active ethernet connection found; configure the IP manually." >&2
    fi
fi

echo
echo "Managed node ${NODE_NAME} is ready: ssh ${LAB_USER}@${NODE_IP}"
