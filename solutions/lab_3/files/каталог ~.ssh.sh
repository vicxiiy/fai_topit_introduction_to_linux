21:24:20 vicxiiy ~/lab3 $ mkdir -p ~/.ssh
21:24:42 vicxiiy ~/lab3 $ chmod 700 ~/.ssh
21:24:56 vicxiiy ~/lab3 $ cat ~/mykey. pub >> ~/.ssh/authorized_keys
21:25:40 vicxiiy ~/lab3 $ chmod 600 ~/.ssh/authorized_keys
21:26:19 vicxiiy ~/lab3 $ rm ~/mykey. pub
21:26:45 vicxiiy ~/lab3 $ ls -ld ~/.ssh
drwx------ 2 vicxiiy vicxiiy 4096 Nov 17 21:25 /home/vicxiiy/.ssh
21:26:59 vicxiiy ~/lab3 $ ls -l ~/. ssh/authorized_keys
-rw------- 1 vicxiiy vicxiiy 123 Nov 17 21:25 /home/vicxiiy/.ssh/authorized keys
