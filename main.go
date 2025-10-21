package main

import (
	"flag"
	"fmt"
	"log"
	"os"
	"os/signal"
	"syscall"
)

// version is set at build time via -ldflags
var version = "HEAD"

// reapZombies reaps all terminated child processes.
// This is necessary because this process runs as PID 1 and must
// adopt and reap orphaned child processes.
func reapZombies() {
	for {
		// Wait4 waits for state changes in a child of the calling process.
		// -1: wait for any child process
		// nil: do not store the exit status (matches NULL in C)
		// syscall.WNOHANG: return immediately if no child has exited
		// nil: do not store resource usage (matches NULL in C)
		pid, err := syscall.Wait4(-1, nil, syscall.WNOHANG, nil)

		// The loop breaks when:
		// - err == syscall.ECHILD: No child processes exist.
		// - pid <= 0: No child was reaped (either an error or no zombies).
		if err == syscall.ECHILD || pid <= 0 {
			break
		}
	}
}

func main() {
	// 1. Use idiomatic 'flag' package for argument parsing
	// This replaces the C loop checking strcasecmp(argv[i], "-v").
	var showVersion = flag.Bool("v", false, "print version string and exit")
	flag.Parse()

	if *showVersion {
		fmt.Printf("pause.go %s\n", version)
		os.Exit(0)
	}

	// 2. Check if PID is 1
	if os.Getpid() != 1 {
		log.Printf("Warning: pause should be the first process")
	}

	// 3. Set up signal handling
	// This is the standard Go way to handle signals.
	sigChan := make(chan os.Signal, 1)
	signal.Notify(sigChan,
		syscall.SIGINT,  // sigdown
		syscall.SIGTERM, // sigdown
		syscall.SIGCHLD, // sigreap
	)

	// 4. Main loop to wait for signals
	// This is the Go equivalent of the for(;;) pause(); loop.
	for {
		sig := <-sigChan
		switch sig {
		case syscall.SIGINT, syscall.SIGTERM:
			// This is the sigdown logic
			log.Printf("Shutting down, got signal: %v", sig)
			os.Exit(0)
		case syscall.SIGCHLD:
			// This is the sigreap logic
			reapZombies()
		}
	}
}
