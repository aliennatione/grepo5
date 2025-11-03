# Terraform backend configuration (optional)

# Usa questo per salvare lo stato remoto
# Scommenta e configura secondo le tue esigenze

/*
terraform {
  backend "s3" {
    bucket = "your-terraform-state-bucket"
    key    = "k3s-cluster/terraform.tfstate"
    region = "eu-central-1"
    
    # Configurazione per S3-compatible storage (es. MinIO, Wasabi)
    # endpoint   = "https://s3.wasabisys.com"
    # skip_region_validation = true
    # skip_credentials_validation = true
  }
}
*/

# Oppure usa il backend locale (default)
terraform {
  backend "local" {
    path = "terraform.tfstate"
  }
}
