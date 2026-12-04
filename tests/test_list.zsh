# Test list command
run_test "list shows the manager" "[[ \"\$(plugin list)\" == zsh-plugin-manager ]]"
run_test "list with no plugins is empty" "ZPLUGINDIR=\$tmp/home; [[ -z \"\$(plugin list)\" ]]"
