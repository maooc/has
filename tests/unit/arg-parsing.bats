#!/usr/bin/env bats

## Tests for argument parsing and error handling

BATS_TMPDIR="${BATS_TMPDIR:-/tmp}"

setup() {
  export PATH="$BATS_TEST_DIRNAME/mocks:$PATH"
  export HAS_TMPDIR="${BATS_TMPDIR}/tmp-for-test-args"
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

@test "unrecognized short option prints error and exits with 2" {
  run $has -x

  [ "$status" -eq 2 ]
  [[ "${output}" =~ "unrecognized option" ]]
  [[ "${output}" =~ "Usage:" ]]
}

@test "unrecognized long option prints error and exits with 2" {
  run $has --unknown-option

  [ "$status" -eq 2 ]
  [[ "${output}" =~ "unrecognized option" ]]
  [[ "${output}" =~ "Usage:" ]]
}

@test "combined short flags are treated as separate options" {
  # -qv should be treated as -q and -v, but -v exits with version
  run $has -qv

  # -v triggers version print and exit 0
  [ "$status" -eq 0 ]
  [[ "${output}" =~ ^v[0-9]+\.[0-9]+\.[0-9]+ ]]
}

@test "multiple valid options work together" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  # Test -q (quiet) with a command
  run $has -q git

  [ "$status" -eq 0 ]
  # In quiet mode, output should be empty
  [ -z "${output}" ]
}

@test "option after command arguments is treated as command" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  # After git, --help is treated as a command name, not an option
  run $has git --help

  [ "$status" -eq 1 ]
  # git should pass, --help should fail (not a real command)
  [[ "${output}" =~ "git" ]]
  [[ "${output}" =~ "--help" ]]
}
