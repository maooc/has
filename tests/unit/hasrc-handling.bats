#!/usr/bin/env bats

## Tests for .hasrc file handling
## Note: There's a bug where empty .hasrc (after filtering) causes " not understood" error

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

@test ".hasrc with comments only triggers empty command bug" {
  printf "# this is a comment\n# another comment\n" > .hasrc

  run $has

  [ "$status" -eq 1 ]
  [[ "${output}" == *"not understood"* ]]
}

@test ".hasrc with empty lines only triggers empty command bug" {
  printf "\n\n\n" > .hasrc

  run $has

  [ "$status" -eq 1 ]
  [[ "${output}" == *"not understood"* ]]
}

@test ".hasrc filters out comment lines" {
  printf "git\n# this is a comment\nmake\n" > .hasrc

  run $has

  [ "$status" -eq 0 ]
  [[ "${output}" == *"git"* ]]
  [[ "${output}" == *"make"* ]]
}

@test ".hasrc filters out empty lines" {
  printf "git\n\n\nmake\n" > .hasrc

  run $has

  [ "$status" -eq 0 ]
  [[ "${output}" == *"git"* ]]
  [[ "${output}" == *"make"* ]]
}

@test ".hasrc filters out lines with only whitespace" {
  printf "git\n   \n\t\nmake\n" > .hasrc

  run $has

  [ "$status" -eq 0 ]
  [[ "${output}" == *"git"* ]]
  [[ "${output}" == *"make"* ]]
}

@test ".hasrc with mixed content: commands, comments, empty lines" {
  printf "# header comment\ngit\n\n# another comment\nmake\n   \nbash\n" > .hasrc

  run $has

  [ "$status" -eq 0 ]
  [[ "${output}" == *"git"* ]]
  [[ "${output}" == *"make"* ]]
  [[ "${output}" == *"bash"* ]]
}

@test ".hasrc with inline comments (not supported, treated as command)" {
  printf "git # inline comment\n" > .hasrc

  run $has

  [ "$status" -eq 1 ]
}

@test ".hasrc combined with CLI args" {
  printf "git\nmake\n" > .hasrc

  run $has bash

  [ "$status" -eq 0 ]
  [[ "${output}" == *"git"* ]]
  [[ "${output}" == *"make"* ]]
  [[ "${output}" == *"bash"* ]]
}

@test ".hasrc CLI args processed before .hasrc content" {
  printf "make\nbash\n" > .hasrc

  run $has git

  [ "$status" -eq 0 ]
  [[ "${lines[0]}" == *"git"* ]]
}

@test ".hasrc with non-existent command returns correct exit code" {
  printf "git\nnonexistent_cmd\nmake\n" > .hasrc
  HAS_ALLOW_UNSAFE=y run $has

  [ "$status" -eq 1 ]
}

@test ".hasrc with all failed commands returns correct exit code" {
  printf "foo\nbar\nbaz\n" > .hasrc
  HAS_ALLOW_UNSAFE=y run $has

  [ "$status" -eq 3 ]
}

@test ".hasrc in parent directory is not read" {
  printf "git\n" > .hasrc
  mkdir -p subdir
  cd subdir

  run $has

  [ "$status" -eq 0 ]
  [ "${lines[0]}" = 'Usage: has [OPTION] <command-names>...' ]
}

@test ".hasrc with leading/trailing whitespace in command names still works" {
  printf "  git  \n" > .hasrc

  run $has

  [ "$status" -eq 0 ]
  [[ "${output}" == *"git"* ]]
}

@test "empty .hasrc file shows usage" {
  touch .hasrc

  run $has

  [ "$status" -eq 0 ]
  [ "${lines[0]}" = 'Usage: has [OPTION] <command-names>...' ]
}

@test ".hasrc with only whitespace and comments triggers empty command bug" {
  printf "  \n# comment\n\t\n" > .hasrc

  run $has

  [ "$status" -eq 1 ]
  [[ "${output}" == *"not understood"* ]]
}

@test ".hasrc with valid command followed by comments works" {
  printf "git\n# this is ignored\n" > .hasrc

  run $has

  [ "$status" -eq 0 ]
  [[ "${output}" == *"git"* ]]
}
