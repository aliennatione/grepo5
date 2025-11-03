# 🛠️ Configurazione di SemaphoreUI

## Passo 1: Repository & Credenziali
1. Clona `my-golden-repo` in SemaphoreUI.
2. Crea una **SSH Key** con la chiave privata per accedere agli host:
   - Name: `deployer-key`
   - Paste your private key (es. `id_ed25519`)
3. Crea un **Environment Group** `k3s-secrets` con:
   - `vault_k3s_token`: token segreto per k3s (genera con `openssl rand -hex 16`)
4. Crea un **Environment Group** `backup-secrets` con:
   - `vault_restit_password`: password per crittografia Restic
   - `vault_restit_repo`: URL del repository Restic (es. `s3:bucket-name/path`)
   - `vault_aws_access_key`: chiave accesso AWS/S3
   - `vault_aws_secret_key`: chiave segreta AWS/S3

## Passo 2: Inventario
1. Crea un **Inventory** basato su file: `inventory/inventory.ini`
2. Associa la chiave SSH `deployer-key`.

## Passo 3: Task Templates

| Nome | Playbook | Inventario | Vault | Options | Note |
|------|----------|-----------|-------|---------|------|
| `01 - Build Cluster` | `playbooks/bootstrap_k3s.yml` | `inventory.ini` | `k3s-secrets` | `--become` | Prima esecuzione |
| `02 - Deploy Apps` | `playbooks/deploy_k8s_apps.yml` | `localhost` | — | — | GitOps continuo |
| `99 - Backup` | `playbooks/backup_data.yml` | `inventory.ini` | `backup-secrets` | `--become` | Schedulato (CRON: `0 3 * * *`) |
| `98 - Restore` | `playbooks/restore_backup.yml` | `inventory.ini` | `backup-secrets` | `--become` | Solo per emergenze |

## ⚙️ Configurazione Avanzata

### Gestione del Kubeconfig
Dopo l'esecuzione del task `01 - Build Cluster`, il file kubeconfig viene salvato in `output/kubeconfig_master.yaml`. Per usarlo nei task successivi:

1. **Opzione 1 (Consigliata)**: Configura SemaphoreUI per mantenere i file nell'output tra esecuzioni (artifact persistence).
2. **Opzione 2**: Scarica manualmente il file e caricalo come segreto in un Environment Group `kubeconfig-secrets`.

### Webhook per GitOps
Configura un webhook in GitHub/GitLab per triggerare automaticamente il task `02 - Deploy Apps` quando vengono pushati cambiamenti in `manifests/apps/`.

### Notifiche
Configura le notifiche di SemaphoreUI per inviare alert su Slack/Email quando:
- Un task fallisce
- Il backup non riesce per 3 volte consecutive
- Viene eseguito un restore di emergenza

## 🔄 Aggiornamento del Sistema

Per aggiornare k3s o i componenti di sistema:
1. Modifica le versioni nei playbook
2. Esegui nuovamente il task `01 - Build Cluster`
3. Esegui il task `02 - Deploy Apps`

I servizi rimarranno disponibili grazie al rolling update di Kubernetes.
