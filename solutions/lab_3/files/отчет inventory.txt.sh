13:16:39 vicxiiy ~ $ sudo rm -f PASSPORT/passport.log
13:16:55 vicxiiy ~ $ sudo ./script_passport_v3.sh
Done. Report saved to: PASSPORT/inventory.txt
13:17:29 vicxiiy ~ $ sudo ./script_passport_v3.sh
Done. Report saved to: PASSPORT/inventory.txt
13:17:49 vicxiiy ~ $ cat PASSPORT/inventory.txt
===== SYSTEM PASSPORT (format v3) =====
Date: Wed Dec  2 01:17:48 PM MSK 2026
Note: this script requires root rights (run it as root or with sudo)

--- Kernel and architecture ---
Kernel name: Linux
Kernel version: 6.12.111+deb13-amd64
Architecture: x86_64

--- Operating system ---
OS version: Debian GNU/Linux 13 (trixie)

--- Processor ---
Model: Intel(R) Core(TM) Ultra 5 125H
Frequency (MHz): 2995.198
Logical cores: 1

--- CPU cache ---
L1d cache:                               48 KiB (1 instance)
L1i cache:                               64 KiB (1 instance)
L2 cache:                                2 MiB (1 instance)
L3 cache:                                18 MiB (1 instance)

--- Physical memory ---
Total memory: 1973 MB

--- Motherboard ---
Manufacturer: Oracle Corporation
Product Name: VirtualBox

--- BIOS ---
Vendor: innotek GmbH
Version: VirtualBox
Release Date: 12/01/2006

--- PCI devices ---
00:00.0 Host bridge: Intel Corporation 440FX - 82441FX PMC [Natoma] (rev 02)
00:01.0 ISA bridge: Intel Corporation 82371SB PIIX3 ISA [Natoma/Triton II]
00:01.1 IDE interface: Intel Corporation 82371AB/EB/MB PIIX4 IDE (rev 01)
00:02.0 VGA compatible controller: VMware SVGA II Adapter
00:03.0 Ethernet controller: Intel Corporation 82540EM Gigabit Ethernet Controller (rev 02)
00:04.0 System peripheral: InnoTek Systemberatung GmbH VirtualBox Guest Service
00:05.0 Multimedia audio controller: Intel Corporation 82801AA AC'97 Audio Controller (rev 01)
00:06.0 USB controller: Apple Inc. KeyLargo/Intrepid USB
00:07.0 Bridge: Intel Corporation 82371AB/EB/MB PIIX4 ACPI (rev 08)
00:0b.0 USB controller: Intel Corporation 82801FB/FBM/FR/FW/FRW (ICH6 Family) USB2 EHCI Controller
00:0d.0 SATA controller: Intel Corporation 82801HM/HEM (ICH8M/ICH8M-E) SATA Controller [AHCI mode] (rev 02)

--- Users ---
User: root (UID 0)
  Groups: root
  Last login: root             pts/2    10.0.2.2                                   Tue Nov 17 21:57:18 +0300 2026
  Password last changed: Nov 16, 2026
User: vicxiiy (UID 1000)
  Groups: vicxiiy sudo users
  Last login: vicxiiy          ssh      10.0.2.2                                   Wed Dec  2 13:06:46 +0300 2026
  Password last changed: Oct 15, 2026
User: mvp-1 (UID 1001)
  Groups: mvp-1 sudo users
  Last login: mvp-1            pts/2    10.0.2.2                                   Mon Nov 16 15:13:22 +0300 2026
  Password last changed: Nov 04, 2026
User: u1 (UID 1002)
  Groups: u1 project
  Last login: no data
  Password last changed: Nov 16, 2026
User: u2 (UID 1003)
  Groups: u2 project
  Last login: no data
  Password last changed: Nov 18, 2026
User: u3 (UID 1004)
  Groups: u3 project
  Last login: no data
  Password last changed: Nov 16, 2026
User: u4 (UID 1005)
  Groups: u4 sec2ro
  Last login: no data
  Password last changed: Nov 16, 2026
User: u5 (UID 1006)
  Groups: u5 sec2ro
  Last login: no data
  Password last changed: Nov 16, 2026

--- sshd parameters ---
permitrootlogin = no (set explicitly in config)
port = 22 (default value)
logingracetime = 30 (set explicitly in config)
maxauthtries = 2 (set explicitly in config)
passwordauthentication = no (set explicitly in config)
pubkeyauthentication = yes (set explicitly in config)

--- Top 5 processes by memory ---
    PID    PPID USER     %MEM CMD
   1569    1398 vicxiiy  15.4 /usr/bin/gnome-shell
   2033    1569 vicxiiy   5.5 /usr/libexec/mutter-x11-frames
   1650    1537 vicxiiy   4.0 /usr/libexec/evolution-data-server/evolution-alarm-notify
   2208    1398 vicxiiy   3.8 /usr/bin/gnome-calendar --gapplication-service
   2001    1398 vicxiiy   3.7 /usr/libexec/gsd-xsettings

--- Suspicious accounts ---
Users with an empty password:
  none found
Users with UID 0 (except root):
  none found

--- Files with suid (/usr/bin and /usr/sbin) ---
-rwsr-xr-x root /usr/bin/chfn
-rwsr-xr-x root /usr/bin/chsh
-rwsr-xr-x root /usr/bin/fusermount3
-rwsr-xr-x root /usr/bin/gpasswd
-rwsr-xr-x root /usr/bin/mount
-rwsr-xr-x root /usr/bin/newgrp
-rwsr-xr-x root /usr/bin/ntfs-3g
-rwsr-xr-x root /usr/bin/passwd
-rwsr-xr-x root /usr/bin/pkexec
-rwsr-xr-x root /usr/bin/su
-rwsr-xr-x root /usr/bin/sudo
-rwsr-xr-x root /usr/bin/umount
-rwsr-xr-- root /usr/sbin/pppd
