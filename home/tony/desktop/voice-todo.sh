inbox=$HOME/notes/00-Inbox/$(date +%F-%H%M%S).md
if ! memo=$(voxtype record stop --wait); then
  notify-send "Voice to-do" "Nothing was transcribed"
  exit
fi

login() { printf 'user = "voice:%s"\n' "$(<"$PASSWORD_FILE")"; }
if reply=$(curl -fsS --max-time 150 -K <(login) --data-binary @- https://tv.tuxcloud.xyz/voice <<<"$memo"); then
  notes=$(jq -r '.notes | join("\n\n")' <<<"$reply")
  if [ -n "$notes" ]; then echo "$notes" >"$inbox"; fi
  notify-send "Voice to-do" "$(jq -r '(.todos[] | "To-do: " + .), (.notes[] | "Note: " + .)' <<<"$reply")"
else
  echo "$memo" >"$inbox"
  notify-send -u critical "Voice to-do" "tux did not answer. Saved to the vault inbox."
fi
