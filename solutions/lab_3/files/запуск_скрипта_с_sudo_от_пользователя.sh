15:02:15 vicxiiy ~ $ sudo ./script_passport_v3.sh
[sudo] password for vicxiiy:
Done. Report saved to: PASSPORT/inventory.txt
15:23:50 vicxiiy ~ $ ./script_passport_v3.sh
Done. Report saved to: PASSPORT/inventory.txt
15:24:20 vicxiiy ~ $ cp script_passport_v3.sh /tmp/
15:25:31 vicxiiy ~ $ chmod 755 /tmp/script_passport_v3.sh
15:26:08 vicxiiy ~ $ sudo -u u4 /tmp/script_passport_v3.sh
Error: not enough privileges. Run as root or as a user from the sudo group.
rm: cannot remove 'pp _*. tmp': Permission denied
15:26:37 vicxiiy ~ $ echo $?
1
