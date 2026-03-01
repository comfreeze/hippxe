#!/usr/bin/env bats

setup() {
    load '../helpers/test_helper'
    PROJECT_DIR="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd)"
}

# --- --help / -h ---

@test "update-images.sh --help exits 0 and shows Usage" {
    run "${PROJECT_DIR}/update-images.sh" --help
    assert_success
    assert_output --partial "Usage:"
}

@test "update-images.sh -h exits 0 and shows Usage" {
    run "${PROJECT_DIR}/update-images.sh" -h
    assert_success
    assert_output --partial "Usage:"
}

# --- unknown flags ---

@test "update-images.sh unknown flag exits 1 with error" {
    run "${PROJECT_DIR}/update-images.sh" --invalid-flag
    assert_failure
    assert_output --partial "Unknown option"
}

# --- --dry-run / -n ---

@test "update-images.sh --dry-run shows DRY RUN banner" {
    run "${PROJECT_DIR}/update-images.sh" --dry-run nonexistent-distro
    assert_success
    assert_output --partial "DRY RUN"
}

@test "update-images.sh -n shows DRY RUN banner" {
    run "${PROJECT_DIR}/update-images.sh" -n nonexistent-distro
    assert_success
    assert_output --partial "DRY RUN"
}

# --- summary report ---

@test "update-images.sh shows summary with download counts and elapsed time" {
    run "${PROJECT_DIR}/update-images.sh" --dry-run nonexistent-distro
    assert_success
    assert_output --partial "Summary"
    assert_output --partial "Downloads attempted"
    assert_output --partial "Elapsed time"
}
