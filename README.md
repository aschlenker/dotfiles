# Dotfiles

My personal dotfiles for Linux (Fedora/Bazzite) and macOS.

## macOS prerequisites

Install Xcode Command Line Tools:

```bash
xcode-select --install
```

Install GUI apps manually before running `./bootstrap`:

- Alacritty
- Visual Studio Code
    - Open the Command Palette (`Cmd+Shift+P`) and run `Shell Command: Install 'code' command in PATH`

### Hostname

Bootstrap links the machine-specific Alacritty config only when `hostname -s` returns a hostname configured under `Configuring Alacritty` in [`./bootstrap`](bootstrap).

Show the current value:

```bash
hostname -s
```

Change it, for example to `my-hostname`:

```bash
sudo scutil --set HostName my-hostname
sudo scutil --set LocalHostName my-hostname
```

Verify with `hostname -s` before running `./bootstrap`.

## Quick start

```bash
./bootstrap
```
