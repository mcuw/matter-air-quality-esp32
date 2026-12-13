# Dev container for matter-air-quality-esp32
#
# Mirrors .github/workflows/build-firmware.yml:
#   - ESP-IDF v5.4.1 (official espressif/idf image)
#   - esp-matter at a fixed commit (ESP_MATTER_REF)
#   - connectedhomeip patches from patches/
#
# Keep IDF_VERSION and ESP_MATTER_REF in sync with the workflow
# (env.IDF_IMAGE / env.ESP_MATTER_REF).
ARG IDF_VERSION=v5.4.1
FROM espressif/idf:${IDF_VERSION}

ARG ESP_MATTER_REF=d25e5de7c976ad7efb7965e50f674ac3115f1bb9
ENV ESP_MATTER_PATH=/opt/espressif/esp-matter \
    IDF_TARGET=esp32c6 \
    CCACHE_DIR=/opt/ccache \
    CCACHE_MAXSIZE=2G \
    CCACHE_ENABLE=1 \
    IDF_CCACHE_ENABLE=1

# System dependencies (same as the workflow) + a few dev conveniences
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      git wget curl unzip zstd ccache pkg-config ninja-build build-essential \
      python3-dev python3-venv libffi-dev libssl-dev \
      bash-completion less nano usbutils sudo \
 && rm -rf /var/lib/apt/lists/*

# Checkout esp-matter at the pinned commit (shallow, esp32 + linux submodules only)
RUN mkdir -p "$ESP_MATTER_PATH" \
 && cd "$ESP_MATTER_PATH" \
 && git init -q \
 && git remote add origin https://github.com/espressif/esp-matter.git \
 && git fetch origin --depth=1 "$ESP_MATTER_REF" \
 && git checkout -q FETCH_HEAD \
 && git submodule update --init --depth=1 \
 && cd connectedhomeip/connectedhomeip \
 && ./scripts/checkout_submodules.py --platform esp32 linux --shallow \
 # googleapis-common-protos>=1.75 needs protobuf>=6, conflicts with pigweed's pin
 && echo "googleapis-common-protos==1.65.0" >> scripts/setup/constraints.txt

# Install esp-matter (Matter bootstrap + Python deps into the IDF venv)
RUN bash -c 'export IDF_PATH_FORCE=1 \
 && . "$IDF_PATH/export.sh" \
 && cd "$ESP_MATTER_PATH" \
 && ./install.sh --no-host-tool' \
 && rm -rf /root/.cache/pip

# Apply local connectedhomeip patches (separate layer: changing a patch
# only rebuilds from here, not the esp-matter checkout/install above)
COPY patches/ /tmp/patches/
RUN cd "$ESP_MATTER_PATH/connectedhomeip/connectedhomeip" \
 && for p in /tmp/patches/connectedhomeip-*.patch; do \
      [ -e "$p" ] || continue; \
      echo "Applying $(basename "$p")"; \
      git apply "$p"; \
    done \
 && rm -rf /tmp/patches

# Load ESP-IDF + esp-matter environment in every interactive shell
COPY .devcontainer/esp-env.sh /etc/profile.d/esp-env.sh
RUN echo '. /etc/profile.d/esp-env.sh' >> /etc/bash.bashrc \
 && mkdir -p "$CCACHE_DIR"
