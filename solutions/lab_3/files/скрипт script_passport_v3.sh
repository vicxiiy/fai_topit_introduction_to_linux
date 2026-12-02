13:06:46 vicxiiy ~ $ cat script_passport_v3.sh
#!/bin/bash

export PATH="$PATH:/usr/sbin:/sbin"

REPORT="PASSPORT/inventory.txt"
SUDO=""
HAVE_SSHD=0

# ---------- Functions ----------
usage() {
    echo "Usage: $0 [-h] [-o report_file]"
    echo "  -h              show this help"
    echo "  -o report_file  report file (default: PASSPORT/inventory.txt)"
    echo "Run as root or as a user from the sudo group."
}

die() {
    echo "Error: $1" >&2
    exit "${2:-1}"
}

cleanup() {
    rm -f pp_*.tmp
}

check_privileges() {
    if [ "$(id -u)" -eq 0 ]; then
        SUDO=""
        return 0
    fi
    if id -nG | grep -qw sudo && sudo -v 2>/dev/null; then
        SUDO="sudo"
        return 0
    fi
    die "not enough privileges. Run as root or as a user from the sudo group." 1
}

check_tool() {
    if ! command -v "$1" > /dev/null 2>&1; then
        echo "Tool '$1' is not installed. Install it: sudo apt install $2" >&2
        return 1
    fi
    return 0
}

write_section() {
    echo "--- $1 ---" >> "$REPORT"
    cat >> "$REPORT"
    echo >> "$REPORT"
}

log_run() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') script_passport_v3.sh run by ${SUDO_USER:-$(whoami)}, report format v3, report: $REPORT" >> "$LOG"
}

last_login() {
    if ! command -v lastlog2 > /dev/null 2>&1; then
        echo "no data (lastlog2 is not installed)"
        return
    fi
    line=$(lastlog2 2>/dev/null | grep -E "^$1[[:space:]]" | head -n 1)
    echo "${line:-no data}"
}

fix_owner() {
    if [ "$(id -u)" -eq 0 ]; then
        owner=$(stat -c %U .)
        chown "$owner" "$(dirname "$REPORT")" "$REPORT" "$LOG" 2>/dev/null
    fi
}

# ---------- Arguments ----------
while getopts "ho:" opt; do
    case $opt in
        h) usage; exit 0 ;;
        o) REPORT=$OPTARG ;;
        *) usage; exit 1 ;;
    esac
done
LOG="$(dirname "$REPORT")/passport.log"

# ---------- Checks ----------
trap cleanup EXIT
trap 'exit 130' INT TERM HUP

check_privileges

missing=0
check_tool lscpu util-linux || missing=1
check_tool lspci pciutils || missing=1
check_tool dmidecode dmidecode || missing=1
[ "$missing" -eq 1 ] && die "install the missing tools and run again" 2
check_tool sshd openssh-server && HAVE_SSHD=1

mkdir -p "$(dirname "$REPORT")" || die "cannot create the report folder"
touch "$REPORT" 2>/dev/null || die "cannot write to $REPORT (check the owner of the folder)"

# ---------- Stage 1: collect raw data ----------
uname -s > pp_kname.tmp
uname -r > pp_kver.tmp
uname -m > pp_arch.tmp
cat /etc/os-release > pp_os.tmp
lscpu > pp_lscpu.tmp
cat /proc/cpuinfo > pp_cpuinfo.tmp
cat /proc/meminfo > pp_mem.tmp
$SUDO dmidecode -t baseboard > pp_board.tmp 2>/dev/null
$SUDO dmidecode -t bios > pp_bios.tmp 2>/dev/null
lspci > pp_pci.tmp
getent passwd | awk -F: '($3 >= 1000 && $3 < 65534) || $3 == 0 {print $1 ":" $3}' > pp_users.tmp
[ "$HAVE_SSHD" -eq 1 ] && $SUDO sshd -T > pp_sshd.tmp 2>/dev/null
ps -eo pid,ppid,user,%mem,cmd --sort=-%mem | head -n 6 | cut -c1-110 > pp_top.tmp
$SUDO awk -F: '$2 == "" {print $1}' /etc/shadow > pp_nopass.tmp 2>/dev/null
awk -F: '$3 == 0 && $1 != "root" {print $1}' /etc/passwd > pp_uid0.tmp
find /usr/bin /usr/sbin -type f -perm -4000 -printf '%M %u %p\n' 2>/dev/null | sort -k3 > pp_suid.tmp

# ---------- Stage 2: build the report ----------
{
    echo "===== SYSTEM PASSPORT (format v3) ====="
    echo "Date: $(date)"
    echo "Note: this script requires root rights (run it as root or with sudo)"
    echo
} > "$REPORT"

{
    echo "Kernel name: $(cat pp_kname.tmp)"
    echo "Kernel version: $(cat pp_kver.tmp)"
    echo "Architecture: $(cat pp_arch.tmp)"
} | write_section "Kernel and architecture"

echo "OS version: $(grep PRETTY_NAME pp_os.tmp | sed 's/PRETTY_NAME=//; s/"//g')" | write_section "Operating system"

{
    echo "Model: $(grep -m1 'Model name' pp_lscpu.tmp | sed 's/.*: *//')"
    freq=$(grep -m1 'cpu MHz' pp_cpuinfo.tmp | sed 's/.*: *//')
    echo "Frequency (MHz): ${freq:-not available}"
    echo "Logical cores: $(grep -m1 '^CPU(s):' pp_lscpu.tmp | sed 's/.*: *//')"
} | write_section "Processor"

grep -E '^\s*L[0-9]' pp_lscpu.tmp | sed 's/^ *//' | write_section "CPU cache"

mem_kb=$(grep MemTotal pp_mem.tmp | sed 's/[^0-9]//g')
echo "Total memory: $((mem_kb / 1024)) MB" | write_section "Physical memory"

grep -E 'Manufacturer|Product Name' pp_board.tmp | sed 's/^\s*//' | write_section "Motherboard"
grep -E 'Vendor|Version|Release Date' pp_bios.tmp | sed 's/^\s*//' | write_section "BIOS"
write_section "PCI devices" < pp_pci.tmp

{
    while IFS=: read -r name uid; do
        pw=$($SUDO env LC_ALL=C chage -l "$name" < /dev/null 2>/dev/null | grep 'Last password change' | sed 's/.*: *//')
        echo "User: $name (UID $uid)"
        echo "  Groups: $(id -nG "$name")"
        echo "  Last login: $(last_login "$name")"
        echo "  Password last changed: ${pw:-no data}"
    done < pp_users.tmp
} | write_section "Users"

{
    if [ "$HAVE_SSHD" -eq 1 ] && [ -s pp_sshd.tmp ]; then
        for p in permitrootlogin port logingracetime maxauthtries passwordauthentication pubkeyauthentication; do
            value=$(grep -m1 "^$p " pp_sshd.tmp | cut -d' ' -f2-)
            if grep -qiE "^[[:space:]]*$p[[:space:]]" /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null; then
                src="set explicitly in config"
            else
                src="default value"
            fi
            echo "$p = ${value:-no data} ($src)"
        done
    else
        echo "no data (sshd is not installed or sshd -T failed)"
    fi
} | write_section "sshd parameters"

write_section "Top 5 processes by memory" < pp_top.tmp

{
    echo "Users with an empty password:"
    if [ -s pp_nopass.tmp ]; then sed 's/^/  /' pp_nopass.tmp; else echo "  none found"; fi
    echo "Users with UID 0 (except root):"
    if [ -s pp_uid0.tmp ]; then sed 's/^/  /' pp_uid0.tmp; else echo "  none found"; fi
} | write_section "Suspicious accounts"

write_section "Files with suid (/usr/bin and /usr/sbin)" < pp_suid.tmp

# ---------- Stage 3: log ----------
log_run
fix_owner
echo "Done. Report saved to: $REPORT"
