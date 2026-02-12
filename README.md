# Reverse (Natural) Scrolling for External Mice on Linux X11

Linux desktop environments (Cinnamon, MATE, GNOME, etc.) expose a natural scrolling toggle for touchpads but **not for external mice**. This repo provides two approaches to fix that.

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
sudo cp xinput/99-natural-scroll.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
```

The udev rule triggers `xinput/on-mouse-connect.sh` whenever a matching mouse is connected.

## Customisation

The config and scripts match mice by product name. To add your own mouse:

1. Find your mouse name: `xinput --list`
2. **libinput approach:** Add a new `InputClass` section to `90-natural-scrolling.conf` with your mouse's `MatchProduct` value
3. **xinput approach:** Add your mouse name to the device list in `reverse-mouse-scroll.sh` and `on-mouse-connect.sh`

For the udev rule, find your device's vendor/product IDs with `lsusb` or check `/sys/class/input/*/device/id/`.

## Requirements

- X11 (does not work on Wayland)
- `xserver-xorg-input-libinput` (usually pre-installed)
- `xinput` (only for approach 2)

## Background

- [PRD](PRD.md) — product requirements document
- [Spec](spec.md) — implementation specification

## License

[MIT](LICENSE)
