20:57:56 vicxiiy ~/lab3 $ sudo stat -c '%A %a %U:%G %n' /DATA /DATA/sec1 /DATA/sec2 /DATA/sec3 /DATA/sec3/nano /DATA/sec2/filel.txt
[sudo] password for vicxiiy:
drwxrwsr-x 2775 root : project /DATA
drwxrwsrwt 3777 root:project /DATA/sec1
drwxr-s--- 2750 ul:sec2ro /DATA/sec2
drwxr-sr-x 2755 root:project /DATA/sec3
rwsr-xr-x  4755 ul:project /DATA/sec3/nano
rw-r--r--  644 ul:sec2ro /DATA/sec2/filel.txt
21:16:42 vicxiiy ~/lab3 $ sudo ls -ld /DATA /DATA/sec1 /DATA/sec2 /DATA/sec3
drwxrwsr-x 5 root project 4096 Nov 17 20:51 /DATA
drwxrwsrwt 2 root project 4096 Nov 17 20:33 /DATA/sec1
drwxr-s--- 2 ul sec2ro 4096 Nov 17 20:48 /DATA/sec2
drwxr-sr-x 2 root project 4096 Nov 17 20:52 /DATA/sec3
21:17:37 vicxiiy ~/lab3 $ sudo ls -l /DATA/secl /DATA/sec2 /DATA/sec3
/DATA/sec1:
total 4
-rw-rw-r-- 1 ul project 3 Nov 17 20:33 file_ul

/DATA/sec2:
total 4
-rw-r--r-- 1 ul sec2ro 17 Nov 17 20:55 filel. txt

/DATA/sec3:
total 300
rwsr-xr-x 1 ul project 303960 Nov 17 20:52 nano
