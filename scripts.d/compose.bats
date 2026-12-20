#!/usr/bin/env bats
#
# Tests of compose.sh and of the two scripts that call it, server.sh and
# compose-down.sh. Each test runs copies of the scripts in a temporary
# tree, with a fake docker that prints its folder and its arguments. No
# test starts a container or needs the CitrineOS submodule.

setup() {
  ROOT="${BATS_TEST_TMPDIR}/repo"
  BIN="${BATS_TEST_TMPDIR}/bin"
  mkdir -p "${ROOT}/scripts.d" "${ROOT}/citrineos-core" "${BIN}"
  cp "${BATS_TEST_DIRNAME}"/*.sh "${ROOT}/scripts.d/"
  # The real folder, as pwd -P prints it, for the comparisons below.
  ROOT="$(cd "${ROOT}" && pwd -P)"
  BASH_BIN="$(command -v bash)"
  # PATH for the scripts: the fakes and dirname. A real docker stays out.
  ln -s "$(PATH="/usr/local/bin:/usr/bin:/bin" command -v dirname)" "${BIN}/dirname"
  ln -s "${BASH_BIN}" "${BIN}/bash"
  ln -s "$(PATH="/usr/local/bin:/usr/bin:/bin" command -v env)" "${BIN}/env"
}

# fake_docker writes a docker that prints its folder and its arguments,
# one per line, and exits with the given status (default 0).
fake_docker() {
  cat > "${BIN}/docker" <<EOF
#!${BASH_BIN}
echo "cwd=\$(pwd -P)"
printf 'arg=%s\n' "\$@"
exit ${1:-0}
EOF
  chmod +x "${BIN}/docker"
}

@test "compose.sh fails with an install hint when docker is missing" {
  PATH="${BIN}" run "${BASH_BIN}" "${ROOT}/scripts.d/compose.sh" ps
  [ "${status}" -eq 1 ]
  [ "${output}" = "Please install docker: https://www.docker.com" ]
}

@test "compose.sh runs docker compose in citrineos-core" {
  fake_docker
  PATH="${BIN}" run "${BASH_BIN}" "${ROOT}/scripts.d/compose.sh" ps
  [ "${status}" -eq 0 ]
  [ "${lines[0]}" = "cwd=${ROOT}/citrineos-core" ]
}

@test "compose.sh adds the upstream file, then the pin file, then its arguments" {
  fake_docker
  PATH="${BIN}" run "${BASH_BIN}" "${ROOT}/scripts.d/compose.sh" --profile ocpi up -d
  [ "${status}" -eq 0 ]
  expected="arg=compose arg=-f arg=docker-compose.yml arg=-f arg=${ROOT}/docker-compose.pin.yml"
  expected+=" arg=--profile arg=ocpi arg=up arg=-d"
  [ "$(echo "${lines[@]:1}")" = "${expected}" ]
}

@test "compose.sh keeps an argument with a space as one argument" {
  fake_docker
  PATH="${BIN}" run "${BASH_BIN}" "${ROOT}/scripts.d/compose.sh" exec db "select 1"
  [ "${status}" -eq 0 ]
  [ "${lines[${#lines[@]} - 1]}" = "arg=select 1" ]
}

@test "compose.sh finds the repository from any working directory" {
  fake_docker
  cd /
  PATH="${BIN}" run "${BASH_BIN}" "${ROOT}/scripts.d/compose.sh" ps
  [ "${status}" -eq 0 ]
  [ "${lines[0]}" = "cwd=${ROOT}/citrineos-core" ]
}

@test "compose.sh exits with the status of docker" {
  fake_docker 7
  PATH="${BIN}" run "${BASH_BIN}" "${ROOT}/scripts.d/compose.sh" ps
  [ "${status}" -eq 7 ]
}

@test "server.sh starts the stack with the ui profile, detached" {
  fake_docker
  PATH="${BIN}" run "${BASH_BIN}" "${ROOT}/scripts.d/server.sh"
  [ "${status}" -eq 0 ]
  [[ "$(echo "${lines[@]}")" == *"docker-compose.pin.yml arg=--profile arg=ui arg=up arg=-d" ]]
}

@test "compose-down.sh stops the ui and ocpi profiles" {
  fake_docker
  PATH="${BIN}" run "${BASH_BIN}" "${ROOT}/scripts.d/compose-down.sh"
  [ "${status}" -eq 0 ]
  [[ "$(echo "${lines[@]}")" == *"docker-compose.pin.yml arg=--profile arg=ui arg=--profile arg=ocpi arg=down" ]]
}

@test "server.sh fails when docker is missing" {
  PATH="${BIN}" run "${BASH_BIN}" "${ROOT}/scripts.d/server.sh"
  [ "${status}" -eq 1 ]
  [[ "${output}" == *"Please install docker"* ]]
}
