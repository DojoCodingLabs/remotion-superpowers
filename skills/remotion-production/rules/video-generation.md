# Video Generation — AI Video Clips & Workflow

## Overview

Generate custom AI video clips for Remotion projects. **Replicate is the default** (the bundled `replicate-mcp` server); KIE via the optional remotion-media server is an add-on for cheap drafts. This file covers prompt technique and what's specific to Remotion: model choice, durations that fit scenes, consistency across scenes, and integration.

## Provider Decision Matrix

| Need | Provider | Model (as of Dec 2026) | Why |
|---|---|---|---|
| Draft clip, simple scene | Replicate | Veo 3.1 Fast (`google/veo-3.1-fast`) | Default for drafts; text/image-to-video with audio |
| Final clip | Replicate | Veo 3.1 (`google/veo-3.1`) or Kling v3 | Higher quality, same prompt |
| Cinematic image-to-video, end frame | Replicate | Kling v3 (`kwaivgi/kling-v3-video`) | `start_image` / `end_image` |
| Reference images or videos | Replicate | Seedance 2 (`bytedance/seedance-2.0`, `-fast`) or Kling v3 Omni (`kwaivgi/kling-v3-omni-video`) | `image`, `last_frame_image`, `reference_images` on Seedance |
| Longer clips or 1080p | Replicate | Wan 3 (`alibaba/wan-3`) | Up to 1080p / 30 s per Replicate's listing; verify the schema |
| Open-weights, cheaper | Replicate | Wan 2.7 (`wan-video/wan-2.7-t2v`, `-i2v`) | |
| Fast turnaround | Replicate | MiniMax H3 Lite (`minimax/h3-lite`) | New; read the schema |
| Real footage | Pexels MCP | N/A | Free stock video |

Search with `search_models` and read the model's input schema (`get_models` / `list_models_examples`) before calling: durations, resolutions, audio and frame inputs differ per model. See `replicate-models.md` for the create → `get_predictions` → download flow.

```
# Draft text-to-video (inputs from get_models)
create_models_predictions:
  model_owner: "google"
  model_name: "veo-3.1-fast"
  input:
    prompt: "<prompt>"
    # duration, aspect ratio, resolution, audio: names and allowed values from the schema
# then get_predictions every 10–20 s until succeeded, and curl -L the output into public/footage/
```

### Optional: remotion-media (KIE) for cheap drafts

The `remotion-media` server is no longer bundled (unmaintained, with an open security report). To use it for drafts, add it yourself:

- Claude Code: `claude mcp add remotion-media -e KIE_API_KEY=your_key -- npx -y remotion-media-mcp@1.2.2`
- Codex: `codex mcp add remotion-media --env KIE_API_KEY=your_key -- npx -y remotion-media-mcp@1.2.2`
- Gemini CLI: `gemini mcp add remotion-media npx -y remotion-media-mcp@1.2.2 -e KIE_API_KEY=your_key`

```
generate_video_from_text:
  prompt: "<prompt>"
  output_name: "clip-city-aerial"   # saved as public/clip-city-aerial.mp4
  model: "veo3_fast"                # or "veo3"
  aspect_ratio: "16:9"              # "9:16" for shorts; no square option

generate_video_from_image:
  prompt: "<how the image should move>"
  image_urls: ["https://..."]       # 1 to animate, 2 to transition; public URLs only
  output_name: "clip-hero-move"
```

KIE's Veo clips run ~8 s at 720p and depend on a Google preview that is being shut down, so if a call errors, times out or returns nothing, switch to Replicate with the same prompt instead of retrying. Never use its subtitles tool.

## Prompt Engineering

Technique that works across current video models:

- **Describe a scene, not a caption.** Say what happens over the clip, in order.
- **Name the shot and the camera move**: "wide establishing shot", "close-up", "slow dolly in", "orbit left", "handheld".
- **Use lens and light language**: "shallow depth of field", "anamorphic", "golden hour", "neon-lit".
- **Audio layers** (for models that generate sound): describe ambience and effects separately from any dialogue, or ask for none.
- **Pace**: "slow motion", "real-time speed", "time-lapse".

What we add for Remotion:

### Prompt Structure

```
[Camera Motion] + [Subject/Action] + [Setting] + [Lighting/Mood] + [Speed]
```

**Example:** "Slow dolly push into a modern coffee shop interior as a barista pours latte art, warm morning light through large windows, cinematic, real-time speed."

### Video-specific additions

- **One shot per clip.** Remotion does the cutting; ask for a single continuous shot, and cut between clips with `TransitionSeries`.
- **Leave room for overlays.** Ask for negative space where titles or captions go ("subject on the right third, clean sky above").
- **No burned-in text.** Ask for "no text, no subtitles"; Remotion renders titles and captions.
- **Plan the audio.** Veo and some Replicate models generate sound. Mute it unless the scene needs it; the voiceover and music come from ElevenLabs.

### I2V Motion Prompts

When animating a still, describe only what should move, not the scene:
- "gentle push in with subtle parallax"
- "clouds moving slowly across the sky"
- "camera slowly panning right"
- "water rippling, leaves swaying in wind"
- "person turning to face camera, smiling"

### Consistency across scenes

- Write one **style block** (look, lighting, palette, lens, grain) and paste it verbatim into every clip's prompt. Change only the subject, action and camera.
- Repeat a recurring character's description word for word, and prefer image-to-video from stills that already match (see `image-generation.md`).
- Keep one model for the whole video; mixing Veo, Kling and Wan clips changes the look. If you switch models mid-project (or move from KIE drafts to Replicate finals), regenerate the earlier clips with the same model when the difference shows.
- Match the aspect ratio to the composition on every clip.

## Image-to-Video Pipeline

The most controlled workflow for AI video:

1. **Generate a still** with `/generate-image`, matching the composition's aspect ratio.
2. **Animate it**: on Replicate, pass the still's output URL to a model like Kling v3 (`start_image`) or Veo 3.1 (check the schema for the image input).
3. **Write a motion-only prompt** (above).

```
# Animate a Nano Banana Pro or FLUX.2 still with Kling v3 (inputs from get_models)
create_models_predictions:
  model_owner: "kwaivgi"
  model_name: "kling-v3-video"
  input:
    start_image: "<output URL of the still's prediction>"
    prompt: "gentle push in, clouds slowly moving, subtle parallax"
    # duration, aspect ratio, mode: take names and allowed values from the schema
# then get_predictions until succeeded, and curl -L the output into public/footage/
```

## Durations That Fit Scenes

| Duration | Frames (24fps) | Frames (30fps) | Use Case |
|---|---|---|---|
| 3 seconds | 72 | 90 | Transition shots, B-roll |
| 5 seconds | 120 | 150 | Standard scene clip |
| 8 seconds | 192 | 240 | Extended establishing shot |
| 10 seconds | 240 | 300 | Maximum for most AI models |

**Sweet spot: 3-5 seconds on screen.** Sequence several short clips rather than generating one long one.

- **Generate a little longer than the scene**, then trim. On Replicate, `duration` is usually an enum (often a few fixed values); pick the smallest value that covers the scene plus about 1 s of handle, then keep the best 3-5 s with `trimBefore` and `durationInFrames`. KIE's Veo drafts always give ~8 s.
- **The scene drives the clip, not the reverse.** Size each `Sequence` from the voiceover or the script (`Math.ceil(seconds * fps)`), and trim the clip to fit.
- If a scene must last as long as the clip itself, measure it in `calculateMetadata` with Mediabunny, as the official `remotion-multimedia` skill shows (get-video-duration.md), instead of trusting the requested duration.
- AI clips can come out at a different frame rate or size than the composition; `<Video>` handles it, and `objectFit="cover"` fills the frame.

## Remotion Integration

### Where the files land

- **Replicate** returns the URL in the prediction's `output` once `get_predictions` reports `succeeded`. Download it within the hour: `mkdir -p public/footage && curl -L -o public/footage/clip-city-aerial.mp4 "<output_url>"`, then `staticFile("footage/clip-city-aerial.mp4")`.
- **remotion-media** (optional) writes `public/<output_name>.mp4`: `output_name: "clip-city-aerial"` becomes `staticFile("clip-city-aerial.mp4")`.

### Placing clips

Place clips with `<Video>` from `@remotion/media` (install with `npx remotion add @remotion/media`), following the official `remotion-markup` skill: embedding-videos.md for trimming, volume and looping, video-editing.md for cutting several clips together with `TransitionSeries` or a `Track`, and transitions.md for cross-fades. Trim with `trimBefore` plus `durationInFrames`.

```tsx
import { Video } from "@remotion/media";
import { TransitionSeries } from "@remotion/transitions";
import { staticFile, useVideoConfig } from "remotion";

// Keep the best 3-5 s of each clip and mute the generated audio
export const AiBroll: React.FC = () => {
  const { fps } = useVideoConfig();

  return (
    <TransitionSeries name="AI b-roll">
      <TransitionSeries.Sequence name="Aerial" durationInFrames={4 * fps}>
        <Video name="Aerial clip" src={staticFile("footage/clip-city-aerial.mp4")} muted objectFit="cover" />
      </TransitionSeries.Sequence>
      <TransitionSeries.Sequence name="Close-up" trimBefore={1 * fps} durationInFrames={3 * fps}>
        <Video name="Close-up clip" src={staticFile("footage/clip-closeup.mp4")} muted objectFit="cover" />
      </TransitionSeries.Sequence>
    </TransitionSeries>
  );
};
```

For a title over a clip, layer an `<AbsoluteFill>` with a bottom gradient (`linear-gradient(transparent 50%, rgba(0,0,0,0.7))`) and the text above the `<Video>`. For a grade, use the official effects on the `<Video>` (see `visual-effects.md`).

## Best Practices

1. **Start with 3-5 second clips** — the sweet spot for AI video quality
2. **Use image-to-video for more control** — generate a perfect still first, then animate
3. **Be specific about camera motion** — "slow dolly zoom" beats "moving camera"
4. **Sequence short clips** — 3 x 4-second clips > 1 x 12-second clip
5. **Use `<Video>` from `@remotion/media`** — the official video component for every clip
6. **Keep the asset convention** — Replicate downloads go to `public/footage/clip-<name>.mp4`; optional remotion-media clips land at `public/clip-<name>.mp4`
7. **Draft fast, finish on a final tier** — `veo-3.1-fast` (or KIE, if added) for drafts; `veo-3.1` or Kling v3 for finals, after reading the schema
8. **Combine with stock footage** — intercut AI clips with Pexels footage for variety
9. **Add subtle post-processing** — a slight zoom or a `colorCorrection()` grade in Remotion adds polish
10. **Mute generated audio** — Veo clips can include sound; add `muted` unless you want it
