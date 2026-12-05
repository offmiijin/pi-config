#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PKG_MANAGER=""
APT_UPDATED=0
SUDO=()
OPTIONAL_PACKAGES=()

fail() {
  printf 'Erro: %s\n' "$*" >&2
  exit 1
}

warn() {
  printf 'Aviso: %s\n' "$*" >&2
}

[[ "$(uname -s)" == "Linux" ]] || fail "este instalador oferece suporte apenas a Linux (o pi-sandbox depende de bubblewrap)."
(( EUID != 0 )) || fail "execute como usuário normal, sem sudo; o script solicita privilégios só para instalar pacotes do sistema."

if command -v apt-get >/dev/null 2>&1; then
  PKG_MANAGER=apt
elif command -v dnf >/dev/null 2>&1; then
  PKG_MANAGER=dnf
elif command -v pacman >/dev/null 2>&1; then
  PKG_MANAGER=pacman
elif command -v zypper >/dev/null 2>&1; then
  PKG_MANAGER=zypper
elif command -v apk >/dev/null 2>&1; then
  PKG_MANAGER=apk
else
  fail "gerenciador de pacotes não reconhecido. Instale bubblewrap, git e ripgrep manualmente e tente novamente."
fi

if command -v sudo >/dev/null 2>&1; then
  SUDO=(sudo)
elif command -v doas >/dev/null 2>&1; then
  SUDO=(doas)
fi

install_packages() {
  (($# > 0)) || return 0
  if ((${#SUDO[@]} == 0)); then
    warn "instalação de pacotes do sistema requer sudo ou doas."
    return 1
  fi

  case "$PKG_MANAGER" in
    apt)
      if (( APT_UPDATED == 0 )); then
        "${SUDO[@]}" apt-get update || return 1
        APT_UPDATED=1
      fi
      "${SUDO[@]}" apt-get install -y --no-install-recommends "$@"
      ;;
    dnf)
      "${SUDO[@]}" dnf install -y "$@"
      ;;
    pacman)
      "${SUDO[@]}" pacman -S --needed --noconfirm -- "$@"
      ;;
    zypper)
      "${SUDO[@]}" zypper --non-interactive install --no-recommends "$@"
      ;;
    apk)
      "${SUDO[@]}" apk add --no-progress "$@"
      ;;
  esac
}

required_packages=()
command -v bwrap >/dev/null 2>&1 || required_packages+=(bubblewrap)
command -v git >/dev/null 2>&1 || required_packages+=(git)
command -v rg >/dev/null 2>&1 || required_packages+=(ripgrep)

if ((${#required_packages[@]})); then
  printf 'Instalando dependências essenciais do sistema (%s)...\n' "$PKG_MANAGER"
  install_packages "${required_packages[@]}" || fail "não foi possível instalar as dependências essenciais."
else
  printf 'Dependências essenciais do sistema já estão disponíveis (bubblewrap, git, ripgrep).\n'
fi

if ! command -v node >/dev/null 2>&1 || ! command -v npm >/dev/null 2>&1; then
  fail "Node.js >= 24 e npm precisam estar no PATH. Exemplo com mise: mise install node@24; depois execute este script novamente."
fi

node_version="$(node -p 'process.versions.node' 2>/dev/null || true)"
if ! node -e 'process.exit(Number(process.versions.node.split(".")[0]) >= 24 ? 0 : 1)' >/dev/null 2>&1; then
  fail "Node.js $node_version encontrado; o projeto requer Node.js >= 24. Atualize-o (por exemplo, mise install node@24) e execute novamente."
fi

printf 'Instalando dependências npm do repositório...\n'
(
  cd "$ROOT_DIR"
  npm ci --ignore-scripts --no-audit --no-fund
)

ask_yes_no() {
  local question="$1"
  local answer

  if [[ ! -t 0 ]]; then
    printf '%s [n] (sem terminal interativo; ignorado)\n' "$question"
    return 1
  fi

  printf '%s [y/N]: ' "$question" > /dev/tty
  IFS= read -r answer < /dev/tty || return 1
  [[ "$answer" =~ ^[Yy]$ ]]
}

has_optional_dependency() {
  case "$1" in
    curl) command -v curl >/dev/null 2>&1 ;;
    github) command -v gh >/dev/null 2>&1 ;;
    poppler)
      command -v pdftotext >/dev/null 2>&1 && command -v pdftoppm >/dev/null 2>&1
      ;;
    docker)
      command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1
      ;;
    python)
      command -v python3 >/dev/null 2>&1 && python3 -m venv --help >/dev/null 2>&1
      ;;
  esac
}

get_optional_packages() {
  OPTIONAL_PACKAGES=()
  local feature="$1"

  case "$PKG_MANAGER:$feature" in
    apt:curl) OPTIONAL_PACKAGES=(curl) ;;
    dnf:curl) OPTIONAL_PACKAGES=(curl) ;;
    pacman:curl) OPTIONAL_PACKAGES=(curl) ;;
    zypper:curl) OPTIONAL_PACKAGES=(curl) ;;
    apk:curl) OPTIONAL_PACKAGES=(curl) ;;

    apt:github) OPTIONAL_PACKAGES=(gh) ;;
    dnf:github) OPTIONAL_PACKAGES=(gh) ;;
    pacman:github) OPTIONAL_PACKAGES=(github-cli) ;;
    zypper:github) OPTIONAL_PACKAGES=(gh) ;;
    apk:github) OPTIONAL_PACKAGES=(github-cli) ;;

    apt:poppler) OPTIONAL_PACKAGES=(poppler-utils) ;;
    dnf:poppler) OPTIONAL_PACKAGES=(poppler-utils) ;;
    pacman:poppler) OPTIONAL_PACKAGES=(poppler) ;;
    zypper:poppler) OPTIONAL_PACKAGES=(poppler-tools) ;;
    apk:poppler) OPTIONAL_PACKAGES=(poppler-utils) ;;

    apt:docker) OPTIONAL_PACKAGES=(docker.io docker-compose-v2) ;;
    dnf:docker) OPTIONAL_PACKAGES=(docker docker-compose-plugin) ;;
    pacman:docker) OPTIONAL_PACKAGES=(docker docker-compose) ;;
    zypper:docker) OPTIONAL_PACKAGES=(docker docker-compose) ;;
    apk:docker) OPTIONAL_PACKAGES=(docker docker-cli-compose) ;;

    apt:python) OPTIONAL_PACKAGES=(python3 python3-venv) ;;
    dnf:python) OPTIONAL_PACKAGES=(python3 python3-virtualenv) ;;
    pacman:python) OPTIONAL_PACKAGES=(python python-virtualenv) ;;
    zypper:python) OPTIONAL_PACKAGES=(python311 python311-venv) ;;
    apk:python) OPTIONAL_PACKAGES=(python3 py3-virtualenv) ;;
  esac
}

offer_optional() {
  local feature="$1"
  local question="$2"

  if has_optional_dependency "$feature"; then
    printf 'Opcional já disponível: %s\n' "$feature"
    return 0
  fi

  get_optional_packages "$feature"
  if ! ask_yes_no "$question"; then
    printf 'Ignorado: %s\n' "$feature"
    return 0
  fi

  if ((${#OPTIONAL_PACKAGES[@]} == 0)); then
    warn "não há mapeamento de pacotes para $feature em $PKG_MANAGER."
    return 0
  fi

  if ! install_packages "${OPTIONAL_PACKAGES[@]}"; then
    warn "não foi possível instalar $feature; as outras opções continuarão."
    return 0
  fi

  if ! has_optional_dependency "$feature"; then
    warn "$feature não ficou totalmente disponível após a instalação. Confira os pacotes da sua distribuição."
    return 0
  fi

  printf 'Instalado: %s\n' "$feature"
}

printf '\nDependências opcionais — responda y para instalar ou n para pular.\n'
offer_optional curl 'Instalar curl? Necessário para o sandbox_fetch.'
offer_optional github 'Instalar GitHub CLI (gh)? Necessário para a extensão pi-github; a autenticação é configurada separadamente.'
offer_optional poppler 'Instalar Poppler? Necessário para extrair texto de PDFs e fazer OCR de PDFs escaneados.'
offer_optional docker 'Instalar Docker e Compose V2? Necessário apenas para executar o SearXNG local.'
offer_optional python 'Instalar Python 3 e suporte a venv? Pré-requisito do renderer Playwright opcional.'

printf '\nInstalação concluída. Execute /doctor no Pi para diagnosticar o ambiente.\n'
printf 'Para autenticar o GitHub CLI, use: gh auth login\n'
printf 'Para instalar o renderer web, use: /web_search config renderer install\n'
