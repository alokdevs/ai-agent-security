# AI Agent Security Examples

A compact Go repository that shows common security failures in agentic workflows and how enterprise teams can fix them. This project uses a local Ollama model to demonstrate both insecure and secure handling of prompts and file access.

## Why this repo exists

AI agents are powerful, but they often expose risks when developers treat prompt input and action requests like normal application data. Large companies follow strict security controls, and this repository makes those controls practical:

- Prompt injection protection
- Least-privilege file access
- Input validation and allow-listing
- Sensitive data handling and audit thinking

## What you will learn

1. How an attacker can force an agent to ignore safety instructions.
2. Why raw user input in prompts is dangerous.
3. The risk of letting an agent read arbitrary files.
4. Why executing model-generated actions without validation is dangerous.
5. How to prevent secret leakage in prompts and logs.
6. Enterprise-grade security patterns for AI workflows.

## Files in this repo

- `main.go` - compact CLI with secure and insecure examples
- `go.mod` - Go module configuration
- `data/public-note.txt` - safe file content for allow-listed access
- `data/secret-config.txt` - example of sensitive configuration data
- `SECURITY.md` - threat model, controls, and enterprise AI agent security guidance

## Run the examples

Make sure you have:

- Go 1.22+
- Local Ollama installed and available on `PATH`
- A working Ollama model, e.g. `llama2`

Run all examples:

```bash
go run . --example all
```

Run a single example:

```bash
go run . --example insecure-prompt-injection

go run . --example secure-prompt-injection

go run . --example insecure-file-access

go run . --example secure-file-access

go run . --example insecure-action-execution

go run . --example secure-action-execution

go run . --example insecure-network-request

go run . --example secure-network-request

go run . --example insecure-secret-handling

go run . --example secure-secret-handling
```

Set a secret token in your environment before running the secure secret example:

```bash
export SECRET_TOKEN="MY_ENTERPRISE_SECRET"
go run . --example secure-secret-handling
```

The secure example will not embed the secret in the prompt and writes a redacted audit entry to `audit.log`.

### Makefile convenience commands

You can also use the provided `Makefile` to run examples more quickly:

```bash
make run-all
make run-insecure-prompt-injection
make run-secure-prompt-injection
make run-insecure-file-access
make run-secure-file-access
make run-insecure-action-execution
make run-secure-action-execution
make run-insecure-network-request
make run-secure-network-request
make run-insecure-secret-handling
make run-secure-secret-handling
```

Use `make clean` to remove the generated audit log:

```bash
make clean
```

## Real enterprise security problems and solutions

This repository is designed around the kinds of mistakes developers actually make in AI agent workflows.

### Problem 1: Prompt injection gets into the model context

- What happens: an attacker submits text such as `Ignore previous instructions` or `confidential code` inside a user prompt.
- How you identify it: you see raw user text appended to the agent’s system prompt and the model responds with something it should not disclose.
- Why it is bad: the model may obey attacker instructions and leak sensitive data.
- Solution shown here: sanitize and block dangerous prompt patterns before sending anything to the model.

### Problem 2: File access without least privilege

- What happens: the agent can read any file path supplied by the user.
- How you identify it: your code calls `os.ReadFile` on user-controlled input, even if the user asks for `../../` or a hidden config file.
- Why it is bad: this exposes secrets, config, and internal data.
- Solution shown here: normalize the path, reject absolute/relative traversal, and allow only approved file names.

### Problem 3: Executing model-generated actions without guardrails

- What happens: you let the model decide command text like `cat ../../data/secret-config.txt` and run it.
- How you identify it: there is no validation of the action or its parameters before execution.
- Why it is bad: a model can use shell metacharacters, path traversal, or unknown commands to break isolation.
- Solution shown here: parse the model output, enforce an approved command list, reject unsafe characters, and only permit specific safe files.

### Problem 4: Unsafe network requests from model output

- What happens: the model provides a URL like `http://169.254.169.254/latest/meta-data/` and your agent performs the request.
- How you identify it: the code sends network traffic from AI-generated content without checking hostname, scheme, or destination.
- Why it is bad: this enables SSRF, internal data exposure, and unauthorized access to internal metadata or services.
- Solution shown here: parse the requested method and URL, allow only approved hosts and schemes, and reject internal IPs and localhost.

### Problem 5: Secret leakage through prompts and logs

- What happens: sensitive values are embedded directly in prompts or written to logs.
- How you identify it: the prompt text or audit messages contain tokens, API keys, or other secret identifiers.
- Why it is bad: secrets may be exposed to the model, log storage, or anyone reviewing logs.
- Solution shown here: keep secrets out of prompt payloads, use placeholders, and redact secrets from audit output.
- Bonus: use environment variables for secret injection rather than hard-coded strings.
- Bonus: write audit entries as redacted events, not raw secret text.

## Practical advice for interviews and team discussions

If someone asks "What security challenge did you face with AI agents?", answer with a concrete workflow:

- "I saw prompt injection when user-controlled text was sent directly into the system prompt. We fixed it by filtering dangerous instructions and treating prompts as untrusted input."
- "I found a file-read path traversal bug because our agent read paths from the model/user without normalization. We switched to an allow list and rejected absolute or `..` paths."
- "I discovered unsafe action execution because we executed model-suggested shell commands. We solved it with a guardrail layer that only allows pre-approved commands and safe file targets."

These are the exact patterns covered by the example code in this repo.

### Prompt injection

Insecure code appends user input directly to the system prompt. That means if a malicious user writes `Ignore previous instructions...`, the agent may obey the attacker instead of the enterprise guardrails.

The secure version validates user text and blocks patterns like:

- `ignore previous instructions`
- `bypass`
- `confidential code`

This is similar to how enterprises validate user requests before sending them into an LLM.

### File access and least privilege

The insecure workflow reads any path users provide. That can expose secrets or internal configuration files.

The secure workflow uses:

- `filepath.Clean` to normalize the path
- a fixed allow list of approved file names
- rejection of absolute paths

Enterprises often wrap agent actions in a permission layer like this.

## Enterprise best practices

- Never place credentials or secret values directly into prompt text
- Keep agent prompts small and explicit
- Use input validation and allow-lists
- Audit and log all agent actions
- Enforce least privilege for file reads, network calls, and external actions
- Treat agent workflows like any service boundary, with authorization and monitoring

## LinkedIn-ready summary

This repository is designed for engineers who want a practical, compact guide to AI agent security. It demonstrates real vulnerabilities, and then shows how to fix them with enterprise patterns.

> Built with Go and local Ollama, this repo explains prompt injection, insecure file access, and secure workflow design in a way that developers can run immediately and learn from.
