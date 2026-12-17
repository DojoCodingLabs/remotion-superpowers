# ImagineArt Models — AI Image & Video Generation (Optional)

ImagineArt is an optional second provider for AI images and clips, next to the Replicate default. One key reaches ImagineArt's own models plus partner models (Seedance, Kling, MiniMax, Nano Banana, GPT Image, Seedream, Grok). There is no MCP server: the bundled `scripts/imagineart.mjs` does the submit, poll and download, and reads the key from `IMAGINE_API_KEY` (Claude Code: the "ImagineArt API key" plugin option), so the key never appears in a shell command.

**The catalog is live.** The script reads `GET https://api.imagine.art/v1/models` on every run and checks the model type, required inputs and allowed values against it before submitting. A field the model does not take fails locally with the list of fields it does take. New models work without a plugin update.

## Generate

Run from the Remotion project root. The output path follows the asset convention (`public/images/img-*`, `public/footage/clip-*`):

```bash
# Image, default model imagineart-2.0
node "${CLAUDE_PLUGIN_ROOT:-.}/scripts/imagineart.mjs" image \
  --prompt "A modern tech startup office from above, bright natural light, photorealistic, no text" \
  --aspect-ratio 16:9 --out public/images/img-office.png

# Clip, default model seedance-2.5
node "${CLAUDE_PLUGIN_ROOT:-.}/scripts/imagineart.mjs" video \
  --prompt "Slow overhead crane shot of a city at golden hour, warm cinematic lighting" \
  --duration 5 --aspect-ratio 16:9 --out public/footage/clip-city-aerial.mp4
```

Outside Claude Code, point the path at wherever the plugin or skills are installed. The script prints one JSON line with the generation id, model and output path when the file is downloaded.

Model-specific inputs go through `--input` as JSON, for example image editing and avatar video:

```bash
# Edit a still (imagineart-2.0-edit needs image_urls)
node scripts/imagineart.mjs image --model imagineart-2.0-edit \
  --prompt "Change the sofa to green velvet, keep everything else" \
  --input '{"image_urls":["https://example.com/room.png"]}' \
  --out public/images/img-room-green.png

# Talking avatar (imagineart-frame-1.0 needs a portrait, audio and a resolution)
node scripts/imagineart.mjs video --model imagineart-frame-1.0 \
  --input '{"image_url":"https://example.com/portrait.png","audio_url":"https://example.com/voice.mp3","resolution":"720p"}' \
  --out public/footage/clip-avatar.mp4
```

## Starting points (Dec 2026, live catalog wins)

| Need | Model | Notes |
|---|---|---|
| Image, default | `imagineart-2.0` | Realism and accurate text, $0.045/image |
| Image edit | `imagineart-2.0-edit` | `image_urls` plus an instruction, $0.075/edit |
| Cheap image drafts | `z-image-turbo` | $0.015/image |
| Clip, default | `seedance-2.5` | Text-to-video, up to 1080P; check duration limits in the catalog |
| Clip, cinematic | `kling-4.5` | Text-to-video; `kling-4.5-frames` animates a still |
| Talking avatar | `imagineart-frame-1.0` | Portrait plus audio, 480p or 720p, about $0.035/second |

Prices move; `GET https://api.imagine.art/v1/cost` is the live source. Frame and reference variants (`-frames`, `-references`) take image inputs instead of, or next to, the prompt. The script's error message lists exactly what a model takes.

## Flow and limits

1. **Submit** `POST /v1/image/generate` or `/v1/video/generate` with `{model, input}`. Only the inputs the catalog lists for that model; anything else is a 400.
2. **Poll** `GET /v1/generations/{id}/status` every 3 seconds for images, 5 for video, up to about 10 minutes. The script does this.
3. **Download** happens in the script. Output URLs are signed, so the file lands in `public/` right away either way.

A failed generation is retried by ImagineArt and refunded if every attempt fails. Keep one model for a whole video, same as with Replicate, so scenes match. Prompt technique lives in `image-generation.md` and `video-generation.md`; it applies unchanged.
