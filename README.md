# CitrineOS-Server

This repository runs [CitrineOS](https://github.com/citrineos/citrineos-core),
an open-source charging station management system (CSMS) for OCPP 1.6, 2.0.1
and 2.1. CitrineOS is a Git submodule in `citrineos-core`. This repository does
not change the CitrineOS code.

Current CitrineOS release: **v2.1.0**.

## Requirements

- Docker with Docker Compose v2, to run the stack.
- Node.js 24.16.0 and pnpm 10.19.0 (through `corepack enable`), to build
  CitrineOS without Docker.
- [bats](https://github.com/bats-core/bats-core), to run the tests of the
  scripts (`make test-scripts`).

## Get the code

```sh
git clone --recurse-submodules https://github.com/evcoredotco/CitrineOS-Server.git
```

In an existing clone:

```sh
git submodule update --init
```

## Run CitrineOS

| Command             | What it does                                                           |
| ------------------- | ---------------------------------------------------------------------- |
| `make up`           | Starts CitrineOS and the operator UI with Docker.                      |
| `make down`         | Stops the Docker stack.                                                |
| `make up-no-docker` | Builds CitrineOS with pnpm and starts the OCPP server with Node.js.    |
| `make test-scripts` | Runs the bats tests of the scripts in `scripts.d`.                     |
| `make help`         | Lists all targets.                                                     |

`make up` uses the upstream `citrineos-core/docker-compose.yml` with
`docker-compose.pin.yml`. The pin file replaces the `latest` image tags with
the release of the submodule, so the images always match the code.

To run any other Docker Compose command with the same files, use
`scripts.d/compose.sh`, for example:

```sh
scripts.d/compose.sh ps
scripts.d/compose.sh --profile ocpi up -d
```

The upstream README in `citrineos-core/README.md` describes the ports, the
services and the configuration.

## Update CitrineOS

1. Check out the new release tag in the submodule:

   ```sh
   cd citrineos-core
   git fetch --tags
   git checkout vX.Y.Z
   cd ..
   ```

2. Set the same tag on every image in `docker-compose.pin.yml`.
3. Check `NODE_VERSION` and `PNPM_VERSION` in
   `.github/workflows/citrine-nodejs.yml` against `citrineos-core/.nvmrc` and
   the `packageManager` field in `citrineos-core/package.json`.
4. Update the release number in this README.
5. Open a pull request. CI builds, lints and tests the new release.
