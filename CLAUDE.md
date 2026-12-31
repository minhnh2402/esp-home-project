# ESPHome smart home project

ESPHome configs for the devices in one home, controlled through Home Assistant.
Builds run on the owner's Linux PC, not in the Home Assistant add-on.

## Working with the owner

- Correct the grammar of each question first, then answer in simple, natural English.
- Explain first. Change files only when asked to.

## Commands

```bash
source .venv/bin/activate                              # always first
./scripts/build-all.sh --check                         # validate every device
./scripts/flash.sh desk-panel --no-logs                # flash over Wi-Fi, then stop
./scripts/flash.sh desk-panel /dev/ttyACM0 --no-logs   # flash over USB, then stop
```

Always pass `--no-logs`. Without it the script follows the device log and never ends.

## Order of work

1. Edit.
2. Run `./scripts/build-all.sh --check`. Do not flash if it fails.
3. Ask before flashing. Flash only the device that changed.
4. Ask the owner what the real device shows. A passing check does not prove that it works.
5. Commit after the owner confirms. Ask before pushing.

## Rules

- This repository is public. Never commit or print `devices/secrets.yaml`, Wi-Fi passwords,
  API keys or the Claude usage webhook ID. New secrets go in `secrets.example.yaml` as placeholders.
- Keep the ESPHome version in `requirements.txt` unless asked to change it.
- Never remove `wifi:`, `api:` or `ota:` from a device. Without them it needs a USB cable to recover.
- Device names do not resolve on this PC (mDNS fails). Wi-Fi flashing needs `use_address`
  and a reserved IP address in the router.

## Devices

| File | What it is | Home Assistant entity |
|---|---|---|
| `bedroom-light.yaml` | Two-relay board: "Ceiling Light" and "Desk Lamp" | check in Home Assistant |
| `bedroom-ac.yaml` | Infrared control of the AC, `ballu` protocol | `climate.bedroom_ac` |
| `desk-panel.yaml` | Touch panel, see below | none |

The lamp button on the desk panel controls `light.tube_light`. That is a separate Home Assistant
device (a switch shown as a light), not one of the files here.

Infrared is one-way: Home Assistant shows the last command, not the AC's real state.
If the AC ignores commands, check the aim and distance of the IR board first.

## Desk panel

Board: Waveshare ESP32-S3-Touch-LCD-4.3C, 800 x 480, 16 MB flash, 8 MB PSRAM. The 4.3 and 4.3B
are different boards. ESPHome with LVGL. Everything goes through Home Assistant except Wake-on-LAN.

Pages, changed by swiping: 1 Claude usage, 2 lamp and AC (temperature dial), 3 desk (PC, scenes, Pomodoro).

Sections of `desk-panel.yaml`: 1 names to edit, 2 board pins (do not change), 3 data from
Home Assistant and scripts, 4 screen design.

Decisions already made:

- **Pages change instantly.** Sliding the full screen lagged on the real board, because it has no
  graphics chip. Do not bring back slide animations or a scrolling tileview.
- **Animations run only on the visible page** (`start_motion`, `swipe_page`).
- **`pet_still` is needed.** ESPHome cannot use an animated image directly as a widget's `src`,
  so the widget starts with a still picture and the code switches frames of `pet_frames`.
- **The pet is a pixel Claude mascot** (`pet.gif`, 19 frames, redrawn from the MIT-licensed LobeHub Claude Code icon). It walks while session usage is
  rising, rests for 5 minutes, then sleeps.
- **Page 3 has no sleep, lock or shut down.** The owner does those on the PC. Page 3 has Turn on (Wake-on-LAN), two scene buttons (Home Assistant scripts) and a Pomodoro timer that runs on the panel.
- **All three pages use the warm Claude colors** (clay orange `0xD97757`, cream `0xF0EEE6`, warm charcoal `0x1F1E1D`).
  Icons are Phosphor (thin outline, filled bulb for the lamp when on).
- **Page 2 has a temperature dial** (LVGL arc). Dragging it must not change the page: `arc_until` makes
  `swipe_page` ignore swipes for 0.6 s after a touch on the dial. Do not use a flag cleared on release:
  `lv_indev_wait_release` discards the release event and the flag stays set forever.
- **Idle clock and night dimming.** After `idle_timeout` without a touch, `show_clock` covers the screen with a
  clock (layer `clock_overlay`) and lowers the backlight. A touch, or a finished Pomodoro phase, calls `wake_screen`.
  Brightness levels and the night hours are substitutions at the top of `desk-panel.yaml`. While `screen_idle`
  is true, nothing else animates.
  After `screen_off_after` seconds without a touch the backlight turns off (`screen_off`) and the clock texts are hidden, because the board glows a little at 0%; a touch wakes it.
- Touch targets are at least 80 px, text at least 20 px. Avoid gradients: they show stripes.
- Home Assistant must allow this device to perform actions (ESPHome integration, device options).

## Claude usage on page 1

Claude Code's status line runs `~/.claude/claude-usage.py` (Linux) or `claude-usage.ps1` (Windows).
The script posts the numbers to a Home Assistant webhook, which fills four sensors:
`sensor.claude_usage_session_usage`, `..._session_reset_time`, `..._week_usage`, `..._weekly_reset_time`.

Do not suggest integrations that sign in to the Claude account from a third-party tool.

## Not finished

- `desk-panel.yaml`: `use_address` is commented out.
- Page 3 needs these in Home Assistant: `binary_sensor.192_168_1_17` (Ping of the PC), and the scripts
  `script.desk_focus` and `script.goodnight`. `pc_mac` is in `devices/secrets.yaml`.
