FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

ENV DEBIAN_FRONTEND=noninteractive \
    DISPLAY=:1 \
    VNC_RESOLUTION=1280x800

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       xfce4 xfce4-terminal dbus-x11 \
       tigervnc-standalone-server tigervnc-tools \
       novnc websockify \
       xterm x11-xserver-utils \
       firefox \
       ca-certificates curl wget git \
       procps iproute2 net-tools \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /home/vscode/.vnc /home/vscode/.config \
    && chown -R vscode:vscode /home/vscode

COPY start-desktop.sh /usr/local/bin/start-desktop
RUN chmod 0755 /usr/local/bin/start-desktop

EXPOSE 6080
