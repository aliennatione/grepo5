#!/bin/bash
set -e

# Scarica l'ultima versione stabile di cert-manager
CERT_MANAGER_VERSION="v1.15.1"
DEST_DIR="manifests/base"

echo "Scaricando cert-manager $CERT_MANAGER_VERSION..."
curl -L "https://github.com/cert-manager/cert-manager/releases/download/${CERT_MANAGER_VERSION}/cert-manager.yaml" -o "${DEST_DIR}/00-cert-manager.yaml"

echo "Verifica del file scaricato..."
if ! kubectl apply --dry-run=client -f "${DEST_DIR}/00-cert-manager.yaml" >/dev/null 2>&1; then
    echo "⚠️ Attenzione: Il file potrebbe non essere compatibile con la tua versione di Kubernetes."
    echo "Verifica manualmente il contenuto del file prima di applicarlo."
elso
    echo "✅ File cert-manager verificato con successo."
fi

echo ""
echo "Per applicare cert-manager manualmente:"
echo "kubectl apply -f ${DEST_DIR}/00-cert-manager.yaml"
echo ""
echo "Attesa raccomandata dopo l'installazione: 60 secondi"
echo "Verifica con: kubectl get pods -n cert-manager"
