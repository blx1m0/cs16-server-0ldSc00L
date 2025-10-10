#!/usr/bin/env bash
# ----------------------------------------------------------------------------
# HLDS entrypoint for CS 1.6
# - Installs/updates HLDS via steamcmd
# - Applies runtime config from env vars
# - Starts the server
#
# Entrypoint HLDS для CS 1.6
# - Устанавливает/обновляет HLDS через steamcmd
# - Применяет конфигурацию из переменных окружения
# - Запускает сервер
# ----------------------------------------------------------------------------
set -euo pipefail

HLDS_DIR="${HLDS_DIR:-/home/steam/steamcmd/hlds}"
STEAMCMD_DIR="${STEAMCMD_DIR:-/home/steam/steamcmd}"

MAP_ARG="${MAP:-de_dust2}"
MAXPLAYERS_ARG="${MAXPLAYERS:-16}"
HOSTNAME_ARG="${HOSTNAME:-CS 1.6 Server}"
RCON_PASSWORD_ARG="${RCON_PASSWORD:-changeme}"
SV_PASSWORD_ARG="${SV_PASSWORD:-}"
SV_LAN_ARG="${SV_LAN:-0}"

mkdir -p "$HLDS_DIR"
# Ensure writable dir and proper ownership for steam user
# Обеспечиваем запись и корректного владельца для пользователя steam
chown -R steam:steam "$HLDS_DIR" || true
chmod -R 0777 "$HLDS_DIR" || true

if [[ "${UPDATE_ON_START:-1}" == "1" ]]; then
  echo "[entrypoint] Updating HLDS via steamcmd (root)..."
  UPDATE_SCRIPT="/tmp/hlds_update.txt"
  cat > "$UPDATE_SCRIPT" <<EOF
@sSteamCmdForcePlatformType linux
force_install_dir $HLDS_DIR
login anonymous
app_update 70 validate
app_set_config 90 mod cstrike
app_update 90 validate
quit
EOF
  su -l steam -s /bin/sh -c "\"$STEAMCMD_DIR/steamcmd.sh\" +runscript \"$UPDATE_SCRIPT\""
fi

# Install optional modules from /modules (host-mounted)
# Установка опциональных модулей из /modules (смонтировано с хоста)
if [[ -d "/modules" ]]; then
  echo "[entrypoint] Installing modules from /modules..."
  # Iterate modules/*/install.sh and execute as root
  # Проходим по modules/*/install.sh и выполняем от root
  find /modules -maxdepth 2 -type f -name install.sh -print | sort | while read -r installer; do
    echo "[entrypoint] Running module installer: $installer"
    chmod +x "$installer" || true
    "$installer" "$HLDS_DIR" || echo "[entrypoint] Module failed: $installer"
  done
fi

CFG_DIR="$HLDS_DIR/cstrike"
mkdir -p "$CFG_DIR"
SERVER_CFG="$CFG_DIR/server.cfg"

touch "$SERVER_CFG"
grep -qE "^hostname\s+" "$SERVER_CFG" || echo "hostname \"$HOSTNAME_ARG\"" >> "$SERVER_CFG"
grep -qE "^rcon_password\s+" "$SERVER_CFG" || echo "rcon_password \"$RCON_PASSWORD_ARG\"" >> "$SERVER_CFG"
if [[ -n "$SV_PASSWORD_ARG" ]]; then
  grep -qE "^sv_password\s+" "$SERVER_CFG" || echo "sv_password \"$SV_PASSWORD_ARG\"" >> "$SERVER_CFG"
fi
grep -qE "^sv_lan\s+" "$SERVER_CFG" || echo "sv_lan $SV_LAN_ARG" >> "$SERVER_CFG"

# Start HLDS
# Запускаем HLDS
if [[ $# > 0 && "$1" != "$HLDS_DIR/hlds_run" ]]; then
  exec "$@"
fi

exec "$HLDS_DIR/hlds_run" -console -game cstrike +map "$MAP_ARG" +maxplayers "$MAXPLAYERS_ARG"


