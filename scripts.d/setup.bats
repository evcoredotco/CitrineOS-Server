#!/usr/bin/env bats
#
# Tests of setup.sh and server-no-docker.sh. Each test runs copies of the
# scripts in a temporary tree, with fakes of corepack and pnpm that write
# their folder and their arguments to ${LOG}. No test installs a package
# or needs the CitrineOS submodule.

setup() {
  ROOT="${BATS_TEST_TMPDIR}/repo"
  BIN="${BATS_TEST_TMPDIR}/bin"
  export LOG="${BATS_TEST_TMPDIR}/log"
  mkdir -p "${ROOT}/scripts.d" "${ROOT}/citrineos-core/apps/ocpp-server" "${BIN}"
  cp "${BATS_TEST_DIRNAME}"/*.sh "${ROOT}/scripts.d/"
  ROOT="$(cd "${ROOT}" && pwd -P)"
  : > "${LOG}"
  for tool in corepack pnpm; do
    cat > "${BIN}/${tool}" <<EOF
#!/usr/bin/env bash
echo "${tool} \$* in \$(pwd -P)" >> "\${LOG}"
if [[ -e "\${LOG}.fail-${tool}" ]]; then
  exit 3
fi
EOF
    chmod +x "${BIN}/${tool}"
  done
  export PATH="${BIN}:${PATH}"
}

@test "setup.sh enables corepack and installs with the frozen lockfile" {
  run bash "${ROOT}/scripts.d/setup.sh"
  [ "${status}" -eq 0 ]
  [ "$(sed -n 1p "${LOG}")" = "corepack enable in ${ROOT}/citrineos-core" ]
  [ "$(sed -n 2p "${LOG}")" = "pnpm install --frozen-lockfile in ${ROOT}/citrineos-core" ]
}

@test "setup.sh does nothing when node_modules exists" {
  mkdir "${ROOT}/citrineos-core/node_modules"
  run bash "${ROOT}/scripts.d/setup.sh"
  [ "${status}" -eq 0 ]
  [ ! -s "${LOG}" ]
}

@test "setup.sh fails when the install fails" {
  : > "${LOG}.fail-pnpm"
  run bash "${ROOT}/scripts.d/setup.sh"
  [ "${status}" -eq 3 ]
}

@test "setup.sh does not install when corepack fails" {
  : > "${LOG}.fail-corepack"
  run bash "${ROOT}/scripts.d/setup.sh"
  [ "${status}" -eq 3 ]
  run grep -q '^pnpm' "${LOG}"
  [ "${status}" -ne 0 ]
}

@test "setup.sh fails when the submodule folder is missing" {
  rmdir "${ROOT}/citrineos-core/apps/ocpp-server" "${ROOT}/citrineos-core/apps" "${ROOT}/citrineos-core"
  run bash "${ROOT}/scripts.d/setup.sh"
  [ "${status}" -ne 0 ]
  [ ! -s "${LOG}" ]
}

@test "server-no-docker.sh builds in citrineos-core, then starts the OCPP server" {
  run bash "${ROOT}/scripts.d/server-no-docker.sh"
  [ "${status}" -eq 0 ]
  [ "$(sed -n 1p "${LOG}")" = "pnpm run build in ${ROOT}/citrineos-core" ]
  [ "$(sed -n 2p "${LOG}")" = "pnpm run start in ${ROOT}/citrineos-core/apps/ocpp-server" ]
}

@test "server-no-docker.sh does not start the server when the build fails" {
  : > "${LOG}.fail-pnpm"
  run bash "${ROOT}/scripts.d/server-no-docker.sh"
  [ "${status}" -eq 3 ]
  [ "$(wc -l < "${LOG}")" -eq 1 ]
}
