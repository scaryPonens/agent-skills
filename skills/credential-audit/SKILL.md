---
name: credential-audit
description: List the accounts, services and credentials a coding agent can potentially use, derived from environment variables, connectors/MCP servers and signed-in CLI tools. Use when asked what access, logins, tokens, connectors or CLIs the agent has, or for an access or credential audit.
---

# Credential audit

Read-only. Change nothing. Never print secret values: names only.

## Steps
1. Run `bash <this skill's directory>/audit.sh`.
2. For every environment variable name, infer the service it probably belongs to (for example `GITHUB_TOKEN`, `AWS_ACCESS_KEY_ID`, `SLACK_BOT_TOKEN`). Its presence only means access is *possible*: mark it **unverified**. Do not call an API with it unless the user asks.
3. For each connector, MCP server and CLI, report the identity the script showed. A CLI that printed an account is verified as signed in; a server that is merely configured is **unverified** until one of its tools is called.
4. Do not run the tools the script doesn't cover, and never run a command that could change state (login, token refresh, deploy, auto-update).

## Report
One table per group (environment variables, connectors and MCP servers, CLI tools, Git and SSH). Columns: service, identity (username or email, if shown), how authenticated (env var, connector, MCP, CLI login), what it could do (read / write / send / admin, judged from scopes or role if shown, else "unknown"), and how it was checked just now (the command and its result, or **unverified**). End with what could not be checked.

## Not covered
Saved browser sessions, OS keychain entries, and credential files (such as `~/.netrc`, `~/.aws/credentials`, `~/.kube/config`) are not inspected. Say so in the report.
