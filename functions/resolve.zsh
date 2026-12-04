#!/bin/zsh

##? Is the argument safe to use as the name of a directory in $ZPLUGINDIR?
function _plugin-valid-name {
  [[ -n "$1" && "$1" != "." && "$1" != ".." && "$1" != */* ]]
}

##? Locate an installed plugin
# @arg    $1 A plugin name, the user/repo it was installed from, or repo/subpath
#
# Sets repo_name, subpath and plugin_location, which the caller declares local
function _plugin-resolve {
  repo_name="${1%%/*}"
  subpath=""
  if [[ "$1" == */* ]]; then
    subpath="${1#*/}"
  fi

  if [[ -z "$ZPLUGINDIR" ]] || ! _plugin-valid-name "$repo_name" || [[ "/$subpath/" == */(.|..)/* ]]; then
    echo "${fg[yellow]}Invalid plugin name \"$1\"${reset_color}"
    return 1
  fi

  # Accept the user/repo form used to install, if the checkout's origin matches
  if [[ ! -d "$ZPLUGINDIR/$repo_name" && -n "$subpath" ]] && _plugin-valid-name "$subpath" &&
    [[ -d "$ZPLUGINDIR/$subpath/.git" ]]; then
    local origin="$(git -C "$ZPLUGINDIR/$subpath" config --get remote.origin.url)"
    if [[ "${origin%.git}" == *[/:]"$1" ]]; then
      repo_name="$subpath"
      subpath=""
    fi
  fi

  plugin_location="$ZPLUGINDIR/$repo_name"

  if [[ ! -d "$plugin_location" ]]; then
    echo "${fg[yellow]}Cannot find plugin \"$1\" at $plugin_location${reset_color}"
    return 1
  fi
}
