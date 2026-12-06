# Replicate Models — AI Image & Video Generation via MCP

## Overview

Replicate hosts thousands of image and video models, and it's this plugin's default path for AI images and clips. The plugin reaches them through the bundled local `replicate-mcp@0.9.0` server. In Claude Code the plugin asks for your Replicate API token when you enable it and stores it in the system keychain (change it in `/plugin` → Installed → remotion-superpowers → **Configure options**); Codex and Gemini CLI read `REPLICATE_API_TOKEN` from the environment. Call the MCP tools rather than hand-writing `curl` requests to the API, so the token never appears in a shell command. (The hosted server at `mcp.replicate.com` is a documented alternative; it uses an OAuth browser login and ignores the token.)

**This file is self-sufficient.** It covers the whole flow (search → read the schema → create → poll → download) plus the Remotion layer: where the files land and how outputs fit a composition. Prompt technique lives in `image-generation.md` and `video-generation.md`. Replicate's own skills repo is currently unavailable; if `npx skills add replicate/skills` works again, those skills add detail, but nothing here depends on them.

## The Rule: Search + Read the Schema First

Models and their schemas change every few weeks. Never call a model from memory, including the shortlist below.

1. **Search**: `search_models` with `body: "<task>"` (e.g. `"text to video"`, `"image editing multi reference"`). Prefer official models (always warm) and recent releases.
2. **Read the schema**: `get_models` with `model_owner` and `model_name`. The inputs are at `latest_version.openapi_schema.components.schemas.Input.properties` (types, enums, min/max, defaults). `list_models_examples` shows inputs that are known to work; `get_models_readme` has the author's notes.
3. **Use only inputs that exist in that schema.** Leave optional inputs at their defaults unless you have a reason.

Clients prefix MCP tool names differently (for example `mcp__replicate__get_predictions`); the operation names below are what matter.

## Running a Model

```
# Official models (owner/name, always warm)
create_models_predictions:
  model_owner: "<owner>"
  model_name: "<name>"
  input: { prompt: "...", aspect_ratio: "16:9" }   # keys from the schema you just read

# Community models (need a pinned version from get_models → latest_version.id)
create_predictions:
  version: "<owner>/<name>:<version_id>"
  input: { ... }
```

Then poll:

1. Keep the `id` from the create response.
2. Call `get_predictions` with `prediction_id: "<id>"` until `status` is terminal: `succeeded`, `failed` or `canceled` (it passes through `starting` and `processing`). Images take seconds; video takes minutes, so poll every 10–20 s. Use `cancel_predictions` to stop a job you no longer need.
3. On `failed`, read the prediction's `error` and `logs`, fix the input against the schema and retry once before switching models.
4. On `succeeded`, the `output` field holds a URL or an array of URLs. Download it right away (URLs expire after 1 hour):

```bash
mkdir -p public/images public/footage
curl -L -o public/images/img-hero.png "<output URL>"
curl -L -o public/footage/clip-city.mp4 "<output URL>"
```

- `Prefer: "wait"` on the create call blocks for up to 60 s. Use it only for fast image models, never for video.
- Start independent predictions in parallel (one per scene), then poll them together.
- `download_files` is for files in Replicate's Files API (ones uploaded with `create_files`), not for prediction outputs. Outputs are plain delivery URLs: `curl -L` them.
- Image inputs (a still to animate, a reference) must be URLs or small data URLs. A previous prediction's output URL works directly while it's valid, which is the easiest way to chain image-to-video.

## Shortlist (as of Dec 2026, verify before use)

Starting points for `search_models`, not a catalog. Confirm each one exists and read its schema before calling.

| Need | Model (as of Dec 2026) | Inputs worth knowing (check the schema) |
|---|---|---|
| **Default image**, image with text, image editing | Nano Banana Pro (`google/nano-banana-pro`) | Reference images input; aspect ratio and resolution |
| Fast image drafts | Nano Banana 2 (`google/nano-banana-2`) | |
| Photoreal or general image, multi-reference | FLUX.2 Pro / Max (`black-forest-labs/flux-2-pro`, `black-forest-labs/flux-2-max`) | `input_images[]` for several references |
| OpenAI image | GPT Image 2 (`openai/gpt-image-2`) | |
| Typography, logos | Ideogram v3 tiers (owner `ideogram-ai`; `search_models` with `body: "ideogram"` for the exact tier ID) | There is no bare v3 ID: pick a tier |
| Edit from a single reference | FLUX Kontext Pro (`black-forest-labs/flux-kontext-pro`) | One `input_image` only; use FLUX.2 for multi-reference |
| **Default clip** (drafts), text/image-to-video with audio | Veo 3.1 Fast (`google/veo-3.1-fast`) | Duration, resolution and audio inputs from the schema |
| Final clip, text/image-to-video with audio | Veo 3.1 (`google/veo-3.1`) | Same family as the draft model |
| Image-to-video, cinematic, start/end image | Kling v3 (`kwaivgi/kling-v3-video`) | `start_image`, `end_image`, `mode`, `generate_audio` |
| Video from references | Kling v3 Omni (`kwaivgi/kling-v3-omni-video`) | New; read the schema for the reference inputs |
| Text/image-to-video with references | Seedance 2 (`bytedance/seedance-2.0`, `bytedance/seedance-2.0-fast`) | `image`, `last_frame_image`, `reference_images` |
| Longer or 1080p clips | Wan 3 (`alibaba/wan-3`) | New; up to 1080p / 30 s per Replicate's listing, verify the schema |
| Open-weights video | Wan 2.7 (`wan-video/wan-2.7-t2v`, `wan-video/wan-2.7-i2v`) | First/last-frame inputs; length is set by the schema's duration input, not a frame count |
| Fast clips | MiniMax H3 Lite (`minimax/h3-lite`) | New; read the schema |

Suggested defaults: images `google/nano-banana-pro` (drafts `google/nano-banana-2`); clips `google/veo-3.1-fast` for drafts, `google/veo-3.1` or `kwaivgi/kling-v3-video` for finals. Keep one model per video so the scenes match.

Avoid Sora 2 (OpenAI shut the API down on 2026-09-24) and Imagen 4 (legacy; Google names Nano Banana as its replacement).

## Optional: remotion-media (KIE) for cheap drafts

The `remotion-media` MCP server (`remotion-media-mcp@1.2.2`, KIE.ai backend) is no longer bundled: it has been unmaintained since 2026-02-25 and has an open shell-injection report. Users who want KIE's cheaper drafts can add it themselves with a `KIE_API_KEY`:

- Claude Code: `claude mcp add remotion-media -e KIE_API_KEY=your_key -- npx -y remotion-media-mcp@1.2.2`
- Codex: `codex mcp add remotion-media --env KIE_API_KEY=your_key -- npx -y remotion-media-mcp@1.2.2`
- Gemini CLI: `gemini mcp add remotion-media npx -y remotion-media-mcp@1.2.2 -e KIE_API_KEY=your_key`

Its tools are `generate_image`, `generate_video_from_text`, `generate_video_from_image`, plus `generate_speech`, `generate_music` and `generate_sound_effect` (audio for drafts only). It writes `public/<output_name>.<ext>`, and `image_urls` must be public URLs. Never use its subtitles tool. Use Replicate for anything it can't do (exact durations, 1080p, typography, several references) and whenever a KIE call fails.

## Output Handling in Remotion

Reference downloads with `staticFile()` and the path relative to `public/`:

```tsx
import { Video } from "@remotion/media";
import { Img, staticFile } from "remotion";

<Img src={staticFile("images/img-hero.png")} />
<Video src={staticFile("footage/clip-city.mp4")} />
```

`<Video>` comes from `@remotion/media` (`npx remotion add @remotion/media`); sizing, trimming and effects follow the official `remotion-markup` skill (embedding-videos.md, images.md).

## Best Practices

1. **Search and read the schema first**, every time; the shortlist is only a starting point
2. **Match the composition**: pass the schema's aspect-ratio or size input that matches the composition (16:9 for 1920x1080, 9:16 for 1080x1920)
3. **Start with fast tiers** for iteration (`nano-banana-2`, `veo-3.1-fast`), switch to pro/quality tiers for finals
4. **Download outputs immediately**: URLs expire after 1 hour
5. **Use typed filenames**: `img-hero.png`, `clip-city.mp4`, not `output.png`
6. **Keep KIE for drafts only**: if the optional remotion-media server is added, regenerate finals on Replicate
7. **Never `Prefer: "wait"` for video**: create, then poll `get_predictions`
