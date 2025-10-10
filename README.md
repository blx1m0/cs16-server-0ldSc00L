# CS 1.6 Server (HLDS) in Docker / Сервер CS 1.6 (HLDS) в Docker

## Overview / Обзор
- Lightweight CS 1.6 dedicated server (HLDS) packaged with Docker Compose.
- Uses `cm2network/steamcmd` to install/update HLDS on container start.
- Persistent data stored in named volume `hlds-data`.

- Лёгкий выделенный сервер CS 1.6 (HLDS) в Docker Compose.
- Использует `cm2network/steamcmd` для установки/обновления HLDS при старте контейнера.
- Данные сервера сохраняются в именованном томе `hlds-data`.

## Requirements / Требования
- Docker + Docker Compose v2
- Open UDP/TCP ports: 27015 (game/query), 27020 (HLTV)

- Установленные Docker и Docker Compose v2
- Открытые порты UDP/TCP: 27015 (игра/запросы), 27020 (HLTV)

## Quick start (step-by-step) / Быстрый старт (по шагам)
```bash
# 1) clone repo / клонировать репозиторий
git clone <this-repo-url> cs16-server && cd cs16-server

# 2) build image / собрать образ
docker compose build --no-cache

# 3) start server / запустить сервер
docker compose up -d

# 4) follow logs until 'VAC secure mode is activated' / ждать логов до строки
#    'VAC secure mode is activated' (сервер готов)
docker compose logs -f

# 5) connect from CS 1.6 client / подключиться из клиента CS 1.6
#    connect <server-ip>:27015
```

Tips / Подсказки:
- Change env vars in `docker-compose.yml`: `MAP`, `MAXPLAYERS`, `HOSTNAME`, `RCON_PASSWORD`, `SV_LAN`.
- HLDS files path inside container: `/home/steam/steamcmd/hlds`.
- Named volume `hlds-data` persists maps/configs/logs between restarts.

- Меняйте переменные окружения в `docker-compose.yml`: `MAP`, `MAXPLAYERS`, `HOSTNAME`, `RCON_PASSWORD`, `SV_LAN`.
- Путь HLDS внутри контейнера: `/home/steam/steamcmd/hlds`.
- Именованный том `hlds-data` сохраняет карты/конфиги/логи между перезапусками.

## Modules (plug-ins) / Модули (плагины)
- Place modules under `./modules/<name>/install.sh` on host. All `install.sh` are executed automatically at startup before HLDS runs. Installers receive HLDS path as first arg.
- Example: YaPB bots module is provided in `modules/yapb/install.sh`.

- Располагаете модули в `./modules/<имя>/install.sh` на хосте. Все `install.sh` автоматически выполняются при старте до запуска HLDS. Путь HLDS приходит первым аргументом.
- Пример: модуль ботов YaPB в `modules/yapb/install.sh`.

Add/remove module / Добавить/удалить модуль:
```bash
# add / добавить
mkdir -p modules/my-module
cat > modules/my-module/install.sh <<'SH'
#!/usr/bin/env sh
set -eu
HLDS_DIR="$1"
# ... download/copy files into "$HLDS_DIR/cstrike" ...
SH
chmod +x modules/my-module/install.sh

docker compose restart cs16

# remove / удалить
rm -rf modules/my-module
```

## AMX Mod X
- Installed via module: `modules/amxmodx/install.sh` (auto-run at container start).
- Main configs: `/home/steam/steamcmd/hlds/cstrike/addons/amxmodx/configs/`.
- Admins: edit `users.ini`, example (full admin by SteamID):
```
; format: "STEAM_ID" "flags" "password" "access"
"STEAM_0:1:123456" "abcdefgjkmnopqrstu" "" "ce"
```
- Common commands (in console or chat with `amx_` prefix):
  - `amx_help` — list commands
  - `amxmodmenu` — main menu
  - `amx_kick <name|#userid>` — kick player
  - `amx_ban <name|#userid> <minutes> <reason>` — ban
  - `amx_map <mapname>` — change map
  - `amx_cvar <cvar> <value>` — set cvar

## AMX Mod X (RU)
- Устанавливается модулем: `modules/amxmodx/install.sh` (автозапуск при старте контейнера).
- Основные конфиги: `/home/steam/steamcmd/hlds/cstrike/addons/amxmodx/configs/`.
- Админы: правьте `users.ini`, пример (полные права по SteamID):
```
; формат: "STEAM_ID" "flags" "password" "access"
"STEAM_0:1:123456" "abcdefgjkmnopqrstu" "" "ce"
```
- Частые команды (в консоли или чат с префиксом `amx_`):
  - `amx_help` — список команд
  - `amxmodmenu` — главное меню
  - `amx_kick <name|#userid>` — кик
  - `amx_ban <name|#userid> <minutes> <reason>` — бан
  - `amx_map <mapname>` — смена карты
  - `amx_cvar <cvar> <value>` — установка cvar

## Configuration / Конфигурация
- Main server config is `/home/steam/steamcmd/hlds/cstrike/server.cfg` (created on first start).
- You can exec into container to edit configs:
```bash
docker exec -it cs16-server sh -lc 'vi /home/steam/steamcmd/hlds/cstrike/server.cfg'
```
- Основной конфиг сервера — `/home/steam/steamcmd/hlds/cstrike/server.cfg` (создаётся при первом старте).
- Можно войти в контейнер и править конфиги:
```bash
docker exec -it cs16-server sh -lc 'vi /home/steam/steamcmd/hlds/cstrike/server.cfg'
```

## Ports / Порты
- 27015/udp, 27015/tcp — game/query
- 27020/udp — HLTV

- 27015/udp, 27015/tcp — игра/запросы
- 27020/udp — HLTV

## Data / Данные
- Named volume `hlds-data` keeps all HLDS files including maps, configs, logs.
- You can backup with:
```bash
docker run --rm -v hlds-data:/home/steam/steamcmd/hlds -v "$PWD":/backup alpine sh -lc 'cd /home/steam/steamcmd && tar czf /backup/hlds-backup.tgz hlds'
```

- Именованный том `hlds-data` хранит все файлы HLDS: карты, конфиги, логи.
- Резервная копия:
```bash
docker run --rm -v hlds-data:/home/steam/steamcmd/hlds -v "$PWD":/backup alpine sh -lc 'cd /home/steam/steamcmd && tar czf /backup/hlds-backup.tgz hlds'
```

## Troubleshooting / Диагностика
- If installation loops or fails with permissions: ensure you use the named volume (default) and the service runs as root (`user: "0:0"`).
- Check logs with `docker compose logs -f`.
- Validate firewall allows UDP 27015 and 27020.

- Если установка зацикливается или рушится из‑за прав: используйте именованный том (по умолчанию) и запуск от root (`user: "0:0"`).
- Проверяйте логи `docker compose logs -f`.
- Убедитесь, что файрвол пропускает UDP 27015 и 27020.

## Commands / Команды
```bash
# stop / остановка
docker compose down

# restart / перезапуск
docker compose restart cs16

# rebuild / пересборка
docker compose build --no-cache
```
