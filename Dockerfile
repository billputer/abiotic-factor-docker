# Stage 1: Base setup
FROM ubuntu:24.04 AS base
ARG DEBIAN_FRONTEND=noninteractive
ENV USER=root HOME=/root

# Set up steam
RUN --mount=type=bind,source=./scripts/setup-steam.sh,target=/tmp/setup-steam.sh \
    /bin/bash /tmp/setup-steam.sh

ENV LANG=en_US.UTF-8 LANGUAGE=en_US:en

# Stage 2: Wine setup
FROM base AS wine
ARG WINEARCH=win64
ARG WINE_MONO_VERSION=4.9.4
ENV TZ=America/Los_Angeles
ENV PYTHONUNBUFFERED=1 DISPLAY=:0 PUID=1000 PGID=1000

# Install dependencies
RUN --mount=type=bind,source=./scripts/install-dependencies.sh,target=/tmp/install-dependencies.sh \
    /bin/bash /tmp/install-dependencies.sh

ENV WINEDEBUG=fixme-all

# Wine installation
RUN --mount=type=bind,source=./scripts/install-wine.sh,target=/tmp/install-wine.sh \
    /bin/bash /tmp/install-wine.sh

# Add winetricks
ADD --chmod=755 https://raw.githubusercontent.com/Winetricks/winetricks/master/src/winetricks /usr/local/bin/winetricks

# Stage 4: Final stage
FROM wine AS final

# Copy entrypoint script with correct permissions
COPY --chmod=0755 --chown=steam:steam scripts/ /home/steam/scripts/

RUN usermod -u ${PUID} steam && \
    groupmod -g ${PGID} steam && \
    echo "steam ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers

# Switch to steam user
USER steam
WORKDIR /home/steam
ENV HOME=/home/steam USER=steam
ENV LD_LIBRARY_PATH=/home/steam/.steam/sdk32:/home/steam/.steam/sdk64:/home/steam/.steam/sdk32

# Set entrypoint
ENTRYPOINT ["/home/steam/scripts/entrypoint.sh"]
