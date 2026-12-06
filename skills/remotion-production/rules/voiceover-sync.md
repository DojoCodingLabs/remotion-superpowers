# Voiceover Sync — Per-Scene TTS & Timing

Official `remotion-markup` (audio.md) says to use audio the user supplies or generates with their chosen tools, measure each file with `getAudioDuration` and set the durations in `calculateMetadata`. This plugin owns the generation half: the audio comes from the official ElevenLabs `text-to-speech` skill, through the one generation script in `audio-integration.md`. What this rule adds is one file per scene, the names, the voice choice and the per-scene sizing.

## Generating Voiceover

Split the approved script into scenes and put one entry per scene in the script's `voiceover` list:

```ts
const voiceover = [
  { name: "vo-scene1", text: "Welcome to our app." },       // this scene's narration only
  { name: "vo-scene2", text: "Everything in one place." },  // vo-scene3, vo-scene4, ...
];
```

Run `node scripts/generate-audio.ts` from the project root. Each line lands at `public/vo-sceneN.mp3`; existing files are skipped, so delete one to regenerate just that line. The script reports **no duration**; measure the files as shown below.

- **Model:** `eleven_v4` (the official default, up to 100,000 characters per request). It takes only `stability` and `similarity_boost`, with no `style` or `speed`: steer delivery with audio tags (`[excited]`, `[whispers]`) and punctuation instead. For a long single read that has to stay very even, `eleven_multilingual_v2` is the official alternative.
- **Language:** pass `languageCode` (e.g. `"es"`) for non-English narration, per the official skill.

**Drafts:** if you added the optional remotion-media server, KIE `generate_speech` makes cheap drafts (`text`, `output_name: "vo-scene1"`, `voice: "Eric"`, max 5000 characters). Suno and the other KIE-resold models aren't licensed by their owners through KIE. Use KIE audio for drafts and internal work, and generate final commercial audio with ElevenLabs.

## Voice Selection Guide

Set `VOICE_ID` in the script once and use the same voice for every scene of one narrator.

**Never hardcode a voice name or ID from memory.** ElevenLabs retired its legacy voices (Rachel, Charlotte, Josh and others), so remembered IDs fail. List or search the voices first and take the ID from the result: `client.voices.search()` for the account's voices, `client.voices.getShared()` for the shared library (see "Voice Library" in `elevenlabs-advanced.md`). The official `text-to-speech` skill defaults to **George** (`JBFqnCBsd6RMkjVDRZzb`). Free plans get a 402 error on Voice Library voices, so on a free plan pick from the account's own voices.

Cloned voices and several speakers in one script are covered in `elevenlabs-advanced.md` too.

KIE drafts use voice names instead of IDs; take them from the `generate_speech` tool's schema (default Eric).

## Sizing Scenes from the Audio

Measure each scene file with `getAudioDuration` in `calculateMetadata`, as official `remotion-markup` (audio.md) says. Create `get-audio-duration.ts` (Mediabunny) exactly as the official `remotion-multimedia` skill shows (get-audio-duration.md), then:

```tsx
import { CalculateMetadataFunction, staticFile } from "remotion";
import { getAudioDuration } from "./get-audio-duration";

// Match the fps on this composition's <Composition> registration.
const compositionFps = 30;
const PADDING_FRAMES = 15; // breathing room after each line

const SCENE_AUDIO_FILES = ["vo-scene1.mp3", "vo-scene2.mp3", "vo-scene3.mp3"];

export const calculateMetadata: CalculateMetadataFunction<Props> = async ({
  props,
}) => {
  const durations = await Promise.all(
    SCENE_AUDIO_FILES.map((file) => getAudioDuration(staticFile(file))),
  );

  const sceneDurations = durations.map(
    (seconds) => Math.ceil(seconds * compositionFps) + PADDING_FRAMES,
  );

  return {
    durationInFrames: sceneDurations.reduce((sum, d) => sum + d, 0),
    props: { ...props, sceneDurations },
  };
};
```

- Keep `fps`, `width` and `height` inline on `<Composition>`; return only what depends on the audio.
- Inside the component, read `const { fps } = useVideoConfig()` and use `sceneDurations` for each scene's `durationInFrames`. Place each scene's `<Audio>` from `@remotion/media` inside that scene, following official audio.md.
- If scenes are joined with `<TransitionSeries>`, subtract the transition overlaps from the total (official transitions.md).
- When a scene's line is regenerated, Studio re-runs `calculateMetadata` and the timing updates by itself.

## Captions from the Voiceover

Caption each `vo-sceneN.mp3` on its own with the official `remotion-captions` flow (word-level, `npx remotion whisper transcribe`), or with the ElevenLabs Scribe fallback when local transcription can't run. `captions-workflow.md` has both routes and the TikTok-style presets.

## Best Practices

1. **Generate voiceover FIRST** — it determines the video's pacing
2. **One file per scene** — regenerating a line never shifts the other scenes
3. **Add padding** — a few frames after each line, plus 1-2 seconds at the start or end if the visuals need room
4. **Break scripts into short sentences** — easier for TTS and for scene matching
5. **Listen in Studio before building visuals** — Studio is already open; play the scene
6. **Use captions** — for accessibility and muted autoplay
7. **Volume levels** — voiceover at 1.0, music at 0.1-0.2 under narration, SFX at 0.5-0.8 (see `audio-integration.md`)
