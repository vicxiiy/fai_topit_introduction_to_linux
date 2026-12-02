12:19:24 vicxiiy ~ $ echo $$
12:19:45 vicxiiy ~ $ ps -eo pid, ppid, user, stat, cmd | grep -E "sshd | bash" | grep -v grep
   7123    7061 u3       Ss+  -bash
   8241       1 root     Ss   sshd-session: vicxiiy [priv]
   8250    8241 vicxiiy  S    sshd-session: vicxiiy@pts/1
   8251    8250 vicxiiy  Ss+  -bash
   8845       1 root     Ss   sshd: /usr/sbin/sshd -D [listener] 0 of 10-100 startups
  11100    9706 vicxiiy  Ss+  bash
  11104    8845 root     Ss   sshd-session: vicxiiy [priv]
  11113   11104 vicxiiy  S    sshd-session: vicxiiy@pts/0
  11114   11113 vicxiiy  Ss   -bash
12:21:27 vicxiiy ~ $ pstree -sp $$
systemd(1)---sshd(8845)---sshd-session(11104)---sshd-session(11113)---bash(11114)---pstr+
