#!/bin/bash -x

NAMESPACE_SMB='smb-csi'
HELM_VALUES='csi-smb.helm.yaml'
RELEASE_VERIONS='v1.20.3'
RELEASE_NAME='csi-driver-smb'
CHART_NAME='csi-driver-smb/csi-driver-smb'
KUBECTL='microk8s.kubectl'

if [ "${1:-install}" != 'install' ]; then
  "$KUBECTL" delete -f ~/GIT/k8s/apps/recipes
  "$KUBECTL" delete -f ~/GIT/k8s/apps/stormshot
  "$KUBECTL" delete -f ~/GIT/k8s/apps/versions
  "$KUBECTL" delete -f ~/GIT/k8s/apps/web
  "$KUBECTL" delete -f ~/GIT/k8s/production/pv-smb-volumes
  helm uninstall -n "$NAMESPACE_SMB" "$RELEASE_NAME"
  "$KUBECTL" delete -f ~/GIT/k8s/production/microk8s.1.36/traefic.crd.yaml
  "$KUBECTL" delete namespace "$NAMESPACE_SMB"

else

  "$KUBECTL" create namespace "$NAMESPACE_SMB"
  "$KUBECTL" create -f ~/GIT/k8s/production/microk8s.1.36/traefic.crd.yaml
  helm install -n "$NAMESPACE_SMB" -f "$HELM_VALUES" --version "$RELEASE_VERIONS" "$RELEASE_NAME" "$CHART_NAME"
  "$KUBECTL" create -f ~/GIT/k8s/production/pv-smb-volumes
  "$KUBECTL" create -f ~/GIT/k8s/apps/recipes
  "$KUBECTL" create -f ~/GIT/k8s/apps/stormshot
  "$KUBECTL" create -f ~/GIT/k8s/apps/versions
  "$KUBECTL" create -f ~/GIT/k8s/apps/web

fi