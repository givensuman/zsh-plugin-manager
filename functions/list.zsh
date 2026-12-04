#!/bin/zsh

##? List installed plugins
function plugin-list {
  if [[ $1 == "--help" || $1 == "-h" ]]; then
    echo "Usage: plugin list [regex]"
    echo ""
    echo "Arguments:"
    echo "  regex    Optional regex to filter plugin names"
    return 0
  fi

  local plugins=()
  local plugin subplugin

  # (N) expands to nothing when no plugins are installed
  for plugin in $ZPLUGINDIR/*(N/:t); do
    # Determine if the plugin is a sparse-checkout
    if [[ "$(git -C "$ZPLUGINDIR/$plugin" config --get core.sparseCheckout)" == "true" ]]; then
      for subplugin in ${(f)"$(git -C "$ZPLUGINDIR/$plugin" sparse-checkout list)"}; do
        plugins+=("$plugin/$subplugin")
      done
    else
      plugins+=("$plugin")
    fi
  done

  (( $#plugins )) || return 0

  if (( $# == 0 )); then
    print -rl -- $plugins
  else # Filter with regex
    print -rl -- $plugins | grep -E -- "$1"
  fi
}
