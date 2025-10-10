############################################################
# CS 1.6 HLDS Docker image based on cm2network/steamcmd   #
# Образ для CS 1.6 HLDS на базе cm2network/steamcmd        #
############################################################
FROM cm2network/steamcmd:root

# Runtime paths
# Рабочие пути
ENV HLDS_DIR=/home/steam/steamcmd/hlds \
    STEAMCMD_DIR=/home/steam/steamcmd

# Prepare installation directory (mounted as a volume at runtime)
# Подготовка каталога установки (монтируется как volume при запуске)
RUN mkdir -p "$HLDS_DIR"

# Entrypoint script: installs/updates HLDS and starts the server
# Entrypoint-скрипт: устанавливает/обновляет HLDS и запускает сервер
COPY entrypoint.sh /entrypoint.sh

# Make entrypoint executable
# Делаем entrypoint исполняемым
RUN chmod +x /entrypoint.sh

# Exposed ports (game/query)
# Порты (игровой/запросы)
EXPOSE 27015/tcp 27015/udp 27020/udp

# Default environment variables
# Значения переменных по умолчанию
ENV MAP=de_dust2 \
    MAXPLAYERS=16 \
    HOSTNAME="CS 1.6 Server" \
    RCON_PASSWORD=changeme \
    SV_PASSWORD= \
    SV_LAN=0 \
    UPDATE_ON_START=1

# HLDS files volume for persistence
# Том для постоянного хранения файлов HLDS
VOLUME ["/home/steam/steamcmd/hlds"]

# Work directory
# Рабочий каталог
WORKDIR /home/steam/steamcmd/hlds

# Start sequence
# Последовательность запуска
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/home/steam/steamcmd/hlds/hlds_run", "-console", "-game", "cstrike", "+map", "de_dust2", "+maxplayers", "16"]
