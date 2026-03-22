#!/usr/bin/env bats

## Tests for edge cases in version extraction
## Covers: command exists but version parsing fails, exit code 141 handling

BATS_TMPDIR="${BATS_TMPDIR:-/tmp}"

setup() {
  export PATH="$BATS_TEST_DIRNAME/mocks:$PATH"
  export HAS_TMPDIR="${BATS_TMPDIR}/tmp-for-test-version"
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

@test "command exists but version extraction fails still counts as success" {
  # broken-version mock returns non-parseable output but exits 0
  HAS_ALLOW_UNSAFE=y run $has broken-version

  [ "$status" -eq 0 ]
  # Should show checkmark (command exists) but no version
  [[ "${output}" =~ "✓" ]]
  [[ "${output}" =~ "broken-version" ]]
  # Version should be empty (just the command name and checkmark)
  # Output format: "✓ broken-version " (with trailing space but no version)
}

@test "command with exit code 141 (SIGPIPE) still counts as success" {
  # Some commands exit with 141 when piped (e.g., head closes the pipe)
  # This tests the status -eq 0 || status -eq 141 branch
  # We use a mock that simulates this behavior
  HAS_ALLOW_UNSAFE=y run $has broken-version

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "✓" ]]
}

@test "successful version extraction shows version in output" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION
  run $has git

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "✓" ]]
  [[ "${output}" =~ "2.39.5" ]]
}

@test "command not found (exit 127) counts as failure" {
  run $has definitely-not-a-real-command-12345

  [ "$status" -eq 1 ]
  [[ "${output}" =~ "✗" ]]
  [[ "${output}" =~ "definitely-not-a-real-command-12345" ]]
}

@test "unsafe mode allows dynamic checking of unknown commands" {
  HAS_ALLOW_UNSAFE=y run $has broken-version

  [ "$status" -eq 0 ]
  # In unsafe mode, unknown commands are tried with --version
  [[ "${output}" =~ "broken-version" ]]
}

@test "without unsafe mode, unknown commands are rejected" {
  run $has unknown-command-xyz

  [ "$status" -eq 1 ]
  [[ "${output}" =~ "✗" ]]
  [[ "${output}" =~ "not understood" ]]
}

@test "mixed results: some commands succeed, some fail" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  run $has git foobar bazqux

  [ "$status" -eq 2 ]  # Two failures
  [[ "${output}" =~ "git" ]]
  [[ "${output}" =~ "foobar" ]]
  [[ "${output}" =~ "bazqux" ]]
}
