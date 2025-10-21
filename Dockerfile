# --- Stage 1: Build ---
# Use an official Go image as the builder.
# Using alpine for a smaller builder image.
FROM golang:1.25.1-alpine AS builder

# Set the working directory inside the container
WORKDIR /app

# Copy the Go source code into the container
COPY main.go .

# Build the static, CGO-disabled binary for Linux.
# - CGO_ENABLED=0: Disables CGO to create a pure Go binary with no C dependencies.
# - GOOS=linux: Ensures the binary is built for the Linux kernel.
# - -a: Forces rebuilding of all packages, which is good for static linking.
# - -ldflags:
#   -w: Omit the DWARF symbol table (smaller binary).
#   -s: Omit the symbol table and debug information (even smaller).
#   -X main.version=0.1-golang: Injects the version string into our 'version' variable.
RUN CGO_ENABLED=0 GOOS=linux go build \
    -a \
    -ldflags '-w -s -X main.version=0.1-golang' \
    -o /pause main.go

# --- Stage 2: Final Image ---
# Use the minimal 'scratch' image. It is completely empty.
FROM scratch

# Copy *only* the compiled binary from the builder stage
COPY --from=builder /pause /pause

# Set the binary as the entrypoint. When the container starts,
# it will execute /pause as PID 1.
ENTRYPOINT ["/pause"]
