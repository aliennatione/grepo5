# Variables for Hetzner Cloud infrastructure

variable "hcloud_token" {
  description = "Token API di Hetzner Cloud"
  type        = string
  sensitive   = true
}

variable "hcloud_location" {
  description = "Località del datacenter (es. hel1, nbg1, fsn1)"
  type        = string
  default     = "hel1"
}

variable "cluster_name" {
  description = "Nome del cluster k3s"
  type        = string
  default     = "k3s-cluster"
}

variable "environment" {
  description = "Ambiente (es. prod, staging, dev)"
  type        = string
  default     = "prod"
}

variable "ssh_private_key_path" {
  description = "Percorso della chiave SSH privata"
  type        = string
  default     = "~/.ssh/id_ed25519"
}

variable "ssh_public_key" {
  description = "Contenuto della chiave SSH pubblica"
  type        = string
  default     = ""
}

variable "ssh_key_ids" {
  description = "ID delle chiavi SSH in Hetzner Cloud"
  type        = list(string)
  default     = []
}

variable "deploy_user" {
  description = "Nome utente per il deployment"
  type        = string
  default     = "deployer"
}

variable "server_image" {
  description = "Immagine del sistema operativo"
  type        = string
  default     = "ubuntu-24.04"
}

variable "master_server_type" {
  description = "Tipo di server per il master k3s"
  type        = string
  default     = "cx21"  # 2 vCPU, 4 GB RAM
}

variable "worker_server_type" {
  description = "Tipo di server per i worker k3s"
  type        = string
  default     = "cx21"
}

variable "worker_count" {
  description = "Numero di nodi worker"
  type        = number
  default     = 1
}

variable "network_name" {
  description = "Nome della rete privata"
  type        = string
  default     = "k3s-private-net"
}

variable "network_cidr" {
  description = "CIDR per la rete privata"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR per la subnet"
  type        = string
  default     = "10.0.1.0/24"
}
