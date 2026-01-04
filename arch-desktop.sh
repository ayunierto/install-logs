#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$SCRIPT_DIR/arch.env"

if [[ $EUID -ne 0 ]]; then
  echo "Este script debe ejecutarse como root." >&2
  exit 1
fi

if [[ ! -f "$ENV_FILE" ]]; then
  echo "No se encontró $ENV_FILE. Crea o ajusta la configuración antes de continuar." >&2
  exit 1
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

: "${USERNAME:?Define USERNAME en arch.env}"
: "${ENABLE_SEATD_GREETD:=1}"
: "${ENABLE_AMD_STACK:=1}"
: "${INSTALL_LIB32:=0}"
: "${GREETD_USER:=greeter}"  # usuario sin privilegios para greetd/tuigreet
: "${GREETD_CMD:=tuigreet --time --remember --user-menu --cmd 'river'}"

backup_if_exists() {
  local path="$1"
  if [[ -f "$path" ]]; then
    cp "$path" "$path.bak.$(date +%s)"
  fi
}

user_in_group() {
  local user="$1" group="$2"
  id -nG "$user" | tr ' ' '\n' | grep -qx "$group"
}

ensure_seatd_greetd() {
  if [[ "$ENABLE_SEATD_GREETD" -ne 1 ]]; then
    echo "Omitiendo seatd/greetd (ENABLE_SEATD_GREETD=0)."
    return
  fi

  pacman -S --noconfirm seatd greetd tuigreet
  systemctl enable seatd.service

  if ! id "$GREETD_USER" >/dev/null 2>&1; then
    useradd --system --shell /usr/bin/nologin --home /var/lib/greetd "$GREETD_USER"
  fi

  if ! user_in_group "$USERNAME" seat; then
    gpasswd --add "$USERNAME" seat
  fi

  local cfg="/etc/greetd/config.toml"
  backup_if_exists "$cfg"
  cat > "$cfg" <<EOF
[terminal]
shell = "/bin/bash"

[default_session]
command = "$GREETD_CMD"
user = "$GREETD_USER"
EOF

  systemctl enable greetd.service
}

ensure_amd_stack() {
  if [[ "$ENABLE_AMD_STACK" -ne 1 ]]; then
    echo "Omitiendo pila AMD (ENABLE_AMD_STACK=0)."
    return
  fi

  local pkgs=(mesa vulkan-radeon)
  if [[ -f /sys/module/amdgpu ]]; then
    pkgs+=(xf86-video-amdgpu)
  fi

  if [[ "$INSTALL_LIB32" -eq 1 ]]; then
    if ! grep -q "\[multilib\]" /etc/pacman.conf; then
      echo "Multilib no está habilitado; omitiendo lib32.*"
    else
      pkgs+=(lib32-mesa lib32-vulkan-radeon)
    fi
  fi

  pacman -S --noconfirm "${pkgs[@]}"
}

ensure_seatd_greetd
ensure_amd_stack

echo "Configuración de escritorio completada."