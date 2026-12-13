# Dev Container (VS Code)

Reproduces the CI build environment (`.github/workflows/build-firmware.yml`) locally:

| Component | Version |
|---|---|
| ESP-IDF | `v5.4.1` (image `espressif/idf:v5.4.1`) |
| esp-matter | commit `d25e5de7c976ad7efb7965e50f674ac3115f1bb9` |
| connectedhomeip patches | all `patches/connectedhomeip-*.patch`, applied while building the image |

## Usage

1. Install Docker and the VS Code extension **Dev Containers** (`ms-vscode-remote.remote-containers`).
2. Open the repository in VS Code → *Dev Containers: Reopen in Container*.
   The first build takes a while (esp-matter checkout + Matter bootstrap, several GB).
3. In the integrated terminal ESP-IDF and esp-matter are already exported:

```bash
idf.py set-target esp32c6
idf.py build
```

Other variants (same as CI):

```bash
idf.py -D SDKCONFIG_DEFAULTS="sdkconfig.defaults;sdkconfig.flash_16mb;sdkconfig.nvs_encrypted" set-target esp32c6
idf.py -D SDKCONFIG_DEFAULTS="sdkconfig.defaults;sdkconfig.flash_16mb;sdkconfig.nvs_encrypted" build
```

ccache is enabled (also for the Matter GN build via `connectedhomeip-ccache.patch`);
the cache lives in the Docker volume `matter-air-quality-ccache` and survives rebuilds.

## Flashing / monitor

**Linux host:** `/dev` is mounted into the container, USB serial devices
(`ttyACM*`, `ttyUSB*`) are allowed, also when plugged in later:

```bash
idf.py -p /dev/ttyACM0 flash monitor
```

**Windows / macOS (Docker Desktop):** USB cannot be passed through directly. Options:

- Windows: [usbipd-win](https://github.com/dorssel/usbipd-win) to attach the board to WSL2
  (`usbipd bind` / `usbipd attach --wsl`), then it appears as `/dev/ttyACM0`.
- Flash from the host with esptool using the files in `build/`
  (`build/merged-binary.bin` after `idf.py merge-bin`, written to offset `0x0`).
- Or use esptool's RFC2217 server on the host and `idf.py -p rfc2217://host.docker.internal:4000?ign_set_control flash monitor`.

If the devcontainer fails to start on Docker Desktop because of `runArgs`,
remove the `runArgs` block in `devcontainer.json`.

## Updating versions

`IDF_VERSION` and `ESP_MATTER_REF` are build args in `devcontainer.json`
(defaults in `Dockerfile`). Keep them in sync with `env.IDF_IMAGE` /
`env.ESP_MATTER_REF` in the workflow, then *Dev Containers: Rebuild Container*.
Changing a file in `patches/` also requires a rebuild.
