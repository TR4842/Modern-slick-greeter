# Modern-Slick theme

![Modern-Slick greeter preview](preview.png)

A self-contained, dark GTK 3 theme for the Slick Greeter. It uses the greeter's
`lightdm` style class, so its rules are scoped to the login screen. The theme
provides a charcoal/navy surface, readable muted text, rounded controls, and a
clear blue keyboard-focus accent. It does not bundle fonts, icons, wallpapers,
or third-party assets.

## Install

From the repository root, run:

```sh
sudo ./install-theme.sh install
```

The installer copies the theme to `/usr/share/themes/Modern-Slick` and sets
`theme-name=Modern-Slick` in the `[Greeter]` section of
`/etc/lightdm/slick-greeter.conf`. If that config already exists, an untouched
copy is saved as `/etc/lightdm/slick-greeter.conf.pre-modern-slick` before the
first install. Make a copy of any current config you want to preserve before
running the installer. Applying a greeter configuration typically requires a
LightDM restart, which ends the current graphical session.

## Uninstall

```sh
sudo ./install-theme.sh uninstall
```

This removes the installed theme and restores the installer backup if one was
created. Without a backup, the script leaves the configuration file unchanged.
