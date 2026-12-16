<div align="center">

<img src="banner.png" alt="Arch OS Boot Splash">

<p><b>Arch Linux</b> boots in Nord,<br>from the first frame to the desktop.</p>

**[➜ Contributing](CONTRIBUTING.md)**

<p>
  <a href="https://github.com/murkl/arch-os"><img src="https://img.shields.io/static/v1?label=made%20for&message=Arch%20OS&color=5e81ac&style=flat-square" alt="Made for Arch OS"></a>
  <a href="https://aur.archlinux.org/packages/plymouth-theme-arch-os"><img src="https://img.shields.io/aur/version/plymouth-theme-arch-os?style=flat-square&label=aur&color=5e81ac" alt="AUR version"></a>
  <a href="https://github.com/murkl/plymouth-theme-arch-os/releases/latest"><img src="https://img.shields.io/github/v/release/murkl/plymouth-theme-arch-os?style=flat-square&label=release&color=5e81ac" alt="Latest release"></a>
  <a href="../LICENSE"><img src="https://img.shields.io/badge/license-GPL--2.0--or--later-5e81ac?style=flat-square" alt="License"></a>
</p>

</div>

## Features

- Arch logo and spinner on Nord
- Password prompt with keyboard layout and Caps Lock
- Progress for updates, upgrades and resets
- Boot messages on Esc, in the same colors
- Logo and spinner fade out at the end

## Installation

Install the theme from the **[AUR](https://aur.archlinux.org/packages/plymouth-theme-arch-os)** with paru or yay:

```sh
paru -S plymouth-theme-arch-os
```

Make it the theme, which rebuilds the initramfs:

```sh
sudo plymouth-set-default-theme -R arch-os
```

**Note:** _Plymouth has to be set up first. **[➜ Arch Wiki](https://wiki.archlinux.org/title/Plymouth)**_

<br>

<p align="center"><sub>Copyright © <a href="https://moritz-schaal.de">Moritz Schaal</a>. Licensed under <a href="../LICENSE">GPL-2.0-or-later</a>. The Arch Linux logo is a trademark of Arch Linux, used under its <a href="https://terms.archlinux.org/docs/trademark-policy/">trademark policy</a>.</sub></p>
