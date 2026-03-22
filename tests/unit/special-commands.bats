#!/usr/bin/env bats

## Tests for special commands with custom version extraction logic
## Covers: openssl, ssh, hub, zip, has

BATS_TMPDIR="${BATS_TMPDIR:-/tmp}"

setup() {
  export PATH="$BATS_TEST_DIRNAME/mocks:$PATH"
  export HAS_TMPDIR="${BATS_TMPDIR}/tmp-for-test-special"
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

@test "openssl version extraction with letter suffix" {
  local OPENSSL_VERSION="1.1.1j"
  export OPENSSL_VERSION
  run $has openssl

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "openssl" ]]
  [[ "${output}" =~ "1.1.1j" ]]
  [[ "${output}" =~ "✓" ]]
}

@test "openssl version extraction with different letter suffix" {
  local OPENSSL_VERSION="3.0.15a"
  export OPENSSL_VERSION
  run $has openssl

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "openssl" ]]
  [[ "${output}" =~ "3.0.15a" ]]
}

@test "ssh version extraction from stderr" {
  local SSH_VERSION="9.0p1"
  export SSH_VERSION
  run $has ssh

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "ssh" ]]
  [[ "${output}" =~ "9.0p1" ]]
  [[ "${output}" =~ "✓" ]]
}

@test "hub version extraction from second line" {
  local HUB_VERSION="2.14.2"
  export HUB_VERSION
  run $has hub

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "hub" ]]
  [[ "${output}" =~ "2.14.2" ]]
  [[ "${output}" =~ "✓" ]]
}

@test "zip version extraction from second line" {
  local ZIP_VERSION="3.0"
  export ZIP_VERSION
  run $has zip

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "zip" ]]
  [[ "${output}" =~ "3.0" ]]
  [[ "${output}" =~ "✓" ]]
}

@test "has self version check when in PATH" {
  # Add has to PATH for this test
  export PATH="${HAS_TMPDIR}:$PATH"
  run $has has

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "has" ]]
  [[ "${output}" =~ "1.5.2" ]]
  [[ "${output}" =~ "✓" ]]
}

@test "ssl alias maps to openssl" {
  local OPENSSL_VERSION="1.1.1k"
  export OPENSSL_VERSION
  run $has ssl

  [ "$status" -eq 0 ]
  # 'ssl' alias should map to 'openssl' command
  [[ "${output}" =~ "openssl" ]]
  [[ "${output}" =~ "1.1.1k" ]]
}

@test "openssh alias maps to ssh" {
  local SSH_VERSION="8.9p1"
  export SSH_VERSION
  run $has openssh

  [ "$status" -eq 0 ]
  # 'openssh' alias should map to 'ssh' command
  [[ "${output}" =~ "ssh" ]]
  [[ "${output}" =~ "8.9p1" ]]
}
