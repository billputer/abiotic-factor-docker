#!/usr/bin/env bash

set -euo pipefail
set -v

setup_steam_repository() {
  echo steam steam/question select "I AGREE" | debconf-set-selections
  echo steam steam/license note "" | debconf-set-selections
  dpkg --add-architecture i386
}

install_steam_packages() {
  apt-get update -y
  apt-get install -y --no-install-recommends \
    ca-certificates \
    locales \
    steamcmd \
    jq \
    curl \
    wget \
    zip \
    unzip \
    sudo \
    gosu \
    dos2unix
  rm -rf /var/lib/apt/lists/*
}

setup_locale() {
  locale-gen en_US.UTF-8
}

main() {
  setup_steam_repository
  install_steam_packages
  setup_locale
}

main "$@"
