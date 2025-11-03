# 🥇 Golden Repo – Infrastructure as Code Completo e Ottimizzato

Questo repository è un sistema **auto-costruente** che abilita la creazione e gestione di un cluster k3s operativo da zero, completo di servizi HTTPS, backup automatici e procedure di disaster recovery documentate. Progettato per essere robusto e facile da mantenere, aderisce ai principi GitOps per un deployment continuo e affidabile.

## Descrizione

Il "Golden Repo" fornisce una soluzione Infrastructure as Code (IaC) chiavi in mano, permettendo di provisionare infrastrutture virtuali su Hetzner Cloud, installare un cluster Kubernetes leggero (k3s), configurare servizi essenziali come la gestione dei certificati (Cert-Manager) e il routing del traffico (Traefik), e implementare solide strategie di backup e ripristino con Restic. L'automazione è gestita tramite Ansible e OpenTofu, con un'integrazione fluida per l'automazione CI/CD basata su GitOps tramite SemaphoreUI.

## Funzionalità Principali

*   **Provisioning Infrastruttura**: Crea e gestisce macchine virtuali e reti su Hetzner Cloud utilizzando OpenTofu.
*   **Installazione Cluster k3s**: Distribuisce un cluster k3s completo su nodi configurati, inclusa la configurazione di Traefik come Ingress Controller.
*   **Configurazione HTTPS automatica**: Gestione dei certificati SSL/TLS tramite Cert-Manager e Let's Encrypt, integrato con Traefik Middleware.
*   **Backup e Restore Dati**: Implementa backup automatici dei dati persistenti e del database etcd del cluster su storage compatibile S3 o SSH con Restic.
*   **Disaster Recovery (DR)**: Fornisce una procedura completa e documentata per la ricostruzione dell'intero sistema in caso di perdita totale degli host.
*   **Automazione CI/CD GitOps**: Integrazione con SemaphoreUI per un deployment automatico e continuo delle applicazioni e dei componenti del cluster basato su repository Git.
*   **Hardening del Sistema**: Configurazioni di sicurezza di base applicate ai nodi tramite ruoli Ansible.
*   **Gestione Configurazione**: Utilizzo di Ansible per la configurazione granulare di tutti i componenti del sistema e del cluster.

## Tecnologie Utilizzate

*   **Ansible**: Per la gestione della configurazione e l'orchestrazione del deployment di k3s e dei servizi.
*   **k3s**: Distribuzione Kubernetes leggera e certificata, inclusa l'integrazione di Traefik come Ingress Controller.
*   **OpenTofu**: Per il provisioning dell'infrastruttura su Hetzner Cloud.
*   **Hetzner Cloud**: Fornitore di servizi cloud per le risorse infrastrutturali.
*   **Cert-Manager**: Per la gestione automatica dei certificati SSL/TLS con Let's Encrypt.
*   **Traefik**: Come Ingress Controller e per la gestione del traffico HTTP/HTTPS, inclusi middleware per redirezioni e sicurezza.
*   **Restic**: Per backup cifrati, deduplicati e efficienti su diverse destinazioni di storage (es. S3, SSH).
*   **SemaphoreUI**: Piattaforma di automazione e CI/CD per l'implementazione di flussi GitOps.
*   **cloud-init**: Per la configurazione iniziale delle VM al primo avvio, inclusa la creazione dell'utente `deployer` e l'impostazione di base.
*   **kubectl**: Strumento a riga di comando per interagire con il cluster Kubernetes.
*   **jq**: Per l'elaborazione di output JSON negli script di verifica.

## Struttura del Progetto

Il repository è organizzato in modo modulare per separare le diverse responsabilità:

```
my-golden-repo/
├── .gitignore               # Definizioni per file da ignorare
├── README.md                # Questo file
├── SEMAPHORE_SETUP.md       # Guida alla configurazione di SemaphoreUI
├── DR_PROCEDURE.md          # Procedura completa di Disaster Recovery
├── setup-scripts/           # Script utili per setup e verifica
│   ├── download-cert-manager.sh # Script per scaricare i manifest di Cert-Manager
│   └── verify-cluster.sh    # Script per verificare lo stato del cluster
├── inventory/               # Inventari Ansible, generati automaticamente
│   └── inventory.ini
├── roles/                   # Ruoli Ansible riutilizzabili
│   ├── common_config/       # Configurazione comune del sistema e hardening
│   └── k3s_install/         # Installazione e configurazione del cluster k3s
├── playbooks/               # Playbook Ansible per le operazioni principali
│   ├── bootstrap_k3s.yml    # Avvio del cluster k3s
│   ├── deploy_k8s_apps.yml  # Deployment delle applicazioni Kubernetes
│   ├── backup_data.yml      # Esecuzione dei backup
│   └── restore_backup.yml   # Ripristino dei dati
├── manifests/               # Manifest Kubernetes per componenti base e applicazioni
│   ├── base/                # Namespace, Cert-Manager, ClusterIssuer, configurazione Traefik
│   └── apps/                # Applicazioni di esempio (es. whoami)
└── terraform/               # Moduli OpenTofu per il provisioning dell'infrastruttura
    ├── main.tf              # Definizione delle risorse Hetzner Cloud
    ├── variables.tf         # Variabili di input per OpenTofu
    ├── outputs.tf           # Output utili da OpenTofu
    ├── providers.tf         # Configurazione dei provider OpenTofu
    ├── backend.tf           # Configurazione del backend di stato OpenTofu
    └── templates/           # Template per cloud-init e inventory.ini
```

## Installazione e Utilizzo

Per avviare il tuo cluster k3s da zero su Hetzner Cloud:

### Prerequisiti

*   Account Hetzner Cloud con un token API generato.
*   Una chiave SSH pubblica caricata nel tuo account Hetzner Cloud e la corrispondente chiave privata sulla tua macchina locale (es. `~/.ssh/id_ed25519.pub`).
*   OpenTofu (o Terraform compatibile) e Ansible installati localmente.
*   Questo repository clonato.

### Setup Rapido

1.  **Clona il repository**:
    ```bash
    git clone https://github.com/your-username/my-golden-repo.git
    cd my-golden-repo
    ```

2.  **Configura le variabili d'ambiente**:
    Imposta il token API di Hetzner Cloud e il percorso della tua chiave SSH privata.
    ```bash
    export HCLOUD_TOKEN="<IL_TUO_TOKEN_HETZNER>"
    export TF_VAR_hcloud_token="<IL_TUO_TOKEN_HETZNER>" # Per OpenTofu
    export TF_VAR_ssh_public_key="$(cat ~/.ssh/id_ed25519.pub)" # Assicurati che il percorso sia corretto
    export DEPLOY_SSH_KEY_PATH="~/.ssh/id_ed25519" # Percorso della chiave privata per Ansible
    ```
    _Nota_: Per `ssh_key_ids`, puoi preconfigurare gli ID delle chiavi SSH direttamente in `terraform/variables.tf` o passandoli come `--var 'ssh_key_ids=["id1", "id2"]'` durante `tofu apply`.

3.  **Provisioning dell'infrastruttura con OpenTofu**:
    Questo creerà le VM su Hetzner Cloud e genererà il file `inventory/inventory.ini` per Ansible.
    ```bash
    cd terraform
    tofu init
    tofu apply -auto-approve
    cd ..
    ```

4.  **Installazione del cluster k3s**:
    Questo eseguirà il provisioning del software sui nodi, l'installazione di k3s e la configurazione di base del sistema.
    _Nota_: Avrai bisogno di un `vault/secrets.yml` locale o di passare direttamente il token k3s. Per il setup rapido, puoi creare un file `vault/secrets.yml` nella root del progetto (non committarlo!) con:
    ```yaml
    ---
    vault_k3s_token: "il_tuo_token_segreto_k3s" # Genera con 'openssl rand -hex 16'
    ```
    Oppure, passa il token direttamente con `--extra-vars`:
    ```bash
    ansible-playbook -i inventory/inventory.ini playbooks/bootstrap_k3s.yml --extra-vars "vault_k3s_token=<IL_TUO_TOKEN_K3S>"
    ```

5.  **Deployment delle applicazioni e servizi base**:
    Questo applicherà i manifest Kubernetes per Cert-Manager, ClusterIssuers, Traefik Middleware e le applicazioni di esempio.
    ```bash
    ansible-playbook playbooks/deploy_k8s_apps.yml
    ```
    _Assicurati di modificare gli indirizzi email e i domini nei manifest in `manifests/base/` e `manifests/apps/whoami/` prima di questo passo._

### Documentazione Aggiuntiva

*   **Configurazione SemaphoreUI**: Per istruzioni dettagliate su come integrare questo repository con SemaphoreUI per il CI/CD GitOps, consulta [SEMAPHORE_SETUP.md](SEMAPHORE_SETUP.md).
*   **Procedura di Disaster Recovery**: Per la procedura completa su come ricostruire il sistema da zero, consulta [DR_PROCEDURE.md](DR_PROCEDURE.md).

### Checklist di Verifica Post-Deployment

Dopo aver completato il deployment, si consiglia di eseguire i seguenti controlli:

*   [ ] Tutti i nodi k3s sono in stato `Ready` (`kubectl get nodes`).
*   [ ] Tutti i pod di sistema e delle applicazioni sono in stato `Running` (`kubectl get pods -A`).
*   [ ] L'IngressRoute per le applicazioni di esempio (es. `whoami`) funziona correttamente e le applicazioni sono accessibili esternamente.
*   [ ] I certificati SSL sono validi e non scaduti (verifica con `openssl s_client -connect <TUA_APP_DOMAIN>:443 -servername <TUA_APP_DOMAIN>`).
*   [ ] Il backup automatico è configurato e funzionante (controlla i task schedulati e lo stato del repository Restic).

È possibile utilizzare lo script `setup-scripts/verify-cluster.sh` per una verifica automatizzata.

## Contribuire

Questo repository segue le best practice GitOps. Tutte le modifiche al codice devono passare attraverso Pull Request (PR) e, idealmente, test automatici.

Se desideri contribuire, segnalare problemi o suggerire miglioramenti:
1.  Apri una [Issue](https://github.com/your-username/my-golden-repo/issues) per discutere la tua proposta o il problema riscontrato.
2.  Effettua un fork del repository.
3.  Crea un nuovo branch per le tue modifiche.
4.  Applica le modifiche e assicurati che non ci siano regressioni.
5.  Invia una Pull Request con una descrizione chiara delle modifiche.

## Licenza

Questo progetto è rilasciato sotto licenza MIT. Per maggiori dettagli, consulta il file `LICENSE` (non incluso in questo output, ma generalmente presente in un repository open-source).
