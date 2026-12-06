---
name: setup
description: First-run setup wizard for Remotion Superpowers. Checks dependencies, scaffolds a Remotion project if needed, installs and updates Remotion's 14 official Agent Skills (a required companion), walks through API key configuration, and verifies MCP server connections.
---

# Remotion Superpowers — Setup Wizard

You are running the setup wizard for the Remotion Superpowers plugin. Follow these steps carefully and guide the user through each one.

## Step 1: Check System Dependencies

Run these checks and report results:

```bash
node --version
npm --version
```

**Required:**
- Node.js 22.18 or newer (needed for Remotion and MCP servers)
- npm (comes with Node.js)

Nothing else is needed: no Python or `uv`. Captions use the official `remotion-captions` flow (local Whisper), or ElevenLabs Scribe when that isn't an option.

Report each as ✓ or ✗ with version.

## Step 2: Check Remotion Project

Check if the current directory already has a Remotion project (a `remotion` dependency in `package.json`, usually with a `remotion.config.ts`).

**If YES:** Tell the user their Remotion project was detected.

**If NO:** Ask the user if they want to create one here or move to an existing project. To create one, scaffold it exactly as the official `remotion-create` skill says:
1. Inspect the current folder first, including hidden files (`ls -la`). Files such as `.env` or `.git` count as meaningful contents; only OS metadata such as `.DS_Store` is disposable.
2. Empty folder (or only disposable metadata, removed first):
   ```bash
   npx create-video@latest --yes --blank --no-tailwind --skills .
   ```
3. Folder with meaningful contents: scaffold into a subfolder and move into it:
   ```bash
   npx create-video@latest --yes --blank --no-tailwind --skills my-video
   cd my-video
   ```

`create-video` installs the dependencies itself (no separate `npm i`), and `--skills` installs Remotion's official Agent Skills without a prompt, so Step 3 is just a check. Don't add TailwindCSS unless the user asks for it; the official skills scaffold without it.

Do NOT proceed until the user is in a Remotion project directory. If you moved into a new folder, restart the agent from there so it works from the project root (the optional remotion-media server also writes to `public/` of the directory the agent was launched from).

## Step 3: Install Remotion's Official Agent Skills (required)

Remotion Superpowers layers on top of Remotion's official Agent Skills. They're a **required companion**: this plugin generates and sources the media, and the official skills own Remotion markup, scaffolding, preview, captions and rendering. Without them the workflows have no Remotion API guidance.

Check that all 14 are installed (for example in `.claude/skills/`, `.agents/skills/`, `.codex/skills/` or `.gemini/skills/`):

`remotion-best-practices`, `remotion-captions`, `remotion-create`, `remotion-docs`, `remotion-elements`, `remotion-interactivity`, `remotion-license`, `remotion-maps`, `remotion-markup`, `remotion-multimedia`, `remotion-render`, `remotion-saas`, `remotion-studio`, `remotion-upgrade`

**If any are missing**, run this inside the Remotion project:
```bash
npx remotion skills add
```

If that doesn't work (for example, no `@remotion/cli` installed yet), use the fallback:
```bash
npx skills add remotion-dev/skills
```

`npx skills` detects the installed agents (Claude Code, Codex, Gemini CLI, Cursor, Copilot…) and installs to each. If it asks which skills to install, select all 14. Official docs: https://www.remotion.dev/docs/agents/skills

**Keep them current.** Remotion ships often, and the skills change with each release. From the project, run:
```bash
npx remotion upgrade
```
This upgrades Remotion and its packages and also updates the project-local Remotion skills (official `remotion-upgrade`). If `@remotion/cli` isn't installed locally, update the skills directly:
```bash
npx skills update remotion-best-practices remotion-captions remotion-create remotion-docs remotion-elements remotion-interactivity remotion-license remotion-maps remotion-markup remotion-multimedia remotion-render remotion-saas remotion-studio remotion-upgrade --yes
```

**Also install the ElevenLabs skills** this plugin builds on:
```bash
npx skills add elevenlabs/skills   # voice, sound effects, music, transcription
```

Replicate needs no extra skills: the `remotion-production` rules cover search, schema, prediction and download. If `npx skills add replicate/skills` works again (the repo was offline as of Dec 2026), those skills add detail, but they're optional.

Tell the user: "Remotion's official skills are installed. Your agent now knows Remotion's current APIs, preview, captions and rendering; Remotion Superpowers adds media generation on top."

## Step 4: Configure API Keys

ElevenLabs (audio) and Replicate (AI images and clips) are the core. TwelveLabs (footage analysis and AI review) and Pexels (stock footage) are optional features; it's OK to skip them.

Where the keys live depends on the agent:

- **Claude Code:** the plugin asks for `TwelveLabs API key`, `Pexels API key` and `Replicate API token` when it's enabled and stores them in the system keychain. To add or change one later: `/plugin` → Installed → remotion-superpowers → **Configure options**. Claude Code doesn't read shell environment variables for these three.
- **Codex:** export `TWELVELABS_API_KEY`, `PEXELS_API_KEY` and `REPLICATE_API_TOKEN` in the shell you start Codex from (add them to `~/.zshrc` or `~/.bashrc` to persist).
- **Gemini CLI:** extensions don't inherit the shell environment. The keys are prompted for when the extension is installed; to change one later, run `gemini extensions config remotion-superpowers "Replicate API token"` (or the matching setting name).
- **`ELEVENLABS_API_KEY`, every agent:** an environment variable or a line in the project's `.env`, because the project's audio script reads it. It isn't one of the plugin's configured options.

For each key, explain what the service provides, give the signup URL, and tell the user where to put it (above). Ask them to confirm before moving to the next one.

### 4a. ElevenLabs API Key (REQUIRED: voice, sound effects, music)
- **What:** Voiceovers, sound effects and music (Eleven Music, cleared for commercial use on paid plans), plus transcription for word-level captions when local Whisper isn't an option. Generated through the official ElevenLabs skills.
- **Signup:** https://elevenlabs.io (free tier available; a paid plan is needed for commercial music). Or run `npx -y @elevenlabs/cli@latest onboard init`, which signs in and stores a key for the project.
- **Variable:** `ELEVENLABS_API_KEY`
- **Command:** `export ELEVENLABS_API_KEY=your-key-here`, or add `ELEVENLABS_API_KEY=your-key-here` to the project's `.env` (keep `.env` out of git)
- **Persistence:** `echo 'export ELEVENLABS_API_KEY=your-key-here' >> ~/.zshrc`

### 4b. Replicate API Token (REQUIRED: AI images and clips)
- **What:** The default path for AI images and video clips (Nano Banana Pro, FLUX.2, Veo 3.1, Kling, Seedance, Wan and more) through the bundled `Replicate` MCP server.
- **Signup:** https://replicate.com (create an account, get an API token)
- **Claude Code:** `Replicate API token` in Configure options
- **Codex:** `export REPLICATE_API_TOKEN=your-token-here` (persist it in `~/.zshrc`)
- **Gemini CLI:** the `Replicate API token` setting (prompted on install)

### 4c. TwelveLabs API Key (OPTIONAL: video understanding and AI review)
- **What:** Lets your agent watch video: analyse footage, find moments, and review your rendered video with actionable fixes. Needed for `/analyze-footage` and `/review-video`.
- **Signup:** https://www.twelvelabs.io (free tier available)
- **Claude Code:** `TwelveLabs API key` in Configure options
- **Codex:** `export TWELVELABS_API_KEY=your-key-here` (persist it in `~/.zshrc`)
- **Gemini CLI:** the `TwelveLabs API key` setting (prompted on install)

### 4d. Pexels API Key (OPTIONAL: free stock footage)
- **What:** Free stock photos and videos. Search by keyword and download HD/4K clips into your project. Needed for `/find-footage`.
- **Signup:** https://www.pexels.com/api/ (free, instant)
- **Claude Code:** `Pexels API key` in Configure options
- **Codex:** `export PEXELS_API_KEY=your-key-here` (persist it in `~/.zshrc`)
- **Gemini CLI:** the `Pexels API key` setting (prompted on install)

### 4e. KIE API Key (OPTIONAL add-on: cheap drafts)
Only if the user wants the optional `remotion-media` server (KIE.ai) for cheap image, clip and audio drafts. It isn't bundled anymore: it has been unmaintained since Feb 2026 and has an open security report. Never use its subtitles tool, and use its audio for drafts only. Signup: https://kie.ai. To add it:
- **Claude Code:** `claude mcp add remotion-media -e KIE_API_KEY=your_key -- npx -y remotion-media-mcp@1.2.2`
- **Codex:** `codex mcp add remotion-media --env KIE_API_KEY=your_key -- npx -y remotion-media-mcp@1.2.2`
- **Gemini CLI:** `gemini mcp add remotion-media npx -y remotion-media-mcp@1.2.2 -e KIE_API_KEY=your_key`

## Step 5: Reload Shell & Verify

If the user exported variables, tell them to reload their shell (`source ~/.zshrc`) and restart the agent.

Then verify the environment variables that apply:
```bash
echo "ELEVENLABS_API_KEY: ${ELEVENLABS_API_KEY:+SET}"
grep -q '^ELEVENLABS_API_KEY=' .env 2>/dev/null && echo "ELEVENLABS_API_KEY: SET in .env"
# Codex only (Claude Code keeps these in the keychain; Gemini CLI in its extension settings):
echo "REPLICATE_API_TOKEN: ${REPLICATE_API_TOKEN:+SET}"
echo "TWELVELABS_API_KEY: ${TWELVELABS_API_KEY:+SET}"
echo "PEXELS_API_KEY: ${PEXELS_API_KEY:+SET}"
```

## Step 6: Verify MCP Connections

Tell the user to check MCP server status:
```
/mcp
```

The bundled servers are `TwelveLabs`, `Pexels` and `Replicate` (plus `remotion-media` if they added it). Servers whose key was skipped won't connect; that's expected. If one fails:
- **Claude Code:** check the key in `/plugin` → Installed → remotion-superpowers → Configure options
- **Codex:** check the environment variable is set in the shell Codex started from
- **Gemini CLI:** re-enter it with `gemini extensions config remotion-superpowers "<setting name>"`
- Ensure Node.js 22.18 or newer is installed (all servers run with `npx`)
- Try restarting your agent (Claude Code, Codex, Gemini CLI…)

## Step 7: Setup Complete

Print a summary:

```
🎬 Remotion Superpowers — Setup Complete!

✓ Dependencies verified
✓ Remotion project detected
✓ Remotion official skills installed (14)
✓ API keys configured
✓ MCP servers connected

🎬 Production Commands:
  /create-video      — Full video production from a prompt
  /create-short      — Short-form vertical video (TikTok/Reels/Shorts)

🎨 Asset Commands:
  /find-footage      — Search & download stock footage from Pexels
  /generate-image    — Generate AI images for your video
  /generate-clip     — Generate AI video clips

🔊 Audio Commands:
  /add-voiceover     — Generate and add narration
  /add-music         — Generate and add background music
  /transcribe        — Transcribe audio/video to text

✨ Enhancement Commands:
  /add-captions      — TikTok-style animated captions
  /add-transitions   — Professional scene transitions

👁️ Analysis Commands:
  /analyze-footage   — Analyze existing video files with AI vision
  /review-video      — AI feedback loop (renders frames and the video for review)

Keep Remotion and its skills current: npx remotion upgrade

Try it: "Create a 30-second product demo video for a todo app"
```
