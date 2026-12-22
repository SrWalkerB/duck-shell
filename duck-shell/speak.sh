#!/bin/sh
# Ensina um idioma ao sistema, para os outros programas poderem usá-lo. Roda como administrador. Uso: speak.sh dnf|pacman pt_BR
name=$2; code=${name%_*}
case $name in [a-z][a-z]_[A-Z][A-Z]|[a-z][a-z][a-z]_[A-Z][A-Z]) ;; *) exit 9 ;; esac
case $1 in
dnf) exec dnf install -y "glibc-langpack-$code" ;;
pacman)
  sed -i "s/^# *\($name.UTF-8 UTF-8\)/\1/" /etc/locale.gen; grep -q "^$name.UTF-8" /etc/locale.gen || echo "$name.UTF-8 UTF-8" >> /etc/locale.gen
  locale-gen || exit
  # O Firefox do Arch traz só o inglês; sem internet, fica para depois.
  pacman -Q firefox >/dev/null 2>&1 || exit 0
  for p in "$(echo "$name" | tr _A-Z -a-z)" "$code"; do ! pacman -Si "firefox-i18n-$p" >/dev/null 2>&1 || { pacman -S --noconfirm --needed "firefox-i18n-$p"; break; }; done; exit 0 ;;
*) exit 9 ;;
esac
