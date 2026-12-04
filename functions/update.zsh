#!/bin/zsh

##? Update plugins
function plugin-update {
  if [[ $1 == "--help" || $1 == "-h" ]]; then
    echo "Usage: plugin update [name...]"
    return 0
  fi

  local -a names=("$@")
  if (( ! $# )); then
    names=( ${(f)"$(plugin-list)"} )
  fi

  local name failed=0

  for name in $names; do
    local repo_name subpath plugin_location
    if ! _plugin-resolve "$name"; then
      failed=1
      continue
    fi

    if ! git -C "$plugin_location" pull > /dev/null; then
      echo "${fg[red]}Failed to update $name${reset_color}"
      failed=1
    fi
  done

  return $failed
}
