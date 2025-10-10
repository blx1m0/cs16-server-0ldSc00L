#!/usr/bin/env bash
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

HLDS_DIR="${HLDS_DIR:-/hlds}"
STEAMCMD_DIR="${STEAMCMD_DIR:-/home/steam/steamcmd}"

mkdir -p "$HLDS_DIR"
# Some FS (NTFS/CIFS) may ignore chown — continue as root
# На некоторых FS (NTFS/CIFS) chown игнорируется — продолжаем от root

if [[ "${UPDATE_ON_START:-1}" == "1" ]]; then
  echo "[entrypoint] Updating HLDS via steamcmd (root)..."
  "$STEAMCMD_DIR/steamcmd.sh" +force_install_dir "$HLDS_DIR" +login anonymous +app_update 90 validate +quit
fi

MAP_ARG="${MAP:-de_dust2}"
MAXPLAYERS_ARG="${MAXPLAYERS:-16}"
HOSTNAME_ARG="${HOSTNAME:-CS 1.6 Server}"
RCON_PASSWORD_ARG="${RCON_PASSWORD:-changeme}"
SV_PASSWORD_ARG="${SV_PASSWORD:-}"
SV_LAN_ARG="${SV_LAN:-0}"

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
if [[ $# -gt 0 && "$1" != "/hlds/hlds_run" ]]; then
  exec "$@"
fi

exec /hlds/hlds_run -console -game cstrike +map "$MAP_ARG" +maxplayers "$MAXPLAYERS_ARG"


