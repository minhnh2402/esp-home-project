# ESPHome IoT

ESPHome firmware for my Home Assistant devices, built and flashed locally.

## Folder structure

```
esphome-iot/
├── requirements.txt        # pinned ESPHome version
├── secrets.example.yaml    # template for secrets (safe to commit)
├── devices/                # one YAML per physical device
│   ├── secrets.yaml        # real secrets (git-ignored, you create it)
│   ├── bedroom-ac.yaml     # ESP32 test board: LED + BOOT button
│   ├── desk-panel.yaml     # ESP32-S3 4.3" touch panel: Claude usage, room, PC
│   ├── pet.gif             # the panel's pixel cat
│   ├── living-room-sensor.yaml
│   └── garage-relay.yaml
├── common/                 # shared config, reused via `packages:`
│   ├── base.yaml           # wifi, api, ota, logger, time, diagnostics
│   ├── esp32.yaml          # ESP32 board settings
│   ├── esp8266.yaml        # ESP8266 board settings
│   └── sensors/
│       └── dht22.yaml      # reusable sensor block
└── scripts/
    ├── build-all.sh        # validate / compile every device
    ├── flash.sh            # build + upload one device
    └── new-device.sh       # create a new device from a template
```

## First-time setup

```bash
cd esphome-iot
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

cp secrets.example.yaml devices/secrets.yaml
nano devices/secrets.yaml            # fill in real values
```

### Secrets

| Secret | What it is |
|---|---|
| `wifi_ssid`, `wifi_password` | Your home Wi-Fi |
| `ap_password` | Password of the fallback hotspot the ESP creates when it can't join Wi-Fi |
| `<device>_api_key` | Encryption key between the device and Home Assistant. One per device. Also protects OTA uploads. |

- Existing device: copy its key from its YAML in the HA ESPHome add-on,
  otherwise Home Assistant loses the connection.
- New device: `openssl rand -base64 32`

## Daily commands

Always activate the environment first: `source .venv/bin/activate`

| Task | Command |
|---|---|
| Check all configs (fast) | `./scripts/build-all.sh --check` |
| Compile all devices | `./scripts/build-all.sh` |
| Build + flash over Wi-Fi | `./scripts/flash.sh bedroom-ac` |
| Build + flash over USB | `./scripts/flash.sh bedroom-ac /dev/ttyUSB0` |
| View logs | `esphome logs devices/bedroom-ac.yaml` |
| New device | `./scripts/new-device.sh bedroom-light "Bedroom Light" esp32` |
| See full config with defaults | `esphome config devices/<name>.yaml` |

USB on Linux: if you get "permission denied" on `/dev/ttyUSB0`, run
`sudo usermod -aG dialout $USER`, then log out and back in.

## Desk panel

Board: Waveshare ESP32-S3-Touch-LCD-4.3C.

1. Add `desk_panel_api_key` to `devices/secrets.yaml`.
2. Set your entities in section 1 of `devices/desk-panel.yaml`.
3. First flash over USB: `./scripts/flash.sh desk-panel /dev/ttyACM0`
4. In Home Assistant, add the device and allow it to perform Home Assistant actions.

## Firmware files

After compiling, the files are in
`devices/.esphome/build/<name>/.pioenvs/<name>/`:

- `firmware.factory.bin` – first flash over USB (e.g. https://web.esphome.io)
- `firmware.ota.bin` – wireless updates

## Notes

- Keep `requirements.txt` on the same ESPHome version as the HA add-on.
- `secrets.yaml` is git-ignored. Never commit it.
