FROM ubuntu:26.04

ARG DEBIAN_FRONTEND=noninteractive

LABEL org.opencontainers.image.description="ubuntu with kubernetes, docker, oc, helm, used in ci/cd tasks"
LABEL maintainer="digitaal-techniek@vpro.nl,michiel@mmprogrami.nl"

ENV HELM_VERSION=4.3.0-1
ENV TZ=Europe/Amsterdam

RUN apt-get update &&\
  apt-get -y upgrade &&\
  apt-get -y install tzdata curl gnupg libxml2-utils make docker.io ca-certificates sudo gpg apt-transport-https && \
  ln -snf "/usr/share/zoneinfo/$TZ" /etc/localtime && \
  echo "$TZ" > /etc/timezone && \
  apt-get clean && rm -rf /var/lib/apt/lists/*


RUN cd /tmp && \
    ARCH=$(dpkg --print-architecture) && \
    case "$ARCH" in \
      amd64) OC_SUFFIX="" ;; \
      *)     OC_SUFFIX="-${ARCH}" ;; \
    esac && \
    curl -fLO https://mirror.openshift.com/pub/openshift-v5/clients/ocp/stable/openshift-client-linux${OC_SUFFIX}.tar.gz && \
    curl -fsSL https://mirror.openshift.com/pub/openshift-v5/clients/ocp/stable/sha256sum.txt | grep " openshift-client-linux${OC_SUFFIX}.tar.gz$" | sha256sum -c - && \
    tar -xvf openshift-client-linux${OC_SUFFIX}.tar.gz &&  \
    mv oc /usr/local/bin &&\
    chmod +x /usr/local/bin/oc &&\
    mv kubectl /usr/local/bin &&\
    chmod +x /usr/local/bin/kubectl &&\
    rm -f *


RUN curl -fsSL https://packages.buildkite.com/helm-linux/helm-debian/gpgkey | gpg --dearmor -o /usr/share/keyrings/helm.gpg &&\
     echo "deb [signed-by=/usr/share/keyrings/helm.gpg] https://packages.buildkite.com/helm-linux/helm-debian/any/ any main" > /etc/apt/sources.list.d/helm-stable-debian.list &&\
     apt-get update &&\
     apt-get -y install helm=$HELM_VERSION &&\
     apt-get clean && rm -rf /var/lib/apt/lists/*


ENV KANIKO_SCRIPTS=/
ENV HELM_SCRIPTS=/

COPY --from=ghcr.io/npo-poms/kaniko:13 /dockerfile-functions.sh $KANIKO_SCRIPTS
COPY scripts/* $HELM_SCRIPTS


RUN chmod +x /script.sh && \
    mkdir /workspace

WORKDIR /workspace

# Use bash for the RUN instructions below (this does not change the shell of containers started from the image)
SHELL ["/bin/bash", "-c"]


RUN date > /DOCKER.BUILD
