---
name: generate-image
description: Generate AI images for your Remotion project. Describe what you need — backgrounds, thumbnails, characters, abstract art — and get production-ready images from Replicate models.
---

# Generate Image — AI Image Creation

You are helping the user generate custom images for their Remotion video project.

## Workflow

### 1. Understand the Need

Ask the user (if not already clear):
- **What is the image for?** — Scene background, thumbnail, character, product shot, abstract art, diagram?
- **Style** — Photorealistic, illustration, 3D render, flat design, watercolor, pixel art?
- **Dimensions** — Landscape (1920x1080), portrait (1080x1920), square (1080x1080)?
- **Mood/Colors** — Bright, dark, warm, cool, neon, pastel?

### 2. Craft the Prompt

Write the prompt in full sentences (technique in `skills/remotion-production/rules/image-generation.md`). Cover, in order: subject, style, lighting, camera angle, color palette, background details.

**Good prompt examples:**
- "A modern tech startup office seen from above, clean minimalist design with white desks and blue accents, bright natural light from large windows, photorealistic."
- "An abstract geometric pattern of glowing neon purple and blue lines on a dark background, futuristic 3D render."
- "A friendly robot mascot waving, cartoon illustration with pastel colors on a clean white background, suitable for a logo."
- "A downtown skyline silhouetted against a warm orange and pink golden-hour sky, drone aerial shot, cinematic."

For a video, also:
- **Leave negative space** where Remotion will place titles or captions, and ask for "no text, no watermark"; Remotion renders the text.
- **Keep scenes consistent:** reuse one style block verbatim across every image in the video, and pass the first good image as a reference. See `skills/remotion-production/rules/image-generation.md`.

### 3. Generate via Replicate (default)

It needs the bundled `replicate-mcp` server and your Replicate API token (Claude Code asks for it when you enable the plugin; Codex and Gemini CLI read `REPLICATE_API_TOKEN`).

1. **Search, then read the schema.** `search_models` with `body: "<task>"`, then `get_models` (`model_owner`, `model_name`) and `list_models_examples`. Use only inputs that exist in the schema; the aspect-ratio input name varies per model.
2. **Create the prediction.** Official models: `create_models_predictions` with `model_owner`, `model_name` and `input`. Community models: `create_predictions` with `version: "owner/name:<version_id>"`. Fast image models can take `Prefer: "wait"` (blocks up to 60 s).

```
# Default image model (check the schema first)
create_models_predictions:
  model_owner: "google"
  model_name: "nano-banana-pro"
  input:
    prompt: "[crafted prompt]"
    # aspect ratio, resolution, reference images: names and allowed values from the schema
```

3. **Poll** `get_predictions` with `prediction_id` until `status` is `succeeded`, `failed` or `canceled`.
4. **Download** the URL in `output` right away (it expires after 1 hour):

```bash
mkdir -p public/images
curl -L -o public/images/img-[descriptive-name].png "<output URL>"
```

Starting points, as of Dec 2026 (search and read the schema before calling):
- **Nano Banana Pro** (`google/nano-banana-pro`): the default; image with text, editing. **Nano Banana 2** (`google/nano-banana-2`) for fast drafts
- **FLUX.2 Pro / Max** (`black-forest-labs/flux-2-pro`, `-max`): photoreal, several reference images via `input_images`
- **GPT Image 2** (`openai/gpt-image-2`)
- **Ideogram v3 tiers** (owner `ideogram-ai`, one ID per tier; search `ideogram`): typography, logos
- **FLUX Kontext Pro** (`black-forest-labs/flux-kontext-pro`): edit from a single reference (`input_image`)

See `skills/remotion-production/rules/replicate-models.md` for the full flow and `rules/image-generation.md` for model choice and consistency guidance.

### 4. Optional: ImagineArt

If the user has an ImagineArt key (`IMAGINE_API_KEY`, or the Claude Code plugin option), the bundled script generates and downloads in one step. Default model `imagineart-2.0`; `imagineart-2.0-edit` edits a still from `image_urls`.

```bash
node "${CLAUDE_PLUGIN_ROOT:-.}/scripts/imagineart.mjs" image \
  --prompt "[crafted prompt]" --aspect-ratio 16:9 \
  --out public/images/img-[descriptive-name].png
```

The script checks the model and inputs against the live catalog before submitting. Full guide: `skills/remotion-production/rules/imagineart-models.md`.

### 5. Optional: cheap drafts via remotion-media (KIE)

The `remotion-media` server (KIE.ai) is no longer bundled: it's unmaintained and has an open security report. If the user added it themselves for cheap drafts (see `rules/image-generation.md` for the opt-in commands), its `generate_image` takes `prompt`, `output_name: img-hero`, `aspect_ratio` (always pass it; the default is 1:1), `resolution` (`2K` for 1080p) and optional `image_urls` (public URLs only, not files in `public/`). It saves `public/img-hero.png` in the directory the agent was launched from.

### 6. Show Usage in Remotion

Add the image with `<CanvasImage>` from `remotion`, as the official `remotion-markup` skill does (`<Img>` still works; both accept `effects`). Sizing and animation follow its images.md and timing.md. Replicate downloads go to `public/images/`; the optional remotion-media `generate_image` saves to `public/<output_name>.png`.

```tsx
import { CanvasImage, Easing, interpolate, staticFile, useCurrentFrame, useVideoConfig } from "remotion";

const frame = useCurrentFrame();
const { fps } = useVideoConfig();

// As a background (Replicate download)
<CanvasImage
  src={staticFile("images/img-hero.png")}
  style={{ width: "100%", height: "100%", objectFit: "cover" }}
/>

// As an element that pops in
<CanvasImage
  src={staticFile("images/img-product.png")}
  style={{
    scale: interpolate(frame, [0, 0.6 * fps], [0, 1], {
      extrapolateLeft: "clamp", extrapolateRight: "clamp",
      easing: Easing.spring({ damping: 200 }),
      output: "perceptual-scale",
    }),
  }}
/>
```

For a slow Ken Burns move on a still, see `skills/remotion-production/rules/image-generation.md`.

### 7. Iterate

If the image isn't right:
- Adjust the prompt — be more specific about what's wrong (see `rules/image-generation.md` for consistency and common pitfalls)
- Generate multiple variations and let the user pick
- Use exclusions only if the model supports them ("no text, no watermark"); some models get worse with negative prompts
- Change one thing at a time so the image still matches the other scenes
