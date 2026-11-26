#!/usr/bin/env bash
# Read-only credential audit. Derives *potential* access from environment variable
# names, connectors/MCP servers and signed-in CLI tools. Never prints secret values
# and never uses a token from the environment to call an API.
have(){ command -v "$1" >/dev/null 2>&1; }
sec(){ printf '\n== %s\n' "$1"; }
try(){ # try <label> <cmd...>: run only if the tool exists, show first lines
  l="$1"; shift; sec "$l"
  if have "$1"; then "$@" 2>&1 | head -8; else echo "not installed"; fi
}

sec "Environment variables that look like credentials (names only)"
env | cut -d= -f1 | grep -iE 'token|secret|passw|credential|api_?key|access_?key|private_?key|auth|session' | sort

sec "Connectors and MCP servers (names only)"
python3 - <<'PY'
import json,os
h=os.path.expanduser("~")
def names(path,fn):
    p=os.path.join(h,path) if not path.startswith("/") else path
    if os.path.exists(p):
        try: print(path, "->", fn(json.load(open(p))))
        except Exception as e: print(path, "-> unreadable:", e)
mcp=lambda d:list((d.get("mcpServers") or {}))
names(".claude.json",mcp); names(".claude/settings.json",mcp)
names(".cursor/mcp.json",mcp); names(".pi/agent/mcp-auth.json",lambda d:list(d))
names(".pi/agent/auth.json",lambda d:{k:v.get("type") for k,v in d.items()})
names(os.path.join(os.getcwd(),".mcp.json"),mcp)
PY
if have "${ORCA_CLI_COMMAND:-orca}"; then sec "Orca connectors"; "${ORCA_CLI_COMMAND:-orca}" bot connectors 2>&1 | head -20; fi

sec "CLI tools: signed-in identity (read-only commands)"
try "gh"        gh auth status
try "glab"      glab auth status
try "gt"        gt auth
try "gcloud"    gcloud auth list
try "aws"       aws sts get-caller-identity
try "az"        az account show --query user -o tsv
try "kubectl"   kubectl config current-context
try "docker"    docker info --format '{{.Name}} {{.ServerVersion}}'
try "vault"     vault token lookup
try "terraform" terraform version
try "op"        op whoami
try "npm"       npm config get registry
try "heroku"    heroku auth:whoami
try "fly"       fly auth whoami
try "vercel"    vercel whoami
try "wrangler"  wrangler whoami

sec "Git and SSH"
git config --global --get credential.helper 2>/dev/null || echo "no git credential helper"
if ssh-add -l >/dev/null 2>&1; then ssh-add -l | awk '{print $3,$4}'; else echo "no SSH agent keys"; fi
exit 0
