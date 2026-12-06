# Open questions

Q1–Q19 (Oct 2026 triage, cross-agent, Remotion layering, provider audit, distribution) were all resolved. Their answers are summarised in the project memory and in CHANGELOG 2.1.1–2.3.0.

Research basis for Q20+: `.context/research-2026-12-05.md`.

## Q20 — Scope of the December maintenance release (2026-12-05) — RESOLVED 2026-12-05
Since v2.3.0: `replicate/skills` returns 404, Remotion deleted the voiceover guide we cite, the number of official skills went from 12 to 14, the captions flow moved to Elements, ElevenLabs SFX/STT models moved to v3, CI actions are on removed Node 20, and the ElevenLabs MCP drop is already due.
Recommended: one v2.4.0 PR with all of these.
**Answer:** one v2.4.0 PR with all fixes.

## Q21 — Secrets via `userConfig` for Anthropic's directory (2026-12-05) — RESOLVED 2026-12-05
The directory blocks plugins that read keys from the environment (`env_vars`). Fixing it means Claude-only MCP config (`${user_config.KEY}`) separate from Codex/Gemini.
Recommended: adopt it in v2.4.0, then submit.
**Answer:** adopt userConfig in v2.4.0 (inline Claude MCP config, icon + URLs), then submit.

## Q22 — remotion-media-mcp (KIE): unmaintained, unpatched injection report (2026-12-05) — RESOLVED 2026-12-05
No release since 2026-02-25; issue #7 has no reply after 39 days.
Recommended: remove it from the default bundle and document it as an opt-in.
**Answer:** make it opt-in; default image/clip generation moves to Replicate.

## Q23 — Optional media add-ons to list (Runway, fal, Kling #22) (2026-12-05) — RESOLVED 2026-12-05
Recommended: list Runway and fal; list Kling with a caveat that we're not affiliated and it costs paid credits; answer and close #22.
**Answer:** list Runway, fal and Kling (with caveat); reply to and close #22.

## Q24 — Codex/ChatGPT directory listing (2026-12-05) — LOGGED, not yet asked
That directory accepts only skills-only uploads or a remote OAuth MCP. Decide after Q21 ships.

## Q25 — How to provide STATS_TOKEN for the daily stats workflow (2026-12-05) — OPEN
GitHub's traffic API (clones and views) needs a token with Administration: read on this repo. Actions' built-in token can't read it. The workflow has failed daily since 2026-10-29.
Recommended: a fine-grained PAT scoped to this repo only (Administration: read, Contents: read), created in the browser and stored as the secret.

## Q25 — How to provide STATS_TOKEN for the daily stats workflow (2026-12-05) — RESOLVED 2026-12-05
GitHub's traffic API (clones and views) needs a token with Administration: read; Actions' built-in token can't read it. The workflow had failed daily since 2026-10-29.
Recommended: a fine-grained PAT scoped to this repo.
**Answer:** use Juan's `gh` CLI token. Set as `STATS_TOKEN` on 2026-12-05; the manual run succeeded and wrote the first row to the `stats` branch. If that token is rotated or revoked, the stats workflow fails again until the secret is updated.
