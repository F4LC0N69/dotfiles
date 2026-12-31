<div align="center">

# 🐾 Cat Dots

*Dotfiles **almost** entirely based on the [Catppuccin Mocha](https://github.com/catppuccin/catppuccin) colorscheme.*

![macOS](https://img.shields.io/badge/OS-macOS-CBA6F7?style=for-the-badge&logo=apple&logoColor=11111B)
![Catppuccin Mocha](https://img.shields.io/badge/Theme-Catppuccin_Mocha-F5C2E7?style=for-the-badge&logo=catppuccin&logoColor=11111B)
![GNU Stow](https://img.shields.io/badge/Managed_with-GNU_Stow-89B4FA?style=for-the-badge&logo=gnu&logoColor=11111B)

</div>

---

## 📦 Installation

### 1. Install GNU Stow

```bash
brew install stow
```

### 2. Install GohuFont

Install the patched Nerd Font variant directly via Homebrew Cask (no tap required):

```bash
brew install --cask font-gohufont-nerd-font
```

> **Note:** This installs the `11` and `14` variants (including `Mono`, `Propo`, and `uni` builds) into `~/Library/Fonts/`.

To verify the exact family name registered on your system:

```bash
fc-list | grep -i gohu
```

### 3. Clone this repository

```bash
git clone https://github.com/F4LC0N69/dotfiles.git && cd dotfiles
```

### 4. Stow the configs you need

You can symlink individual packages using `stow` or simply copy the files you want.

```bash
# Example: zsh config
stow zsh
```

---

## ⚠️ Important Notes

> [!WARNING]
> **Read the wallpaper script once** before running it to make sure paths and settings match your setup.

> [!TIP]
> To enable the theme for `fast-syntax-highlighting`, run this command once:
>
> ```bash
> fast-theme XDG:catppuccin-mocha
> ```

---

<div align="center">
  <sub>Made with ☕ and Catppuccin Mocha</sub>
</div>
