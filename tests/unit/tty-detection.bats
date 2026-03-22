#!/usr/bin/env bats

## Tests for non-TTY output fallback behavior

BATS_TMPDIR="${BATS_TMPDIR:-/tmp}"

setup() {
  export PATH="$BATS_TEST_DIRNAME/mocks:$PATH"
  export HAS_TMPDIR="${BATS_TMPDIR}/tmp-for-test-tty"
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

@test "non-TTY output uses plain checkmark without ANSI colors" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  # Bats runs tests without TTY, so this tests the fallback behavior
  run $has git

  [ "$status" -eq 0 ]
  # Should contain unicode checkmark
  [[ "${output}" =~ "✓" ]]
  # Should NOT contain ANSI color escape sequences in auto mode (non-TTY)
  # The output should be plain text
  [[ ! "${output}" =~ $'\x1b\[1m' ]]
}

@test "non-TTY output uses plain X symbol for failures" {
  run $has foobar

  [ "$status" -eq 1 ]
  # Should contain unicode X mark
  [[ "${output}" =~ "✗" ]]
  # Should NOT contain bold/color ANSI codes
  [[ ! "${output}" =~ $'\x1b\[1m' ]]
}

@test "TERM=dumb forces plain output" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  export TERM=dumb
  run $has git

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "✓" ]]
}

@test "empty TERM defaults to xterm but non-TTY still produces plain output" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  unset TERM
  run $has git

  [ "$status" -eq 0 ]
  # Should still work and produce output
  [[ "${output}" =~ "git" ]]
}

@test "pipe output produces plain text" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  # Test piping output (definitely not a TTY)
  output=$(echo "$($has git)" | cat)

  [[ "$output" =~ "git" ]]
  [[ "$output" =~ "✓" ]]
}
