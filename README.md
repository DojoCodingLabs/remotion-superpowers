<p align="center">
  <a href="https://dojocoding.io">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/assets/banner-dark.svg">
      <source media="(prefers-color-scheme: light)" srcset="docs/assets/banner-light.svg">
      <img alt="Remotion Superpowers by Dojo Coding: Turns Remotion into a full video studio" src="docs/assets/banner-light.svg" width="100%">
    </picture>
  </a>
</p>

<p align="center">
  <strong>One prompt in, a finished MP4 out.</strong><br>
  Voiceover, music, sound effects, stock footage, AI images and clips, TikTok captions, transitions, and an AI review loop,<br>
  all wired into <a href="https://www.remotion.dev">Remotion</a> by your coding agent.
</p>

<p align="center">
  <a href="https://github.com/DojoCodingLabs/remotion-superpowers/stargazers"><img alt="GitHub stars" src="https://img.shields.io/github/stars/DojoCodingLabs/remotion-superpowers?style=flat&logo=github&color=FF7151&labelColor=201E3D"></a>
  <a href="https://github.com/DojoCodingLabs/remotion-superpowers/network/members"><img alt="GitHub forks" src="https://img.shields.io/github/forks/DojoCodingLabs/remotion-superpowers?style=flat&logo=github&color=FF7151&labelColor=201E3D"></a>
  <a href="https://github.com/DojoCodingLabs/remotion-superpowers/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/DojoCodingLabs/remotion-superpowers?color=FF7151&labelColor=201E3D"></a>
  <a href="https://github.com/DojoCodingLabs/remotion-superpowers/actions/workflows/validate.yml"><img alt="CI" src="https://img.shields.io/github/actions/workflow/status/DojoCodingLabs/remotion-superpowers/validate.yml?branch=main&label=CI&labelColor=201E3D"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/License-MIT-FF7151?labelColor=201E3D"></a>
</p>

<p align="center">
  <a href="#claude-code"><img alt="Claude Code" src="https://img.shields.io/badge/Claude%20Code-plugin-201E3D?labelColor=201E3D"></a>
  <a href="#codex"><img alt="Codex" src="https://img.shields.io/badge/Codex-plugin-201E3D?labelColor=201E3D"></a>
  <a href="#gemini-cli"><img alt="Gemini CLI" src="https://img.shields.io/badge/Gemini%20CLI-extension-201E3D?labelColor=201E3D"></a>
  <a href="#cursor-github-copilot-and-other-agents"><img alt="Agent Skills" src="https://img.shields.io/badge/Agent%20Skills-15-201E3D?labelColor=201E3D"></a>
  <a href="#mcp-servers"><img alt="MCP servers" src="https://img.shields.io/badge/MCP%20servers-3-201E3D?labelColor=201E3D"></a>
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#quick-start">Quick start</a> ·
  <a href="#commands">Commands</a> ·
  <a href="#api-keys">API keys</a> ·
  <a href="#troubleshooting">Troubleshooting</a> ·
  <a href="CONTRIBUTING.md">Contribute</a>
</p>

---

```text
> /create-video "30-second promo for a coffee shop: drone shot of the city,
                 warm voiceover, background jazz, animated shop name and address"

  ✓ script & scene plan       ✓ voiceover (ElevenLabs)     ✓ jazz (Eleven Music)
  ✓ city footage (Pexels)     ✓ captions (Whisper)         ✓ transitions
  ✓ live preview in Studio    ✓ render → out/video.mp4     ✓ AI review → fixes
```

Remotion turns React into video, and [Remotion's official Agent Skills](https://www.remotion.dev/docs/agents/skills) teach your agent how to write it. **Remotion Superpowers** layers on top and gives your agent everything else a video needs. It can **see** (video analysis), **speak** (voiceovers), **hear** (music and SFX), **source** (stock footage and AI generation), **caption**, **transition**, and **review** its own render, then fix it.

## Install

| Agent | Start with (full steps below) |
|---|---|
| [Claude Code](#claude-code) | `/plugin marketplace add DojoCodingLabs/remotion-superpowers` |
| [Codex](#codex) | `codex plugin marketplace add DojoCodingLabs/remotion-superpowers` |
| [Gemini CLI](#gemini-cli) | `gemini extensions install https://github.com/DojoCodingLabs/remotion-superpowers` |
| [Cursor, Copilot, others](#cursor-github-copilot-and-other-agents) | `npx skills add DojoCodingLabs/remotion-superpowers` |

**Requires** [Node.js](https://nodejs.org) 22.18+ (it runs the TypeScript audio script directly), plus the official skills this plugin builds on, which `/setup` installs for you: Remotion's (`npx remotion skills add` inside your project, or `npx skills add remotion-dev/skills`) and ElevenLabs' (`npx skills add elevenlabs/skills`). No Python or uv needed.

### Claude Code

```bash
/plugin marketplace add DojoCodingLabs/remotion-superpowers
/plugin install remotion-superpowers@remotion-superpowers
```

Claude Code asks for the Replicate, TwelveLabs and Pexels keys when you enable the plugin and keeps them in your system keychain (leave the optional ones blank). Change them later in `/plugin` → **Installed** → remotion-superpowers → **Configure options**. `ELEVENLABS_API_KEY` goes in your shell or the project's `.env`. Then run `/setup`.

### Codex

```bash
codex plugin marketplace add DojoCodingLabs/remotion-superpowers
codex plugin add remotion-superpowers@remotion-superpowers
```

Export your [API keys](#api-keys) in the shell you start Codex from; the plugin forwards them to the MCP servers. Then ask Codex to run the `setup` skill.

### Gemini CLI

```bash
gemini extensions install https://github.com/DojoCodingLabs/remotion-superpowers
```

Gemini asks for each API key during install (leave the optional ones blank). Change one later with `gemini extensions config remotion-superpowers "Replicate API token"`.

### Cursor, GitHub Copilot, and other agents

```bash
npx skills add DojoCodingLabs/remotion-superpowers
```

This installs the 15 skills into every agent it detects. Then add the servers from [`.mcp.json`](.mcp.json) to your agent's MCP config and set the keys listed under each server's `env_vars`.

> [!NOTE]
> **Built on the official skills.** Remotion's own skills handle the markup, preview, captions and rendering; ElevenLabs' handle voice, sound and music. This plugin puts it all together for video: what to generate, where it goes, how it's timed, and the AI review loop.
>
> Skills and MCP servers work in every agent above. The 3 subagents in `agents/` and the hooks (API-key guard, captions tip) are Claude Code extras.
>
> Using [Remotion's own Claude Code plugin](https://www.remotion.dev/docs/agents/claude-code-plugin) (`remotion@remotion`)? Keep it: it carries the same official skills `/setup` installs, and this plugin adds the media on top.

<details>
<summary><strong>Updating</strong></summary>

| Agent | Update |
|---|---|
| Claude Code | `claude plugin marketplace update DojoCodingLabs/remotion-superpowers`, then `claude plugin update remotion-superpowers@remotion-superpowers`, and restart the session |
| Codex | `codex plugin marketplace upgrade` |
| Gemini CLI | `gemini extensions update remotion-superpowers` |
| Agent Skills | `npx skills update` |

</details>

<details>
<summary><strong>Local development</strong></summary>

```bash
git clone https://github.com/DojoCodingLabs/remotion-superpowers.git
cd remotion-superpowers

# In Claude Code:
/plugin marketplace add .
/plugin install remotion-superpowers
```

Run `bash scripts/ci/validate.sh` before opening a PR. CI runs the same checks.

</details>

## Quick start

**1. Set up.** Run `/setup` to check dependencies, create or detect a Remotion project, install Remotion's official skills, configure API keys, and verify the MCP servers.

**2. Make a video.** Run `/create-video`, or just describe it. Remotion Studio opens right away, so you can watch the video come together and steer:

> "Create a 30-second promo video for a coffee shop. Include drone footage of a city, a warm voiceover, background jazz music, and animated text overlays with the shop's name and address."

**3. Render and make it better.** Ask for the MP4 when you're happy, or run `/review-video`: the agent renders, watches the result, lists what to fix, fixes it, and re-renders.

> [!TIP]
> Start your agent from the Remotion project root. Generated audio, images and clips land in that directory's `public/`.

## What you get

| | Capability | Powered by |
|---|---|---|
| 🗣️ | Voiceovers from a script | ElevenLabs (`eleven_v4`) |
| 🎵 | Background music from a mood | Eleven Music, cleared for commercial use |
| 🔊 | Sound effects from a description | ElevenLabs SFX + Remotion's hosted SFX |
| 📸 | Free HD/4K stock video and photos | Pexels |
| 🖼️ | AI images | Replicate (Nano Banana Pro, FLUX.2, GPT Image 2 and more) |
| 🎬 | AI video clips, text-to-video and image-to-video | Replicate (Veo 3.1, Kling v3, Seedance 2, Wan 3) |
| 👁️ | Video understanding: describe footage, find the best moments | TwelveLabs (Pegasus) |
| 🔄 | AI review of your render, with timestamped fixes | TwelveLabs (Pegasus) |
| 📝 | TikTok-style word-by-word captions | Remotion's official captions Element (local Whisper, or ElevenLabs Scribe) |
| 🎯 | Scene transitions: fade, slide, wipe, flip, clock-wipe | `@remotion/transitions` (official skills) |
| 📱 | 9:16 short-form pipeline for TikTok, Reels, Shorts | Built-in presets |
| 🎲 | 3D scenes and product showcases | `@remotion/three` (official skills) |
| 📊 | Animated charts, dashboards, counters | SVG + D3 |
| ✨ | Light leaks, film grain, vignettes, color grading, Lottie | `@remotion/effects` (official skills) |
| 🚀 | Render on PR or on demand | GitHub Actions |

## Commands

In Claude Code these are slash commands. In Codex, Gemini CLI and other agents they're skills with the same names: ask for one ("use the create-video skill") or just describe what you want.

| | Command | What it does |
|---|---|---|
| **Produce** | `/setup` | First-run wizard: dependencies, project, keys, MCP check |
| | `/create-video` | Full pipeline from a prompt to a rendered MP4 |
| | `/create-short` | 9:16 vertical video with a hook-first structure and captions |
| **Assets** | `/find-footage` | Search and download Pexels stock footage |
| | `/generate-image` | AI backgrounds, thumbnails, characters, art |
| | `/generate-clip` | AI clips from text or from a still image |
| **Audio** | `/add-voiceover` | Generate narration and wire it into the composition |
| | `/add-music` | Generate a track with fades and ducking |
| | `/transcribe` | Audio or video to text with word-level timestamps |
| **Polish** | `/add-captions` | Animated word-by-word captions |
| | `/add-transitions` | Professional scene transitions |
| **Analyze** | `/analyze-footage` | Understand existing footage with AI vision |
| | `/review-video` | Render, review, fix, repeat |

## How it works

```text
Your prompt → /create-video (or /create-short)
    │
    ├── 1. Studio     → Remotion Studio opens as soon as the project runs; watch it build
    ├── 2. Concept    → scenes, script, audio needs → you approve the plan
    ├── 3. Voiceover  → per-scene ElevenLabs TTS, measured for timing
    ├── 4. Music      → background track (Eleven Music)
    ├── 5. SFX        → hosted or generated sound effects
    ├── 6. Footage    → Pexels / AI images and clips (Replicate) / TwelveLabs analysis
    ├── 7. Visuals    → Remotion markup via the official skills: scenes, transitions, effects
    ├── 8. Captions   → word-level, TikTok-style
    ├── 9. Iterate    → tweak live in Studio
    ├── 10. Render    → when you ask: npx remotion render → MP4
    └── 11. Review    → /review-video → AI watches, suggests, iterates
```

## API keys

| Service | Variable / Claude Code option | Needed? | Cost | Unlocks |
|---|---|---|---|---|
| [ElevenLabs](https://elevenlabs.io) | `ELEVENLABS_API_KEY` (shell or `.env`) | ✅ Yes | Free tier; paid for commercial music | Voiceover, music, SFX, Scribe captions |
| [Replicate](https://replicate.com) | `REPLICATE_API_TOKEN` / Replicate API token | ✅ Yes | Pay per use | AI images and video clips |
| [TwelveLabs](https://www.twelvelabs.io) | `TWELVELABS_API_KEY` / TwelveLabs API key | Recommended | Free tier | Footage analysis and AI review |
| [Pexels](https://www.pexels.com/api/) | `PEXELS_API_KEY` / Pexels API key | Recommended | Free | Stock photos and videos |

Where they go:

- **Claude Code:** the plugin asks for the three MCP keys when you enable it and stores them in your system keychain; it doesn't read them from your shell. Change them in `/plugin` → **Installed** → remotion-superpowers → **Configure options**.
- **Codex** and other agents: export them in the shell you start the agent from.
- **Gemini CLI:** it asks on install; change them with `gemini extensions config`.
- `ELEVENLABS_API_KEY` is read by the audio script, so it lives in your shell or the project's `.env` in every agent.

Captions run locally with Whisper (`npx remotion whisper transcribe`, or `@remotion/whisper-webgpu` in the browser), or through ElevenLabs Scribe.

## MCP servers

The plugin configures 3 MCP servers for you, each pinned to a tested version:

- **Replicate** (official `replicate-mcp`): AI images and video clips from hundreds of models.
- **TwelveLabs** (official): footage analysis and AI review.
- **Pexels**: free stock footage and photos.

Voice, music and sound effects don't need a server: they go through the official ElevenLabs skills and one SDK script.

## Works well with

Not bundled. Add them if you want more models; each one bills you directly.

- [Runway](https://github.com/runwayml/skills): Runway's skills and hosted MCP (also in Anthropic's official plugin marketplace as `runway-api`).
- [fal](https://fal.ai/docs/documentation/setting-up/mcp): hosted MCP with 1,000+ image, video and audio models, plus [skills](https://github.com/fal-ai-community/skills).
- [Kling](https://github.com/klingai-tech/claude-plugin): Kling's Claude Code plugin with image and video skills and a sign-in MCP (`https://kling.ai/mcp/plugin`; China: [claude-plugin-cn](https://github.com/klingai-tech/claude-plugin-cn)). It spends paid Kling credits, and accounts are per region. We're not affiliated and haven't tested the handoff end to end.
- [ElevenLabs hosted MCP](https://elevenlabs.io/docs/eleven-agents/operate/hosted-mcp): browser sign-in, handy for interactive voice work. This plugin uses the ElevenLabs skills instead.
- [Gemini skills](https://github.com/google-gemini/gemini-skills): Google's models through the Gemini API.
- [MartLLM](https://martllm.com/docs/mcp?ref=agent:remotion-superpowers): hosted MCP (`https://api.martllm.com/mcp/connect` with browser sign-in, or `https://api.martllm.com/mcp` with an API key) for images, video clips, music, sound effects and voiceovers from one prepaid balance. `quote` prices a request before it runs, and the free `mix_sound` tool lays music, effects and voice-overs under a finished MP4. Generations spend MartLLM credit.
- **KIE drafts** (`remotion-media-mcp`): cheap image, clip and audio drafts. It was bundled until 2.3.0; it's now opt-in because it hasn't been updated since February 2026 and has an open security report. Its audio is for drafts only (KIE resells those models without their owners' licence), and don't use its subtitles tool. To add it:

  ```bash
  claude mcp add remotion-media -e KIE_API_KEY=your_key -- npx -y remotion-media-mcp@1.2.2          # Claude Code
  codex mcp add remotion-media --env KIE_API_KEY=your_key -- npx -y remotion-media-mcp@1.2.2        # Codex
  gemini mcp add remotion-media npx -y remotion-media-mcp@1.2.2 -e KIE_API_KEY=your_key             # Gemini CLI
  ```

## Troubleshooting

<details>
<summary><strong>The plugin shows "failed to load"</strong></summary>

You're on 2.1.0. Update to the [latest release](https://github.com/DojoCodingLabs/remotion-superpowers/releases/latest) (see Updating under [Install](#install)); 2.1.1 fixed the hooks schema.

</details>

<details>
<summary><strong>An MCP server won't connect</strong></summary>

- Check its key. In Claude Code, open `/plugin` → **Installed** → remotion-superpowers → **Configure options** (the plugin doesn't read these keys from your shell). In Codex: `echo ${REPLICATE_API_TOKEN:+set}`. In Gemini CLI, use `gemini extensions config`, because extensions don't see your shell environment.
- `npx` servers and the audio script need Node.js 22.18+.
- Restart your agent after changing keys. In Claude Code, `/mcp` shows each server's status.

</details>

<details>
<summary><strong>Generated files end up in the wrong folder</strong></summary>

Generated files land in `public/` of the directory your agent was started from. Start it from the Remotion project root.

</details>

Still stuck? [Open an issue](https://github.com/DojoCodingLabs/remotion-superpowers/issues/new/choose). Search the existing ones first; there's a good chance someone has hit the same thing.

<details>
<summary><strong>Project structure</strong></summary>

```text
remotion-superpowers/
├── .claude-plugin/               # Claude Code plugin (servers + keychain options) + marketplace
├── .codex-plugin/plugin.json     # Codex plugin manifest
├── gemini-extension.json         # Gemini CLI extension manifest
├── .mcp.json                     # 3 MCP servers (Codex and other agents)
├── skills/                       # 15 Agent Skills (SKILL.md, portable)
│   ├── setup/                    # setup wizard
│   ├── create-video/             # full video production from a prompt
│   ├── create-short/             # TikTok/Reels/Shorts
│   ├── find-footage/  generate-image/  generate-clip/
│   ├── add-voiceover/  add-music/  transcribe/
│   ├── add-captions/  add-transitions/
│   ├── analyze-footage/  review-video/
│   ├── remotion-production/      # media orchestration (17 rules), on top of Remotion's official skills
│   └── setup-guide/              # setup & troubleshooting knowledge
├── agents/                       # 3 Claude Code subagents
├── hooks/hooks.json              # Claude Code hooks (API key checks, tips)
├── scripts/                      # setup check, hook scripts, ci/validate.sh
├── CHANGELOG.md
└── README.md
```

</details>

## Star history

<a href="https://star-history.com/#DojoCodingLabs/remotion-superpowers&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=dojocodinglabs/remotion-superpowers&type=Date&theme=dark">
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=dojocodinglabs/remotion-superpowers&type=Date">
    <img alt="Star history chart" src="https://api.star-history.com/svg?repos=dojocodinglabs/remotion-superpowers&type=Date" width="100%">
  </picture>
</a>

If this saves you an afternoon of video editing, a ⭐ helps other builders find it.

## Contributors

<a href="https://github.com/DojoCodingLabs/remotion-superpowers/graphs/contributors">
  <img alt="Contributors" src="https://contrib.rocks/image?repo=DojoCodingLabs/remotion-superpowers">
</a>

Thanks to everyone who has sent a fix, filed a sharp bug report, or forked this to build something of their own. New here? Read [CONTRIBUTING.md](CONTRIBUTING.md). Better prompt flows, new production rules, and support for more agents are all welcome.

See [CHANGELOG.md](CHANGELOG.md) for what changed in each release.

## Built by Dojo Coding

[Dojo Coding](https://dojocoding.io) is a LATAM-first tech education ecosystem. We build tools for developers and teach people to code.

**More from Dojo Coding:** [CodeSensei](https://github.com/DojoCodingLabs/code-sensei) (learn to code while you vibecode) · [juan-workflow](https://github.com/DojoCodingLabs/juan-workflow) (dev lifecycle guardrails) · [VibeCoding Bootcamp](https://dojocoding.io) (structured curriculum with live mentors)

Free forever. Open source. [MIT licensed](LICENSE).

<p align="center">
  <a href="https://dojocoding.io"><img src="docs/assets/dojocoding-mark.png" alt="Dojo Coding" width="48"></a>
</p>
