# Inventory file generato automaticamente da Terraform
# Non modificare manualmente - verrà sovrascritto

[${k3s_server_group}]
master ansible_host=${master_ip} ansible_user=${ssh_user} ansible_ssh_private_key_file="${ssh_private_key_path}"

[${k3s_agents_group}]
%{ for i, ip in worker_ips ~}
worker${i + 1} ansible_host=${ip} ansible_user=${ssh_user} ansible_ssh_private_key_file="${ssh_private_key_path}"
%{ endfor ~}

[${k3s_parent_group}:children]
${k3s_server_group}
${k3s_agents_group}

# Variabili globali
[${k3s_parent_group}:vars]
ansible_python_interpreter=/usr/bin/python3
