# Test source command
run_test "source non-existent" "! plugin source non-existent"
run_test "source a plugin" "plugin source demo && (( demo_loaded ))"
run_test "source a subpath" "plugin source mono/two && (( two_loaded ))"
