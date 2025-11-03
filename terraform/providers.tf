# Provider configuration for Terraform

terraform {
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.49"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
  required_version = ">= 1.6"
}

provider "hcloud" {
  token = var.hcloud_token
}

provider "local" {
  # No configuration required
}
