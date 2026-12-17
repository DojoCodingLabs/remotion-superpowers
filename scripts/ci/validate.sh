#!/usr/bin/env bash
# Remotion Superpowers — CI validation
# Runs the same checks as .github/workflows/validate.yml. Run it locally
# from anywhere in the repo before opening a PR:
#
#   bash scripts/ci/validate.sh
#
# Needs: jq, python3, shellcheck. `claude` is optional locally (the check is
# skipped with a warning if it's missing) and required in CI.
#
# Exit code: 0 if every check passes, 1 otherwise.

set -u

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT" || exit 1

FAILURES=0

section() { printf '\n== %s\n' "$1"; }
pass() { printf '  ok   %s\n' "$1"; }
fail() { printf '  FAIL %s\n' "$1"; FAILURES=$((FAILURES + 1)); }
warn() { printf '  warn %s\n' "$1"; }

# Markdown dirs that describe tools. commands/ may go away, so only scan what exists.
DOC_DIRS=()
for d in commands agents skills; do
  [ -d "$d" ] && DOC_DIRS+=("$d")
done

# --- 1. JSON files parse ---------------------------------------------------
section "JSON files parse"
JSON_COUNT=0
while IFS= read -r -d '' f; do
  JSON_COUNT=$((JSON_COUNT + 1))
  if err=$(jq empty "$f" 2>&1); then
    pass "$f"
  else
    fail "$f: $err"
  fi
done < <(find . \( -name node_modules -o -name .git \) -prune -o -type f -name '*.json' -print0)
[ "$JSON_COUNT" -gt 0 ] || fail "no JSON files found"

# --- 2. claude plugin validate ---------------------------------------------
section "claude plugin validate"
if command -v claude >/dev/null 2>&1; then
  if out=$(claude plugin validate . 2>&1); then
    pass "claude plugin validate ."
  else
    printf '%s\n' "$out"
    fail "claude plugin validate ."
  fi
elif [ -n "${CI:-}" ]; then
  fail "claude CLI not found (install with: npm install -g @anthropic-ai/claude-code)"
else
  warn "claude CLI not found, skipping (CI runs this check)"
fi

# --- 3. shellcheck ---------------------------------------------------------
section "shellcheck scripts/*.sh"
if command -v shellcheck >/dev/null 2>&1; then
  if shellcheck scripts/*.sh scripts/ci/*.sh; then
    pass "shellcheck"
  else
    fail "shellcheck"
  fi
else
  fail "shellcheck not found"
fi

# --- 4. Stale tool names ---------------------------------------------------
# Tool names the pinned MCP servers don't expose (or we've retired), removed models,
# and upstream docs that no longer exist (remotion-markup/voiceover.md).
# \b treats '_' as a word character, so generate_video_from_text doesn't match.
section "No stale MCP tool names in ${DOC_DIRS[*]:-(no doc dirs)}"
STALE_RE='generate_(tts|sfx)\b|\bgenerate_video\b|project_path|searchPhotos|searchVideos|downloadVideo|generate_subtitles|replicate_(run|create_prediction|get_prediction|output_url)|\b(photos_search|videos_search|photo_get|video_get)\b|pegasus1\.2|create-index|scribe_v2|eleven_text_to_sound_v2|elevenlabs-mcp|voiceover\.md|@remotion/captions/BasicCaptions|\b12 official|select all 12'
if [ "${#DOC_DIRS[@]}" -gt 0 ]; then
  if hits=$(grep -rnE --include='*.md' "$STALE_RE" "${DOC_DIRS[@]}"); then
    printf '%s\n' "$hits"
    fail "stale tool names found (see CHANGELOG 2.1.1 for the current names)"
  else
    pass "no stale tool names"
  fi
fi

# --- 5. SKILL.md frontmatter -----------------------------------------------
# Agent Skills standard: frontmatter with non-empty name and description,
# and name must equal the skill's directory name.
section "skills/*/SKILL.md frontmatter"
check_frontmatter() {
  python3 - "$1" "$2" <<'PY'
import re, sys

path, dirname = sys.argv[1], sys.argv[2]
lines = open(path, encoding="utf-8").read().splitlines()
if not lines or lines[0].strip() != "---":
    sys.exit("missing YAML frontmatter (first line must be ---)")
try:
    end = next(i for i in range(1, len(lines)) if lines[i].strip() == "---")
except StopIteration:
    sys.exit("frontmatter is not closed with ---")
fm = lines[1:end]

def value(key):
    for i, line in enumerate(fm):
        m = re.match(r"^%s:\s*(.*)$" % key, line)
        if not m:
            continue
        v = m.group(1).strip()
        if v in ("|", ">", "|-", ">-", "|+", ">+"):
            # Block scalar: take the following indented lines.
            body = []
            for nxt in fm[i + 1:]:
                if nxt and not nxt[0].isspace():
                    break
                body.append(nxt.strip())
            v = " ".join(b for b in body if b)
        if len(v) >= 2 and v[0] == v[-1] and v[0] in "'\"":
            v = v[1:-1]
        return v.strip()
    return None

errors = []
name = value("name")
desc = value("description")
if not name:
    errors.append("missing or empty 'name'")
elif name != dirname:
    errors.append("name '%s' does not match directory '%s'" % (name, dirname))
if not desc:
    errors.append("missing or empty 'description'")
if errors:
    sys.exit("; ".join(errors))
PY
}

SKILL_COUNT=0
for skill in skills/*/SKILL.md; do
  [ -e "$skill" ] || continue
  SKILL_COUNT=$((SKILL_COUNT + 1))
  dir=$(basename "$(dirname "$skill")")
  if err=$(check_frontmatter "$skill" "$dir" 2>&1); then
    pass "$skill"
  else
    fail "$skill: $err"
  fi
done
[ "$SKILL_COUNT" -gt 0 ] || fail "no skills/*/SKILL.md found"

# --- 6. Hook scripts -------------------------------------------------------
section "Hook scripts"

# check-mcp-server.sh, Claude Code (CLAUDE_PLUGIN_ROOT set): only the plugin option counts
stderr=$(echo '{}' | env -u CLAUDE_PLUGIN_OPTION_REPLICATE_API_TOKEN CLAUDE_PLUGIN_ROOT=. REPLICATE_API_TOKEN=x sh scripts/check-mcp-server.sh Replicate REPLICATE_API_TOKEN replicate_api_token 2>&1 >/dev/null)
code=$?
if [ "$code" -eq 2 ] && [ -n "$stderr" ]; then
  pass "check-mcp-server.sh blocks (exit 2 + stderr) in Claude Code when only the shell variable is set"
else
  fail "check-mcp-server.sh in Claude Code without the plugin option: expected exit 2 + stderr, got exit $code, stderr '${stderr}'"
fi

echo '{}' | env -u REPLICATE_API_TOKEN CLAUDE_PLUGIN_ROOT=. CLAUDE_PLUGIN_OPTION_REPLICATE_API_TOKEN=x sh scripts/check-mcp-server.sh Replicate REPLICATE_API_TOKEN replicate_api_token >/dev/null 2>&1
code=$?
if [ "$code" -eq 0 ]; then
  pass "check-mcp-server.sh approves in Claude Code when the plugin option is set"
else
  fail "check-mcp-server.sh in Claude Code with the plugin option: expected exit 0, got $code"
fi

# ...elsewhere, the environment variable counts
stderr=$(echo '{}' | env -u CLAUDE_PLUGIN_ROOT -u REPLICATE_API_TOKEN sh scripts/check-mcp-server.sh Replicate REPLICATE_API_TOKEN replicate_api_token 2>&1 >/dev/null)
code=$?
if [ "$code" -eq 2 ] && [ -n "$stderr" ]; then
  pass "check-mcp-server.sh blocks (exit 2 + stderr) outside Claude Code when REPLICATE_API_TOKEN is unset"
else
  fail "check-mcp-server.sh outside Claude Code without a key: expected exit 2 + stderr, got exit $code"
fi

echo '{}' | env -u CLAUDE_PLUGIN_ROOT REPLICATE_API_TOKEN=x sh scripts/check-mcp-server.sh Replicate REPLICATE_API_TOKEN replicate_api_token >/dev/null 2>&1
code=$?
if [ "$code" -eq 0 ]; then
  pass "check-mcp-server.sh approves outside Claude Code when REPLICATE_API_TOKEN is set"
else
  fail "check-mcp-server.sh outside Claude Code with REPLICATE_API_TOKEN=x: expected exit 0, got $code"
fi

# post-tool-note.sh emits valid hookSpecificOutput JSON after a remotion render
out=$(echo '{"tool_input":{"command":"npx remotion render A out.mp4"}}' | sh scripts/post-tool-note.sh captions-tip)
if printf '%s' "$out" | jq -e '.hookSpecificOutput.additionalContext | type == "string" and length > 0' >/dev/null 2>&1; then
  pass "post-tool-note.sh captions-tip emits hookSpecificOutput.additionalContext"
else
  fail "post-tool-note.sh captions-tip: expected JSON with hookSpecificOutput.additionalContext, got '${out}'"
fi

# --- 7. Cross-agent manifests stay in sync ---------------------------------
# Claude Code, Codex and Gemini CLI each have a manifest; versions must match.
# Claude Code runs the servers declared inline in .claude-plugin/plugin.json
# (keys from userConfig, stored in the keychain); Codex reads .mcp.json
# (keys from env_vars); Gemini reads gemini-extension.json (keys from settings).
# All three must run the same servers with the same command and args.
section "Cross-agent manifests in sync"
if err=$(python3 - <<'PY' 2>&1
import json, re, sys
claude = json.load(open(".claude-plugin/plugin.json"))
market = json.load(open(".claude-plugin/marketplace.json"))
codex = json.load(open(".codex-plugin/plugin.json"))
gemini = json.load(open("gemini-extension.json"))
mcp = json.load(open(".mcp.json"))["mcpServers"]
errors = []
versions = {
    ".claude-plugin/plugin.json": claude["version"],
    ".claude-plugin/marketplace.json": market["version"],
    ".claude-plugin/marketplace.json plugins[0]": market["plugins"][0]["version"],
    ".codex-plugin/plugin.json": codex["version"],
    "gemini-extension.json": gemini["version"],
}
if len(set(versions.values())) != 1:
    errors.append("versions differ: " + ", ".join("%s=%s" % kv for kv in versions.items()))

inline = claude.get("mcpServers", {})
gem = gemini.get("mcpServers", {})
for label, other in ((".claude-plugin/plugin.json mcpServers", inline), ("gemini-extension.json", gem)):
    if set(other) != set(mcp):
        errors.append("%s servers %s != .mcp.json servers %s" % (label, sorted(other), sorted(mcp)))
    for name in set(other) & set(mcp):
        if (other[name]["command"], other[name]["args"]) != (mcp[name]["command"], mcp[name]["args"]):
            errors.append("%s: command/args differ between %s and .mcp.json" % (name, label))

# Each Claude server passes exactly the env var Codex forwards, from a declared sensitive userConfig option.
options = claude.get("userConfig", {})
for name in set(inline) & set(mcp):
    env = inline[name].get("env", {})
    if set(env) != set(mcp[name].get("env_vars", [])):
        errors.append("%s: plugin.json env %s != .mcp.json env_vars %s" % (name, sorted(env), mcp[name].get("env_vars", [])))
    for var, value in env.items():
        m = re.fullmatch(r"\$\{user_config\.(\w+)\}", value)
        if not m:
            errors.append("%s: env %s must be a ${user_config.KEY} reference, got %r" % (name, var, value))
        elif not options.get(m.group(1), {}).get("sensitive"):
            errors.append("%s: userConfig option %s is missing or not sensitive" % (name, m.group(1)))

# Gemini asks for every key the servers need, plus ELEVENLABS_API_KEY and
# IMAGINE_API_KEY for the scripts that read them.
gem_keys = {s["envVar"] for s in gemini.get("settings", [])}
mcp_keys = {k for s in mcp.values() for k in s.get("env_vars", [])} | {"ELEVENLABS_API_KEY", "IMAGINE_API_KEY"}
if gem_keys != mcp_keys:
    errors.append("gemini settings envVars %s != .mcp.json env_vars + script keys %s" % (sorted(gem_keys), sorted(mcp_keys)))

# Codex directory limits.
iface = codex.get("interface", {})
for field in ("displayName", "shortDescription"):
    if len(iface.get(field, "")) > 30:
        errors.append(".codex-plugin/plugin.json interface.%s is over 30 characters" % field)
if errors:
    sys.exit("; ".join(errors))
PY
); then
  pass "versions match; Claude, Codex and Gemini run the same servers with matching keys"
else
  fail "$err"
fi

# --- 8. Remotion API drift guard ---------------------------------------------
# Remotion's official skills are the source of truth for markup. Fail on APIs
# they've replaced, so our docs can't drift back.
section "No outdated Remotion APIs in ${DOC_DIRS[*]:-(no doc dirs)}"
DRIFT_RE='OffthreadVideo|startFrom=|endAt=|@remotion/light-leaks|npm run dev|localhost:3000|Math\.random|getAudioDurationInSeconds|import \{[^}]*\b(Audio|Video)\b[^}]*\} from "remotion"'
if [ "${#DOC_DIRS[@]}" -gt 0 ]; then
  if hits=$(grep -rnE --include='*.md' "$DRIFT_RE" "${DOC_DIRS[@]}"); then
    printf '%s\n' "$hits"
    fail "outdated Remotion APIs found (see the official remotion-markup skill for the current ones)"
  else
    pass "no outdated Remotion APIs"
  fi
fi

# --- Summary ---------------------------------------------------------------
echo ""
if [ "$FAILURES" -eq 0 ]; then
  echo "All checks passed."
  exit 0
fi
echo "$FAILURES check(s) failed."
exit 1
