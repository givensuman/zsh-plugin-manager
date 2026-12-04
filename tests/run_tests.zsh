#!/bin/zsh

# Test runner for zsh-plugin-manager. Run it from any directory:
#   zsh tests/run_tests.zsh
#
# Everything happens in a temporary directory: "GitHub" is a set of local
# repositories, so no network access is needed.

tests_dir=${0:A:h}
tmp=${$(mktemp -d):A}
trap 'command rm -rf -- "$tmp"' EXIT

export HOME=$tmp/home
export ZPLUGINDIR=$tmp/zsh/plugins
export GIT_CONFIG_NOSYSTEM=1 XDG_CONFIG_HOME=$tmp/home/.config
mkdir -p $HOME $ZPLUGINDIR/zsh-plugin-manager
cp -R $tests_dir/../zsh-plugin-manager.zsh $tests_dir/../functions $ZPLUGINDIR/zsh-plugin-manager/

git config --global user.name test
git config --global user.email test@example.invalid
git config --global init.defaultBranch main
git config --global url."file://$tmp/remotes/".insteadOf https://github.com/

# Create a local repository that stands in for github.com/$1
make_remote() {
  local dir=$tmp/remotes/$1.git
  mkdir -p $dir/one $dir/two
  echo "${${1:t}//-/_}_loaded=1" > $dir/${1:t}.plugin.zsh
  echo "one_loaded=1" > $dir/one/one.plugin.zsh
  echo "two_loaded=1" > $dir/two/two.plugin.zsh
  git -C $dir init -q && git -C $dir add -A && git -C $dir commit -qm init
}

make_remote user/demo
make_remote user/zsh-history-substring-search
make_remote user/mono

source $ZPLUGINDIR/zsh-plugin-manager/zsh-plugin-manager.zsh || exit 1

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

passed=0
failed=0

# Each test runs in a subshell, so it cannot affect the next one
run_test() {
  local test_name="$1"
  local test_cmd="$2"
  echo -n "Running $test_name... "
  if (eval "$test_cmd") > $tmp/output 2>&1; then
    echo -e "${GREEN}PASS${NC}"
    (( ++passed ))
  else
    echo -e "${RED}FAIL${NC}"
    sed 's/^/    /' $tmp/output
    (( ++failed ))
  fi
}

# Run individual tests
for file in help list install remove update source; do
  source $tests_dir/test_$file.zsh
done

echo
echo "Tests completed: $passed passed, $failed failed"

(( failed == 0 ))
