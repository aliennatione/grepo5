# Outputs for Terraform deployment

output "cluster_info" {
  description = "Informazioni complete del cluster"
  value = {
    name        = var.cluster_name
    environment = var.environment
    master_ip   = hcloud_server.k3s_master.ipv4_address
    worker_ips  = hcloud_server.k3s_workers[*].ipv4_address
    total_nodes = 1 + var.worker_count
    network     = hcloud_network.k3s_network.ip_range
  }
}

output "connection_details" {
  description = "Dettagli di connessione"
  value = {
    ssh_user           = var.deploy_user
    ssh_command_master = "ssh -i ${var.ssh_private_key_path} ${var.deploy_user}@${hcloud_server.k3s_master.ipv4_address}"
    ansible_inventory  = local_file.ansible_inventory.filename
  }
}

output "next_steps" {
  description = "Prossimi passi dopo la creazione dell'infrastruttura"
  value = [
    "1. Verifica la connettività: ansible all -i ${local_file.ansible_inventory.filename} -m ping",
    "2. Esegui il bootstrap del cluster: ansible-playbook -i ${local_file.ansible_inventory.filename} ../playbooks/bootstrap_k3s.yml --extra-vars \"vault_k3s_token=$(openssl rand -hex 16)\"",
    "3. Deploya le applicazioni: ansible-playbook ../playbooks/deploy_k8s_apps.yml"
  ]
}
