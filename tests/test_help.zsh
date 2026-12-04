# Test help command
run_test "help command" "plugin help | grep -q 'Usage:'"
run_test "help succeeds" "plugin help"
run_test "unknown command fails" "! plugin bogus"
