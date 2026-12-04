# Test install command
run_test "install invalid" "! plugin install invalid-plugin-name"
run_test "install rejects a '..' repository name" "! plugin install user/.."
run_test "install option without a value fails" "! plugin install user/demo --path"
run_test "install user/repo" "plugin install user/demo && [[ -f \$ZPLUGINDIR/demo/demo.plugin.zsh ]]"
run_test "install a name containing -h" "plugin install user/zsh-history-substring-search && [[ -d \$ZPLUGINDIR/zsh-history-substring-search ]]"
run_test "install --path" "plugin install --path one user/mono && [[ -d \$ZPLUGINDIR/mono/one && ! -e \$ZPLUGINDIR/mono/two ]]"
make_remote user/mono2
run_test "install --path keeps PATH intact" "git() { print -r -- \"\$PATH\" >> \$tmp/paths; command git \"\$@\"; }; plugin install --path two user/mono2 && [[ -s \$tmp/paths ]] && ! grep -qx '' \$tmp/paths"
run_test "list shows subpaths" "plugin list | grep -qx mono/one"
