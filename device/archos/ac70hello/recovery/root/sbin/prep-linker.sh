#!/sbin/sh

# Vendor HALs use /system/bin/linker64 as interpreter; provide it from the ramdisk
{
    mkdir -p /system/bin
    ln -sf /sbin/linker64 /system/bin/linker64
    ls -l /system/bin
} > /dev/prep-linker.log 2>&1
