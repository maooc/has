#!/usr/bin/env bats

## Comprehensive tests for edge cases and missing coverage scenarios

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

@test "unrecognized short option prints error and exits with code 2" {
  run $has -x

  [ "$status" -eq 2 ]
  [[ "${output}" =~ "unrecognized option" ]]
}

@test "unrecognized long option prints error and exits with code 2" {
  run $has --unknown-option

  [ "$status" -eq 2 ]
  [[ "${output}" =~ "unrecognized option" ]]
}

@test "invalid --color=xxx option prints error" {
  run $has --color=invalid git

  [[ "${output}" =~ "Error: wrong flag" ]]
}

@test "invalid --color-xxx option prints error" {
  run $has --color-invalid git

  [[ "${output}" =~ "Error: wrong flag" ]]
}

@test "--color=never disables color codes (equal sign syntax)" {
  run $has --color=never git

  [ "$status" -eq 0 ]
  # Should not contain color escape sequences
  [[ ! "${output}" =~ $'\033' ]]
  # Should still contain checkmark in plain form
  [[ "${output}" =~ "${checkmark}" ]]
}

@test "--color-never disables color codes (hyphen syntax)" {
  run $has --color-never git

  [ "$status" -eq 0 ]
  # Should not contain color escape sequences
  [[ ! "${output}" =~ $'\033' ]]
  # Should still contain checkmark in plain form
  [[ "${output}" =~ "${checkmark}" ]]
}

@test "--color=always is accepted (equal sign syntax)" {
  run $has --color=always git

  [ "$status" -eq 0 ]
  # In non-TTY environment (bats test), output won't have color codes even with always
  # Just verify it's accepted and produces valid output
  [[ "${output}" =~ "git" ]]
}

@test "--color-always is accepted (hyphen syntax)" {
  run $has --color-always git

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "git" ]]
}

@test "--color=auto is accepted (equal sign syntax)" {
  run $has --color=auto git

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "git" ]]
}

@test "--color-auto is accepted (hyphen syntax)" {
  run $has --color-auto git

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "git" ]]
}

@test "non-TTY output uses plain symbols without colors" {
  # Force non-TTY behavior by piping
  run bash -c "$has git | cat"

  [ "$status" -eq 0 ]
  # In non-TTY, should use plain symbols (implementation sets TERM=dumb)
  [[ ! "${output}" =~ $'\033' ]]
}

@test ".hasrc filters out empty lines" {
  printf "bash\n\nmake\n\ngit\n" >> .hasrc

  run $has

  [ "$status" -eq 0 ]
  [ "$(echo "${output}" | grep -c "${checkmark}")" -eq 3 ]
}

@test ".hasrc handles whitespace-only lines" {
  printf "bash\n   \n\t\nmake\n  git  \n" >> .hasrc

  run $has

  [ "$status" -eq 0 ]
  [ "$(echo "${output}" | grep -c "${checkmark}")" -eq 3 ]
}

@test "CLI arguments take precedence over .hasrc (combined)" {
  printf "bash\nmake\n" >> .hasrc

  run $has git jq

  [ "$status" -eq 0 ]
  # Should have 4 items: bash, make, git, jq
  [ "$(echo "${output}" | grep -c "${checkmark}")" -eq 4 ]
}

@test "HAS_ALLOW_UNSAFE=y allows checking unknown commands" {
  HAS_ALLOW_UNSAFE=y run $has unknowncmd

  [ "$status" -eq 1 ]
  # Should say command not found (not "not understood")
  [[ "${output}" =~ "unknowncmd" ]]
  [[ ! "${output}" =~ "not understood" ]]
}

@test "HAS_ALLOW_UNSAFE not set blocks unknown commands" {
  run $has unknowncmd

  [ "$status" -eq 1 ]
  [[ "${output}" =~ "not understood" ]]
}

@test "exit code is exactly number of failed commands" {
  run $has git unknown1 unknown2

  [ "$status" -eq 2 ]
}

@test "exit code is capped at 126" {
  # Create 130 failing commands
  run $has $(for i in {1..130}; do echo "unknown${i}"; done)

  [ "$status" -eq 126 ]
}

@test "command exists but version extraction fails still counts as success" {
  # Create a mock command that returns non-127 error (command exists but --version fails)
  cat > "${HAS_TMPDIR}/customcmd" << 'EOF'
#!/usr/bin/env bash
if [[ "$1" == "--version" ]]; then
    echo "some error"
    exit 1  # Non-127 means command exists but version extraction failed
fi
EOF
  chmod +x "${HAS_TMPDIR}/customcmd"
  export PATH="${HAS_TMPDIR}:$PATH"

  HAS_ALLOW_UNSAFE=y run $has customcmd

  # Should still pass because command exists (status != 127)
  [ "$status" -eq 0 ]
  [[ "${output}" =~ "${checkmark}" ]]
}

@test "-q suppresses output but maintains exit code" {
  run $has -q git unknown1 unknown2

  [ "$status" -eq 2 ]
  [ -z "${output}" ]
}

@test "-h and --help produce identical output" {
  run $has -h
  local help_h="${output}"

  run $has --help
  local help_help="${output}"

  [ "${help_h}" = "${help_help}" ]
}

@test "-v and --version produce identical output" {
  run $has -v
  local ver_v="${output}"

  run $has --version
  local ver_version="${output}"

  [ "${ver_v}" = "${ver_version}" ]
  [[ "${ver_v}" =~ ^v[0-9]+\.[0-9]+\.[0-9]+ ]]
}

@test ".hasrc with comments and various line formats" {
  cat > .hasrc << 'EOF'
# This is a comment
bash

   # indented comment
make

# git with comment on separate line
git
jq
EOF

  run $has

  [ "$status" -eq 0 ]
  # Should have 4 commands: bash, make, git, jq
  [ "$(echo "${output}" | grep -c "${checkmark}")" -eq 4 ]
}

@test "special command: openssl extracts version with special regex" {
  export OPENSSL_VERSION="1.1.1j"

  run $has openssl

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "1.1.1j" ]]
}

@test "special command: ssh extracts version from stderr" {
  export SSH_VERSION="8.9p1"

  run $has ssh

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "8.9p1" ]]
}

@test "special command: hub extracts version from second line" {
  export HUB_VERSION="2.14.2"

  run $has hub

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "2.14.2" ]]
}

@test "special command: zip extracts version from second line" {
  export ZIP_VERSION="3.0"

  run $has zip

  [ "$status" -eq 0 ]
  [[ "${output}" =~ "3.0" ]]
}
