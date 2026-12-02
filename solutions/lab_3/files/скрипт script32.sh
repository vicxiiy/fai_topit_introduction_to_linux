12:49:27 vicxiiy ~/lab3 $ cat script32
#!/bin/bash
while true; do
	echo "$(date '+%Y-%m-%d %H : %M : %S') PID=$$ PPID=$PPID" >> "$HOME/script32.log"
	sleep 2
done
