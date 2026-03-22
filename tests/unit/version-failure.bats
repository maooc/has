#!/usr/bin/env bats

## Tests for commands that exist but have version parsing issues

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

@test "command exists but no version string found - still counts as success" {
  HAS_ALLOW_UNSAFE=y run $has cmd_no_version

  [ "$status" -eq 0 ]
  [[ "${output}" == *"${checkmark}"*"cmd_no_version"* ]]
}

@test "command exists but version check returns non-zero - still counts as success" {
  HAS_ALLOW_UNSAFE=y run $has cmd_version_fails

  [ "$status" -eq 0 ]
  [[ "${output}" == *"${checkmark}"*"cmd_version_fails"* ]]
}

@test "mixed: some commands with version, some without" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  HAS_ALLOW_UNSAFE=y run $has git cmd_no_version

  [ "$status" -eq 0 ]
  [[ "${lines[0]}" == *"git"*"2.39"* ]]
  [[ "${lines[1]}" == *"cmd_no_version"* ]]
}

@test "command not found (exit code 127) counts as failure" {
  HAS_ALLOW_UNSAFE=y run $has nonexistent_command_xyz

  [ "$status" -eq 1 ]
  [[ "${output}" == *"${fancyx}"*"nonexistent_command_xyz"* ]]
}

@test "unknown command without HAS_ALLOW_UNSAFE shows 'not understood'" {
  run $has unknown_command_xyz

  [ "$status" -eq 1 ]
  [[ "${output}" == *"unknown_command_xyz not understood"* ]]
}

@test "unknown command with HAS_ALLOW_UNSAFE=y attempts version check" {
  HAS_ALLOW_UNSAFE=y run $has unknown_command_xyz

  [ "$status" -eq 1 ]
  [[ "${output}" == *"${fancyx}"*"unknown_command_xyz"* ]]
}

@test "exit code 141 (SIGPIPE) is treated as success" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  run $has git

  [ "$status" -eq 0 ]
}

@test "multiple failures with different error types" {
  HAS_ALLOW_UNSAFE=y run $has nonexistent1 cmd_version_fails nonexistent2

  [ "$status" -eq 2 ]
}

@test "version parsing failure does not affect overall success count" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  HAS_ALLOW_UNSAFE=y run $has git cmd_no_version make

  [ "$status" -eq 0 ]
  [ "$(echo "${output}" | grep -c "${checkmark}")" -eq 3 ]
}

@test "command with non-standard version format" {
  HAS_ALLOW_UNSAFE=y run $has cmd_no_version

  [ "$status" -eq 0 ]
  [[ "${output}" == *"${checkmark}"*"cmd_no_version"* ]]
}

@test "all commands fail version extraction but exist" {
  HAS_ALLOW_UNSAFE=y run $has cmd_no_version cmd_version_fails

  [ "$status" -eq 0 ]
}
