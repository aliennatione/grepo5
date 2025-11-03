# Main Terraform configuration for Hetzner Cloud

# Provider configuration is in providers.tf

# Risorsa: rete privata per comunicazione sicura tra nodi
resource "hcloud_network" "k3s_network" {
  name     = var.network_name
  ip_range = var.network_cidr
}

resource "hcloud_network_subnet" "k3s_subnet" {
  network_id   = hcloud_network.k3s_network.id
  type         = "cloud"
  network_zone = var.hcloud_location
  ip_range     = var.subnet_cidr
}

# Server: k3s master
resource "hcloud_server" "k3s_master" {
  name        = "${var.cluster_name}-master"
  server_type = var.master_server_type
  image       = var.server_image
  location    = var.hcloud_location
  ssh_keys    = var.ssh_key_ids
  user_data   = templatefile("${path.module}/templates/cloud-init.yaml.tpl", {
    ssh_public_key = var.ssh_public_key
    username       = var.deploy_user
  })

  network {
    network_id = hcloud_network.k3s_network.id
    ip         = cidrhost(var.subnet_cidr, 10)
  }

  labels = {
    role    = "master"
    cluster = var.cluster_name
    env     = var.environment
  }
}

# Server: k3s workers (numero configurabile)
resource "hcloud_server" "k3s_workers" {
  count       = var.worker_count
  name        = "${var.cluster_name}-worker-${count.index + 1}"
  server_type = var.worker_server_type
  image       = var.server_image
  location    = var.hcloud_location
  ssh_keys    = var.ssh_key_ids
  user_data   = templatefile("${path.module}/templates/cloud-init.yaml.tpl", {
    ssh_public_key = var.ssh_public_key
    username       = var.deploy_user
  })

  network {
    network_id = hcloud_network.k3s_network.id
    ip         = cidrhost(var.subnet_cidr, 20 + count.index)
  }

  labels = {
    role    = "worker"
    cluster = var.cluster_name
    env     = var.environment
  }
}

# Firewall: regole di sicurezza per il cluster
resource "hcloud_firewall" "k3s_firewall" {
  name = "${var.cluster_name}-firewall"

  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "22"
    source_ips = [
      "0.0.0.0/0",  # Limita a IP specifici in produzione!
    ]
  }

  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "6443"
    source_ips = [
      "0.0.0.0/0",  # Solo IP fidati in produzione
    ]
  }

  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "80"
    source_ips = [
      "0.0.0.0/0"
    ]
  }

  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "443"
    source_ips = [
      "0.0.0.0/0"
    ]
  }

  labels = {
    cluster = var.cluster_name
    env     = var.environment
  }
}

# Associa il firewall ai server
resource "hcloud_server_firewall_attachment" "master_fw" {
  firewall_id = hcloud_firewall.k3s_firewall.id
  server_id   = hcloud_server.k3s_master.id
}

resource "hcloud_server_firewall_attachment" "workers_fw" {
  count       = var.worker_count
  firewall_id = hcloud_firewall.k3s_firewall.id
  server_id   = hcloud_server.k3s_workers[count.index].id
}

# Genera il file inventory.ini per Ansible
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/templates/inventory.ini.tpl", {
    master_ip                = hcloud_server.k3s_master.ipv4_address
    worker_ips               = hcloud_server.k3s_workers[*].ipv4_address
    ssh_user                 = var.deploy_user
    k3s_server_group         = "k3s_server"
    k3s_agents_group         = "k3s_agents"
    k3s_parent_group         = "k3s"
  })
  filename = "${path.module}/../inventory/inventory.ini"
}

# Output utili
output "master_public_ip" {
  description = "Indirizzo IP pubblico del server master"
  value       = hcloud_server.k3s_master.ipv4_address
}

output "worker_public_ips" {
  description = "Indirizzi IP pubblici dei server worker"
  value       = hcloud_server.k3s_workers[*].ipv4_address
}

output "private_network" {
  description = "Range della rete privata"
  value       = hcloud_network.k3s_network.ip_range
}

output "ssh_command_master" {
  description = "Comando SSH per connettersi al master"
  value       = "ssh -i ${var.ssh_private_key_path} ${var.deploy_user}@${hcloud_server.k3s_master.ipv4_address}"
}

output "ansible_inventory_path" {
  description = "Percorso del file inventory generato"
  value       = local_file.ansible_inventory.filename
}
