# API Keys Setup — Detailed Guide

| # | Service | Claude Code option | Codex / Gemini variable | Needed? | Powers |
|---|---|---|---|---|---|
| 1 | ElevenLabs | (none: env var or `.env`) | `ELEVENLABS_API_KEY` | Required | Voiceover, sound effects, music, word-level transcription fallback |
| 2 | Replicate | `Replicate API token` | `REPLICATE_API_TOKEN` | Required | AI images and clips (the default path) |
| 3 | TwelveLabs | `TwelveLabs API key` | `TWELVELABS_API_KEY` | Optional | Footage analysis and AI review of renders |
| 4 | Pexels | `Pexels API key` | `PEXELS_API_KEY` | Optional | Free stock photos and videos |
| 5 | ImagineArt | `ImagineArt API key` | `IMAGINE_API_KEY` | Optional | AI images and clips, second provider next to Replicate |
| 6 | KIE | (add-on) | `KIE_API_KEY` | Optional add-on | Cheap image, clip and audio drafts via the `remotion-media` server, not bundled |

Where the keys go:
- **Claude Code:** the plugin asks for the TwelveLabs, Pexels and Replicate keys when it's enabled and stores them in the system keychain. To change one: `/plugin` → Installed → remotion-superpowers → **Configure options**. Shell environment variables aren't read for these three.
- **Codex:** export the variables in the shell you start Codex from.
- **Gemini CLI:** the keys are prompted for on install; change one with `gemini extensions config remotion-superpowers "<setting name>"`. Extensions don't see your shell environment.
- **`ELEVENLABS_API_KEY`** is an environment variable or a line in the project's `.env` in every agent, because the project's audio script reads it.

---

## 1. ElevenLabs API Key (Required)

**What it provides:** Voiceovers (`eleven_v4`), sound effects (`eleven_text_to_sound_v3`), and music (`music_v2_5`; Eleven Music is cleared for commercial use on paid plans), generated through the official ElevenLabs skills (`npx skills add elevenlabs/skills`). Also word-level transcription (Scribe, `scribe_v3`) for captions when local Whisper isn't an option.

**How to get it:** the quickest way is `npx -y @elevenlabs/cli@latest onboard init` from the project folder: it signs you in and stores a key for the project. By hand: https://elevenlabs.io → API keys page → create a key.

```bash
export ELEVENLABS_API_KEY=your-key-here
echo 'export ELEVENLABS_API_KEY=your-key-here' >> ~/.zshrc
# or, per project (keep .env out of git):
echo 'ELEVENLABS_API_KEY=your-key-here' >> .env
```

**Pricing:** free tier available; a paid plan is needed for commercial music. Free plans can't use Voice Library voices through the API (402 error), so list the account's voices first instead of hardcoding a voice. If a key stops working, the official `setup-api-key` skill walks through fixing it.

---

## 2. Replicate API Token (Required for AI images and clips)

**What it provides:** hundreds of image and video models (Nano Banana Pro, FLUX.2, Veo 3.1, Kling, Seedance, Wan, and more) through the bundled local `replicate-mcp` server. It's the default path for AI images and clips. The `remotion-production` rules (`replicate-models.md`) cover search, schema, prediction and download; no extra skills are required.

**How to get it:** https://replicate.com → account → API tokens.

- **Claude Code:** enter it as `Replicate API token` when the plugin asks, or later in Configure options.
- **Gemini CLI:** prompted when the extension is installed (see above).
- **Codex:**

```bash
export REPLICATE_API_TOKEN=your-token-here
echo 'export REPLICATE_API_TOKEN=your-token-here' >> ~/.zshrc
```

**Pricing:** pay per prediction; varies by model. Output URLs expire after an hour, so download results into `public/` right away.

---

## 3. TwelveLabs API Key (Optional)

**What it provides:** video understanding. Upload a file as an asset, then analyse it with Pegasus to describe footage, pick the best moments, or review your rendered video and return fixes. Indexed libraries add search ("find the moment where…"). Needed for `/analyze-footage` and `/review-video`.

**How to get it:** https://www.twelvelabs.io → sign up → dashboard → API keys.

- **Claude Code:** enter it as `TwelveLabs API key` when the plugin asks, or later in Configure options.
- **Gemini CLI:** prompted when the extension is installed (see above).
- **Codex:**

```bash
export TWELVELABS_API_KEY=your-key-here
echo 'export TWELVELABS_API_KEY=your-key-here' >> ~/.zshrc
```

**Pricing:** free tier with limited storage; paid plans for more. Agent docs: https://docs.twelvelabs.io.

---

## 4. Pexels API Key (Optional — Free)

**What it provides:** search and download free stock photos and videos in HD/4K. Needed for `/find-footage`.

**How to get it:** https://www.pexels.com/api/ → "Your API Key" → sign in. The key is shown immediately.

- **Claude Code:** enter it as `Pexels API key` when the plugin asks, or later in Configure options.
- **Gemini CLI:** prompted when the extension is installed (see above).
- **Codex:**

```bash
export PEXELS_API_KEY=your-key-here
echo 'export PEXELS_API_KEY=your-key-here' >> ~/.zshrc
```

**Pricing:** free; 200 requests per hour, 20,000 per month.

**Attribution:** Pexels doesn't require attribution, but it's appreciated. The Pexels terms ban bulk or systematic downloading and using the content to train ML models.

---

## 5. ImagineArt API Key (Optional)

**What it provides:** AI images and clips through `scripts/imagineart.mjs`, which submits, polls and downloads into `public/`. One key reaches ImagineArt's own models (`imagineart-2.0`, `imagineart-2.0-edit`, `imagineart-frame-1.0` avatar) plus partner models like Seedance and Kling. The script checks each model against the live catalog before submitting. Guide: `skills/remotion-production/rules/imagineart-models.md`.

**How to get it:** https://platform.imagine.art → create an account → API keys.

- **Claude Code:** enter it as `ImagineArt API key` in Configure options.
- **Gemini CLI:** prompted when the extension is installed (see above).
- **Codex:**

```bash
export IMAGINE_API_KEY=your-key-here
echo 'export IMAGINE_API_KEY=your-key-here
```

**Pricing:** pay per result, from $0.015 an image; failed generations are refunded. Live prices: `GET https://api.imagine.art/v1/cost`.

---

## 6. KIE API Key (Optional add-on)

**What it provides:** cheap drafts through the `remotion-media` MCP server (`remotion-media-mcp@1.2.2`): `generate_image`, `generate_video_from_text`, `generate_video_from_image`, `generate_speech`, `generate_music`, `generate_sound_effect`. It writes `public/<output_name>.<ext>`, and `image_urls` must be public URLs.

> The server isn't bundled anymore: it has been unmaintained since Feb 2026, and a shell-injection report is still unanswered. Add it only if the user wants it, never use its subtitles tool, and use its audio for drafts only: KIE resells other companies' models (Suno, Veo, ElevenLabs) without claiming their owners' authorization, so final commercial audio comes from ElevenLabs.

**How to get it:** https://kie.ai → create an account → copy the API key from the dashboard. Then add the server:

```bash
# Claude Code
claude mcp add remotion-media -e KIE_API_KEY=your_key -- npx -y remotion-media-mcp@1.2.2
# Codex
codex mcp add remotion-media --env KIE_API_KEY=your_key -- npx -y remotion-media-mcp@1.2.2
# Gemini CLI
gemini mcp add remotion-media npx -y remotion-media-mcp@1.2.2 -e KIE_API_KEY=your_key
```

**Pricing:** pay as you go, in credits. KIE deletes generated files after 14 days, so keep your copies in `public/`.

---

## Troubleshooting

### MCP server won't connect
- The bundled servers are `TwelveLabs`, `Pexels` and `Replicate` (plus `remotion-media` if you added it). A server whose key was skipped won't connect.
- **Claude Code:** check the key in `/plugin` → Installed → remotion-superpowers → Configure options; exporting a shell variable won't help.
- **Codex:** verify the variable is set: `echo ${VARIABLE_NAME:+set}`
- **Gemini CLI:** re-enter it with `gemini extensions config remotion-superpowers "<setting name>"`
- Restart your agent after changing a key
- All servers run with `npx`: Node.js 22.18 or newer

### Keys set but not working
- After adding an export, run `source ~/.zshrc` or open a new terminal, then restart the agent
- Check for extra spaces or quotes in the key
- Confirm the key is active in the service's dashboard; some take a few minutes to activate
