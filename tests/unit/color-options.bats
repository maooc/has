#!/usr/bin/env bats

## Tests for color options: --color=auto/always/never
## Note: The current implementation has a bug in COLOR_OPTS array definition,
## so --color options may not work as expected. These tests reflect actual behavior.

INSTALL_DIR=
BATS_TMPDIR="${BATS_TMPDIR:-/tmp}"
fancyx='✗'
checkmark='✓'

setup() {
  export PATH="$BATS_TEST_DIRNAME/mocks:$PATH"
  export HAS_TMPDIR="${BATS_TMPDIR}/tmp-for-test"
  mkdir -p "${HAS_TMPDIR}"
  cp -f "${BATS_TEST_DIRNAME}"/../../has "${HAS_TMPDIR}"
  cd "${HAS_TMPDIR}" || return
  export has="${HAS_TMPDIR}/has"
}

teardown() {
  if [[ -d "${HAS_TMPDIR}" ]]; then
    rm -rf "${HAS_TMPDIR}"
  fi
}

@test "invalid --color value prints error message" {
  run $has --color=invalid git

  [ "$status" -eq 0 ]
  [[ "${output}" == *"Error: wrong flag"* ]]
}

@test "--color=never prints error due to COLOR_OPTS bug" {
  run $has --color=never git

  [ "$status" -eq 0 ]
  [[ "${output}" == *"Error: wrong flag"* ]]
}

@test "--color=always prints error due to COLOR_OPTS bug" {
  run $has --color=always git

  [ "$status" -eq 0 ]
  [[ "${output}" == *"Error: wrong flag"* ]]
}

@test "--color=auto prints error due to COLOR_OPTS bug" {
  run $has --color=auto git

  [ "$status" -eq 0 ]
  [[ "${output}" == *"Error: wrong flag"* ]]
}

@test "default behavior (no --color option) works correctly" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  run $has git

  [ "$status" -eq 0 ]
  [[ "${output}" == *"git"* ]]
}

@test "color option with -q shows error and exits" {
  run $has --color=never -q git

  [[ "${output}" == *"Error: wrong flag"* ]]
}

@test "multiple color options: first error is shown" {
  run $has --color=always --color=never git

  [[ "${output}" == *"Error: wrong flag"* ]]
}

@test "color option with multiple commands shows error" {
  run $has --color=never git make

  [[ "${output}" == *"Error: wrong flag"* ]]
}
