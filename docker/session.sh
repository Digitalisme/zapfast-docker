#!/bin/bash
# Runs inside the container's desktop session: unlocks a keyring, then keeps
# ZapFast open.
set -u

# Without a password the page would hand the WhatsApp account to anyone who
# reaches the port.
if [ -z "${PASSWORD:-}" ]; then
    zenity --error --title=ZapFast \
        --text="Set PASSWORD for this container and start it again."
    exit 1
fi

# ZapFast keeps its archive key in the Secret Service and will not start
# without one. Nobody is here to type a keyring password, so a random one
# lives in the volume beside the keyring.
secret="$HOME/.config/zapfast-keyring-password"
if [ ! -s "$secret" ]; then
    mkdir -p "$HOME/.config"
    (umask 077 && head -c 32 /dev/urandom | base64 | tr -d '\n' > "$secret")
fi
gnome-keyring-daemon --unlock --components=secrets < "$secret" > /dev/null

# "Save as" and the page's file list both use this folder.
mkdir -p "$FILE_MANAGER_PATH"
echo "XDG_DOWNLOAD_DIR=\"$FILE_MANAGER_PATH\"" > "$HOME/.config/user-dirs.dirs"
cd "$FILE_MANAGER_PATH" || exit 1

# The browser has no tray to bring a closed window back from.
while true; do
    zapfast
    sleep 2
done
