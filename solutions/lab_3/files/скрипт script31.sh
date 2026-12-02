15:49:14 vicxiiy ~/lab3 $ cat script31
#!/bin/bash

if [ $# -ne 2 ]; then
        echo "Usage: $0 count start_number"
        exit 1
fi

if [ "$(id -u)" -ne 0 ]; then
        echo "Error: run this script as root (use sudo)"
        exit 1
fi

count=$1
start=$2

case "$count$start" in
        ''|*[!0-9]*)
                echo "Error: parameters must be positive integers"
                exit 1
                ;;
esac

for ((i = start; i < start + count; i++)); do
        name="u$i"
        if id "$name" > /dev/null 2>&1; then
                echo "User $name already exists, skipping"
        else
                useradd -m -s /bin/bash "$name"
                echo "$name:DerParol$i" | chpasswd
                echo "User $name created"
        fi
done
