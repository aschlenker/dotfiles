# Plasma

## Titles in KDE Konsole

Set `Tab title format` to `%w` under `Edit Current Profile...` > `Tabs`.

## Set default applications

```bash
kcmshell6 componentchooser
```

## Rebuild desktop file cache

```bash
kbuildsycoca6
```

## Fix missing GTK3 theme for GParted

```bash
sudo cp -R ~/.config/gtk-3.0 /root/.config/
```
