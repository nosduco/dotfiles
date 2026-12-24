# caffeine toggle for waybar

TAG="waybar-caffeine"

refresh() {
  systemctl --user kill --kill-whom=main -s SIGRTMIN+8 waybar
}

case "$1" in
  toggle)
    if pgrep -f "^systemd-inhibit .*--who=$TAG" >/dev/null; then
      pkill -f "$TAG hold\$" || true
      pkill -f "^systemd-inhibit .*--who=$TAG" || true
      refresh
    else
      systemd-inhibit --what=idle:sleep:handle-lid-switch --who="$TAG" \
        --why="caffeine: keep system awake (clamshell ok)" "$0" hold &
      disown
    fi
    ;;
  hold)
    refresh || true
    if [[ -z ${LOW:-} ]]; then
      exec sleep infinity
    fi
    bat=(/sys/class/power_supply/BAT*/capacity)
    while systemd-ac-power || [[ $(<"${bat[0]}") -gt $LOW ]]; do
      sleep 60
    done
    notify-send -u critical "Caffeine off" "Battery low, sleep allowed again"
    (sleep 1 && refresh) &
    ;;
  status)
    # other idle blockers: logind locks and hyprland windows
    busctl --json=short call org.freedesktop.login1 /org/freedesktop/login1 \
      org.freedesktop.login1.Manager ListInhibitors |
      jq -c --arg tag "$TAG" --rawfile windows <(hyprctl clients -j) '
        (.data[0] | map(select((.[0] | split(":") | index("idle")) and .[3] == "block"))) as $locks
        | [($locks[] | @html "\(.[1]): \(.[2])"),
           ($windows | (fromjson? // [])[] | select(.inhibitingIdle) | @html "\(.class) (window)")] as $others
        | if any($locks[]; .[1] == $tag) then
            {alt: "activated", class: "activated", tooltip: "Caffeine on: idle/sleep/lid suspend blocked"}
          elif $others != [] then
            {alt: "activated", class: "inhibited", tooltip: "Idle inhibited by:\n\($others | join("\n"))"}
          else
            {alt: "deactivated", class: "deactivated", tooltip: "Caffeine off"}
          end'
    ;;
  *)
    echo "usage: $0 {toggle|status|hold}" >&2
    exit 1
    ;;
esac
