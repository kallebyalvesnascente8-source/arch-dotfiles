#!/usr/bin/env bash
set -euo pipefail
shopt -s dotglob nullglob

DIR="$(cd "$(dirname "$0")" && pwd)"

if [[ $EUID -eq 0 ]]; then
    echo "Execute sem sudo."
    exit 1
fi

echo "=== ARCH DOTFILES INSTALLER ==="
echo "Hyprland + Shiori Shell"

read -rp "Restaurar as dotfiles? [s/N] " resposta
[[ "$resposta" == "s" ]] || exit 0

BACKUP="$(mktemp -d "$HOME/dotfiles-backup.XXXXXX")"

restore() {
    local path="$1"
    [[ -e "$DIR/$path" ]] || return 0

    mkdir -p "$(dirname "$HOME/$path")"

    if [[ -e "$HOME/$path" || -L "$HOME/$path" ]]; then
        mkdir -p "$(dirname "$BACKUP/$path")"
        mv "$HOME/$path" "$BACKUP/$path"
    fi

    cp -a "$DIR/$path" "$HOME/$path"
    echo "Restaurado: $path"
}

read -rp "Instalar pacotes dos repositorios atuais? [s/N] " resposta

if [[ "$resposta" == "s" ]]; then
    mapfile -t pacotes < <(
        comm -12 \
        <(LC_ALL=C sort -u "$DIR/packages.txt") \
        <(pacman -Slq | LC_ALL=C sort -u) |
        grep -vE '^(linux($|-)|grub$|sbctl$|efibootmgr$|cachyos-)'
    )

    if ((${#pacotes[@]})); then
        sudo pacman -Syu --needed "${pacotes[@]}"
    fi
fi

for arquivo in "$DIR"/.config/*; do
    restore ".config/${arquivo##*/}"
done

for arquivo in "$DIR"/.local/share/*; do
    restore ".local/share/${arquivo##*/}"
done

for arquivo in "$DIR"/shiori-shell/*; do
    restore "shiori-shell/${arquivo##*/}"
done

restore ".bashrc"

echo "Instalacao concluida!"
echo "Backup anterior: $BACKUP"
echo "Reinicie sua sessao para aplicar."
