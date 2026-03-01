#!/usr/bin/env bats

setup() {
    load '../helpers/test_helper'
    PROJECT_DIR="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd)"
    TEST_TMPDIR="$(mktemp -d)"

    # Copy project files to isolated temp dir (preserve permissions)
    cp -p "${PROJECT_DIR}/update-images.sh" "${TEST_TMPDIR}/"
    cp -p "${PROJECT_DIR}/files.sh" "${TEST_TMPDIR}/"
    cp -p "${PROJECT_DIR}/colors.sh" "${TEST_TMPDIR}/"
    cp -p "${PROJECT_DIR}/lines.sh" "${TEST_TMPDIR}/"
    cp -p "${PROJECT_DIR}/output.sh" "${TEST_TMPDIR}/"
    cp -p "${PROJECT_DIR}/distro-common.sh" "${TEST_TMPDIR}/"
    chmod +x "${TEST_TMPDIR}/update-images.sh"
    mkdir -p "${TEST_TMPDIR}/pxelinux.cfg/template"
    touch "${TEST_TMPDIR}/pxelinux.cfg/template/back_button"

    # Create mock distro plugin
    mkdir -p "${TEST_TMPDIR}/mockdistro"
    cat > "${TEST_TMPDIR}/mockdistro/update.sh" << 'SCRIPT'
#!/usr/bin/env bash
export TITLE="Mock Distro"
export SUBTITLE="mockdistro"
export TARGET_VERSIONS=("1.0")
export TARGET_ARCHES=("amd64")
export TARGET_OPTIONS=("standard")

function build_url() { URL="https://example.com/mock"; }
function build_filetarget() { FILETARGET="mock-${VERSION}-${ARCH}.iso"; }
export -f build_url
export -f build_filetarget

run_distro_update
SCRIPT
    chmod +x "${TEST_TMPDIR}/mockdistro/update.sh"

    # Create boot/ directory (should be excluded)
    mkdir -p "${TEST_TMPDIR}/boot"
}

teardown() {
    rm -rf "${TEST_TMPDIR}"
}

@test "orchestrator discovers and processes mock plugin" {
    cd "${TEST_TMPDIR}"
    run ./update-images.sh --dry-run
    assert_success
    assert_output --partial "mockdistro"
}

@test "DRY_RUN outputs expected ISO filename" {
    cd "${TEST_TMPDIR}"
    run ./update-images.sh --dry-run
    assert_success
    assert_output --partial "mock-1.0-amd64.iso"
}

@test "EXCLUDES directories are skipped" {
    cd "${TEST_TMPDIR}"
    # Create a script in boot/ — it should NOT be processed
    cat > "${TEST_TMPDIR}/boot/update.sh" << 'SCRIPT'
#!/usr/bin/env bash
echo "SHOULD NOT RUN"
SCRIPT
    chmod +x "${TEST_TMPDIR}/boot/update.sh"

    run ./update-images.sh --dry-run
    assert_success
    refute_output --partial "SHOULD NOT RUN"
}
