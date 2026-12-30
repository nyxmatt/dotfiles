# dotfiles

My configuration files for Arch Linux with Sway.

The original files are in this repository. `deploy.sh` creates symlinks from their usual
locations under `$HOME/.config` to the files here, using the list in `MANIFEST.linux`.

## Contents

- `.zshrc`: zsh
- `vimrc`: Vim
- `emacs/`: Emacs (init files and themes)
- `sway/`: Sway, including `session.sh`
- `foot/`: foot terminal
- `mako/`: mako notifications
- `config.kbd`: kanata key remapping
- `mimeapps.list`: default applications for file types and links
- `MANIFEST.linux`: list of symlinks to create
- `deploy.sh`: script that creates the symlinks

## Required packages

- `git`: cloning this repository
- `zsh`: shell
- `vim`: editor
- `emacs-wayland 31+` (`emacs-pgtk` on Debian): mini OS
- `ttc-iosevka`: font for Emacs
- `sway`: window manager
- `foot`: terminal
- `mako` (`mako-notifier` on Debian): notifications
- `wmenu`: launcher and power menu
- `waylock`: screen locker
- `batsignal`: low-battery warnings
- `wl-clipboard`: clipboard support in Vim
- `firefox` (`firefox-esr` on Debian): web browser
- `kanata`: key remapping

### Arch Linux

```sh
sudo pacman -Syu --needed base-devel git zsh vim emacs-wayland ttc-iosevka sway foot \
    mako wmenu waylock batsignal wl-clipboard firefox
```

```sh
git clone https://aur.archlinux.org/kanata.git /tmp/kanata
cd /tmp/kanata
makepkg -si
```

### Debian 13

```sh
sudo apt update
sudo apt install git zsh vim emacs-pgtk sway foot mako-notifier wmenu wl-clipboard \
    firefox-esr
```

Debian 13 doesn't provide `waylock`, `batsignal`, the Iosevka font or `kanata`. You'd need debian
alternatives for these.

## Clone and deploy

```sh
git clone https://github.com/nyxmatt/dotfiles.git ~/dotfiles
cd ~/dotfiles
chmod +x deploy.sh
./deploy.sh MANIFEST.linux
```

## kanata

`config.kbd` remaps Caps Lock: holding the key acts as Ctrl, and double-tapping it
toggles Caps Lock. `config.kbd` is just a copy of `/etc/kanata/config.kbd` and isn't symlinked
by `deploy.sh` like most of the other files. Hence, you'd have to copy that file into
`etc/kanata/config.kbd` for the remapping to take effect.

## Credits

`deploy.sh` and the `MANIFEST.linux` format come from
[Tsoding's (rexim) dotfiles](https://github.com/rexim/dotfiles).
