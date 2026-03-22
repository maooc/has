#!/usr/bin/env bats

## Tests for .hasrc file edge cases
## Covers: empty lines, whitespace-only lines, mixed content

BATS_TMPDIR="${BATS_TMPDIR:-/tmp}"

setup() {
  export PATH="$BATS_TEST_DIRNAME/mocks:$PATH"
  export HAS_TMPDIR="${BATS_TMPDIR}/tmp-for-test-hasrc"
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

@test ".hasrc with empty lines is filtered correctly" {
  local GIT_VERSION="2.39.5"
  local BASH_VERSION="5.2.0"
  export GIT_VERSION
  export BASH_VERSION

  # Create .hasrc with empty lines between commands
  printf "git\n\nbash\n\n" > .hasrc

  run $has

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "git" ]]
  [[ "${output}" =~ "bash" ]]
}

@test ".hasrc with whitespace-only lines is filtered" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  # Create .hasrc with whitespace-only lines
  printf "git\n   \n\t\n" > .hasrc

  run $has

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "git" ]]
  # Should only have one line of output (one command)
  [ "${#lines[@]}" -eq 1 ]
}

@test ".hasrc with mixed comments and empty lines" {
  local GIT_VERSION="2.39.5"
  local BASH_VERSION="5.2.0"
  local MAKE_VERSION="4.4"
  export GIT_VERSION
  export BASH_VERSION
  export MAKE_VERSION

  # Create .hasrc with comments, empty lines, and commands
  cat > .hasrc << 'EOF'
# This is a comment
git

# Another comment
bash

make
EOF

  run $has

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "git" ]]
  [[ "${output}" =~ "bash" ]]
  [[ "${output}" =~ "make" ]]
  # Should have exactly 3 lines of output
  [ "${#lines[@]}" -eq 3 ]
}

@test ".hasrc with inline comments are treated as commands (not filtered)" {
  local GIT_VERSION="2.39.5"
  export GIT_VERSION

  # Inline comments (not at start of line) should be treated as commands
  printf "git # this is inline\n" > .hasrc

  run $has

  # The whole line "git # this is inline" is treated as a command name
  # which won't be found
  [ "$status" -eq 1 ]
}

@test "CLI args take precedence over .hasrc" {
  local GIT_VERSION="2.39.5"
  local JQ_VERSION="1.7"
  export GIT_VERSION
  export JQ_VERSION

  printf "git\n" > .hasrc
  run $has jq

  [ "$status" -eq 0 ]
  # Both CLI arg (jq) and .hasrc (git) should be checked
  [[ "${output}" =~ "jq" ]]
  [[ "${output}" =~ "git" ]]
}

@test "empty .hasrc with no CLI args shows usage" {
  touch .hasrc
  run $has

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "Usage:" ]]
}

@test ".hasrc with only comments and empty lines results in empty line being processed" {
  printf "# comment 1\n\n# comment 2\n" > .hasrc
  run $has

  # When all lines are filtered out, read still processes an empty line
  # which results in "not understood" error
  [ "$status" -eq 1 ]
  [[ "${output}" =~ "not understood" ]]
}
