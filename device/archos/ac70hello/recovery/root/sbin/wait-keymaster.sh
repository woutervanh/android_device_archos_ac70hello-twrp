#!/sbin/sh

export LD_LIBRARY_PATH=/sbin:/vendor/lib64/hw:/vendor/lib64
OUT=/dev/lshal.out
attempt=0

# lshal blocks forever when hwservicemanager is down, so bound each call
while [ "$attempt" -lt 30 ]; do
    /sbin/lshal > "$OUT" 2>&1 &
    pid=$!
    /sbin/sleep 1
    kill -9 "$pid" 2>/dev/null
    services=$(/sbin/cat "$OUT")
    case "$services" in
        *"android.hardware.keymaster@3.0::IKeymasterDevice/default"*)
            setprop sys.twrp.keymaster ready
            exit 0
            ;;
    esac
    attempt=$((attempt + 1))
done

setprop sys.twrp.keymaster timeout
exit 1
