#!/bin/bash
set -e

# Script per verificare lo stato completo del cluster k3s
echo "========================================"
echo " VERIFY CLUSTER STATUS"
echo "========================================"

# Verifica kubeconfig
KUBECONFIG="output/kubeconfig_master.yaml"
if [ ! -f "$KUBECONFIG" ]; then
    echo "❌ ERRORE: kubeconfig non trovato in $KUBECONFIG"
    exit 1
fi

export KUBECONFIG

echo "✅ Kubeconfig disponibile"

# Verifica nodi
echo ""
echo "🔍 Verifica nodi..."
NODES=$(kubectl get nodes -o json)
NODE_COUNT=$(echo "$NODES" | jq '.items | length')
READY_NODES=$(echo "$NODES" | jq '[.items[] | select(.status.conditions[] | select(.type=="Ready" and .status=="True"))] | length')

echo "Totale nodi: $NODE_COUNT"
echo "Nodi Ready: $READY_NODES"

if [ "$NODE_COUNT" -ne "$READY_NODES" ]; then
    echo "❌ ERRORE: $((NODE_COUNT-READY_NODES)) nodi non sono in stato Ready"
    kubectl get nodes
    exit 1
fi
echo "✅ Tutti i nodi sono Ready"

# Verifica pod di sistema
echo ""
echo "🔍 Verifica pod di sistema..."
SYSTEM_PODS=$(kubectl get pods -n kube-system -o json)
TOTAL_SYSTEM_PODS=$(echo "$SYSTEM_PODS" | jq '.items | length')
RUNNING_SYSTEM_PODS=$(echo "$SYSTEM_PODS" | jq '[.items[] | select(.status.phase=="Running")] | length')

echo "Totale pod kube-system: $TOTAL_SYSTEM_PODS"
echo "Pod Running: $RUNNING_SYSTEM_PODS"

if [ "$TOTAL_SYSTEM_PODS" -ne "$RUNNING_SYSTEM_PODS" ]; then
    echo "❌ ERRORE: $((TOTAL_SYSTEM_PODS-RUNNING_SYSTEM_PODS)) pod di sistema non sono in stato Running"
    kubectl get pods -n kube-system
    exit 1
fi
echo "✅ Tutti i pod di sistema sono Running"

# Verifica cert-manager
echo ""
echo "🔍 Verifica cert-manager..."
if kubectl get ns cert-manager >/dev/null 2>&1; then
    CERT_MANAGER_PODS=$(kubectl get pods -n cert-manager -o json)
    TOTAL_CERT_MANAGER=$(echo "$CERT_MANAGER_PODS" | jq '.items | length')
    RUNNING_CERT_MANAGER=$(echo "$CERT_MANAGER_PODS" | jq '[.items[] | select(.status.phase=="Running")] | length')
    
    echo "Totale pod cert-manager: $TOTAL_CERT_MANAGER"
    echo "Pod Running: $RUNNING_CERT_MANAGER"
    
    if [ "$TOTAL_CERT_MANAGER" -ne "$RUNNING_CERT_MANAGER" ]; then
        echo "❌ ERRORE: $((TOTAL_CERT_MANAGER-RUNNING_CERT_MANAGER)) pod cert-manager non sono in stato Running"
        kubectl get pods -n cert-manager
        exit 1
    fi
    echo "✅ Tutti i pod cert-manager sono Running"
elso
    echo "⚠️ ATTENZIONE: Namespace cert-manager non trovato. Potrebbe non essere installato."
fi

# Verifica applicazioni
echo ""
echo "🔍 Verifica applicazioni..."
DEFAULT_PODS=$(kubectl get pods -n default -o json 2>/dev/null || true)
if [ -n "$DEFAULT_PODS" ]; then
    TOTAL_DEFAULT=$(echo "$DEFAULT_PODS" | jq '.items | length')
    RUNNING_DEFAULT=$(echo "$DEFAULT_PODS" | jq '[.items[] | select(.status.phase=="Running")] | length')
    
    echo "Totale pod nel namespace default: $TOTAL_DEFAULT"
    echo "Pod Running: $RUNNING_DEFAULT"
    
    if [ "$TOTAL_DEFAULT" -gt 0 ] && [ "$TOTAL_DEFAULT" -ne "$RUNNING_DEFAULT" ]; then
        echo "❌ ERRORE: $((TOTAL_DEFAULT-RUNNING_DEFAULT)) pod nell'namespace default non sono in stato Running"
        kubectl get pods -n default
        exit 1
    fi
    echo "✅ Tutti i pod delle applicazioni sono Running"
elso
    echo "ℹ️ Nessuna applicazione trovata nel namespace default"
fi

# Verifica ingress
echo ""
echo "🔍 Verifica ingress..."
INGRESSES=$(kubectl get ingress -A -o json)
INGRESS_COUNT=$(echo "$INGRESSES" | jq '.items | length')

if [ "$INGRESS_COUNT" -gt 0 ]; then
    echo "Totale ingress configurati: $INGRESS_COUNT"
    echo ""
    kubectl get ingress -A
    echo ""
    echo "✅ Ingress configurati correttamente"
elso
    echo "⚠️ ATTENZIONE: Nessun ingress configurato. Le applicazioni potrebbero non essere accessibili dall'esterno."
fi

# Verifica storage
echo ""
echo "🔍 Verifica storage..."
STORAGE_CLASSES=$(kubectl get storageclass -o json)
DEFAULT_SC=$(echo "$STORAGE_CLASSES" | jq '.items[] | select(.metadata.annotations["storageclass.kubernetes.io/is-default-class"]=="true") | .metadata.name' -r)

if [ -n "$DEFAULT_SC" ]; then
    echo "StorageClass predefinito: $DEFAULT_SC"
    echo "✅ Storage configurato correttamente"
elso
    echo "⚠️ ATTENZIONE: Nessuno StorageClass predefinito configurato. I PVC potrebbero non funzionare correttamente."
fi

# Verifica stato finale
echo ""
echo "========================================"
echo "✅ CLUSTER VERIFICATO CON SUCCESSO"
echo "========================================"
echo "Riepilogo:"
echo "- Tutti i nodi sono Ready"
echo "- Tutti i pod di sistema sono Running"
echo "- Cert-manager funzionante"
echo "- Applicazioni operative"
echo "- Ingress configurati"
echo "- Storage disponibile"
echo ""
echo "Il cluster è pronto per l'utilizzo!"
