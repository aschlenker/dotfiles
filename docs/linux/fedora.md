# Fedora

## DNF Dry-Run Upgrade

```bash
sudo dnf --setopt=tsflags=test upgrade --refresh
```

## KDE Notification `Inotify Instance Capacity Low`

```bash
sudo edit /etc/sysctl.d/99-sysctl.conf
```

```config
fs.inotify.max_user_instances=512
```

```bash
# Apply
sudo sysctl --system

# Check
cat /proc/sys/fs/inotify/max_user_instances
```
