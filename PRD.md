# PRD: Persistent Natural Scrolling for External Mice via libinput Config

## Task Summary
Replace the manual `reverse-mouse-scroll.sh` xinput script (and the proposed udev rule approach) with a declarative libinput xorg.conf.d config file that persists natural scrolling across Bluetooth disconnects/reconnects automatically, with no scripting needed.

## Context
The desktop environment (likely Cinnamon/MATE) only exposes a natural scrolling toggle for the touchpad, not for external mice. The current workaround is a bash script using `xinput --set-prop` that must be re-run on every login and every Bluetooth reconnect.

## Relevant Files
| File | Purpose | Why Relevant |
|------|---------|--------------|
| `reverse-mouse-scroll.sh` | Current workaround using xinput | Will be superseded by the new config |
| `on-mouse-connect.sh` | udev-triggered script (just created) | Will be superseded — can be deleted |
| `99-natural-scroll.rules` | udev rule (just created) | Will be superseded — can be deleted |
| `/usr/share/X11/xorg.conf.d/40-libinput.conf` | System default libinput config | Our config loads after this (higher number) |
| `/etc/X11/xorg.conf.d/` | User xorg config directory (currently empty) | Where the new config file goes |

## Target Devices
| Device | Name in X11 | Vendor:Product | Connection |
|--------|-------------|----------------|------------|
| Logitech MX Master 3 | `Logitech Wireless Mouse MX Master 3` | `046d:b023` | Bluetooth |
| DaKai Mouse | `DaKai 2.4G RX Mouse` | — | 2.4G dongle |

## How libinput xorg.conf.d Works
- `InputClass` sections in xorg.conf.d are evaluated every time a device is hot-plugged (including Bluetooth reconnect)
- `MatchProduct` does substring matching against the device name
- `MatchIsPointer "on"` ensures we only affect the pointer device, not the keyboard sub-device
- File numbering (e.g., `90-`) controls load order; higher numbers override lower
- **Changes require X restart (logout/login) to take effect**

## Dependencies & Constraints
- X11 only — does not work on Wayland (but current setup is X11, `DISPLAY=:0`)
- `xserver-xorg-input-libinput 1.4.0` is already installed and active
- Requires `sudo` to copy file to `/etc/X11/xorg.conf.d/`
- Requires logout/login after installation (not instant)
- Desktop environment settings (gsettings/dconf) may override xorg.conf.d — needs testing

## Rollback Plan
If the libinput config doesn't work as expected (e.g., DE overrides it, causes conflicts, or breaks other input behavior):

1. **Remove the config file**: `sudo rm /etc/X11/xorg.conf.d/90-natural-scrolling.conf`
2. **Log out and back in** to restart X with default settings
3. **Fall back to the original script**: `reverse-mouse-scroll.sh` remains in the repo unchanged and can be re-run manually as before
4. **If udev approach is preferred instead**: `on-mouse-connect.sh` and `99-natural-scroll.rules` are also in the repo ready to install

The change is fully reversible — it's a single file addition to an empty directory, touching no existing system config.

## Open Questions
- Does Cinnamon/MATE override the libinput NaturalScrolling option via its own settings daemon? (If so, we may need to set it via dconf instead, or ensure the DE setting is "unset" for external mice)
- Should we use `MatchProduct` (substring, readable) or `MatchUSBID` (exact, resilient to name changes)?
- Should we match both mice in one section (`"MX Master 3|DaKai 2.4G RX Mouse"`) or separate sections for clarity?
