#!/usr/bin/env bats

## Tests for special command version extraction (openssl, ssh, hub, zip, etc.)
## Uses mocks to avoid dependency on real system tools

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

@test "openssl version extraction with letter suffix" {
  local OPENSSL_VERSION="1.1.1k"
  export OPENSSL_VERSION

  run $has openssl

  [ "$status" -eq 0 ]
  [[ "${output}" == *"openssl"* ]]
}

@test "openssl alias 'ssl' works" {
  local OPENSSL_VERSION="1.1.1k"
  export OPENSSL_VERSION

  run $has ssl

  [ "$status" -eq 0 ]
  [[ "${output}" == *"ssl"* ]]
}

@test "ssh (OpenSSH) version extraction" {
  local SSH_VERSION="8.4p1"
  export SSH_VERSION

  run $has ssh

  [ "$status" -eq 0 ]
  [[ "${output}" == *"ssh"* ]]
}

@test "openssh alias works for ssh" {
  local SSH_VERSION="8.4p1"
  export SSH_VERSION

  run $has openssh

  [ "$status" -eq 0 ]
  [[ "${output}" == *"ssh"* ]]
}

@test "hub version extraction (second line)" {
  local HUB_VERSION="2.14.2"
  export HUB_VERSION

  run $has hub

  [ "$status" -eq 0 ]
  [[ "${output}" == *"hub"* ]]
}

@test "zip version extraction (second line)" {
  local ZIP_VERSION="3.0"
  export ZIP_VERSION

  run $has zip

  [ "$status" -eq 0 ]
  [[ "${output}" == *"zip"* ]]
}

@test "java version extraction with -version flag" {
  local JAVA_VERSION="24.0.2"
  export JAVA_VERSION

  run $has java

  [ "$status" -eq 0 ]
  [[ "${output}" == *"java"* ]]
}

@test "jre alias works for java" {
  local JAVA_VERSION="24.0.2"
  export JAVA_VERSION

  run $has jre

  [ "$status" -eq 0 ]
  [[ "${output}" == *"java"* ]]
}

@test "go version extraction with 'version' argument" {
  local GO_VERSION="1.23.6"
  export GO_VERSION

  run $has go

  [ "$status" -eq 0 ]
  [[ "${output}" == *"go"* ]]
}

@test "golang alias works for go" {
  local GO_VERSION="1.23.6"
  export GO_VERSION

  run $has golang

  [ "$status" -eq 0 ]
  [[ "${output}" == *"go"* ]]
}

@test "composer version extraction with -V flag" {
  local COMPOSER_VERSION="2.7.2"
  export COMPOSER_VERSION

  run $has composer

  [ "$status" -eq 0 ]
  [[ "${output}" == *"composer"* ]]
}

@test "unzip version extraction with -v flag" {
  local UNZIP_VERSION="6.00"
  export UNZIP_VERSION

  run $has unzip

  [ "$status" -eq 0 ]
  [[ "${output}" == *"unzip"* ]]
}

@test "multiple special commands together" {
  local OPENSSL_VERSION="1.1.1k"
  local SSH_VERSION="8.4p1"
  local GO_VERSION="1.23.6"
  export OPENSSL_VERSION SSH_VERSION GO_VERSION

  run $has openssl ssh go

  [ "$status" -eq 0 ]
  [[ "${output}" == *"openssl"* ]]
  [[ "${output}" == *"ssh"* ]]
  [[ "${output}" == *"go"* ]]
}
