#!/usr/bin/env bats

## Tests for exit code logic and HAS_ALLOW_UNSAFE behavior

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

@test "exit code 0 when all commands succeed" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  run $has git

  [ "$status" -eq 0 ]
}

@test "exit code 1 when single command fails" {
  HAS_ALLOW_UNSAFE=y run $has nonexistent_cmd

  [ "$status" -eq 1 ]
}

@test "exit code 2 when two commands fail" {
  HAS_ALLOW_UNSAFE=y run $has fail1 fail2

  [ "$status" -eq 2 ]
}

@test "exit code equals number of failed commands" {
  HAS_ALLOW_UNSAFE=y run $has fail1 fail2 fail3 fail4 fail5

  [ "$status" -eq 5 ]
}

@test "exit code capped at 126 for many failures" {
  HAS_ALLOW_UNSAFE=y run $has $(for i in {1..200}; do echo "fail$i"; done)

  [ "$status" -eq 126 ]
}

@test "exit code exactly 126 when failures equal 126" {
  HAS_ALLOW_UNSAFE=y run $has $(for i in {1..126}; do echo "fail$i"; done)

  [ "$status" -eq 126 ]
}

@test "exit code capped at 126 even with more than 126 failures" {
  HAS_ALLOW_UNSAFE=y run $has $(for i in {1..300}; do echo "fail$i"; done)

  [ "$status" -eq 126 ]
}

@test "HAS_ALLOW_UNSAFE not set: unknown command returns 'not understood'" {
  run $has unknowncmd

  [ "$status" -eq 1 ]
  [[ "${output}" == *"unknowncmd not understood"* ]]
}

@test "HAS_ALLOW_UNSAFE=y: unknown command attempts version check" {
  HAS_ALLOW_UNSAFE=y run $has unknowncmd

  [ "$status" -eq 1 ]
  [[ "${output}" == *"${fancyx}"*"unknowncmd"* ]]
}

@test "HAS_ALLOW_UNSAFE empty: unknown command returns 'not understood'" {
  HAS_ALLOW_UNSAFE= run $has unknowncmd

  [ "$status" -eq 1 ]
  [[ "${output}" == *"unknowncmd not understood"* ]]
}

@test "HAS_ALLOW_UNSAFE=n: unknown command returns 'not understood'" {
  HAS_ALLOW_UNSAFE=n run $has unknowncmd

  [ "$status" -eq 1 ]
  [[ "${output}" == *"unknowncmd not understood"* ]]
}

@test "HAS_ALLOW_UNSAFE=y with known command works normally" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  HAS_ALLOW_UNSAFE=y run $has git

  [ "$status" -eq 0 ]
  [[ "${output}" == *"git"*"2.39"* ]]
}

@test "mixed success and failure: exit code equals failure count" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  HAS_ALLOW_UNSAFE=y run $has git fail1 make fail2

  [ "$status" -eq 2 ]
}

@test "all success: exit code 0" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  run $has git make bash

  [ "$status" -eq 0 ]
}

@test "unknown command counts as single failure" {
  run $has unknowncmd

  [ "$status" -eq 1 ]
}

@test "multiple unknown commands: each counts as failure" {
  run $has unknown1 unknown2 unknown3

  [ "$status" -eq 3 ]
}

@test "HAS_ALLOW_UNSAFE with .hasrc" {
  printf "git\nunknowncmd\nmake\n" > .hasrc
  HAS_ALLOW_UNSAFE=y run $has

  [ "$status" -eq 1 ]
}

@test "exit code with quiet mode" {
  HAS_ALLOW_UNSAFE=y run $has -q fail1 fail2

  [ "$status" -eq 2 ]
  [ -z "${output}" ]
}

@test "exit code 0 with quiet mode and all success" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  run $has -q git

  [ "$status" -eq 0 ]
  [ -z "${output}" ]
}

@test "exit code reflects only failed commands, not total" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  HAS_ALLOW_UNSAFE=y run $has git fail1 make fail2 bash fail3

  [ "$status" -eq 3 ]
}

@test "exit code 0 with version flag" {
  run $has -v

  [ "$status" -eq 0 ]
}

@test "exit code 0 with help flag" {
  run $has -h

  [ "$status" -eq 0 ]
}

@test "exit code 2 with unrecognized option" {
  run $has --invalid-option

  [ "$status" -eq 2 ]
}
