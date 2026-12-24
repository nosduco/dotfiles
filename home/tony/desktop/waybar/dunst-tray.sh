# dunst state for waybar; ends when dunst dies, because the next run starts dunst again

BUS=(busctl --user --json=short)
PROPS="type='signal',path='/org/freedesktop/Notifications',member='PropertiesChanged'"
GONE="type='signal',member='NameOwnerChanged',arg0='org.freedesktop.Notifications'"

jq --unbuffered -nc '
  foreach (inputs | if .member == "NameOwnerChanged" then halt else . end) as $msg ({};
    . + ($msg.payload.data[1] // $msg.data[0]);
    if .paused.data | not then {alt: "on"}
    elif .waitingLength.data > 0 then {alt: "waiting", text: " \(.waitingLength.data)"}
    else {alt: "paused"} end)' < <(
  "${BUS[@]}" call org.freedesktop.Notifications /org/freedesktop/Notifications \
    org.freedesktop.DBus.Properties GetAll s org.dunstproject.cmd0 &&
    "${BUS[@]}" monitor --match="$PROPS" --match="$GONE"
)
