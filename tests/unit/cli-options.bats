#!/usr/bin/env bats

## Tests for CLI argument parsing and options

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

__assert_usage() {
  [ "${lines[0]}" = 'Usage: has [OPTION] <command-names>...' ]
  [ "${lines[1]}" = 'Has checks the presence of various command line tools on the PATH and reports their installed version.' ]
  [ "${lines[2]}" = 'Options:' ]
  [ "${lines[3]}" = '        -q              Silent mode' ]
  [ "${lines[4]}" = '        -h, --help      Display this help text and quit' ]
  [ "${lines[5]}" = '        -v, --version   Show version number and quit' ]
  [ "${lines[6]}" = 'Examples: has git curl node' ]
}

@test "unrecognized short option -x prints error and exits 2" {
  run $has -x git

  [ "$status" -eq 2 ]
  [[ "${output}" == *"unrecognized option"* ]]
  [[ "${output}" == *"Usage:"* ]]
}

@test "unrecognized short option -z prints error and exits 2" {
  run $has -z

  [ "$status" -eq 2 ]
  [[ "${output}" == *"unrecognized option"* ]]
}

@test "unrecognized long option --unknown prints error and exits 2" {
  run $has --unknown

  [ "$status" -eq 2 ]
  [[ "${output}" == *"unrecognized option"* ]]
}

@test "unrecognized long option --foo=bar prints error and exits 2" {
  run $has --foo=bar git

  [ "$status" -eq 2 ]
  [[ "${output}" == *"unrecognized option"* ]]
}

@test "multiple unrecognized options: first error causes exit 2" {
  run $has -x -y git

  [ "$status" -eq 2 ]
  [[ "${output}" == *"unrecognized option"* ]]
}

@test "-h prints help and exits 0" {
  run $has -h

  [ "$status" -eq 0 ]
  __assert_usage
}

@test "--help prints help and exits 0" {
  run $has --help

  [ "$status" -eq 0 ]
  __assert_usage
}

@test "-v prints version and exits 0" {
  run $has -v

  [ "$status" -eq 0 ]
  [[ "${output}" =~ ^v[0-9]+\.[0-9]+\.[0-9]+ ]]
}

@test "--version prints version and exits 0" {
  run $has --version

  [ "$status" -eq 0 ]
  [[ "${output}" =~ ^v[0-9]+\.[0-9]+\.[0-9]+ ]]
}

@test "-q enables quiet mode with no output" {
  run $has -q git

  [ "$status" -eq 0 ]
  [ -z "${output}" ]
}

@test "-q with failed command still returns correct exit code" {
  HAS_ALLOW_UNSAFE=y run $has -q nonexistent_cmd

  [ "$status" -eq 1 ]
  [ -z "${output}" ]
}

@test "combined short options -q -h: -h takes precedence (exits 0 with help)" {
  run $has -q -h

  [ "$status" -eq 0 ]
  __assert_usage
}

@test "option after command name is treated as command, not option" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  run $has git -h

  [[ "${output}" == *"git"* ]]
}
