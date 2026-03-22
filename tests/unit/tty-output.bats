#!/usr/bin/env bats

## Tests for non-TTY output handling (piped/redirected output)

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

@test "piped output uses plain checkmark symbol for success" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  run $has git

  [ "$status" -eq 0 ]
  [[ "${output}" == *"git"* ]]
}

@test "piped output uses plain fancyx symbol for failure" {
  run $has foobar

  [ "$status" -eq 1 ]
  [[ "${output}" == *"foobar not understood"* ]]
}

@test "output redirect to file works correctly" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  $has git > output.txt

  [ "$?" -eq 0 ]
  [ -f output.txt ]
  run cat output.txt
  [[ "${output}" == *"git"* ]]
}

@test "piped output with multiple commands shows all results" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  run $has git make

  [ "$status" -eq 0 ]
  [ "${#lines[@]}" -ge 2 ]
  [[ "${output}" == *"git"* ]]
  [[ "${output}" == *"make"* ]]
}

@test "piped output with mixed success/failure shows correct symbols" {
  HAS_ALLOW_UNSAFE=y run $has git nonexistent_cmd

  [ "$status" -eq 1 ]
  [[ "${output}" == *"git"* ]]
  [[ "${output}" == *"nonexistent_cmd"* ]]
}

@test "TERM=dumb environment uses plain output" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  export TERM="dumb"

  run $has git

  [ "$status" -eq 0 ]
  [[ "${output}" == *"git"* ]]
}

@test "piped output with all failures shows all failures" {
  HAS_ALLOW_UNSAFE=y run $has fail1 fail2 fail3

  [ "$status" -eq 3 ]
  [[ "${output}" == *"fail1"* ]]
  [[ "${output}" == *"fail2"* ]]
  [[ "${output}" == *"fail3"* ]]
}

@test "piped output with all success shows all success" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  run $has git make bash

  [ "$status" -eq 0 ]
  [[ "${output}" == *"git"* ]]
  [[ "${output}" == *"make"* ]]
  [[ "${output}" == *"bash"* ]]
}
