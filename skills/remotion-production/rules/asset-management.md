# Asset Management — Organizing Generated Media

## Overview

Remotion projects accumulate many generated assets — audio, video, images, captions. Consistent organization prevents broken references, makes projects maintainable, and ensures `staticFile()` calls work reliably.

## Where Files Land

There is one convention, and it follows from how the tools write files:

| Source | Lands in | How the type is encoded |
|---|---|---|
| Audio script (`scripts/generate-audio.ts`, official ElevenLabs skills) | `public/<name>.mp3`, the `public/` **root** | The `name` in the script: `vo-`, `music-`, `sfx-` |
| Replicate predictions (images and clips, downloaded with `curl -L` within the hour) | `public/images/` and `public/footage/` | Folder plus prefix: `images/img-*`, `footage/clip-*` |
| Captions you transcribe (`captions-workflow.md`) | `public/<source>.captions.json`, and `public/<source>.srt` if exported | Named after the source file |
| Stock you download yourself (Pexels) | `public/footage/` and `public/images/` | Folder plus `stock-` prefix, after `mkdir -p public/footage public/images` |
| Optional add-on: remotion-media (KIE drafts; not bundled) | `public/<output_name>.<ext>`, the `public/` **root** | Prefix in `output_name`: `img-`, `clip-`, `vo-`, `music-`, `sfx-` |
| Hosted SFX (`https://remotion.media/*.wav`) | Nowhere; use the URL as `src` | — |

Generated audio stays at the root with a type prefix; don't create `public/audio/`. Files you download (Replicate outputs, Pexels stock) go into `images/` or `footage/`. If you added the optional remotion-media server, it can't write into subfolders: its files land at the root with the prefix from `output_name`, resolved against the directory the agent was launched from, so start the agent from the Remotion project root.

```
public/
├── vo-scene1.mp3                  # scripts/generate-audio.ts
├── vo-scene2.mp3
├── music-bg.mp3                   # scripts/generate-audio.ts
├── sfx-whoosh-transition.mp3      # scripts/generate-audio.ts
├── vo-scene1.captions.json        # word-level captions (Caption[])
├── vo-scene1.srt                  # optional SRT export
├── footage/                       # downloaded by you
│   ├── clip-city-aerial.mp4       # Replicate prediction
│   └── stock-city-aerial-sunset.mp4
└── images/
    ├── img-hero-office.png        # Replicate prediction
    ├── stock-team-meeting.jpg
    └── logo-white.png
```

## Naming Conventions

### Pattern: `[type]-[description]-[detail]`

This is the `name` in the audio script and the filename you give downloads (and the `output_name` if you use the optional remotion-media tools; no extension there, the tools add it).

| Type | Prefix | Examples |
|---|---|---|
| Voiceover | `vo-` | `vo-scene1`, `vo-scene2-features`, `vo-line03-guest` |
| Music | `music-` | `music-bg`, `music-intro`, `music-bg-jazz` |
| Sound effect | `sfx-` | `sfx-whoosh-transition`, `sfx-pop-text` |
| AI image (Replicate, downloaded) | `images/img-` | `images/img-hero-office.png`, `images/img-bg-gradient-dark.png` |
| AI clip (Replicate, downloaded) | `footage/clip-` | `footage/clip-city-aerial.mp4`, `footage/clip-product-rotate.mp4` |
| Stock footage (downloaded) | `footage/stock-` | `footage/stock-coffee-pouring.mp4` |
| Stock photo (downloaded) | `images/stock-` | `images/stock-team-meeting.jpg` |

Captions take the source file's name: `vo-scene1.mp3` gives `vo-scene1.captions.json` (word-level `Caption[]`) and, if exported, `vo-scene1.srt`. User-supplied SRT files keep their name in `public/` and are read with `parseSrt()`.

### What to Avoid

- `output.mp3`, `image1.png`, `video.mp4` — meaningless names
- `final_v2_FINAL_revised.mp3` — version chaos
- Spaces in filenames — use hyphens instead
- Special characters — stick to alphanumeric, hyphens, dots

## Using staticFile()

Remotion accesses public assets through `staticFile()` with the exact path relative to `public/`. Place them with `<Audio>`/`<Video>` from `@remotion/media` and `<Img>` from `remotion`, following the official `remotion-markup` skill:

```tsx
import { Audio, Video } from "@remotion/media";
import { Img, staticFile } from "remotion";

<Audio src={staticFile("vo-scene1.mp3")} />            // generated: root
<Img src={staticFile("images/img-hero-office.png")} />  // downloaded: subfolder
<Video src={staticFile("footage/stock-city-aerial-sunset.mp4")} />  // downloaded: subfolder
```

### Common Mistakes

| Mistake | Problem | Fix |
|---|---|---|
| `staticFile("/public/vo-scene1.mp3")` | Leading slash and `public/` prefix | `staticFile("vo-scene1.mp3")` |
| `staticFile("./vo-scene1.mp3")` | Relative path prefix | `staticFile("vo-scene1.mp3")` |
| `staticFile("audio/vo-scene1.mp3")` | Generated audio is at the root, not in `audio/` | `staticFile("vo-scene1.mp3")` |
| `staticFile("stock-city.mp4")` | Downloaded footage lives in `footage/` | `staticFile("footage/stock-city.mp4")` |
| `src="/vo-scene1.mp3"` | Not using staticFile | `src={staticFile("vo-scene1.mp3")}` |
| `staticFile("footage/My File.mp4")` | Spaces in filename | Rename to `my-file.mp4` |

The path inside `staticFile()` is relative to the `public/` directory. No leading slash, no `public/` prefix, no `./`.

## The Asset Library (`list_assets`, optional add-on only)

This only applies if you added the optional remotion-media server. `list_assets` is **not** a view of `public/`. It browses the Airtable asset library that remotion-media keeps when `AIRTABLE_API_KEY` is set: files someone backed up with `backup_asset`, each with an AID, filename, description, file type and creation date.

```
list_assets:
  file_type: "audio"   # optional: image, video, audio, subtitle, other
  max_records: 20      # optional, max 100
```

- To reuse a library asset, pull it with `get_asset` (`aid: "A42"`, `target_dir: "public"`). It saves with an AID prefix, so reference that exact filename in `staticFile()`.
- To keep an asset for later projects, `backup_asset` it (`file_path: "public/music-bg.mp3"`, plus a `description`).
- To see what's in the current project, use `ls -R public/`.

## Asset Audit Workflow

Before a render or a `review-video` run, verify all assets are accounted for:

1. **List all assets**: Run `ls -R public/` to see what's in `public/`
2. **Check references**: Search your Remotion source for `staticFile(` calls
3. **Find orphans**: Assets in `public/` not referenced in code (safe to remove)
4. **Find missing**: `staticFile()` calls pointing to files that don't exist (will break render)

```bash
# Quick check for staticFile references in your Remotion code
grep -r "staticFile(" src/ --include="*.tsx" --include="*.ts"
```

## Best Practices

1. **Follow the convention from the start** — generated audio at the `public/` root with a type prefix; downloaded images and clips (Replicate, Pexels) in `images/` and `footage/`
2. **Use descriptive names** — your future self (and Claude) will thank you
3. **Never put assets in `src/`** — only `public/` works with `staticFile()`
4. **Run `ls -R public/` before a render** — catch missing files early
5. **Delete unused assets** — keeps project size manageable for rendering
6. **Keep original and processed separate** — if you edit an audio file, save as a new name
7. **Match naming to code** — if your component is `IntroScene`, name assets `intro-*`
