#!/bin/bash

# Initialize the lab12 directory
mkdir -p ~/lab12/precedence && cd ~/lab12/precedence
mkdir -p group_vars host_vars inventory/{group,host}_vars roles/{common,simple}/{defaults,vars,tasks}

echo "Creating the ansible.cfg file..."

echo "[defaults]
inventory = inventory
roles_path = roles
host_key_checking = false
display_skipped_hosts = false
interpreter_python = auto_silent" > ansible.cfg

echo "Creating the inventory files..."
echo "[web]
node1 ansible_host=10.8.0.11
node2 ansible_host=10.8.0.12
[web:vars]
ansible_connection=local" > inventory/hosts

# Create the files
function create_file() {
    echo "---" > $1
    echo "color: \"$2\"" >> $1
}

create_file "inventory/group_vars/web" "dark-gray"
create_file "inventory/host_vars/node1" "violet"
create_file "inventory/host_vars/node2" "dark-green"
create_file "group_vars/web.yml" "light-gray"
create_file "host_vars/node1.yml" "light-blue"
create_file "host_vars/node2.yml" "light-green"
create_file "varfile.yml" "light-yellow"
create_file "included_vars.yml" "light-orange"
create_file "roles/common/defaults/main.yml" "light-red"
create_file "roles/common/vars/main.yml" "light-purple"
create_file "roles/simple/defaults/main.yml" "light-brown"
create_file "roles/simple/vars/main.yml" "light-pink"

# Download playbooks
curl -o roles/common/tasks/main.yml https://raw.githubusercontent.com/jmedinar/automation-labs/refs/heads/main/managed-nodes/labs/lab12/common.yml
curl -o roles/simple/tasks/main.yml https://raw.githubusercontent.com/jmedinar/automation-labs/refs/heads/main/managed-nodes/labs/lab12/simple.yml
curl -o playbook.yml https://raw.githubusercontent.com/jmedinar/automation-labs/refs/heads/main/managed-nodes/labs/lab12/playbook.yml
