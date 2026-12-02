12:07:29 vicxiiy ~ $ cat /etc/sudoers.d/ul
cat: /etc/sudoers.d/ul: Permission denied
12:08:38 vicxiiy ~ $ sudo visudo -f /etc/sudoers.d/ul
12:10:32 vicxiiy ~ $ sudo visudo -c
/etc/sudoers: parsed OK
/etc/sudoers.d/README: parsed OK
/etc/sudoers.d/ul: parsed OK
12:10:54 vicxiiy ~ $ ls -l /etc/sudoers.d/ul
-r--r----- 1 root root 55 Nov 18 12:10 /etc/sudoers.d/ul

