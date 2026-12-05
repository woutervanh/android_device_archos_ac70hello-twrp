#!/sbin/sh

VENDOR_DEV=/dev/block/platform/bootdevice/by-name/vendor
attempt=0

while [ ! -e "$VENDOR_DEV" ] && [ "$attempt" -lt 60 ]; do
    /sbin/sleep 1
    attempt=$((attempt + 1))
done

if [ ! -e "$VENDOR_DEV" ]; then
    echo "Vendor block device did not appear" >&2
    setprop sys.twrp.vendor timeout
    exit 1
fi

if ! grep -q ' /vendor ' /proc/mounts; then
    if ! mount -t ext4 -o ro,noload "$VENDOR_DEV" /vendor; then
        echo "Failed to mount vendor read-only" >&2
        setprop sys.twrp.vendor timeout
        exit 1
    fi
fi

if grep -q ' /vendor ' /proc/mounts; then
    setprop sys.twrp.vendor ready
    exit 0
fi

echo "Vendor did not mount" >&2
setprop sys.twrp.vendor timeout
exit 1
