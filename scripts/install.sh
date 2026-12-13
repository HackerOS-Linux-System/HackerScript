#!/bin/bash
# Instaluje hackerc z wydania na GitHubie.
#   VERSION=0.7 TARGET_DIR=/usr/bin scripts/install.sh
set -euo pipefail

VERSION="${VERSION:-0.7}"
TARGET_DIR="${TARGET_DIR:-/usr/bin}"
URL="https://github.com/HackerOS-Linux-System/HackerScript/releases/download/v$VERSION/hackerc"
TEMP_FILE=$(mktemp)
trap 'rm -f "$TEMP_FILE" "$TEMP_FILE.sha256"' EXIT

echo "Pobieranie hackerc $VERSION..."
curl -fsSL "$URL" -o "$TEMP_FILE"

# Starsze wydania (do 0.6 wlacznie) nie maja pliku z suma kontrolna.
if curl -fsSL "$URL.sha256" -o "$TEMP_FILE.sha256" 2>/dev/null; then
    expected=$(cut -d' ' -f1 "$TEMP_FILE.sha256")
    actual=$(sha256sum "$TEMP_FILE" | cut -d' ' -f1)
    if [ "$expected" != "$actual" ]; then
        echo "BLAD: suma SHA-256 sie nie zgadza - przerywam." >&2
        exit 1
    fi
    echo "Suma SHA-256 zgodna."
else
    echo "UWAGA: wydanie $VERSION nie ma pliku .sha256 - pobrany plik nie zostal zweryfikowany." >&2
fi

chmod +x "$TEMP_FILE"
SUDO=""
[ -w "$TARGET_DIR" ] || SUDO="sudo"
$SUDO install -m 755 "$TEMP_FILE" "$TARGET_DIR/hackerc"
echo "Zainstalowano $TARGET_DIR/hackerc"
