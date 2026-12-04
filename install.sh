#!/usr/bin/env bash
set -euo pipefail
UPSTREAM=https://github.com/7azu/shiori-shell.git
REV=5875295d472c25ce7c1673b1212ef62c9794ff11
DIR="$(cd "$(dirname "$0")" && pwd)"

if [[ -e "$HOME/shiori-shell" || $EUID -eq 0 ]]; then
    echo "Execute como usuario normal em um Arch novo."
    exit 1
fi

sudo pacman -Syu --needed git base-devel

git clone "$UPSTREAM" "$HOME/shiori-shell"
git -C "$HOME/shiori-shell" checkout --detach "$REV"

cd "$HOME/shiori-shell"
bash install.sh --greeter

bash "$DIR/restore.sh"
