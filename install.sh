#!/bin/bash
# Cria links simbólicos das configurações deste repositório na home.
# Arquivos que já existem são movidos para <arquivo>.bak antes.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"

link() {
    local origem="$DIR/$1" destino="$HOME/$2"
    mkdir -p "$(dirname "$destino")"
    if [ -e "$destino" ] && [ ! -L "$destino" ]; then
        mv "$destino" "$destino.bak"
        echo "backup: $destino.bak"
    fi
    ln -sfn "$origem" "$destino"
    echo "link:   $destino -> $origem"
}

link bash/bashrc                 .bashrc
link bash/bash_profile           .bash_profile
link bin/aviso-bateria.sh        .local/bin/aviso-bateria.sh
link applications/dolphin-emu.desktop .local/share/applications/dolphin-emu.desktop
for f in "$DIR"/systemd/user/*; do
    link "systemd/user/$(basename "$f")" ".config/systemd/user/$(basename "$f")"
done
for f in "$DIR"/dolphin-emu/Profiles/Wiimote/*.ini; do
    link "dolphin-emu/Profiles/Wiimote/$(basename "$f")" ".config/dolphin-emu/Profiles/Wiimote/$(basename "$f")"
done

systemctl --user daemon-reload
echo
echo "Para ativar os serviços:"
echo "  systemctl --user enable --now aviso-bateria.timer"
echo "  systemctl --user enable --now nao-suspender.service   # opcional"
