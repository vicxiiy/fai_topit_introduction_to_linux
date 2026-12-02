21:27:32 vicxiiy ~/lab3 $ sudo nano /etc/ssh/sshd_config
21:32:22 vicxiiy ~/lab3 $ sudo grep -ri -E "PermitRootLogin|PubkeyAuthentication |AuthorizedKeysFile|PasswordAuthentication" /etc/ssh/sshd_config.d/
21:36:24 vicxiiy ~/lab3 $ sudo sshd -T | grep -i -E "permitrootlogin|pubkeyauthentication | authorizedkeysfile | passwordauthentication"
permitrootlogin no
pubkeyauthentication yes
passwordauthentication no
authorizedkeysfile .ssh/authorized keys
