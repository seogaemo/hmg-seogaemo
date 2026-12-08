#!/system/bin/sh
# Root operation lock. A directory with an owner line "pid start" (start is the
# kernel start time from /proc/<pid>/stat, field 22). A dead pid, a reused pid or
# an owner that never wrote its line is evicted after bounded retries, so an
# interrupted install or uninstall cannot wedge later work. Callers release only
# a lock whose recorded pid is their own.
#
# sg_lock_acquire <lock-dir> [tries]  0 acquired, 1 still held
# sg_lock_release <lock-dir>          remove only our own lock
# The delay between tries is $SG_LOCK_DELAY seconds (default 1; tests use 0).

sg_lock_start() (
    [ -n "$1" ] || exit 1
    sg_ls_file=${SG_PROC_ROOT:-/proc}/$1/stat
    { IFS= read -r sg_ls_line < "$sg_ls_file"; } 2>/dev/null || exit 1
    # comm may hold spaces and parentheses; strip through the last ") ".
    case "$sg_ls_line" in *') '*) sg_ls_line=${sg_ls_line##*) } ;; *) exit 1 ;; esac
    set -- $sg_ls_line
    [ "$#" -ge 20 ] || exit 1
    shift 19
    [ -n "$1" ] || exit 1
    echo "$1"
)

# 0 live, 1 stale, 2 no usable owner yet.
sg_lock_live() {
    sg_ll_owner=$1
    sg_ll_start=$2
    case "$sg_ll_owner" in
        '') return 2 ;;
        *[!0-9]*) return 1 ;;
    esac
    kill -0 "$sg_ll_owner" 2>/dev/null || return 1
    if [ -n "$sg_ll_start" ]; then
        sg_ll_now=$(sg_lock_start "$sg_ll_owner") || return 1
        [ "$sg_ll_now" = "$sg_ll_start" ] || return 1
    fi
    return 0
}

sg_lock_acquire() {
    sg_la_lock=$1
    sg_la_tries=${2:-10}
    case "$sg_la_tries" in ''|*[!0-9]*|0) sg_la_tries=10 ;; esac
    sg_la_delay=${SG_LOCK_DELAY:-1}
    case "$sg_la_delay" in ''|*[!0-9]*) sg_la_delay=1 ;; esac
    sg_la_n=0
    sg_la_evicts=0
    while ! mkdir "$sg_la_lock" 2>/dev/null; do
        if [ -L "$sg_la_lock" ] || { [ -e "$sg_la_lock" ] && [ ! -d "$sg_la_lock" ]; }; then
            # Not ours to delete; give a writer that is replacing it one chance.
            sg_la_n=$((sg_la_n + 1))
            [ "$sg_la_n" -lt "$sg_la_tries" ] || return 1
            [ "$sg_la_delay" -eq 0 ] || sleep "$sg_la_delay"
            continue
        fi
        sg_la_owner=
        sg_la_start=
        { read -r sg_la_owner sg_la_start < "$sg_la_lock/pid"; } 2>/dev/null || :
        sg_la_state=0
        sg_lock_live "$sg_la_owner" "$sg_la_start" || sg_la_state=$?
        # A blank owner is a writer between mkdir and its pid write: wait before evicting.
        if [ "$sg_la_state" -eq 2 ] && [ "$sg_la_n" -lt 2 ]; then
            :
        elif [ "$sg_la_state" -ne 0 ] && [ "$sg_la_evicts" -lt 3 ]; then
            # Re-read before removing: a second waiter may have taken it over.
            sg_la_now_owner=
            sg_la_now_start=
            { read -r sg_la_now_owner sg_la_now_start < "$sg_la_lock/pid"; } 2>/dev/null || :
            if [ "$sg_la_now_owner" = "$sg_la_owner" ] && [ "$sg_la_now_start" = "$sg_la_start" ]; then
                if mv "$sg_la_lock" "$sg_la_lock.gone.$$" 2>/dev/null; then
                    rm -rf "$sg_la_lock.gone.$$" 2>/dev/null || :
                    sg_la_evicts=$((sg_la_evicts + 1))
                    continue
                fi
            fi
        fi
        sg_la_n=$((sg_la_n + 1))
        [ "$sg_la_n" -lt "$sg_la_tries" ] || return 1
        [ "$sg_la_delay" -eq 0 ] || sleep "$sg_la_delay"
    done
    chmod 700 "$sg_la_lock" 2>/dev/null || :
    sg_la_mine=$(sg_lock_start "$$") || sg_la_mine=
    echo "$$ $sg_la_mine" > "$sg_la_lock/pid" || { rm -rf "$sg_la_lock"; return 1; }
    return 0
}

sg_lock_release() {
    sg_lr_lock=$1
    [ -d "$sg_lr_lock" ] && [ ! -L "$sg_lr_lock" ] || return 0
    sg_lr_owner=
    sg_lr_start=
    { read -r sg_lr_owner sg_lr_start < "$sg_lr_lock/pid"; } 2>/dev/null || :
    [ "$sg_lr_owner" = "$$" ] || return 0
    if [ -n "$sg_lr_start" ]; then
        sg_lr_now=$(sg_lock_start "$$") || sg_lr_now=
        [ -z "$sg_lr_now" ] || [ "$sg_lr_now" = "$sg_lr_start" ] || return 0
    fi
    mv "$sg_lr_lock" "$sg_lr_lock.gone.$$" 2>/dev/null && rm -rf "$sg_lr_lock.gone.$$" 2>/dev/null || :
}
