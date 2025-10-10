#!/usr/bin/env sh
# YaPB module installer (bots)
# Установщик модуля YaPB (боты)

set -eu

HLDS_DIR=${1:-/home/steam/steamcmd/hlds}
CS_DIR="$HLDS_DIR/cstrike"
ADDONS_DIR="$CS_DIR/addons/yapb"

echo "[module:yapb] Installing to: $ADDONS_DIR"
mkdir -p "$ADDONS_DIR"

# Download latest YaPB release
# Скачиваем последний релиз YaPB
TMP_DIR=$(mktemp -d)
cd "$TMP_DIR"
ARCHIVE="yapb.zip"
wget -q -O "$ARCHIVE" https://yapb.ru/downloads/yapb-latest.zip || wget -q -O "$ARCHIVE" https://github.com/yapb/yapb/releases/latest/download/yapb.zip
unzip -q "$ARCHIVE"

# Copy files into cstrike
# Копируем файлы в cstrike
cp -r addons/* "$CS_DIR/addons/" 2>/dev/null || true
cp -r liblist.gam* "$CS_DIR/" 2>/dev/null || true

# Enable metamod if present
# Включаем metamod, если присутствует
if [ -f "$CS_DIR/liblist.gam" ]; then
  if ! grep -qi "metamod" "$CS_DIR/liblist.gam"; then
    sed -i 's#^gamedll\s\+".*"#gamedll "addons/metamod/dlls/metamod.dll"#I' "$CS_DIR/liblist.gam" || true
    sed -i 's#^gamedll_linux\s\+".*"#gamedll_linux "addons/metamod/dlls/metamod_i386.so"#I' "$CS_DIR/liblist.gam" || true
  fi
fi

# Append yapb to plugins.ini if metamod exists
# Добавляем yapb в plugins.ini, если установлен metamod
PLUGINS_INI="$CS_DIR/addons/metamod/plugins.ini"
if [ -d "$CS_DIR/addons/metamod" ]; then
  mkdir -p "$(dirname "$PLUGINS_INI")"
  touch "$PLUGINS_INI"
  if ! grep -q "yapb.so" "$PLUGINS_INI" 2>/dev/null; then
    echo "linux addons/yapb/bin/yapb.so" >> "$PLUGINS_INI"
  fi
fi

echo "[module:yapb] Installed. Configure bots via cvars in server.cfg."


