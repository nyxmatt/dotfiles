# Sway setup: where things are

Login with ly, desktop is Sway, Mod is the Super key. This file lives
at `~/.config/sway/README.md`. Note, the config files themselves are the ultimate source of truth
and this README only serves as a guide.
`grep -n bindsym ~/.config/sway/config` lists every key binding.

## Keys

### Windows and workspaces

| Keys | Action |
| --- | --- |
| Super+Enter | Terminal (foot) |
| Super+D | Launcher (desktop apps, wmenu) |
| Super+Q, Super+Shift+Q | Close window |
| Super+H J K L, Super+arrows | Move focus; add Shift to move the window |
| Super+Tab, Super+Shift+Tab | Next / previous window (tab) on this workspace |
| Super+1 2 3 | Switch workspace; add Shift to send the window there |
| Super+W / S / E | Tabbed / stacked / split layout |
| Super+B / V | Split sideways / downwards |
| Super+F | Fullscreen |
| Super+Shift+Space, Super+Space | Float a window, switch focus between tiled and floating |
| Super+A | Focus parent container |
| Super+Shift+Minus, Super+Minus | Send to scratchpad, show scratchpad |
| Super+R | Resize mode (arrows or H J K L, Escape to leave) |
| Super+drag, Super+right-drag | Move, resize a window |
| Super+Shift+C | Reload the Sway config |
| Super+Shift+E | Power menu: lock, log out, suspend, reboot, shut down |
| Super+Escape | Lock the screen (waylock) |


### Tools

| Keys | Action |
| --- | --- |
| Print | Screenshot of the whole screen to `~/Pictures/Screenshots` |
| Shift+Print | Screenshot of a dragged region to the same folder |
| Ctrl+Print | Screenshot of a dragged region to the clipboard |
| Super+Shift+R | Record a dragged region with the mic; press again to stop |
| Super+Ctrl+R | Record the whole screen with the mic; press again to stop |
| Super+Shift+V | Clipboard history |
| Super+N | Dismiss notifications |
| Super+Shift+N | Network settings (nmtui) |
| Super+Ctrl+F / B / N | Night light warmer / cooler / on-off |

Recordings go to `~/Videos`, named by date and time.

### Laptop keys

| Keys | Action |
| --- | --- |
| F1 / F2 / F3 | Mute, volume down, volume up (stops at 150%) |
| F4 | Mute the mic |
| F5 / F6 | Brightness down / up |
| PrtSc (F9 row) | Screenshot, as Print above |
| Fn+Esc | Toggle Fn Lock |

Bottom Bar

Bottom right, left to right: `BT` (only while Bluetooth is on), Wi-Fi name and signal, RAM, `MIC`
(click to toggle), brightness, volume (red when muted or at 0%), battery (yellow below 50%, red
below 20%, ⚡ while charging), date and time. The time updates every second, Wi-Fi and Bluetooth
every 5 s. The script is `~/.config/sway/status.sh`.

## Config file locations

| File                                                   | Controls                                                              |
|--------------------------------------------------------|-----------------------------------------------------------------------|
| `~/.config/sway/config`                                | Keys, bar, input, display scale, wallpaper, idle and lock, login apps |
| `~/.config/sway/session.sh`                            | Login: exports the session environment, starts the Emacs daemon       |
| `~/.config/sway/status.sh`                             | The bar's contents                                                    |
| `~/.config/sway/app-menu.sh`                           | Super+D launcher                                                      |
| `~/.config/sway/power-menu.sh`                         | Super+Shift+E menu                                                    |
| `~/.config/sway/nightlight.sh`                         | Night light; warmth saved in `~/.local/state/nightlight-temp`         |
| `~/.config/mako/config`                                | Notifications: 3 s timeout, sound, drawn above fullscreen windows     |
| `~/.config/foot/foot.ini`                              | Terminal font and colours                                             |
| `~/.config/emacs/init.el`                              | Emacs, including session restore and C-x C-c behaviour                |
| `~/.config/systemd/user/emacs.service.d/override.conf` | Stops the Emacs daemon with the Sway session                          |
| `~/.config/systemd/user/sway-session.target`           | Marks the graphical session for systemd                               |
| `~/.config/xdg-desktop-portal/sway-portals.conf`       | Which portal handles screen sharing, file pickers, secrets            |
| `~/.config/xdg-desktop-portal-wlr/config`              | Screen sharing: 30 fps, notifications hidden while sharing            |
| `~/.config/claude-desktop-flags.conf`                  | Extra switches for the Claude app (keyring)                           |
| `~/.local/share/applications/`                         | Your launcher entries; they override the system ones                  |
| `/etc/kanata/config.kbd`                               | Key remapping (Caps Lock held is Ctrl, double-tap is Caps Lock)       |
| `/etc/ly/config.ini`, `/etc/pam.d/ly`                  | Login screen; keyring unlock at login                                 |
| `/etc/security/faillock.conf`                          | How many wrong passwords lock the account, and for how long           |
| `/var/lib/alsa/asound.state`                           | Saved sound-card settings; update with `sudo alsactl store`           |

Edit files under `/etc` with `SUDO_EDITOR=vim sudoedit <file>`, or in Emacs as `/sudo::<file>`.

## Apps and services

| Job | Program | Use |
| --- | --- | --- |
| Login screen | ly | Pick Sway in the session field |
| Lock screen | waylock | Grey idle, blue typing, red wrong password; locks after 5 min idle and before sleep |
| Notifications | mako | `makoctl restore` brings back the last one, `makoctl history`, `makoctl reload` |
| Network | nmtui | Super+Shift+N |
| Bluetooth | bluetui, bluetoothctl | `bluetui`; `bluetoothctl power on` / `off` |
| Sound | pavucontrol, wpctl | Per-app volume and devices; `wpctl set-volume @DEFAULT_AUDIO_SINK@ 1.0` |
| Clipboard | wl-clipboard, cliphist | `command \| wl-copy` copies output; history on Super+Shift+V |
| Night light | wlsunset | Super+Ctrl+N; running if `pgrep -x wlsunset` prints a number |
| Files | Files (nautilus) | MEGA menu and icons through `nautilus-megasync` |
| Images | imv | `n` / `p` next / previous, `q` quit |
| PDFs | zathura, emureader in Emacs | |
| Editor | Emacs daemon | New window: `emacsclient -c` or Emacs in Super+D |
| Password store | gnome-keyring | Unlocked at login by ly; apps keep their sign-ins |
| Password prompts | polkit-gnome | Started at login |
| USB drives | udiskie | Mounts drives automatically |
| Power mode | power-profiles-daemon | `powerprofilesctl set power-saver` / `balanced` / `performance` |
| Updates | pacman, fwupd | `sudo pacman -Syu`; `fwupdmgr refresh && fwupdmgr update` |
| Spotify | spotify (direct, on Wayland) | Run `spotify-launcher` now and then to update it |

## Applying changes

| Changed | Apply with |
| --- | --- |
| Sway config | Super+Shift+C |
| Sway config, checked first | `WLR_BACKENDS=headless WLR_RENDERER=pixman sway -C` |
| `status.sh` | `pkill -f sway/status.sh; swaymsg reload` |
| mako config | `makoctl reload` |
| Emacs `init.el` | `systemctl --user restart emacs` |
| `exec` lines in the Sway config | Log out and back in |
| Anything under `/etc` | Usually a reboot |

## Finding things

| Question | Command |
| --- | --- |
| What's bound to a key? | `grep -n 'Shift+r' ~/.config/sway/config` |
| What is this window called? | `swaymsg -t get_tree \| grep -E '"(app_id\|class\|shell)"'` |
| Is a window X11 (blurry when scaled)? | Same command: `"class"` and `xwayland` mean X11 |
| Screen and input device names | `swaymsg -t get_outputs`, `swaymsg -t get_inputs` |
| Which package owns a file? | `pacman -Qo <file>` |
| What did a package install? | `pacman -Ql <package>` |
| What depends on a package? | `pacman -Qi <package> \| grep -i 'required by'` |
| Unused packages | `pacman -Qdtq` |
| Running user services | `systemctl --user list-units --type=service` |
| Why did a service fail? | `journalctl --user -u <service> -b --no-pager \| tail` |
| Which app opens a file type? | `xdg-mime query default image/png` |
| Where does a launcher entry come from? | `grep -l '^Name=<name>' ~/.local/share/applications/*.desktop /usr/share/applications/*.desktop` |
| Is the account locked after wrong passwords? | `faillock --user nyxmatt` |

## Fonts and colour schemes

### Fonts

1. Install one:
    - From Arch: `pacman -Ss ttf-` or `pacman -Ss otf-` lists fonts, then
      `sudo pacman -S <package>`.
    - Downloaded: copy the `.ttf` or `.otf` files into `~/.local/share/fonts/` and run
      `fc-cache -f`.
2. Find its exact name: `fc-list : family | sort -u | grep -i <name>`.
3. Use that name wherever a font is set: `font=` in `foot.ini`, `font pango:` in the Sway config,
   `font=` in the mako config, and the font line in Emacs's `early-init.el`.

### Colour schemes

Each app has its own:

- foot: list the bundled themes with `ls /usr/share/foot/themes`, then add
  `include=/usr/share/foot/themes/<name>` to `foot.ini` and remove any `[colors-dark]` section
  of your own. New foot windows use it.
- Emacs: `M-x load-theme` tries built-in themes such as `modus-vivendi`; install more from MELPA
  with `M-x package-install`. Set the one you keep in `init.el`.
- GTK apps: install a theme package, then
  `gsettings set org.gnome.desktop.interface gtk-theme '<Name>'`.
