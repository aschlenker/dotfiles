# Gaming

## Wine

### Wayland

Wine will prefer X if available. You can force the Wayland backend by `unsetting` the `DISPLAY` environment variable.

```bash
# Example
DISPLAY= WINEPREFIX=~/some/prefix wine some.exe
```

## GameScope

### Option `--cursor-scale-height`

The `--cursor-scale-height` option isn't well documented. If you want a cursor that is `2x` larger and you have a screen that's `2160` pixels in height, you need to set it to `1080` (half of 2160). The nested resolution (-w and -h) is irrelevant for OS native cursors.

```bash
# Example
gamescope -w 800 -h 600 -W 3840 -H 2160 -f --cursor-scale-height 1080 -- command
```

## Games

### The Sims Legacy Collection

Add the following mods:

- [Reticulayer](https://github.com/lotharsm/reticulayer)
- [The Sims Seasons](https://simseasons.com/index.html)
