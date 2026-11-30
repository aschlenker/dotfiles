# sudo

## TouchID

```bash
sudo cp /etc/pam.d/sudo_local.template /etc/pam.d/sudo_local
sudo edit /etc/pam.d/sudo_local

# un-comment the line
auth sufficient pam_tid.so

# test
sudo ls
```
