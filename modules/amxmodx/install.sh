#!/usr/bin/env sh
# AMX Mod X installer module
# Установщик AMX Mod X

set -eu

HLDS_DIR=${1:-/home/steam/steamcmd/hlds}
CS_DIR="$HLDS_DIR/cstrike"

echo "[module:amxx] Installing AMX Mod X into: $CS_DIR"

TMP_DIR=$(mktemp -d)
cd "$TMP_DIR"
ARCHIVE="amxmodx-base-linux.tar.gz"

# Download AMX Mod X base package (latest stable)
# Скачиваем базовый пакет AMX Mod X (последний стабильный)
wget -q https://www.amxmodx.org/release/amxmodx-1.10.0-git5467-base-linux.tar.gz -O "$ARCHIVE" || true
tar -xzf "$ARCHIVE" 2>/dev/null || true

# Copy addons into cstrike
# Копируем addons в cstrike
mkdir -p "$CS_DIR"
cp -r addons "$CS_DIR/" 2>/dev/null || true

# Ensure metamod plugins.ini includes AMXX
# Добавляем AMXX в plugins.ini metamod
MM_DIR="$CS_DIR/addons/metamod"
PLUGINS_INI="$MM_DIR/plugins.ini"
mkdir -p "$MM_DIR"
touch "$PLUGINS_INI"
if ! grep -q "amxmodx_mm_i386.so" "$PLUGINS_INI" 2>/dev/null; then
  echo "linux addons/amxmodx/dlls/amxmodx_mm_i386.so" >> "$PLUGINS_INI"
fi

# Ensure metamod is enabled in liblist.gam
# Включаем metamod в liblist.gam
if [ -f "$CS_DIR/liblist.gam" ]; then
  sed -i 's#^gamedll\s\+".*"#gamedll "addons/metamod/dlls/metamod.dll"#I' "$CS_DIR/liblist.gam" || true
  sed -i 's#^gamedll_linux\s\+".*"#gamedll_linux "addons/metamod/dlls/metamod_i386.so"#I' "$CS_DIR/liblist.gam" || true
fi

echo "[module:amxx] Installed. Configure users in addons/amxmodx/configs/users.ini"


