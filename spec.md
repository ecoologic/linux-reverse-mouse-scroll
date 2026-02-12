# Spec: Persistent Natural Scrolling for External Mice

## Overview
Create a libinput xorg.conf.d config file that enables natural scrolling for both external mice (Logitech MX Master 3 and DaKai), replacing the manual xinput script approach. The config is applied automatically on every device hot-plug, including Bluetooth reconnects.

## What We're NOT Doing
- Not modifying `reverse-mouse-scroll.sh` — kept as a manual fallback
- Not touching Wayland or dconf/gsettings configuration
- Not modifying system files in `/usr/share/X11/xorg.conf.d/`
- Not changing touchpad settings (only external mice)

## Implementation Phases

### Phase 1: Create and Install libinput Config

#### Files to Create

##### `90-natural-scrolling.conf` (in repo)
**Purpose:** Declarative libinput config enabling natural scrolling for both external mice. Kept in the repo for version control and portability.

**Code:**
```
# Enable natural (reverse) scrolling for external mice.
# Applied automatically on device hot-plug (including Bluetooth reconnect).
# Install: sudo cp 90-natural-scrolling.conf /etc/X11/xorg.conf.d/

Section "InputClass"
    Identifier "Logitech MX Master 3 - Natural Scrolling"
    MatchProduct "MX Master 3"
    MatchIsPointer "on"
    MatchDriver "libinput"
    Option "NaturalScrolling" "true"
EndSection

Section "InputClass"
    Identifier "DaKai Mouse - Natural Scrolling"
    MatchProduct "DaKai 2.4G RX Mouse"
    MatchIsPointer "on"
    MatchDriver "libinput"
    Option "NaturalScrolling" "true"
EndSection
```

#### Installation Steps (manual, requires sudo)
```bash
sudo cp /home/erik/Dropbox/Personal/laptop/90-natural-scrolling.conf /etc/X11/xorg.conf.d/
```
Then log out and back in.

#### Success Criteria

**Automated:**
- [x] `90-natural-scrolling.conf` created in repo

**Manual:**
- [ ] Install: `sudo cp /home/erik/Dropbox/Personal/laptop/90-natural-scrolling.conf /etc/X11/xorg.conf.d/`
- [ ] File exists at `/etc/X11/xorg.conf.d/90-natural-scrolling.conf`
- [ ] Log out and back in
- [ ] After logout/login, run `xinput list-props <mouse-id>` and confirm `libinput Natural Scrolling Enabled` is `1` for both mice — without running any script
- [ ] Disconnect the Logitech MX Master 3 Bluetooth, reconnect, and confirm natural scrolling is still active without intervention
- [ ] Verify touchpad scrolling direction is unaffected

---

### Phase 2: Clean Up Unnecessary Files

#### Files to Delete

##### `on-mouse-connect.sh`
**Reason:** udev-triggered script, superseded by the libinput config. Was created during earlier exploration and is no longer needed.

##### `99-natural-scroll.rules`
**Reason:** udev rule, superseded by the libinput config. Was created during earlier exploration and is no longer needed.

#### Files to Keep

##### `reverse-mouse-scroll.sh`
**Reason:** Retained as a manual fallback per the rollback plan. If the libinput config is ever overridden by the DE or stops working, this script can be run manually.

#### Success Criteria

**Manual:**
- [ ] `on-mouse-connect.sh` and `99-natural-scroll.rules` no longer exist in the repo
- [ ] `reverse-mouse-scroll.sh` still exists and is unchanged
- [ ] No udev rule installed at `/etc/udev/rules.d/99-natural-scroll.rules`

---

## Rollback Plan
1. `sudo rm /etc/X11/xorg.conf.d/90-natural-scrolling.conf`
2. Log out and back in
3. Run `reverse-mouse-scroll.sh` manually as before

## Testing Strategy
All testing is manual since this is a system-level input configuration:
1. Install the config and restart X (logout/login)
2. Check both mice have natural scrolling enabled via `xinput list-props`
3. Disconnect and reconnect the Logitech via Bluetooth
4. Verify natural scrolling persists without running any script
5. Verify touchpad is unaffected

## References
- PRD: `PRD.md`
- Existing script: `reverse-mouse-scroll.sh`
- System libinput config: `/usr/share/X11/xorg.conf.d/40-libinput.conf`
