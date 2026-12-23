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
	matches=(*/"$${num}"_*.c); \
	if [ ! -e "$${matches[0]}" ]; then \
		echo "No file found matching */$${num}_*.c" >&2; \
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