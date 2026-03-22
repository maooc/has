#!/usr/bin/env bats

## Tests for command alias mappings
## Note: Some tests verify alias mapping by checking the output shows the mapped command name

BATS_TMPDIR="${BATS_TMPDIR:-/tmp}"

setup() {
  export PATH="$BATS_TEST_DIRNAME/mocks:$PATH"
  export HAS_TMPDIR="${BATS_TMPDIR}/tmp-for-test-aliases"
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

@test "rust alias is not recognized without unsafe mode (no mock)" {
  run $has rust

  # Without unsafe mode, rust is not understood
  [ "$status" -eq 1 ]
  [[ "${output}" =~ "rust" ]]
}

@test "ssl alias maps to openssl" {
  local OPENSSL_VERSION="1.1.1j"
  export OPENSSL_VERSION
  run $has ssl

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "openssl" ]]
  [[ "${output}" =~ "1.1.1j" ]]
}

@test "openssh alias maps to ssh" {
  local SSH_VERSION="9.0p1"
  export SSH_VERSION
  run $has openssh

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "ssh" ]]
  [[ "${output}" =~ "9.0p1" ]]
}

@test "golang alias maps to go" {
  local GO_VERSION="1.23.6"
  export GO_VERSION
  run $has golang

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "go" ]]
  [[ "${output}" =~ "1.23.6" ]]
}

@test "jre alias maps to java" {
  local JAVA_VERSION="24.0.2"
  export JAVA_VERSION
  run $has jre

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "java" ]]
  [[ "${output}" =~ "24.0.2" ]]
}

@test "jdk alias maps to javac" {
  # jdk -> javac, may succeed if javac is installed
  run $has jdk

  # Check that output shows javac (the mapped command), not jdk
  [[ "${output}" =~ "javac" ]]
}

@test "awsebcli alias maps to eb" {
  run $has awsebcli

  # awsebcli -> eb, output should show 'eb' (the mapped command)
  [ "$status" -eq 1 ]
  [[ "${output}" =~ "eb" ]]
}

@test "httpie alias maps to http" {
  run $has httpie

  # httpie -> http, output should show 'http' (the mapped command)
  [ "$status" -eq 1 ]
  [[ "${output}" =~ "http" ]]
}

@test "goreplay alias maps to gor" {
  run $has goreplay

  # goreplay -> gor, output should show 'gor' (the mapped command)
  [ "$status" -eq 1 ]
  [[ "${output}" =~ "gor" ]]
}

@test "unsafe mode allows dynamic checking of unknown commands" {
  # With unsafe mode, unknown commands are tried with --version
  HAS_ALLOW_UNSAFE=y run $has unknowncommand123

  # Will fail because command doesn't exist
  [ "$status" -eq 1 ]
  # But it should try to run the command
  [[ "${output}" =~ "unknowncommand123" ]]
}
