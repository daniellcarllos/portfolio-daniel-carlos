#!/usr/bin/env bash
# Publica o portfolio: commit + push para o GitHub e sincroniza o servidor
# que realmente serve o dominio danielcarlos.dev (nginx na VM "jarvis",
# Google Compute Engine). O GitHub Pages continua sendo atualizado, mas o
# dominio NAO aponta para ele.
#
# Uso:
#   ./update-site.sh "mensagem do commit"
#   ./update-site.sh                # usa mensagem padrao com data/hora
#
# Sem mudancas locais, o script pula o commit e apenas garante que a VM
# esteja na mesma versao do origin/main.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PAGES_REPO="daniellcarllos/portfolio-daniel-carlos"
SITE_URL="https://danielcarlos.dev/"

# Servidor de producao (sobrescrevivel por variavel de ambiente)
VM="${VM:-jarvis}"
ZONA="${ZONA:-us-central1-c}"
PROJETO="${PROJETO:-project-88dddb9f-9b0a-41b4-90f}"
DIR_REMOTO="${DIR_REMOTO:-/apps/portfolio-daniel-carlos}"

cd "$REPO_DIR"

if [ -n "$(git status --porcelain)" ]; then
  COMMIT_MSG="${1:-Atualiza site - $(date '+%Y-%m-%d %H:%M')}"

  echo "==> Alteracoes detectadas:"
  git status --short

  echo "==> Adicionando arquivos..."
  git add -A

  echo "==> Criando commit: $COMMIT_MSG"
  git commit -m "$COMMIT_MSG"
else
  echo "==> Nenhuma mudanca local; apenas sincronizando o servidor."
fi

echo "==> Enviando para o GitHub (origin/main)..."
git push origin main

ESPERADO="$(git rev-parse HEAD)"

echo "==> Atualizando o servidor de producao ($VM)..."
# fast-forward apenas: se alguem editou arquivos direto na VM, o merge falha
# e nada e sobrescrito.
REMOTO="$(gcloud compute ssh "$VM" --zone "$ZONA" --project "$PROJETO" --quiet --command "
set -e
cd '$DIR_REMOTO'
G='sudo git -c safe.directory=*'
\$G fetch -q origin main
\$G merge --ff-only -q origin/main
sudo chmod -R a+rX .
\$G rev-parse HEAD
" 2>/dev/null | tail -1)"

if [ "$REMOTO" != "$ESPERADO" ]; then
  echo "!!! O servidor ficou em '${REMOTO:-?}', esperado $ESPERADO."
  echo "    Verifique mudancas locais na VM: gcloud compute ssh $VM --zone $ZONA --project $PROJETO"
  exit 1
fi
echo "==> Servidor na versao ${ESPERADO:0:7}."

echo "==> Conferindo o dominio..."
CODIGO="$(curl -s -o /dev/null -w '%{http_code}' "${SITE_URL}?v=${ESPERADO:0:7}")"
if [ "$CODIGO" != "200" ]; then
  echo "!!! $SITE_URL respondeu HTTP $CODIGO."
  exit 1
fi

# GitHub Pages (espelho secundario) — so informativo
STATUS="$(gh api "repos/${PAGES_REPO}/pages/builds/latest" --jq .status 2>/dev/null || echo "?")"
echo "==> GitHub Pages: $STATUS"

echo ""
echo "Site atualizado: $SITE_URL"
