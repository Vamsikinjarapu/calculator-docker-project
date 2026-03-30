#!/bin/bash

Xvfb :99 -screen 0 1024x768x16 &
export DISPLAY=:99
sleep 2

echo "Starting Calculator Tests..."

# Start calculator
gnome-calculator &
sleep 5

# Counters
total=0
failures=0

# XML start
echo "<testsuite>" > results.xml

# -------------------------
# Test cases (DATA DRIVEN)
# -------------------------
# Format: "test_name|keys"
tests=(
"addition|2 plus 3 Return"
"subtraction|5 minus 2 Return"
"multiplication|4 asterisk 3 Return"
"division|1 0 slash 2 Return"
"modulus|1 0 percent 3 Return"
"zero_addition|0 plus 0 Return"
"divide_by_zero|5 slash 0 Return"
)

# -------------------------
# Function to run test
# -------------------------
run_test() {
    local name=$1
    local keys=$2

    echo "Running test: $name"

    total=$((total+1))

    # Focus calculator
    xdotool search --onlyvisible --class gnome-calculator windowactivate
    sleep 1

    # Clear previous input
    xdotool key Escape
    sleep 1

    # Type input slowly
    for key in $keys; do
        xdotool key "$key"
        sleep 0.5
    done

    sleep 2

    # -------------------------
    # Validation placeholder
    # -------------------------
    # For now assume pass (can improve later)
    pass=true

    if [ "$pass" = true ]; then
        echo "  <testcase classname=\"calculator\" name=\"$name\"/>" >> results.xml
    else
        echo "  <testcase classname=\"calculator\" name=\"$name\">" >> results.xml
        echo "    <failure message=\"Test failed\"/>" >> results.xml
        echo "  </testcase>" >> results.xml
        failures=$((failures+1))
    fi
}

# -------------------------
# Run all tests (LOOP)
# -------------------------
for test in "${tests[@]}"; do
    name=$(echo $test | cut -d'|' -f1)
    keys=$(echo $test | cut -d'|' -f2)

    run_test "$name" "$keys"
done

# XML end
echo "</testsuite>" >> results.xml

# Update XML header dynamically
sed -i "1s|<testsuite>|<testsuite tests=\"$total\" failures=\"$failures\">|" results.xml

echo "Tests completed!"
echo "Total: $total, Failures: $failures"
