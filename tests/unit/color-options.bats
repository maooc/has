#!/usr/bin/env bats

## Tests for color options (--color=auto/always/never)
## Note: The script parses --color=always as OPTION=--color, OPTARG=always
##       but _set_color expects --color-always format. This is a script bug.
##       These tests document the actual behavior.

BATS_TMPDIR="${BATS_TMPDIR:-/tmp}"

setup() {
  export PATH="$BATS_TEST_DIRNAME/mocks:$PATH"
  export HAS_TMPDIR="${BATS_TMPDIR}/tmp-for-test-color"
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

@test "--color=never prints error but continues (script bug: expects --color-never)" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  run $has --color=never git

  [ "$status" -eq 0 ]
  # Script prints error because it expects --color-never format
  [[ "${output}" =~ "Error: wrong flag --color" ]]
  # But continues to execute
  [[ "${output}" =~ "git" ]]
}

@test "--color=always prints error but continues (script bug: expects --color-always)" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  run $has --color=always git

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "Error: wrong flag --color" ]]
  [[ "${output}" =~ "git" ]]
}

@test "--color=auto prints error but continues (script bug: expects --color-auto)" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  run $has --color=auto git

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "Error: wrong flag --color" ]]
  [[ "${output}" =~ "git" ]]
}

@test "--color=invalid prints error but continues" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  run $has --color=invalid git

  [ "$status" -eq 0 ]
  # Any --color=xxx format results in "Error: wrong flag --color"
  [[ "${output}" =~ "Error: wrong flag --color" ]]
  [[ "${output}" =~ "git" ]]
}

@test "--color without value prints error but continues" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  run $has --color git

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "Error: wrong flag --color" ]]
  [[ "${output}" =~ "git" ]]
}

@test "non-TTY output uses plain symbols without ANSI colors" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  # Bats runs without TTY, so auto should produce plain output
  run $has git

  [ "$status" -eq 0 ]
  # Should contain unicode checkmark
  [[ "${output}" =~ "✓" ]]
  # Should NOT contain ANSI color escape sequences in auto mode (non-TTY)
  [[ ! "${output}" =~ $'\x1b\[' ]]
}

@test "plain fail symbol for unknown command in non-TTY" {
  run $has foobar

  [ "$status" -eq 1 ]
  # Should contain unicode X mark
  [[ "${output}" =~ "✗" ]]
  # Should NOT contain ANSI color escape sequences
  [[ ! "${output}" =~ $'\x1b\[' ]]
}
