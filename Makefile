# Makefile for AI agent security demos

GO=go
APP=.
MODEL=llama3

.PHONY: all run-all run-insecure-prompt-injection run-secure-prompt-injection run-insecure-file-access run-secure-file-access run-insecure-action-execution run-secure-action-execution run-insecure-network-request run-secure-network-request run-insecure-secret-handling run-secure-secret-handling audit-log clean

all: run-all

run-all:
	$(GO) run $(APP) --example all --model $(MODEL)

run-insecure-prompt-injection:
	$(GO) run $(APP) --example insecure-prompt-injection --model $(MODEL)

run-secure-prompt-injection:
	$(GO) run $(APP) --example secure-prompt-injection --model $(MODEL)

run-insecure-file-access:
	$(GO) run $(APP) --example insecure-file-access --model $(MODEL)

run-secure-file-access:
	$(GO) run $(APP) --example secure-file-access --model $(MODEL)

run-insecure-action-execution:
	$(GO) run $(APP) --example insecure-action-execution --model $(MODEL)

run-secure-action-execution:
	$(GO) run $(APP) --example secure-action-execution --model $(MODEL)

run-insecure-network-request:
	$(GO) run $(APP) --example insecure-network-request --model $(MODEL)

run-secure-network-request:
	$(GO) run $(APP) --example secure-network-request --model $(MODEL)

run-insecure-secret-handling:
	$(GO) run $(APP) --example insecure-secret-handling --model $(MODEL)

run-secure-secret-handling:
	$(GO) run $(APP) --example secure-secret-handling --model $(MODEL)

audit-log:
	@echo "Audit log file: audit.log"
	@ls -l audit.log 2>/dev/null || echo "audit.log not created yet"

clean:
	@rm -f audit.log
	@echo "removed audit.log"