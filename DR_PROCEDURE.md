# 🛡️ Disaster Recovery – Procedura Completa

> **Obiettivo**: Ricostruire l'intero sistema da zero dopo la perdita totale degli host.

## ⚠️ Prerequisiti
- [ ] **Codice sorgente**: Repository Git `my-golden-repo` disponibile e aggiornato
- [ ] **Credenziali**:
  - Token API Hetzner Cloud
  - Chiavi SSH per il deployer
  - Vault con tutti i segreti (`vault_k3s_token`, `vault_restit_password`, credenziali S3)
- [ ] **Backup verificato**: Almeno un backup completo e verificato in Restic
- [ ] **Ambiente di test**: Prima di eseguire in produzione, testa la procedura in un ambiente isolato

## 🔁 Fase 1: Ricostruzione dell'Infrastruttura Fisica/Virtuale

### 1.1 Provisioning delle VM con OpenTofu
```bash
cd terraform
# Configura le variabili d'ambiente
export HCLOUD_TOKEN="tuo_token_qui"
export TF_VAR_ssh_key_names='["nome-chiave-in-hetzner"]'

# Applica la configurazione
tofu init
tofu apply -auto-approve
cd ..
```

### 1.2 Verifica della connettività
```bash
ansible all -i inventory/inventory.ini -m ping
```
> **Atteso**: Tutti gli host rispondono con "SUCCESS"

## 🔄 Fase 2: Ricostruzione del Cluster k3s

### 2.1 Esecuzione del bootstrap
```bash
ansible-playbook -i inventory/inventory.ini playbooks/bootstrap_k3s.yml \
  --extra-vars "vault_k3s_token=tuo_token_segreto"
```

### 2.2 Verifica del cluster
```bash
export KUBECONFIG=output/kubeconfig_master.yaml
kubectl get nodes
kubectl get pods -A
```
> **Atteso**: Tutti i nodi in stato "Ready", tutti i pod di sistema in stato "Running"

## 🗃️ Fase 3: Ripristino dei Dati Persistenti

### 3.1 Preparazione delle directory di ripristino
```bash
ansible k3s -i inventory/inventory.ini -m file \
  -a "path=/mnt/restored_data state=directory owner=deployer group=deployer mode=0755" \
  --become
```

### 3.2 Esecuzione del restore
```bash
ansible-playbook -i inventory/inventory.ini playbooks/restore_backup.yml \
  --extra-vars "@vault/backup-secrets.yml"
```

### 3.3 Verifica dell'integrità dei dati
```bash
ansible k3s -i inventory/inventory.ini -m shell \
  -a "ls -la /mnt/restored_data && du -sh /mnt/restored_data" \
  --become
```

## 🚀 Fase 4: Deployment delle Applicazioni

### 4.1 Applicazione dei manifest
```bash
ansible-playbook playbooks/deploy_k8s_apps.yml
```

### 4.2 Verifica della funzionalità completa
```bash
# Verifica i pod
kubectl get pods -n default

# Verifica l'accesso esterno (sostituisci con il tuo dominio)
curl -v https://whoami.tuo-dominio.it

# Verifica i certificati
openssl s_client -connect whoami.tuo-dominio.it:443 -servername whoami.tuo-dominio.it | grep "Verify return code"
```

## 💡 Fase 5: Validazione Finale e Monitoraggio

### 5.1 Checklist post-restore
- [ ] Tutti i servizi sono accessibili
- [ ] I dati applicativi sono integri (confronta checksum con backup)
- [ ] I certificati SSL sono validi e non scaduti
- [ ] Il backup automatico è nuovamente attivo
- [ ] I log di sistema non mostrano errori critici

### 5.2 Comunicazione agli stakeholder
Dopo aver verificato che tutto funziona:
1. Comunica la ripresa del servizio
2. Documenta l'incidente e le lezioni apprese
3. Pianifica un post-mortem per migliorare la resilienza

## 🚨 Procedure di Emergenza Alternative

### Scenario: Il backup Restic non è disponibile
1. Ricostruisci l'infrastruttura (Fasi 1-2)
2. Deploya le applicazioni con dati puliti (Fase 4)
3. Recupera i dati critici da fonti alternative (es. database esterni, export manuali)

### Scenario: Hetzner Cloud non disponibile
1. Modifica `terraform/main.tf` per usare un provider alternativo (es. DigitalOcean)
2. Aggiorna le variabili in `terraform/variables.tf`
3. Procedi con le fasi rimanenti utilizzando la nuova infrastruttura

## 📊 Metriche di Successo DR
- **RTO (Recovery Time Objective)**: < 2 ore dall'inizio della procedura
- **RPO (Recovery Point Objective)**: Perdita dati < 24 ore (in base alla frequenza dei backup)
- **Integrità dati**: 100% dei dati critici ripristinati correttamente

> **Importante**: Esegui questa procedura di test almeno ogni 3 mesi per garantire l'efficacia del piano di disaster recovery.
