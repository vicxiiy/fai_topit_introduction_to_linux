12:01:44 vicxiiy ~ $ su - ul
Password:
ul@debian1:~$ sudo -l
[sudo] password for ul:
Matching Defaults entries for ul on debianl:
    env_reset, mail_badpass,
    secure_path=/usr/local/sbin\:/usr/local/bin\:/usr/sbin\:/usr/bin\:/sbin\:/bin, use_pty

User ul may run the following commands on debianl:
    (root) /usr/bin/passwd *, !/usr/bin/passwd root
ul@debian1:~$ sudo passwd u2
New password:
Retype new password:
passwd: password updated successfully
ul@debian1:~$ sudo passwd root
Sorry, user ul is not allowed to execute '/usr/bin/passwd root' as root on debian1.myguest.virtualbox.org.
ul@debian1:~$ sudo ls /root
Sorry, user ul is not allowed to execute '/usr/bin/ls /root' as root on debian1.myguest. virtualbox.org.
ul@debian1 :~ $ sudo passwd -S root
root P 2026-11-16 0 99999 7 -1
ul@debian1 :~ $ exit
logout
