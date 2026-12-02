15:11:52 vicxiiy ~ $ who
mvp-1    sshd pts/2   2026-11-16 15:13 (10.0.2.2)
root     sshd pts/1   2026-11-16 15:12 (10.0.2.2)
vicxiiy  seat0        2026-11-04 15:11
vicxiiy  tty2         2026-11-04 15:11
15:14:19 vicxiiy ~ $ sudo ss -tnp
State      Recv-Q      Send-Q             Local Address:Port             Peer Address:Port
Process
ESTAB      0           0                      10.0.2.15:22                   10.0.2.2:56226
 users: (("sshd-session",pid=5715, fd=7),("sshd-session",pid=5679, fd=7))
ESTAB      0           0                      10.0.2.15:22                   10.0.2.2:58282
 users: (("sshd-session",pid=5804, fd=7),("sshd-session",pid=5750, fd=7))

















