FROM ubuntu:18.04

RUN apt-get update && \
    apt-get install -y lib32gcc1 lib32stdc++6 && \
    rm -rf /var/lib/apt/lists/*

RUN useradd -m -u 1000 csgo
USER csgo
WORKDIR /home/csgo

# Копируем HLDS (имя папки на хосте не влияет — копируем содержимое)
COPY --chown=csgo:csgo hlds /home/csgo/hlds

# Даём права
RUN chmod +x /home/csgo/hlds/hlds_run

EXPOSE 27015/udp 27015/tcp

# Запускаем из корня hlds
CMD ["/home/csgo/hlds/hlds_run", "-game", "cstrike", "+map", "de_dust2", "-port", "27015"]
