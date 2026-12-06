#!/bin/bash
# Remotion Superpowers — Setup Check
# Validates that all dependencies and API keys are configured.

set -o pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo ""
echo "🎬 Remotion Superpowers — Setup Check"
echo "======================================"
echo ""

ERRORS=0
WARNINGS=0

# --- Dependencies ---
echo "📦 Dependencies"
echo ""

# Node.js
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    NODE_MAJOR=$(echo "$NODE_VERSION" | sed 's/v//' | cut -d. -f1)
    if [ "$NODE_MAJOR" -ge 22 ]; then
        echo -e "  ${GREEN}✓${NC} Node.js $NODE_VERSION"
    else
        echo -e "  ${RED}✗${NC} Node.js $NODE_VERSION (need >= 22.18)"
        ERRORS=$((ERRORS + 1))
    fi
else
    echo -e "  ${RED}✗${NC} Node.js not found"
    ERRORS=$((ERRORS + 1))
fi

# npm
if command -v npm &> /dev/null; then
    echo -e "  ${GREEN}✓${NC} npm $(npm --version)"
else
    echo -e "  ${RED}✗${NC} npm not found"
    ERRORS=$((ERRORS + 1))
fi

echo ""

# --- Remotion Project ---
echo "🎥 Remotion Project"
echo ""

if [ -f "remotion.config.ts" ] || [ -f "remotion.config.js" ]; then
    echo -e "  ${GREEN}✓${NC} Remotion project detected"
else
    echo -e "  ${YELLOW}⚠${NC} No Remotion project in current directory"
    echo "     Run: npx create-video@latest"
    WARNINGS=$((WARNINGS + 1))
fi

# Remotion Skills (installed per agent: .claude, .agents, .codex or .gemini)
SKILLS_FOUND=""
for d in .claude/skills .agents/skills .codex/skills .gemini/skills; do
    [ -d "$d/remotion-best-practices" ] && SKILLS_FOUND="$d"
done
if [ -n "$SKILLS_FOUND" ]; then
    echo -e "  ${GREEN}✓${NC} Remotion skills installed ($SKILLS_FOUND)"
else
    echo -e "  ${YELLOW}⚠${NC} Remotion skills not installed"
    echo "     Run: npx remotion skills add   (or: npx skills add remotion-dev/skills)"
    WARNINGS=$((WARNINGS + 1))
fi

echo ""

# --- API Keys ---
echo "🔑 API Keys"
echo ""

# ElevenLabs (voice, SFX, music) — read by the audio script, so it lives in
# the environment or the project's .env in every agent
if [ -n "$ELEVENLABS_API_KEY" ] || grep -qs '^ELEVENLABS_API_KEY=.' .env; then
    echo -e "  ${GREEN}✓${NC} ELEVENLABS_API_KEY is set (environment or .env)"
else
    echo -e "  ${RED}✗${NC} ELEVENLABS_API_KEY not set (voiceover, sound effects, music)"
    echo "     Signup: https://elevenlabs.io"
    ERRORS=$((ERRORS + 1))
fi

# Keys for the bundled MCP servers. In Claude Code the plugin stores these in
# the keychain (/plugin > Installed > remotion-superpowers > Configure options),
# so they won't show up here; Codex and Gemini CLI read them from the environment.
echo "  MCP server keys (Claude Code keeps these in the plugin's options, not the shell):"

# Replicate (images, clips)
if [ -n "$REPLICATE_API_TOKEN" ]; then
    echo -e "  ${GREEN}✓${NC} REPLICATE_API_TOKEN is set"
else
    echo -e "  ${YELLOW}⚠${NC} REPLICATE_API_TOKEN not in the environment (AI images and video clips)"
    echo "     Get one: https://replicate.com/account/api-tokens"
    WARNINGS=$((WARNINGS + 1))
fi

# TwelveLabs
if [ -n "$TWELVELABS_API_KEY" ]; then
    echo -e "  ${GREEN}✓${NC} TWELVELABS_API_KEY is set"
else
    echo -e "  ${YELLOW}⚠${NC} TWELVELABS_API_KEY not in the environment (optional: video analysis and review)"
    echo "     Signup: https://www.twelvelabs.io"
    WARNINGS=$((WARNINGS + 1))
fi

# Pexels
if [ -n "$PEXELS_API_KEY" ]; then
    echo -e "  ${GREEN}✓${NC} PEXELS_API_KEY is set"
else
    echo -e "  ${YELLOW}⚠${NC} PEXELS_API_KEY not in the environment (optional: free stock footage)"
    echo "     Signup: https://www.pexels.com/api/ (free)"
    WARNINGS=$((WARNINGS + 1))
fi

echo ""

# --- Summary ---
echo "======================================"
if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed! Ready to create videos.${NC}"
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}⚠ $WARNINGS warning(s) — some features may be limited.${NC}"
else
    echo -e "${RED}✗ $ERRORS error(s), $WARNINGS warning(s) — fix errors before proceeding.${NC}"
fi
echo ""

exit $ERRORS
