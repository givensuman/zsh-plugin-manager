#!/bin/zsh

##? Remove plugins
function plugin-remove {
  if [[ $# == 0 || $1 == "--help" || $1 == "-h" ]]; then
    echo "Usage: plugin remove <name|user/repo|repo/subpath>..."
    echo ""
    echo "Arguments:"
    echo "  name        Plugin name, the user/repo it was installed from,"
    echo "              or repo/subpath for sparse installs"
    return 0
  fi

  local plugin

  for plugin in "$@"; do
    # Sets repo_name, subpath and plugin_location, and rejects anything
    # that is not inside $ZPLUGINDIR
    local repo_name subpath plugin_location
    _plugin-resolve "$plugin" || return 1

    if [[ -z "$subpath" ]]; then
      command rm -rf -- "$plugin_location"
      continue
    fi

    # Only a sparse checkout has subpaths that can be removed on their own
    if [[ "$(git -C "$plugin_location" config --get core.sparseCheckout)" != "true" ]]; then
      echo "${fg[yellow]}\"$repo_name\" was not installed with --path; remove it as \"$repo_name\"${reset_color}"
      return 1
    fi

    local -a installed remaining
    installed=( ${(f)"$(git -C "$plugin_location" sparse-checkout list)"} )

    if (( ! ${installed[(Ie)$subpath]} )); then
      echo "${fg[yellow]}Cannot find subpath \"$subpath\" in plugin \"$repo_name\"${reset_color}"
      return 1
    fi

    remaining=( ${installed:#${(b)subpath}} )

    # If no subpaths are left, remove the entire directory
    if (( ! $#remaining )); then
      command rm -rf -- "$plugin_location"
    elif ! git -C "$plugin_location" sparse-checkout set --cone -- $remaining; then
      echo "${fg[red]}Failed to update the sparse checkout${reset_color}"
      return 1
    fi
  done
}
