## Requirements

- Emacs 29+ (tested on Emacs 31.1)
- A truecolor / 256-color terminal (tested with Ghostty + tmux on macOS)
- Optional: `pandoc` (for Markdown HTML preview and rich-text clipboard export)

## Installation

### 1. Back up your existing Emacs setup (if you already use Emacs)

This config keeps packages and state outside `~/.emacs.d` under `~/.local/`:
- Packages: `~/.local/share/emacs/elpa/`
- Custom & desktop state: `~/.local/state/emacs/`

Back up any existing config and state before installing so you can roll back cleanly:

```bash
# Back up existing config (whichever exists on your machine)
[ -e ~/.emacs.d ] && mv ~/.emacs.d ~/.emacs.d.bak
[ -e ~/.emacs ] && mv ~/.emacs ~/.emacs.bak
[ -e ~/.config/emacs ] && mv ~/.config/emacs ~/.config/emacs.bak

# Back up existing ~/.local Emacs state if present
[ -e ~/.local/share/emacs/elpa ] && mv ~/.local/share/emacs/elpa ~/.local/share/emacs/elpa.bak
[ -e ~/.local/state/emacs ] && mv ~/.local/state/emacs ~/.local/state/emacs.bak
```

### 2. Clone the repo

```bash
git clone https://github.com/<your-username>/<your-repo>.git ~/.emacs.d
```

### 3. First launch

Start terminal Emacs inside `tmux`:

```bash
emacs -nw
```

On first boot, Emacs will automatically create `~/.local/share/emacs/elpa/` and `~/.local/state/emacs/`, refresh MELPA/MELPA-Stable, and install all packages.

*(Upstream byte-compile warnings from third-party MELPA packages are normal on first install and only appear once. Quit and relaunch `emacs -nw` for a clean startup.)*

## Rolling back

If you want to restore your previous setup:

```bash
rm -rf ~/.emacs.d ~/.local/share/emacs/elpa ~/.local/state/emacs
[ -e ~/.emacs.d.bak ] && mv ~/.emacs.d.bak ~/.emacs.d
[ -e ~/.emacs.bak ] && mv ~/.emacs.bak ~/.emacs
[ -e ~/.config/emacs.bak ] && mv ~/.config/emacs.bak ~/.config/emacs
[ -e ~/.local/share/emacs/elpa.bak ] && mv ~/.local/share/emacs/elpa.bak ~/.local/share/emacs/elpa
[ -e ~/.local/state/emacs.bak ] && mv ~/.local/state/emacs.bak ~/.local/state/emacs
```
