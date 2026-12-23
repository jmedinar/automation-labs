#!/bin/bash

# Initialize the lab12 directory
mkdir -p ~/lab12/precedence && cd ~/lab12/precedence
mkdir -p group_vars host_vars inventory/{group,host}_vars roles/{common,simple}/{defaults,vars,tasks}

echo "Creating the ansible.cfg file..."

echo "[defaults]
inventory = inventory
roles_path = roles
host_key_checking = false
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
    echo "my_var: \"Hello from $1. Next: remove my_var here.\"" >> $1
}

create_file "inventory/group_vars/web"
create_file "inventory/host_vars/node1"
create_file "inventory/host_vars/node2"
create_file "group_vars/web.yml"
create_file "host_vars/node1.yml"
create_file "host_vars/node2.yml"
create_file "varfile.yml"
create_file "included_vars.yml"
create_file "roles/common/defaults/main.yml"
create_file "roles/common/vars/main.yml"
create_file "roles/simple/defaults/main.yml"
create_file "roles/simple/vars/main.yml"

# Download playbooks
curl -o roles/common/tasks/main.yml https://raw.githubusercontent.com/jmedinar/automation-labs/refs/heads/main/managed-nodes/labs/lab12/common.yml
curl -o roles/simple/tasks/main.yml https://raw.githubusercontent.com/jmedinar/automation-labs/refs/heads/main/managed-nodes/labs/lab12/simple.yml
curl -o playbook.yml https://raw.githubusercontent.com/jmedinar/automation-labs/refs/heads/main/managed-nodes/labs/lab12/playbook.yml
