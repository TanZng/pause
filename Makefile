# Makefile to build and manage a local "pod" simulation.

# Default target when just running `make`
all: run

# Build the go pause container image defined in the Dockerfile
build:
	@echo "--- Building go pause image ---"
	@docker build -t go-pause:latest .

# Run the entire pod stack in detached mode
run:
	@echo "--- Starting local pod (pause, traefik, ghost) ---"
	@docker compose up

# Stop and remove all containers
stop:
	@echo "--- Stopping local pod ---"
	@docker compose down --remove-orphans -v

# View logs from all containers in the pod
logs:
	@echo "--- Tailing logs (Ctrl+C to exit) ---"
	@docker compose logs -f

# Show process tree inside the Traefik container
ps:
	@echo "--- Showing process tree inside traefik container ---"
	@docker compose exec traefik ps fax

# A full clean: stop containers and remove the build cache
clean: stop
	@echo "--- Cleaning up ---"
	@docker rmi go-pause:latest

.PHONY: all build run stop logs ps clean
