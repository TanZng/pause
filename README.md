# Pause Container

This is a simple Go-based example of a pause container, designed to mimic how Kubernetes pods work but using Docker Compose instead.

## What It Does

The project shows how a Kubernetes-style pod can be simulated by using:

- A pause container that holds the shared network namespace.
- The application container (Traefik and Ghost) that run in the same namespace.

The pause container:

- Runs as `PID 1`, just like in Kubernetes.
- Handles signals like `SIGTERM` and reaps zombie processes (acts like a minimal [init](https://linux.die.net/man/8/init)).
- Keeps the network namespace alive, so other containers can join it and share the same IP address.

## Pod Sandbox Concept

In Kubernetes, every pod runs inside a pod sandbox, which is just a special container that owns the pod's Linux namespaces: like network, [IPC](https://tldp.org/LDP/tlk/ipc/ipc.html), and sometimes [PID](https://en.wikipedia.org/wiki/Process_identifier).

The pause container acts as this sandbox:

- **Namespace Anchor**: The container runtime (like containerd) creates the namespaces and starts the pause container inside them. It's the first process in those namespaces.
- **Lifecycle Anchor**: The pause container lives as long as the pod does. If it exits, the pod is considered dead.
- **Resource Sharing**: Other containers in the pod are started with the same namespaces, so they share the same IP address, can talk over localhost, and use shared memory or IPC.
- **Minimal Process**: It does nothing except sit idle and handle signals, using almost no resources.

This is what allows all containers in a Kubernetes pod to act like they're on the same machine, even though they're separate containers, they share the same underlying Linux namespaces.

## Architecture

```
┌──────────────────────────────────────────────┐
│ Pause Container (PID 1)                      │
│ - Holds network, IPC, and PID namespaces     │
│ - Exposes ports 8000 (web), 8080 (dashboard) │
├──────────────────────────────────────────────┤
│ Traefik (network_mode: service:pause)        │
│ - Reverse proxy on :80                       │
│ - Dashboard on :8080                         │
├──────────────────────────────────────────────┤
│ Ghost (network_mode: service:pause)          │
│ - Blog platform on :2368                     │
└──────────────────────────────────────────────┘

```

## Quick Start

```bash
make run    # Start the pod
make ps     # Show PID
```

Access:
- Ghost blog: http://localhost:8000
- Traefik dashboard: http://localhost:8080

## Commands

```bash
make build        # Build pause container image
make run          # Start all containers
make ps           # Show process
make stop         # Stop all containers
make logs         # View logs
make clean        # Remove containers and images
```

## Technical Details

- **Language**: Go 1.25.1
- **Base Image**: Scratch (minimal ~2MB image)
- **Build**: Multi-stage Docker build with static binary
- **Signals**: Handles SIGTERM, SIGINT (shutdown), SIGCHLD (zombie reaping)
