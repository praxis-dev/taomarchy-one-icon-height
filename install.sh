#!/bin/bash
# Links the plugin into the shell's plugins folder and puts it on the bar,
# where it takes no room. ./install.sh --remove undoes it.
set -euo pipefail
here="$(dirname "$(readlink -f "$0")")"
id="$(jq -r .id "$here/manifest.json")"
link="$HOME/.config/omarchy/plugins/$id"
cfg="$HOME/.config/omarchy/shell.json"

if [[ ${1:-} == --remove ]]; then
  if [[ -f $cfg ]] && grep -qF "\"$id\"" "$cfg"; then
    cp "$cfg" "$cfg.bak.$(date +%s)"
    jq --arg id "$id" '.bar.layout |= with_entries(.value |= map(select(.id != $id)))' "$cfg" >"$cfg.new"
    mv "$cfg.new" "$cfg"
  fi
  [[ -L $link ]] && rm "$link"
  echo "Removed."
  exit 0
fi

mkdir -p "$(dirname "$link")"
ln -sfn "$here" "$link"
for (( attempt = 0; attempt < 40; attempt++ )); do
  omarchy-plugin-list --json | jq -e --arg id "$id" 'any(.[]; .id == $id)' >/dev/null && break
  sleep 0.05
done
omarchy bar put "$id" --section right
echo "Installed."
