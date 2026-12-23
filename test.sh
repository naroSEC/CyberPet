#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p .build/tests
run_suite() {
    local suite="$1"
    shift
    xcrun swiftc -swift-version 5 -warnings-as-errors -target "$(uname -m)-apple-macosx13.0" \
        -D RENDER_TOOL "$@" "Tests/$suite.swift" -o ".build/tests/$suite"
    ".build/tests/$suite"
}
run_suite InputActivityTests Sources/InputActivity.swift
run_suite PlacementTests Sources/Placement.swift
run_suite MotionTests Sources/InputActivity.swift Sources/Motion.swift
run_suite RenderTests Sources/*.swift
