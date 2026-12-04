#!/bin/zsh

##? Parse out the repository name and git URL
# @arg    $1 The plugin argument
#
# Sets repo_name and git_url, which the caller declares local
function _plugin-parse {
  # If the argument is a URL
  if [[ $1 =~ ^https?:// || $1 =~ ^git@ ]]; then
    git_url="$1"
  # If the argument is a GitHub repo in the form of `user/repo`
  elif [[ $1 =~ ^[^/]+/[^/]+$ ]]; then
    git_url="https://github.com/${1%.git}.git"
  else
    echo "${fg[yellow]}Invalid plugin name \"$1\"${reset_color}"
    return 1
  fi

  # Remove everything up to the last slash and the .git suffix
  repo_name="${${1##*/}%.git}"

  if ! _plugin-valid-name "$repo_name"; then
    echo "${fg[yellow]}Invalid plugin name \"$1\"${reset_color}"
    return 1
  fi
}

##? Install plugins through `git`
function plugin-install {
  if [[ $# == 0 || $1 == "--help" || $1 == "-h" ]]; then
    echo "Usage: plugin install [--path PATH] [--branch BRANCH] <name...>"
    echo ""
    echo "Arguments:"
    echo "  name    Plugin name (GitHub user/repo, URL, or git@ URL)"
    echo ""
    echo "Options:"
    echo "  --path PATH    Install only a subpath of the repository"
    echo "  --branch BRANCH  Install from a specific branch"
    return 0
  fi

  # Not named `path`: in zsh that parameter is tied to PATH
  local subpath=""
  local branch=""
  local -a names

  while (( $# )); do
    case $1 in
      -p|--path|-b|--branch)
        if (( $# < 2 )); then
          echo "${fg[yellow]}Option \"$1\" needs a value${reset_color}"
          return 1
        fi
        if [[ $1 == (-p|--path) ]]; then
          subpath="$2"
        else
          branch="$2"
        fi
        shift 2
        ;;
      -*)
        echo "${fg[yellow]}Unknown option \"$1\"${reset_color}"
        return 1
        ;;
      *)
        names+=("$1")
        shift
        ;;
    esac
  done

  if (( ! $#names )); then
    echo "${fg[yellow]}No plugin name specified${reset_color}"
    return 1
  fi

  if (( $#names > 1 )) && [[ -n "$subpath$branch" ]]; then
    echo "${fg[yellow]}Cannot specify path and branch for multiple plugins${reset_color}"
    return 1
  fi

  local name repo_name git_url failed=0
  local -a clone_args
  if [[ -n "$branch" ]]; then
    clone_args=(-b "$branch")
  fi

  for name in "${names[@]}"; do
    if ! _plugin-parse "$name"; then
      failed=1
      continue
    fi

    local location="$ZPLUGINDIR/$repo_name"

    if ! git clone $clone_args "$git_url" "$location"; then
      echo "${fg[red]}Failed to clone $git_url${reset_color}"
      failed=1
      continue
    fi

    [[ -z "$subpath" ]] && continue

    # The clone above is new, so it is safe to delete if the rest fails
    if [[ ! -d "$location/$subpath" ]]; then
      echo "${fg[yellow]}Path \"$subpath\" is not a directory${reset_color}"
      command rm -rf -- "$location"
      failed=1
    elif ! git -C "$location" sparse-checkout set --cone -- "$subpath"; then
      echo "${fg[red]}Failed to add path $subpath to sparse-checkout${reset_color}"
      command rm -rf -- "$location"
      failed=1
    fi
  done

  return $failed
}
