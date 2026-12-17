---
name: remotion-production
description: Media orchestration for Remotion videos. Generates and sources the assets a video needs (voiceover, music, sound effects, stock footage, AI images and clips, video analysis and review) through MCP tools, and hands them to Remotion's official skills for the markup. Use whenever a Remotion video needs audio, voiceovers, music, stock footage, AI-generated media, or analysis of existing footage.
---

# Remotion Production Workflow

This skill covers what Remotion's own skills don't: **getting the media**. It produces voiceovers, music and SFX (ElevenLabs SDK), footage, images and clips (3 bundled MCP servers: Replicate, Pexels, TwelveLabs), then wires them into a Remotion composition.

## Works on top of the official skills

This plugin builds on each provider's own Agent Skills and keeps only what's specific to making Remotion videos:

| Provider | Official skills | Install |
|---|---|---|
| Remotion | `remotion-best-practices` + 13 sub-skills (14 in total) | `npx remotion skills add` (fallback: `npx skills add remotion-dev/skills`) |
| ElevenLabs | `text-to-speech`, `sound-effects`, `music`, `speech-to-text`, `voice-isolator`, `voice-changer` | `npx skills add elevenlabs/skills` |

Replicate needs no extra skills: `rules/replicate-models.md` covers search → schema → prediction → download, and `rules/image-generation.md` / `rules/video-generation.md` cover prompts. If `npx skills add replicate/skills` works again (offline as of Dec 2026), those skills add detail; they're optional. TwelveLabs has no Agent Skills; its agent docs are at https://docs.twelvelabs.io (and `llms.txt`).

Remotion maintains the 14 official Agent Skills (`remotion-best-practices` and its sub-skills: `remotion-create`, `remotion-markup`, `remotion-studio`, `remotion-render`, `remotion-captions`, `remotion-multimedia`, `remotion-elements`, `remotion-license`, …). They're the source of truth for Remotion APIs and change with every Remotion release. If they're missing, install them first with `npx remotion skills add` inside the project (or run the `setup` skill). Docs: https://www.remotion.dev/docs/agents/skills

**When both are loaded, split the work like this:**

| Concern | Follow |
|---|---|
| Voiceover, sound effects, music | **Official ElevenLabs skills**: a small SDK script in the project that writes to `public/` with this skill's names. Defaults: `eleven_v4` (speech), `eleven_text_to_sound_v3` (SFX), `music_v2_5` (music). Official `remotion-markup/audio.md` covers placing the files and measuring them in `calculateMetadata`. |
| Images and AI clips | **This skill**: Replicate (`rules/replicate-models.md`); ImagineArt (`rules/imagineart-models.md`) if the user has a key; KIE via `remotion-media` only if the user added that optional server for cheap drafts |
| Stock footage, footage analysis, AI review | **This skill**: Pexels and TwelveLabs MCP tools |
| Remotion markup: components, imports, timing props, animation, effects, transitions, fonts | **Official** `remotion-markup` |
| Project scaffolding | **Official** `remotion-create` |
| Preview | **Official** `remotion-best-practices` / `remotion-studio`: start Studio as soon as the project runs, before building scenes, and keep it open |
| Rendering | **Official** `remotion-render`: only when the user asks for an MP4, or when running `review-video` |
| Captions: word-level transcription and display | **Official** `remotion-captions`: transcribe local files with `npx remotion whisper transcribe <file>`, display with the Basic Captions Element (`npx remotion elements use https://www.remotion.dev/elements/captions/basic-captions/ --composition <id> --yes`, imported from `./basic-captions.element`, one `Interactive.create()` component per captioned source). This skill only adds TikTok-style presets (in our own wrapper, never by editing the `.element.tsx`) and short-form placement. |
| Measuring media durations | **Official** `remotion-multimedia` (Mediabunny), inside `calculateMetadata` |
| Anything not covered here | Check the live docs via the official `remotion-docs` skill rather than guessing |

If a code snippet here ever disagrees with the official skills, the official skills win.

## Providers and MCP tools

### ElevenLabs (voice, SFX, music: the default)
- Generate with the official ElevenLabs skills (SDK script, `ELEVENLABS_API_KEY` from the environment or `.env`). Eleven Music is cleared for commercial use on paid plans.
- Models: `eleven_v4` (speech), `eleven_text_to_sound_v3` (SFX, supports `loop`), `music_v2_5` (music), `scribe_v3` (transcription). Legacy voices were retired: list or search the account's voices first instead of hardcoding a name or ID.
- This plugin bundles no MCP server for ElevenLabs. For interactive one-offs, the user can add ElevenLabs' official hosted MCP (`https://api.elevenlabs.io/v1/mcp`, browser sign-in) themselves.

### Replicate (images and clips: the default)
- Local `replicate-mcp` with the Replicate API token: `search_models`, `get_models`, `list_models_examples`, `get_models_readme`, `create_models_predictions` / `create_predictions`, `get_predictions`, `cancel_predictions`
- Always search for the model and read its input schema before calling. Suggested defaults (as of Dec 2026): images `google/nano-banana-pro` (drafts: `google/nano-banana-2`); clips `google/veo-3.1-fast` for drafts, `google/veo-3.1` or `kwaivgi/kling-v3-video` for finals. See `rules/replicate-models.md` for the dated shortlist.
- Output URLs expire after 1 hour: download right away with `curl -L -o public/images/<name>.png <url>` (clips into `public/footage/`).

These tools return URLs, not durations. Measure durations as the official `remotion-multimedia` skill shows.

### ImagineArt (optional: images and clips)
- No MCP server. The bundled `scripts/imagineart.mjs` submits, polls and downloads, reading the key from `IMAGINE_API_KEY` (Claude Code: the "ImagineArt API key" plugin option).
- It checks the model and inputs against the live catalog (`GET https://api.imagine.art/v1/models`) before submitting, so new models work without a plugin update. Defaults: `imagineart-2.0` for images, `seedance-2.5` for clips. See `rules/imagineart-models.md`.

### remotion-media (optional add-on: KIE drafts)
Not bundled. Only if the user added it (commands in the `setup-guide` skill): `generate_image`, `generate_video_from_text`, `generate_video_from_image` (`image_urls` must be public URLs), and `generate_speech`, `generate_music`, `generate_sound_effect` for **audio drafts only** (KIE-resold models aren't licensed by their owners through KIE). It's unmaintained with an open security report; don't use its subtitles tool.

### TwelveLabs (video understanding and AI review)
- `create-asset` (upload a local file) → `sync-analyse-video` or `async-analyse-video` with `modelName: "pegasus1.5"` and a JSON response schema → `delete-asset` when done
- `search` only finds moments inside an indexed library ("the part where…"); it doesn't analyse.

### Pexels (stock footage)
- `pexels_search_videos`, `pexels_search_photos`, `pexels_popular_videos`, `pexels_curated_photos`, `pexels_get_video`, `pexels_get_photo`, collections
- No download tool: take the file URL from `pexels_get_video` (or the search result) and `curl` it into `public/footage/`.
- Pexels doesn't require attribution, but it's appreciated.

## Asset conventions

- **Files you download yourself** (Replicate outputs, Pexels) go into subfolders: `mkdir -p public/footage public/images`, then `curl -L -o public/footage/<name>.mp4 <url>`. Encode the type in the name: `img-hero`, `clip-city-aerial`.
- **The audio script** writes `public/` files named by type: `vo-scene1`, `music-bg`, `sfx-whoosh`.
- **The optional remotion-media server** writes `public/<output_name>.<ext>` in the directory the agent was launched from (no subfolders), so start the agent from the Remotion project root.
- Reference every file with `staticFile()` and its exact path relative to `public/`, e.g. `staticFile("vo-scene1.mp3")` or `staticFile("footage/city.mp4")`.

## Rules

Read the rule that matches the task:

- `rules/production-pipeline.md`: end-to-end order of MCP steps, from concept to preview
- `rules/audio-integration.md`: layering voiceover, music and SFX; ducking
- `rules/voiceover-sync.md`: per-scene voiceover, timed with `calculateMetadata`
- `rules/music-scoring.md`: music prompts, volume levels, per-scene music
- `rules/sound-effects.md`: SFX prompt library and timing to visual events
- `rules/elevenlabs-advanced.md`: voice cloning, voice library, audio isolation, multi-voice scripts
- `rules/stock-footage-workflow.md`: Pexels search, download, attribution
- `rules/video-analysis.md`: TwelveLabs indexing, search and clip selection
- `rules/image-generation.md`: image prompts and provider choice (Replicate, Pexels, optional KIE)
- `rules/video-generation.md`: clip prompts, provider choice, image-to-video pipeline
- `rules/replicate-models.md`: Replicate model shortlist and the search → schema → predict → download workflow
- `rules/imagineart-models.md`: optional ImagineArt provider, live catalog, submit → poll → download via `scripts/imagineart.mjs`
- `rules/captions-workflow.md`: TikTok-style caption presets on top of the official captions flow
- `rules/animation-presets.md`: text-animation recipes in the official markup style
- `rules/data-visualization.md`: animated charts, dashboards and counters
- `rules/visual-effects.md`: what to use from the official effects, plus letterbox and glitch
- `rules/ci-rendering.md`: GitHub Actions workflows for automated renders
- `rules/asset-management.md`: naming, `public/` layout, `staticFile()` mistakes

For 3D, transitions, light leaks, Lottie, fonts and the other Remotion APIs, use the official `remotion-markup` skill directly.

## Key principles

1. **Audio drives timing.** Generate the voiceover per scene first, measure each file in `calculateMetadata`, and size the scenes and composition from that. Durations in frames are integers: use `Math.ceil`.
2. **Preview first.** Start Studio as soon as the project runs, so the user watches assets land and can steer. Render only when asked, or for `review-video`.
3. **Generate with tools, write markup with the official skills.** MCP tools make the files; the official skills say how to place them (`<Audio>` and `<Video>` from `@remotion/media`, timing props, effects).
4. **Preserve user changes.** If the user edited the code between turns, keep their edits.
