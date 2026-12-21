#!/usr/bin/env bats
#
# Tests of bootstrap.sh, which checks that the tools the make targets need
# are installed. Each test gives the script a PATH with only the tools the
# test wants it to find.

setup() {
  SCRIPT="${BATS_TEST_DIRNAME}/bootstrap.sh"
  BIN="${BATS_TEST_TMPDIR}/bin"
  mkdir -p "${BIN}"
  BASH_BIN="$(command -v bash)"
}

# tool writes an empty program with the given name into ${BIN}.
tool() {
  printf '#!/bin/sh\n' > "${BIN}/$1"
  chmod +x "${BIN}/$1"
}

@test "it passes and prints nothing when node and corepack are installed" {
  tool node
  tool corepack
  PATH="${BIN}" run "${BASH_BIN}" "${SCRIPT}"
  [ "${status}" -eq 0 ]
  [ -z "${output}" ]
}

@test "it fails and names node when node is missing" {
  tool corepack
  PATH="${BIN}" run "${BASH_BIN}" "${SCRIPT}"
  [ "${status}" -eq 1 ]
  [ "${output}" = "Please install node: https://nodejs.org" ]
}

@test "it fails and names corepack when corepack is missing" {
  tool node
  PATH="${BIN}" run "${BASH_BIN}" "${SCRIPT}"
  [ "${status}" -eq 1 ]
  [ "${output}" = "Please install corepack: https://nodejs.org" ]
}

@test "it names every missing tool, not only the first" {
  PATH="${BIN}" run "${BASH_BIN}" "${SCRIPT}"
  [ "${status}" -eq 1 ]
  [ "${#lines[@]}" -eq 2 ]
  [[ "${lines[0]}" == "Please install node:"* ]]
  [[ "${lines[1]}" == "Please install corepack:"* ]]
}

@test "it does not ask for docker" {
  tool node
  tool corepack
  PATH="${BIN}" run "${BASH_BIN}" "${SCRIPT}"
  [ "${status}" -eq 0 ]
  [[ "${output}" != *"docker"* ]]
}
