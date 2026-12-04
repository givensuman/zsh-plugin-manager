# Test update command
run_test "update non-existent" "! plugin update non-existent"
run_test "update an installed plugin" "plugin update demo"
run_test "update reports a failed pull" "! plugin update zsh-plugin-manager"
