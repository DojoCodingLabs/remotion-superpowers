#!/bin/sh
# Remotion Superpowers — pre-tool API key check
# Runs before a bundled MCP server's tools and blocks with a clear message
# when the server has no key, instead of letting the call fail with a 401.
#
# Usage: sh scripts/check-mcp-server.sh <server-name> <ENV_VAR> <user_config_key>
# Receives hook JSON on stdin (unused).
#
# Where the key comes from:
#   Claude Code (CLAUDE_PLUGIN_ROOT set) — only the plugin's userConfig option
#                 (keychain), exported to hooks as CLAUDE_PLUGIN_OPTION_<KEY>.
#   Other agents that run the hook — the environment variable itself.
#
# Exit codes: 0 = approve, 2 = block (stderr is shown to the agent).

SERVER_NAME="${1:-unknown}"
ENV_VAR="${2:-UNKNOWN_KEY}"
OPTION_KEY="${3:-}"

cat > /dev/null 2>&1

# In Claude Code the server gets its key only from the plugin option, so a key
# left in the shell doesn't count there: check the option alone.
if [ -n "${CLAUDE_PLUGIN_ROOT:-}" ] && [ -n "$OPTION_KEY" ]; then
  OPTION_VAR="CLAUDE_PLUGIN_OPTION_$(printf '%s' "$OPTION_KEY" | tr '[:lower:]' '[:upper:]')"
  VALUE=$(printenv "$OPTION_VAR" 2>/dev/null)
else
  VALUE=$(printenv "$ENV_VAR" 2>/dev/null)
fi

if [ -n "$VALUE" ]; then
  exit 0
fi

{
  echo "The $SERVER_NAME MCP server has no API key, so this call would fail."
  echo "Claude Code: open /plugin, go to Installed > remotion-superpowers > Configure options, and add it."
  echo "Codex or Gemini CLI: set $ENV_VAR in your environment and restart the agent."
  echo "Run /setup for help getting a key."
} >&2
exit 2
