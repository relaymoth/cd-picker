# cd-picker

A pop-up folder browser for zsh. Type `cd` and a space, and an fzf card opens under your prompt so you can walk into the folder you want, one level at a time.

| Key | Action |
|---|---|
| type | fuzzy-filter the folders in the current one |
| Tab or → | open the highlighted folder and keep browsing |
| Shift-Tab or ←, or Backspace with an empty filter | go up one level |
| Enter | `cd` into the highlighted folder (lands in your shell history) |
| Esc | close the picker and leave `cd ` on the line to type a path yourself |

It only opens when the line is exactly `cd`, so `cd -`, `cd foo` and normal tab completion work as usual.

## Requirements

- zsh
- [fzf](https://github.com/junegunn/fzf) 0.58 or newer (the installer runs `brew install fzf` if it's missing and Homebrew is available)

## Install

```sh
git clone https://github.com/relaymoth/cd-picker.git ~/.local/share/cd-picker
~/.local/share/cd-picker/install.sh
exec zsh
```

The installer adds two lines to `~/.zshrc`:

```zsh
# cd-picker
source "/path/to/cd-picker/cd-picker.plugin.zsh"
```

Running it again is safe. If you move the checkout, rerun `install.sh` from the new location to update the path.

### With a plugin manager

The file is named `cd-picker.plugin.zsh`, so plugin managers can load it directly. For oh-my-zsh, clone into `$ZSH_CUSTOM/plugins/cd-picker` and add `cd-picker` to `plugins=(...)` instead of running the installer.

## Update

```sh
git -C ~/.local/share/cd-picker pull
exec zsh
```

## Uninstall

```sh
~/.local/share/cd-picker/uninstall.sh
rm -rf ~/.local/share/cd-picker
```

## Notes

- Load it after other plugins that bind the space key, since it takes over the space key and falls back to a normal space everywhere except right after `cd`.
- Colors and size are set in the `fzf` call in `_cdp_pick`; edit them there.
