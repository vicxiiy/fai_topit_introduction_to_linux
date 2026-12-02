14:07:07 vicxiiy ~ $ cd ~/lab3
14:07:17 vicxiiy ~/lab3 $ rm -f ~/script32.log
14:07:32 vicxiiy ~/lab3 $ nohup ./script32 &
[1] 12836
14:07:55 vicxiiy ~/lab3 $ nohup: ignoring input and appending output to 'nohup.out' echo $!
12836
14:08:32 vicxiiy ~/lab3 $ echo $$
12777
14:08:43 vicxiiy ~/lab3 $ ps -o pid,ppid, cmd -p $!
    PID    PPID CMD
  12836   12777 /bin/bash ./script32



