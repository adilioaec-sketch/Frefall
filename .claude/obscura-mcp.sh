#!/usr/bin/env bash
# Inicia o servidor MCP do Obscura (https://github.com/h4ckf0r0day/obscura).
# Na primeira execução baixa o binário oficial (versão e SHA-256 fixos).
# Nada pode ir para stdout antes do exec: é o canal do protocolo MCP.
set -euo pipefail

VERSION=v0.3.0
SHA256=ec768f4ebe0148c32985e62114397a86974691e9f0364d14b24057aab4df1bdd
ASSET=obscura-x86_64-linux.tar.gz
DIR="${XDG_CACHE_HOME:-$HOME/.cache}/obscura/$VERSION"

if [ "$(uname -s)-$(uname -m)" != "Linux-x86_64" ]; then
  echo "obscura-mcp.sh: só há suporte a Linux x86_64" >&2
  exit 1
fi

if [ ! -x "$DIR/obscura" ]; then
  mkdir -p "$DIR"
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  curl -sSfL -o "$tmp/$ASSET" \
    "https://github.com/h4ckf0r0day/obscura/releases/download/$VERSION/$ASSET"
  echo "$SHA256  $tmp/$ASSET" | sha256sum -c - >&2
  tar xzf "$tmp/$ASSET" -C "$tmp" obscura obscura-worker
  mv "$tmp/obscura-worker" "$tmp/obscura" "$DIR/"
  rm -rf "$tmp"
  trap - EXIT
fi

exec "$DIR/obscura" mcp ${HTTPS_PROXY:+--proxy "$HTTPS_PROXY"}
