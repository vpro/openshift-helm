#!/bin/bash
HELM_IMAGE=${HELM_IMAGE:-ghcr.io/vpro/openshift-helm:main}

if [ -f ~/conf/harbor.properties ] ; then
  set -a # export the variables, so docker can pass them by name
  . ~/conf/harbor.properties
  set +a
fi

# -e NAME (without value) takes the value from the environment, so the password doesn't show up in 'ps'
docker run --rm \
    -v ~/conf:/conf -v ~/.docker:/root/.docker -v ~/.kube:/root/.kube -v "$(pwd)":/workspace \
    -e HARBOR_USER \
    -e HARBOR_PASSWORD \
    "$HELM_IMAGE" /script.sh

rm -rf openshift-chart
