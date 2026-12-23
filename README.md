# exercises-with-threads

Repository to learn and practice multithreading concepts and features through incremental exercises written in **C** using the **POSIX Threads (`pthreads`)** library.

---

## Compatibility

These exercises are designed and tested for **Linux (Ubuntu / Debian)** and **WSL (Windows Subsystem for Linux)** with `gcc` and `glibc` POSIX threads support.

> **Note:** Native Windows compilers (such as MSVC) do not include `<pthread.h>` out of the box. If you are on Windows, use **WSL2 with Ubuntu**.

---

## Environment Setup (Ubuntu / WSL)

Check whether `gcc`, `make`, and development headers are already installed:

```bash
gcc --version
make --version
dpkg -l | grep -E "libc6-dev|build-essential"
```

If any package is missing (or you want to update your system first), run:

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y build-essential manpages-posix-dev
```

* `build-essential` provides `gcc`, `make`, and standard C libraries (`glibc`).
* `manpages-posix-dev` lets you check POSIX documentation locally (e.g., `man pthread_create`).

---

## Project Structure

Each exercise lives in its own `.c` file inside its corresponding level folder, using a unique two-digit prefix (`01` to `80`):

```text
exercises-with-threads/
├── Makefile
├── README.md
├── level-1/
│   ├── 01_hello_world.c
│   ├── 02_thread_id.c
│   └── ...
├── level-2/
│   ├── 11_global_counter.c
│   └── ...
└── ...
```

---

## How to Run Exercises

This repository uses a `Makefile` to **compile, run, and automatically delete** the temporary binary in a single command (even if the program crashes or you press `Ctrl+C`).

### `Makefile`

```makefile
SHELL := /bin/bash
CC := gcc
CFLAGS := -Wall -Wextra -Werror -pthread -g

.PHONY: run

run:
	@if [ -z "$(n)" ]; then \
		echo "Usage: make run n=1 [FLAGS=...]"; \
		exit 1; \
	fi
	@num=$$(printf "%02d" "$(n)"); \
	matches=(level-*/"$${num}"_*.c); \
	if [ ! -e "$${matches[0]}" ]; then \
		echo "No file found matching level-*/$${num}_*.c" >&2; \
		exit 1; \
	fi; \
	if [ $${#matches[@]} -gt 1 ]; then \
		echo "Multiple files found for exercise $${num}:" >&2; \
		printf '  %s\n' "$${matches[@]}" >&2; \
		exit 1; \
	fi; \
	src="$${matches[0]}"; \
	bin="/tmp/pthread_$${num}.exe"; \
	trap 'rm -f "$$bin"' EXIT; \
	$(CC) $(CFLAGS) $(FLAGS) "$$src" -o "$$bin" && "$$bin"
```

### Usage

```bash
# Run exercise 1 (matches level-*/01_*.c)
make run n=1

# Zero-padded numbers also work
make run n=01

# Run with ThreadSanitizer to detect race conditions (recommended from Level 2 onward)
make run n=12 FLAGS=-fsanitize=thread
```

> **Tip:** To type even less, you can add `alias ex='make run n='` to your `~/.bashrc`, reload with `source ~/.bashrc`, and run `ex 1`.

---

# Complete Pthreads Training Program (Incremental)

Structured to introduce new concurrency concepts gradually—roughly every 6–10 exercises.

---

## Level 1 — Thread Creation and Termination
**New features:** `pthread_create`, `pthread_join`, `pthread_exit`, `pthread_self`

### Exercises (10)
1. Create a thread that prints `"Hello from thread!"`.
2. Create a thread that prints its own ID (`pthread_self`).
3. Create two threads that print messages in arbitrary order.
4. Pass an integer as an argument; the thread must print its double.
5. Create 5 threads that print the numbers 1 through 5.
6. Create a thread that returns an integer value; `main` prints that value.
7. Create a thread that receives a string and prints it character by character.
8. Create threads that execute different functions.
9. Demonstrate the difference between `main` returning before threads finish and using `pthread_exit`.
10. Run 10 threads simultaneously and have `main` wait for all of them (`pthread_join` in a loop).

**Concept learned:** creating and coordinating threads.

---

## Level 2 — Shared Memory
**New features:** global variables and race conditions.

### Exercises (8)
11. Create a global counter and increment it without a mutex.
12. Test with 1, 2, 5, 10, and 100 threads and observe errors.
13. Create 2 threads that write simultaneously to the same global string.
14. Create one thread that copies values into a global array while another reads it.
15. Create two threads that compete to modify a global `struct`.
16. Demonstrate interleaving by printing `"AAA"` and `"BBB"` in random order.
17. Create one thread that zeroes out a global array while another fills it.
18. Trigger deliberate race conditions and capture anomalous behaviors.

**Concept learned:** *race conditions* are real and non-deterministic.

---

## Level 3 — Mutexes
**New features:** `pthread_mutex_t`, `lock`/`unlock`, critical sections.

### Exercises (10)
19. Redo the global counter using a mutex.
20. Create a bank simulation with a global balance and thread-safe deposits.
21. Adapt Exercise 15 using a mutex to guarantee consistency.
22. Safely increment a global array from multiple threads.
23. Use a mutex to protect printing (avoiding scrambled output).
24. Create a critical file-writing function (one writer at a time).
25. Use mutexes to synchronize a queue of size 1.
26. Create threads that attempt to acquire two different mutexes.
27. Create a "distributed counter" using multiple mutexes (simple sharding).
28. Implement a thread-safe linked list with a global mutex.

**Concept learned:** mutual exclusion.

---

## Level 4 — Deadlocks and Lock Ordering
**New features:** deadlock scenarios and prevention strategies.

### Exercises (6)
29. Create an intentional deadlock (two threads, two mutexes).
30. Fix the deadlock by acquiring locks in the same order.
31. Create a function that uses *two mutexes* sequentially; test combinations.
32. Implement a manual timeout (loop attempting to lock with `pthread_mutex_trylock`).
33. Explore using `pthread_mutex_trylock` in previous exercises.
34. Implement a "always lock in ascending ID order" policy.

**Concept learned:** preventing deadlocks through consistent lock ordering.

---

## Level 5 — Condition Variables (`cond`)
**New features:** `pthread_cond_t`, `wait`, `signal`, `broadcast`.

### Exercises (10)
35. Implement producer–consumer with a single-slot buffer.
36. Make Thread A wait until Thread B signals that it has finished.
37. Create a 5-element circular queue using a mutex and condition variables.
38. Implement a simple barrier for N threads using a condition variable.
39. Create a thread that waits for another thread to create a file.
40. Producer generates numbers; consumer prints them only when available.
41. Implement a conditional delay: thread sleeps until a condition holds.
42. Redo the counter, starting the count only when signaled.
43. Use `broadcast` to wake up 10 threads simultaneously.
44. Simulate a notification system: threads wait for a "global event."

**Concept learned:** *event-driven* synchronization, not just mutual exclusion.

---

## Level 6 — POSIX Semaphores and Barriers
*(Closely related to pthreads, though part of separate APIs.)*

### Semaphore Exercises (5)
45. Implement a binary semaphore to protect a counter.
46. Implement an "N-slot" semaphore to limit concurrent access.
47. Control access to a resource allowing at most 3 simultaneous permissions.
48. Build a thread queue with a semaphore (flow control).
49. Implement a simple throttler (max K executions per second).

### Barrier Exercises (5)
50. Use `pthread_barrier_t` to synchronize a joint start.
51. Implement a manual barrier with a mutex + condition variable.
52. Redo a thread pipeline using barriers between phases.
53. Write a program that computes parallel prefix sums using barriers.
54. Create a synchronization loop: all threads repeat `step → barrier → step`.

---

## Level 7 — Concurrent Data Structures (Thread-Safe)
Building practical, reusable utilities.

### Exercises (8)
55. Implement a thread-safe queue with mutex + condition variable.
56. Create a simple thread pool using that queue.
57. Create a logger: worker threads produce messages, one thread writes them out.
58. Create a multi-producer / multi-consumer circular buffer.
59. Create a "work queue": producers enqueue tasks, consumers process them.
60. Create a readers–writer setup using `pthread_rwlock_t`.
61. Create a hash map with per-bucket mutexes.
62. Create a simple priority-based scheduling simulator.

---

## Level 8 — Classic Concurrency Patterns
Well-known synchronization problems.

### Exercises (6)
63. Solve the Dining Philosophers problem using mutex + condition variables.
64. Solve the Dining Philosophers problem using semaphores.
65. Solve the Readers–Writers problem with fairness.
66. Solve the Sleeping Barber problem.
67. Solve the Bridge Crossing problem (thread = car).
68. Solve a `producer → bufferA → bufferB → consumer` pipeline.

---

## Level 9 — Performance, Cache, and Scheduling
Moving into advanced systems concepts.

### Exercises (7)
69. Measure speedup relative to a sequential version.
70. Demonstrate false sharing using an aligned `struct`.
71. Fix false sharing with padding.
72. Split a huge array across threads (load balancing).
73. Implement parallel mergesort.
74. Implement parallel sum using reduction.
75. CPU affinity: test `taskset` to pin threads to the same core and observe the effect.

---

## Level 10 — Final Projects (Full Integration)
Complete projects combining everything learned.

### Projects (5)
76. **Production-Style Thread Pool**
    * Dynamic task queue
    * Persistent worker threads
    * Graceful shutdown
77. **Simplified Multithreaded Web Crawler**
    * URL queue
    * Parallelism limit
    * Deduplication
78. **Supermarket Simulator**
    * Customers (threads)
    * Cashiers (threads)
    * Protected queues
79. **Multithreaded Pipeline Server**
    * Parse stage
    * Processing stage
    * Write stage
    * Buffered pipelines between stages
80. **Parallel External Sorting**
    * Split large files
    * Threads sort chunks
    * Parallel merge