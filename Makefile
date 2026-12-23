SHELL := /bin/bash
CC := gcc
CFLAGS := -Wall -Wextra -Werror -pthread -g

.PHONY: run

run:
	@if [ -z "$(n)" ]; then \
		echo "Uso: make run n=1 [FLAGS=...]"; \
		exit 1; \
	fi
	@num=$$(printf "%02d" "$(n)"); \
	matches=(level-*/"$${num}"_*.c); \
	if [ ! -e "$${matches[0]}" ]; then \
		echo "Nenhum arquivo encontrado para level-*/$${num}_*.c" >&2; \
		exit 1; \
	fi; \
	if [ $${#matches[@]} -gt 1 ]; then \
		echo "Mais de um arquivo encontrado:" >&2; \
		printf '  %s\n' "$${matches[@]}" >&2; \
		exit 1; \
	fi; \
	src="$${matches[0]}"; \
	bin="/tmp/pthread_$${num}.exe"; \
	trap 'rm -f "$$bin"' EXIT; \
	$(CC) $(CFLAGS) $(FLAGS) "$$src" -o "$$bin" && "$$bin"