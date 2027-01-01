---
name: setup-guide
description: Knowledge for helping users set up the Remotion Superpowers plugin. Covers API key acquisition, dependency installation, Remotion's official Agent Skills (a required companion), and MCP server troubleshooting. Use when running /setup or when a user has issues with MCP connections.
---

# Setup Guide for Remotion Superpowers

This skill contains knowledge for helping users set up the plugin and troubleshoot issues. The step-by-step wizard is the `setup` skill; keep advice here consistent with it.

## Required companion: Remotion's official Agent Skills

Remotion Superpowers layers on top of Remotion's 14 official skills (`remotion-best-practices`, `remotion-captions`, `remotion-create`, `remotion-docs`, `remotion-elements`, `remotion-interactivity`, `remotion-license`, `remotion-maps`, `remotion-markup`, `remotion-multimedia`, `remotion-render`, `remotion-saas`, `remotion-studio`, `remotion-upgrade`). This plugin owns media generation; the official skills own markup, scaffolding, preview, captions and rendering.

- **Install:** `npx remotion skills add` inside a Remotion project (recommended). Fallback: `npx skills add remotion-dev/skills` (detects the installed agents and installs to each; select all 14 if asked). Docs: https://www.remotion.dev/docs/agents/skills
- **Update:** `npx remotion upgrade` from the project (also updates project-local skills), or `npx skills update <the 14 names> --yes` when `@remotion/cli` isn't installed
- **New project:** scaffold as official `remotion-create` says: inspect the folder first, then `npx create-video@latest --yes --blank --no-tailwind --skills` (`.` for an empty folder, or a subfolder name). `create-video` installs dependencies itself, and `--skills` installs the official skills without a prompt. Don't recommend Tailwind unless the user asks.
- **Launch directory:** start the agent from the Remotion project root (the optional remotion-media server writes to `public/` of the directory the agent was launched from).

## Provider skills this plugin builds on

- **ElevenLabs** (voice, SFX, music, transcription): `npx skills add elevenlabs/skills`. Generation runs through its SDK with `ELEVENLABS_API_KEY` (environment variable or the project's `.env`). No Python or `uv` is needed.
- **Replicate** (default for AI images and clips): the bundled local `replicate-mcp` server with the Replicate API token. No extra skills are required; the `remotion-production` rules cover the workflow. If `npx skills add replicate/skills` works again (offline as of Dec 2026), those skills add detail.
- **TwelveLabs** has no Agent Skills; point to https://docs.twelvelabs.io.

## Bundled MCP servers and keys

The plugin bundles `TwelveLabs`, `Pexels` and `Replicate`. In Claude Code their keys are plugin options stored in the system keychain (change them via `/plugin` → Installed → remotion-superpowers → **Configure options**); shell variables aren't read for them. In Codex and Gemini CLI they're the `TWELVELABS_API_KEY`, `PEXELS_API_KEY` and `REPLICATE_API_TOKEN` environment variables (Gemini prompts on install). `ELEVENLABS_API_KEY` is always an environment variable or `.env` entry.

## Optional add-ons (not bundled)

Official servers from other providers that pair well with Remotion videos. Mention them only if the user asks for more models:
- **fal**: hosted MCP server with hundreds of image and video models (`https://mcp.fal.ai/mcp`), skills in `fal-ai-community/skills`
- **Runway**: `runwayml/skills` with a hosted MCP server; also in Anthropic's official marketplace as `runway-api`
- **Kling**: `klingai-tech/claude-plugin` (OAuth MCP at `https://kling.ai/mcp/plugin`; in China, `klingai-tech/claude-plugin-cn`). Uses paid Kling credits; this plugin isn't affiliated with Kling.
- **ElevenLabs hosted MCP**: `https://api.elevenlabs.io/v1/mcp` (browser OAuth sign-in) for interactive one-offs; the user adds it themselves
- **KIE via remotion-media**: cheap image, clip and audio drafts. Unmaintained since Feb 2026 with an open security report; never use its subtitles tool, and use its audio for drafts only. Add it with `claude mcp add remotion-media -e KIE_API_KEY=your_key -- npx -y remotion-media-mcp@1.2.2` (Codex: `codex mcp add remotion-media --env KIE_API_KEY=your_key -- npx -y remotion-media-mcp@1.2.2`; Gemini CLI: `gemini mcp add remotion-media npx -y remotion-media-mcp@1.2.2 -e KIE_API_KEY=your_key`). Details in `rules/api-keys-setup.md`.
- **Google Gemini**: official `google-gemini/gemini-skills` for Veo and Imagen via the Gemini API
- **MartLLM**: hosted MCP server for images, clips, music, sound effects and voiceovers (OAuth at `https://api.martllm.com/mcp/connect`, or `https://api.martllm.com/mcp` with `Authorization: Bearer <key>`); `quote` prices a request first, and `mix_sound` (free) mixes audio under a finished MP4. Uses prepaid MartLLM credit.
- **Codex users:** OpenAI's official Remotion plugin covers Remotion markup; this plugin adds the media on top.

## Rule Files

- `rules/api-keys-setup.md` — Detailed instructions for obtaining each API key, signup URLs, free tiers, and pricing info
