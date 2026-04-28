# Security Guidance for AI Agent Workflows

This repository is intended to teach practical security failures and fixes for AI agent development in enterprise environments.

## Scope

Examples in this project focus on common risks when agents:

- accept user or model-generated prompts
- read files based on untrusted paths
- execute actions suggested by a model
- perform network requests based on agent output

## Threat model

The agent is assumed to run inside a trusted application boundary and may receive input from users, other services, or the model itself. The main threats are:

- prompt injection: attackers hide malicious instructions in prompts
- data exfiltration: insecure file or network access reveals secrets
- action abuse: the model suggests unsafe commands or operations
- SSRF / internal access: the model leads the agent to call internal endpoints

## Security controls demonstrated

### 1. Input validation for prompt content

- Treat all external prompt text as untrusted.
- Block obvious injection patterns and sensitive keywords.
- Avoid composing system prompts and user text into one raw string without validation.

### 2. Least privilege file access

- Normalize paths with `filepath.Clean`.
- Reject absolute paths.
- Use an allow list of known safe file names.
- Never allow user-generated path traversal to reach internal files.

### 3. Guarded action execution

- Do not execute raw model output as a command.
- Parse the desired action and validate it against a safe list.
- Disallow shell operators and suspicious argument patterns.
- Always limit the action to explicit, approved resources.

### 4. Safe network request handling

- Parse HTTP method and URL from model output.
- Allow only safe schemes (`http`, `https`) and approved hostnames.
- Reject requests to internal metadata, localhost, or private/internal IP addresses.
- Use a fixed service allow list instead of dynamic destination selection.

### 5. Secret governance and audit-safe logging

- Never embed secrets directly in prompts or audit logs.
- Use placeholders and key references instead of raw secret values.
- Read secrets from environment variables or secure secret stores, not hard-coded strings.
- Redact sensitive fields before logging any agent interaction.
- Treat logs as sensitive artifacts and avoid writing secrets to persistent storage.
- Simulate audit logging with safe, redacted events instead of raw prompt text.

## Practical learnings

These examples map to real mistakes developers make with AI agents:

- "We sent raw user input into the model context and it ignored our guardrails."
- "We allowed file paths from the model and ended up exposing config or secret files."
- "We executed shell commands suggested by the agent without any authorization checks."
- "We forwarded model-generated URLs directly to HTTP calls and created an SSRF risk."

## Best practices for enterprise AI agents

- Keep the agent's capabilities small and explicit.
- Separate trust boundaries: model output should not directly drive file, action, or network operations.
- Apply validation at each boundary.
- Log and monitor agent actions for auditing.
- Review new prompts and actions as part of security design.
- Prefer explicit allow lists over deny lists.

## Recommended checklist

- [ ] Validate prompt input before sending to the model.
- [ ] Reject prompt injection patterns and secrets in user text.
- [ ] Normalize and restrict file paths.
- [ ] Prevent command execution from raw model output.
- [ ] Enforce approved hosts and methods for network requests.
- [ ] Audit agent actions and guard all external interfaces.
