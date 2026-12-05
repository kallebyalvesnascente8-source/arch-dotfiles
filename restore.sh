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

# LEBINHO_EXTRAS

echo "Instalando pacotes do AUR..."

if command -v paru >/dev/null; then
    paru -S --needed $(cat "$DIR/aur-packages.txt")
elif command -v yay >/dev/null; then
    yay -S --needed $(cat "$DIR/aur-packages.txt")
else
    echo "AUR helper nao encontrado."
fi

mkdir -p "$HOME/Music"
systemctl --user enable mpd.service

WALL="$(xdg-user-dir PICTURES)/Wallpaper"
mkdir -p "$WALL"

if [ -d "$DIR/wallpapers-current" ]; then
    cp -a "$DIR/wallpapers-current/." "$WALL/"
fi

echo "Verificando Quickshell..."

if ! CHECK=$(qs --private-check-compat 2>&1) || [ -n "$CHECK" ]; then
    BUILD=$(mktemp -d)
    git clone https://gitlab.archlinux.org/archlinux/packaging/packages/quickshell.git "$BUILD/quickshell"
    (cd "$BUILD/quickshell" && makepkg -si)
    qs --private-check-compat
fi

echo "Configuracoes adicionais concluidas."

# KEYRING_SETUP
sudo pacman -S --needed gnome-keyring libsecret seahorse

PAM=/etc/pam.d/greetd

if [ -f "$PAM" ]; then
    sudo cp -n "$PAM" "$PAM.bak"

    if ! grep -qE '^auth.*pam_gnome_keyring.so' "$PAM"; then
        echo 'auth optional pam_gnome_keyring.so' | sudo tee -a "$PAM"
    fi

    if ! grep -qE '^session.*pam_gnome_keyring.so' "$PAM"; then
        echo 'session optional pam_gnome_keyring.so auto_start' | sudo tee -a "$PAM"
    fi
fi
