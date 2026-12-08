#!/system/bin/sh
# NEMESIS 1.17 LivePatch puts its script in front of the zygote and keeps the real binary
# in app_process.real. Our host goes behind that script; a script with no real binary is a
# half-installed chain, and writing over it would lose LivePatch's boot-apply.
umask 077
bin=${SG_TARGET_ROOT:-}/system/bin/app_process
if [ -f "$bin" ]; then
    { read -r first; read -r second; } 2>/dev/null < "$bin"
    case $first$second in
        '#!/system/bin/sh'*'NEMESIS LivePatch'*)
            [ -f "$bin.real" ] || {
                echo 'NEMESIS LivePatch app_process.real is missing; restart or reinstall NEMESIS' >&2
                exit 1
            } ;;
    esac
fi
exit 0
