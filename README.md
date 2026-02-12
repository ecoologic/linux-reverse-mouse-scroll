# Reverse (Natural) Scrolling for External Mice on Linux X11

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> **Important:** This only works on **X11**. Wayland uses a different input stack and is not supported. If your distro defaults to Wayland (e.g. Ubuntu 22.04+, Fedora 25+), you'll need to switch to an X11 session at the login screen.

Linux desktop environments (Cinnamon, MATE, GNOME, etc.) expose a natural scrolling toggle for touchpads but **not for external mice**. This repo fixes that.

**Natural scrolling** (also called "reverse scrolling") means scrolling down moves the content up, the same direction as swiping on a phone touchscreen. It's the default on macOS and most mobile devices, but Linux only offers the option for touchpads, not mice.

## How it works

This repo provides two approaches:

| | Approach 1: libinput config | Approach 2: xinput scripts |
|---|---|---|
| **How** | Declarative X11 config file | Shell scripts calling `xinput` |
| **Survives reconnect** | Yes (automatic) | Yes (via udev rule) |
| **Requires** | `xserver-xorg-input-libinput` | `xinput` |
| **Best for** | Most users | DEs that override libinput settings |

Start with **Approach 1**. Only use Approach 2 if your desktop environment overrides the libinput config (some versions of Cinnamon and MATE do this).

## Supported mice

The following mice are pre-configured out of the box:

- **Logitech MX Master 3** (`MX Master 3` / `Logitech Wireless Mouse MX Master 3`)
- **DaKai 2.4G RX Mouse** (`DaKai 2.4G RX Mouse`)

Other mice can be added easily — see [Customisation](#customisation).

## Approach 1: libinput config (recommended)

A declarative xorg.conf.d config that is applied automatically on every device hot-plug, including Bluetooth reconnects. No scripts, no udev rules.

**Install:**

```bash
sudo mkdir -p /etc/X11/xorg.conf.d
sudo cp libinput/90-natural-scrolling.conf /etc/X11/xorg.conf.d/
```

Then **log out and back in** to restart X.

**Verify:**

```bash
xinput list-props <mouse-id> | grep "Natural Scrolling Enabled"
```

## Approach 2: xinput scripts (fallback)

If the libinput config doesn't work (e.g. your DE overrides it), use the xinput script approach instead.

**Manual run:**

```bash
./xinput/reverse-mouse-scroll.sh
```

**Auto-run on device connect (via udev):**

```bash
sudo cp xinput/on-mouse-connect.sh /usr/local/bin/
sudo chmod +x /usr/local/bin/on-mouse-connect.sh
sudo cp xinput/99-natural-scroll.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
```

The udev rule triggers `/usr/local/bin/on-mouse-connect.sh` whenever a matching mouse is connected.

## Customisation

The config and scripts match mice by product name. To add your own mouse:

1. Find your mouse name: `xinput --list`
2. **libinput approach:** Add a new `InputClass` section to `90-natural-scrolling.conf` with your mouse's `MatchProduct` value
3. **xinput approach:** Add your mouse name to the device list in `reverse-mouse-scroll.sh` and `on-mouse-connect.sh`

For the udev rule, find your device's vendor/product IDs with `lsusb` or check `/sys/class/input/*/device/id/`.

## Troubleshooting

**The setting has no effect after log out / log in (Approach 1)**
Some desktop environments (certain versions of Cinnamon, MATE) override xorg.conf.d settings with their own input configuration on session start. Switch to Approach 2, which applies the setting after the DE has finished initialising.

**Scroll direction resets after Bluetooth reconnect (Approach 2)**
Make sure the udev rule is installed (`/etc/udev/rules.d/99-natural-scroll.rules`) and that the script is installed (`/usr/local/bin/on-mouse-connect.sh`). Check `journalctl -e` for `natural-scroll` log entries after reconnecting.

**How do I verify the setting is active?**
Run `xinput --list` to find your mouse's device ID, then:
```bash
xinput list-props <device-id> | grep "Natural Scrolling Enabled"
```
You should see `Natural Scrolling Enabled (XXX): 1`. If it shows `0`, the setting hasn't been applied.

**My mouse isn't listed**
See [Customisation](#customisation) to add your mouse model. PRs to add new mice are welcome.

## Rollback

To restore default (non-natural) scrolling, undo the steps for the approach you installed.

**Approach 1:**

```bash
sudo rm /etc/X11/xorg.conf.d/90-natural-scrolling.conf
```

Then log out and back in.

**Approach 2:**

```bash
sudo rm /etc/udev/rules.d/99-natural-scroll.rules
sudo rm /usr/local/bin/on-mouse-connect.sh
sudo udevadm control --reload-rules
```

Natural scrolling will stop after the next mouse reconnect or reboot. To revert immediately, run:

```bash
xinput --set-prop <device-id> 'libinput Natural Scrolling Enabled' 0
```

## Requirements

- X11 (does not work on Wayland — see note at top)
- `xserver-xorg-input-libinput` (usually pre-installed)
- `xinput` (only for approach 2)

## Contributing

PRs are welcome — especially to:

- Add new mouse models to the config/scripts
- Document alternative approaches for other display servers or DEs

## License

[MIT](LICENSE)
