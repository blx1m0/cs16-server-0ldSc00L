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

## Quick start / Быстрый старт
```bash
# build image / сборка образа
docker compose build

# start server in background / запуск сервера в фоне
docker compose up -d

# follow logs / просмотр логов
docker compose logs -f
```

## Configuration / Конфигурация
- Edit `config/server.cfg` (mounted read-only to `/hlds/cstrike/server.cfg`).
- Change env vars in `docker-compose.yml`:
  - `MAP`, `MAXPLAYERS`, `HOSTNAME`, `RCON_PASSWORD`, `SV_PASSWORD` (optional), `SV_LAN`, `UPDATE_ON_START`.

- Редактируйте `config/server.cfg` (монтируется read-only в `/hlds/cstrike/server.cfg`).
- Меняйте переменные окружения в `docker-compose.yml`:
  - `MAP`, `MAXPLAYERS`, `HOSTNAME`, `RCON_PASSWORD`, `SV_PASSWORD` (опционально), `SV_LAN`, `UPDATE_ON_START`.

## Ports / Порты
- 27015/udp, 27015/tcp — game/query
- 27020/udp — HLTV

- 27015/udp, 27015/tcp — игра/запросы
- 27020/udp — HLTV

## Data / Данные
- Named volume `hlds-data` keeps all HLDS files including maps, configs, logs.
- You can inspect or backup with `docker volume inspect` and `docker run --rm -v hlds-data:/hlds ...`.

- Именованный том `hlds-data` хранит все файлы HLDS: карты, конфиги, логи.
- Для просмотра/бэкапа используйте `docker volume inspect` и `docker run --rm -v hlds-data:/hlds ...`.

## Troubleshooting / Диагностика
- If installation loops with permissions errors, ensure you use named volume (default). Host bind mounts on NTFS/CIFS may block writes or chown.
- Check logs with `docker compose logs -f`.
- Validate ports are open on firewall.

- Если установка зацикливается с ошибками прав, используйте именованный том (по умолчанию). Bind-монты на NTFS/CIFS могут блокировать запись или chown.
- Проверяйте логи `docker compose logs -f`.
- Убедитесь, что порты открыты в файрволе.

## Commands / Команды
```bash
# stop / остановка
docker compose down

# restart / перезапуск
docker compose restart cs16

# rebuild / пересборка
docker compose build --no-cache
```
