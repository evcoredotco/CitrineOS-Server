current-dir := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
SHELL = /bin/bash

ifneq (,$(findstring xterm,${TERM}))
	BLACK        := $(shell tput -Txterm setaf 0)
	RED          := $(shell tput -Txterm setaf 1)
	GREEN        := $(shell tput -Txterm setaf 2)
	YELLOW       := $(shell tput -Txterm setaf 3)
	LIGHTPURPLE  := $(shell tput -Txterm setaf 4)
	PURPLE       := $(shell tput -Txterm setaf 5)
	BLUE         := $(shell tput -Txterm setaf 6)
	WHITE        := $(shell tput -Txterm setaf 7)
	RESET        := $(shell tput -Txterm sgr0)
else
	BLACK        := ""
	RED          := ""
	GREEN        := ""
	YELLOW       := ""
	LIGHTPURPLE  := ""
	PURPLE       := ""
	BLUE         := ""
	WHITE        := ""
	RESET        := ""
endif

help:
	@grep -E '^[a-zA-Z_0-9%-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "${GREEN}%-12s${RESET} %s\n", $$1, $$2}'

default: up

bootstrap: ## check that the tools the project needs are installed
	@./scripts.d/bootstrap.sh

setup: bootstrap ## install the CitrineOS dependencies (pnpm)
	@./scripts.d/setup.sh

up: setup ## start CitrineOS and the operator UI with Docker (images pinned to the submodule release)
	@./scripts.d/server.sh

up-no-docker: setup ## build CitrineOS and start the OCPP server with Node.js
	@./scripts.d/server-no-docker.sh

down: ## stop the Docker stack
	@./scripts.d/compose-down.sh

test-scripts: ## run the bats tests of the scripts in scripts.d (needs bats)
	@bats scripts.d
