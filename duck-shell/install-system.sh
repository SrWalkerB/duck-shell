#!/usr/bin/env bash
# A única parte que pede senha de administrador: diz ao sistema como a tela de bloqueio confere a senha.
set -euo pipefail
[[ -e /etc/pam.d/kde || -e /usr/lib/pam.d/kde ]] && { echo "O sistema já tem esse arquivo"; exit 0; }
base=password-auth; [[ -e /etc/pam.d/$base ]] || base=system-auth # o Arch só tem o segundo
sed "s/password-auth/$base/" "$(dirname "$0")/system/pam/kde" | sudo tee /etc/pam.d/kde >/dev/null && echo "Bloqueio liberado"
