# herdr_editor

Fish plugin for Herdr that opens a small Neovim split for composing text, then sends the saved text back to the previously focused pane.

This is useful for composing Japanese or other IME-heavy text in `$EDITOR` without sending partially typed input to the target terminal pane.

## Requirements

- fish
- herdr
- `$EDITOR` set to an editor that accepts a file path, for example `nvim`

## Install

### Home Manager

```nix
programs.fish.plugins = [
  {
    name = "herdr_editor";
    src = ./path/to/herdr_editor;
  }
];
```

### Fisher

```fish
fisher install /path/to/herdr_editor
```

## Herdr Keybinding

```toml
[[keys.command]]
key = "prefix+i"
type = "shell"
command = "fish -c herdr_editor"
description = "compose text in nvim and send to the previous pane"
```

## How It Works

`herdr_editor` reads `HERDR_ACTIVE_PANE_ID`, opens a focused split below that pane, and starts a temporary fish pane with `HERDR_EDITOR_LAUNCH=1`.

The plugin's startup hook runs `__herdr_editor_edit`, opens `$EDITOR`, then sends the saved buffer to the target pane using bracketed paste.

## License

Apache-2.0
