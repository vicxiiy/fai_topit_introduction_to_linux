14:03:08 vicxiiy ~ $ ps -ef | grep script32 | grep -v grep
vicxiiy    12591       1  0 14:04 ?        00:00:00 /bin/bash ./script32
14:04:57 vicxiiy ~ $ date; tail -n 2 ~/script32.log
Wed Nov 18 02:05:21 PM MSK 2026
2026-11-18 14:05:18 PID=12591 PPID=12525
2026-11-18 14:05:20 PID=12591 PPID=12525
14:05:21 vicxiiy ~ $ sleep 6; date; tail -n 2 ~/script32.log
Wed Nov 18 02:05:35 PM MSK 2026
2026-11-18 14:05:32 PID=12591 PPID=12525
2026-11-18 14:05:34 PID=12591 PPID=12525
14:05:35 vicxiiy ~ $ pkill -f script32
14:06:10 vicxiiy ~ $ ps -ef | grep script32 | grep -v grep
vicxiiy    12836       1  0 14:07 ?        00:00:00 /bin/bash ./script32
14:15:24 vicxiiy ~ $ ps -o pid, ppid, cmd -p 12836
    PID    PPID CMD
  12836       1 /bin/bash ./script32
14:15:42 vicxiiy ~ $ date; tail -n 2 ~/script32.log
Wed Nov 18 02:15:55 PM MSK 2026
2026-11-18 14:15:52 PID=12836 PPID=12777
2026-11-18 14:15:54 PID=12836 PPID=12777
14:15:55 vicxiiy ~ $ sleep 6; date; tail -n 2 ~/script32.log
Wed Nov 18 02:16:11 PM MSK 2026
2026-11-18 14:16:08 PID=12836 PPID=12777
2026-11-18 14:16:10 PID=12836 PPID=12777
14:16:11 vicxiiy ~ $ ps -o pid,cmd -p 1
    PID CMD
      1 /sbin/init
