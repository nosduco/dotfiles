OUTPUT_DIR="$(xdg-user-dir PICTURES)/screenshots"
mkdir -p "$OUTPUT_DIR"

pkill slurp || grimblast --freeze save "${1:-area}" - |
  satty --filename - \
    --output-filename "$OUTPUT_DIR/screenshot-$(date +'%Y-%m-%d_%H-%M-%S').png" \
    --early-exit \
    --actions-on-enter save-to-clipboard \
    --save-after-copy \
    --copy-command 'wl-copy'
