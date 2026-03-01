#!/usr/bin/env bats

setup() {
    load '../helpers/test_helper'
    SPACER=''
}

# --- real_length ---

@test "real_length: ASCII string" {
    run real_length "hello"
    assert_success
    assert_output "5"
}

@test "real_length: empty string" {
    run real_length ""
    assert_success
    assert_output "0"
}

@test "real_length: single Unicode escape" {
    run real_length '\u2500'
    assert_success
    assert_output "1"
}

@test "real_length: multi-char Unicode string" {
    run real_length '\u2500\u2500\u2500'
    assert_success
    assert_output "3"
}

# --- repeat_char ---

@test "repeat_char: repeats correct count" {
    run repeat_char "-" 5
    assert_success
    assert_output "-----"
}

@test "repeat_char: count=1" {
    run repeat_char "X" 1
    assert_success
    assert_output "X"
}

@test "repeat_char: Unicode char produces non-empty output" {
    result=$(repeat_char '\u2500' 10)
    [ -n "${result}" ]
    # Verify the output contains the rendered character
    local rendered
    rendered=$(printf "%b" '\u2500')
    [[ "${result}" == *"${rendered}"* ]]
}

@test "repeat_char: default count is 1" {
    run repeat_char "Z"
    assert_success
    assert_output "Z"
}

# --- box_start / box_line / box_end ---

@test "box_start: output contains title text" {
    run box_start "TestTitle" "${ALIGN_LEFT}"
    assert_success
    assert_output --partial "TestTitle"
}

@test "box_line: output contains content text" {
    run box_line "Some content here"
    assert_success
    assert_output --partial "Some content here"
}

@test "box_end: output contains title text" {
    # box_end requires a matching box_start (sets SPACER)
    box_start "TestTitle" "${ALIGN_LEFT}" > /dev/null
    run box_end "TestTitle" "${ALIGN_RIGHT}"
    assert_success
    assert_output --partial "TestTitle"
}

# --- SPACER nesting ---

@test "SPACER: box_start appends to SPACER" {
    [ -z "${SPACER}" ]
    box_start "Outer" "${ALIGN_LEFT}" > /dev/null
    [ -n "${SPACER}" ]
}

@test "SPACER: box_end trims SPACER" {
    box_start "Outer" "${ALIGN_LEFT}" > /dev/null
    box_end "Outer" "${ALIGN_RIGHT}" > /dev/null
    [ -z "${SPACER}" ]
}

@test "SPACER: nested pairs accumulate and restore correctly" {
    local spacer_before="${SPACER}"
    box_start "Outer" "${ALIGN_LEFT}" > /dev/null
    local spacer_after_outer="${SPACER}"
    box_start "Inner" "${ALIGN_LEFT}" > /dev/null
    local spacer_after_inner="${SPACER}"

    # Inner SPACER is longer than outer
    [ "${#spacer_after_inner}" -gt "${#spacer_after_outer}" ]

    box_end "Inner" "${ALIGN_RIGHT}" > /dev/null
    # After closing inner, SPACER restored to outer level
    [ "${SPACER}" = "${spacer_after_outer}" ]

    box_end "Outer" "${ALIGN_RIGHT}" > /dev/null
    # After closing outer, SPACER restored to original
    [ "${SPACER}" = "${spacer_before}" ]
}

# --- box_boundary alignment ---

@test "box_boundary: ALIGN_CENTER positions title" {
    run box_boundary "Centered" "${BOX_START}" "${ALIGN_CENTER}" 85
    assert_success
    assert_output --partial "Centered"
}
