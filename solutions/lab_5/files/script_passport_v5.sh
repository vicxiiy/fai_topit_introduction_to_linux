root@debian1:/home/vicxiiy# cat script_passport_v5.sh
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
    echo "$(date '+%Y-%m-%d %H:%M:%S') script_passport_v5.sh run by ${SUDO_USER:-$(whoami)}, report format v5, report: $REPORT" >> "$LOG"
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
check_tool lsblk util-linux || missing=1
check_tool blkid util-linux || missing=1
check_tool findmnt util-linux || missing=1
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

LC_ALL=C lsblk -dn -e7,11 -P -o NAME,SIZE,MODEL > pp_disks.tmp
LC_ALL=C lsblk -n -e7,11 -P -o NAME,TYPE,PKNAME,SIZE,PTTYPE,PARTUUID > pp_parts.tmp
LC_ALL=C lsblk -n -e7,11 -P -o NAME,TYPE,FSTYPE,UUID,LABEL,MOUNTPOINT > pp_fs_lsblk.tmp
LC_ALL=C df -hT -P > pp_df.tmp
LC_ALL=C findmnt -rn -o SOURCE,TARGET,FSTYPE,OPTIONS > pp_findmnt.tmp
$SUDO LC_ALL=C blkid > pp_blkid.tmp 2>/dev/null

if command -v pvs > /dev/null 2>&1 && command -v vgs > /dev/null 2>&1 && command -v lvs > /dev/null 2>&1; then
    $SUDO LC_ALL=C pvs --separator '|' -o pv_name,vg_name,pv_fmt,pv_size,pv_free > pp_pvs.tmp 2>/dev/null
    $SUDO LC_ALL=C vgs --separator '|' -o vg_name,pv_count,lv_count,vg_size,vg_free > pp_vgs.tmp 2>/dev/null
    $SUDO LC_ALL=C lvs -a --separator '|' -o lv_name,vg_name,lv_size,segtype,copy_percent,devices > pp_lvs.tmp 2>/dev/null
else
    : > pp_pvs.tmp
    : > pp_vgs.tmp
    : > pp_lvs.tmp
fi

# Docker raw data (Part 6)
if command -v docker > /dev/null 2>&1; then
    echo "installed" > pp_docker_state.tmp
    if systemctl is-active --quiet docker 2>/dev/null; then
        echo "active" > pp_docker_svc.tmp
        $SUDO docker version --format '{{.Client.Version}}' > pp_docker_cver.tmp 2>/dev/null
        $SUDO docker version --format '{{.Server.Version}}' > pp_docker_sver.tmp 2>/dev/null
        $SUDO docker images --format '{{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}' > pp_docker_imgs.tmp 2>/dev/null
        $SUDO docker ps --format '{{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}' > pp_docker_ps.tmp 2>/dev/null
    else
        echo "inactive" > pp_docker_svc.tmp
    fi
else
    echo "missing" > pp_docker_state.tmp
fi
# ---------- Stage 2: build the report ----------
{
    echo "===== SYSTEM PASSPORT (format v5) ====="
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

{
    printf "%-12s %-10s %-14s %-16s %s\n" "Device" "Size" "SectorSize(B)" "Sectors" "Model"
    while read -r line; do
        [ -z "$line" ] && continue
        eval "$line"
        dev="/dev/$NAME"
        ss=$($SUDO blockdev --getss "$dev" 2>/dev/null)
        sz=$($SUDO blockdev --getsz "$dev" 2>/dev/null)
        model=$(echo "$MODEL" | sed 's/^ *//; s/ *$//')
        printf "%-12s %-10s %-14s %-16s %s\n" "$dev" "${SIZE:---}" "${ss:---}" "${sz:---}" "${model:---}"
    done < pp_disks.tmp
} | write_section "Disks"

{
    printf "%-14s %-12s %-10s %-10s %s\n" "Partition" "ParentDisk" "Size" "TableType" "PARTUUID"
    found_part=0
    while read -r line; do
        [ -z "$line" ] && continue
        eval "$line"
        if [ "$TYPE" = "part" ]; then
            found_part=1
            dev="/dev/$NAME"
            parent="${PKNAME:+/dev/$PKNAME}"
            pttype="$PTTYPE"
            partuuid="$PARTUUID"
            if [ -z "$partuuid" ] && [ -s pp_blkid.tmp ]; then
                partuuid=$(grep "^$dev:" pp_blkid.tmp | sed -n 's/.*PARTUUID="\([^"]*\)".*/\1/p')
            fi
            printf "%-14s %-12s %-10s %-10s %s\n" "$dev" "${parent:---}" "${SIZE:---}" "${pttype:---}" "${partuuid:---}"
        fi
    done < pp_parts.tmp
    [ "$found_part" -eq 0 ] && echo "No partitions found"
} | write_section "Partitions"

{
    printf "%-26s %-8s %-38s %-14s %-10s %-10s %s\n" "Device" "FSType" "UUID" "Label" "Size" "Used" "Use%"
    while read -r line; do
        [ -z "$line" ] && continue
        eval "$line"
        if [ "$TYPE" = "lvm" ] || [ "$TYPE" = "raid1" ]; then
            dev="/dev/mapper/$NAME"
        else
            dev="/dev/$NAME"
        fi
        fstype="$FSTYPE"; uuid="$UUID"; label="$LABEL"
        [ -z "$fstype" ] && [ -s pp_blkid.tmp ] && fstype=$(grep -m1 "^$dev:" pp_blkid.tmp | sed -n 's/.*TYPE="\([^"]*\)".*/\1/p')
        [ -z "$uuid" ] && [ -s pp_blkid.tmp ] && uuid=$(grep -m1 "^$dev:" pp_blkid.tmp | sed -n 's/.*UUID="\([^"]*\)".*/\1/p')
        [ -z "$label" ] && [ -s pp_blkid.tmp ] && label=$(grep -m1 "^$dev:" pp_blkid.tmp | sed -n 's/.*LABEL="\([^"]*\)".*/\1/p')
        df_size="—"; df_used="—"; df_pct="—"
        if [ -n "$MOUNTPOINT" ] && [ "$MOUNTPOINT" != "[SWAP]" ]; then
            df_line=$(awk -v mp="$MOUNTPOINT" '$7 == mp {print $3 "|" $4 "|" $6; exit}' pp_df.tmp)
            if [ -n "$df_line" ]; then
                df_size=$(echo "$df_line" | cut -d'|' -f1)
                df_used=$(echo "$df_line" | cut -d'|' -f2)
                df_pct=$(echo "$df_line" | cut -d'|' -f3)
            fi
        fi
        printf "%-26s %-8s %-38s %-14s %-10s %-10s %s\n" "$dev" "${fstype:---}" "${uuid:---}" "${label:---}" "$df_size" "$df_used" "$df_pct"
    done < pp_fs_lsblk.tmp
} | write_section "Filesystems"

{
    echo "Mounted block filesystems:"
    printf "%-28s %-20s %-10s %s\n" "Source" "MountPoint" "FSType" "Options"
    grep '^/dev/' pp_findmnt.tmp | while read -r src target fstype opts; do
        printf "%-28s %-20s %-10s %s\n" "$src" "$target" "$fstype" "$opts"
    done
    echo
    echo "Unmounted /etc/fstab entries:"
    unmounted_count=0
    while read -r fs_spec fs_file fs_vfstype fs_mntops fs_freq fs_passno; do
        case "$fs_spec" in ""|\#*) continue ;; esac
        [ "$fs_vfstype" = "swap" ] || [ "$fs_file" = "none" ] && continue
        if ! awk -v mp="$fs_file" '$2 == mp {found=1} END {exit !found}' pp_findmnt.tmp; then
            echo "  $fs_spec -> $fs_file ($fs_vfstype) [NOT MOUNTED]"
            unmounted_count=$((unmounted_count + 1))
        fi
    done < /etc/fstab
    [ "$unmounted_count" -eq 0 ] && echo "  none (all fstab entries are mounted)"
} | write_section "Mount points"

{
    if [ -s pp_pvs.tmp ] || [ -s pp_vgs.tmp ] || [ -s pp_lvs.tmp ]; then
        echo "Physical Volumes (PV):"
        [ -s pp_pvs.tmp ] && cat pp_pvs.tmp || echo "  none"
        echo
        echo "Volume Groups (VG):"
        [ -s pp_vgs.tmp ] && cat pp_vgs.tmp || echo "  none"
        echo
        echo "Logical Volumes (LV & layout/devices):"
        [ -s pp_lvs.tmp ] && cat pp_lvs.tmp || echo "  none"
    else
        echo "LVM не используется"
    fi
} | write_section "LVM"

# --- New Docker Section (Part 6) ---
{
    d_state=$(cat pp_docker_state.tmp 2>/dev/null)
    if [ "$d_state" != "installed" ]; then
        echo "Docker не установлен"
    else
        d_svc=$(cat pp_docker_svc.tmp 2>/dev/null)
        if [ "$d_svc" != "active" ]; then
            echo "Docker установлен, служба не запущена"
        else
            echo "Client version: $(cat pp_docker_cver.tmp)"
            echo "Server version: $(cat pp_docker_sver.tmp)"
            echo
            echo "Images:"
            if [ -s pp_docker_imgs.tmp ]; then
                {
                    printf "REPOSITORY\tTAG\tID\tSIZE\n"
                    cat pp_docker_imgs.tmp
                } | column -t -s $'\t'
            else
                echo "  none"
            fi
            echo
            echo "Running containers:"
            if [ -s pp_docker_ps.tmp ]; then
                {
                    printf "ID\tNAME\tIMAGE\tSTATUS\tPORTS\n"
                    cat pp_docker_ps.tmp
                } | column -t -s $'\t'
            else
                echo "Запущенных контейнеров нет"
            fi
        fi
    fi
} | write_section "Docker"

# ---------- Stage 3: log ----------
log_run
fix_owner
echo "Done. Report saved to: $REPORT"
