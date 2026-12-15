FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive \
    DISPLAY=:1 \
    WINEPREFIX=/config/.wine \
    WINEARCH=win32 \
    WINEDEBUG=-all \
    LIBGL_ALWAYS_SOFTWARE=1 \
    HOME=/config

RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      unzip \
      xvfb \
      openbox \
      tint2 \
      x11vnc \
      novnc \
      websockify \
      xterm \
      xdotool \
      scrot \
      python3 \
      wine \
      wine32 \
      libgl1:i386 \
      libgl1-mesa-dri:i386 \
      fonts-dejavu-core && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Install official Swiss-PdbViewer (DeepView) 4.10 PC build
RUN mkdir -p /opt/spdbv /config/.wine /workspace/practical /workspace/results && \
    curl -fsSL -o /tmp/SPDBV_4.10_PC.zip https://spdbv.unil.ch/download/binaries/SPDBV_4.10_PC.zip && \
    unzip -q /tmp/SPDBV_4.10_PC.zip -d /opt/spdbv && \
    rm -f /tmp/SPDBV_4.10_PC.zip && \
    EXE_PATH=$(find /opt/spdbv -maxdepth 3 -iname "spdbv*.exe" | head -n 1) && \
    echo "Found SPDBV executable: $EXE_PATH" && \
    printf '#!/bin/sh\nexec wine "%s" "$@"\n' "$EXE_PATH" > /usr/local/bin/spdbv && \
    chmod +x /usr/local/bin/spdbv

# Pre-initialize Wine prefix cleanly at build time so runtime startup is fast
RUN xvfb-run -a wineboot --init && wineserver -w || true

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 3001
WORKDIR /workspace/practical

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
