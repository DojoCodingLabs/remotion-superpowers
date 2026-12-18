#!/usr/bin/env node
// Generate an image or clip with ImagineArt and download it into the project.
//
//   node scripts/imagineart.mjs image --prompt "..." --aspect-ratio 16:9 \
//     --out public/images/img-hero.png
//   node scripts/imagineart.mjs video --model seedance-2.5 --prompt "..." \
//     --duration 5 --aspect-ratio 16:9 --out public/footage/clip-city.mp4
//
// The key comes from IMAGINE_API_KEY (Claude Code plugin users: the
// "ImagineArt API key" option). It is never printed or passed as an argument.
// Models and their inputs are read from the live catalog, so a field the
// model does not accept fails here instead of at the API.
import { mkdir, writeFile } from "node:fs/promises";
import { dirname } from "node:path";
import { pathToFileURL } from "node:url";

const DEFAULTS = { image: "imagineart-2.0", video: "seedance-2.5" };

export function parseArgs(argv) {
  const [kind, ...rest] = argv;
  if (kind !== "image" && kind !== "video") {
    throw new Error("usage: imagineart.mjs <image|video> --prompt \"...\" --out <path> [--model <id>] [--aspect-ratio <r>] [--duration <s>] [--resolution <r>] [--input '<json>']");
  }
  const opts = { kind, model: DEFAULTS[kind], input: {} };
  for (let i = 0; i < rest.length; i += 2) {
    const flag = rest[i];
    const value = rest[i + 1];
    if (value === undefined) throw new Error(`missing value for ${flag}`);
    if (flag === "--model") opts.model = value;
    else if (flag === "--out") opts.out = value;
    else if (flag === "--prompt") opts.input.prompt = value;
    else if (flag === "--aspect-ratio") opts.input.aspect_ratio = value;
    else if (flag === "--resolution") opts.input.resolution = value;
    else if (flag === "--duration") opts.input.duration = Number(value);
    else if (flag === "--input") Object.assign(opts.input, JSON.parse(value));
    else throw new Error(`unknown flag ${flag}`);
  }
  if (!opts.out) throw new Error("--out is required, e.g. public/images/img-hero.png");
  return opts;
}

export function checkInput(model, kind, input) {
  if (model.type !== kind) throw new Error(`${model.id} is a ${model.type} model, not ${kind}`);
  const fields = new Map(model.inputs.map((f) => [f.name, f]));
  for (const key of Object.keys(input)) {
    if (!fields.has(key)) throw new Error(`${model.id} does not take "${key}" (takes: ${[...fields.keys()].join(", ")})`);
  }
  for (const field of model.inputs) {
    const value = input[field.name];
    if (field.required && (value === undefined || value === "" || (Array.isArray(value) && value.length === 0))) {
      throw new Error(`${model.id} needs "${field.name}"`);
    }
    if (Array.isArray(value) && field.max_items && value.length > field.max_items) {
      throw new Error(`${model.id} ${field.name} takes at most ${field.max_items} items`);
    }
    if (value !== undefined && field.values && !field.values.includes(value)) {
      // The catalog spells enums its own way (Seedance resolution is
      // "720P", Kling duration is the string "5"): send its spelling when
      // the value matches apart from case or type.
      const match = field.values.find((v) => String(v).toLowerCase() === String(value).toLowerCase());
      if (match === undefined) {
        throw new Error(`${model.id} ${field.name} must be one of: ${field.values.join(", ")}`);
      }
      input[field.name] = match;
    }
  }
}

async function api(base, key, path, init = {}) {
  const res = await fetch(`${base}${path}`, {
    ...init,
    headers: { Authorization: `Bearer ${key}`, "Content-Type": "application/json", ...init.headers },
    signal: AbortSignal.timeout(60_000),
  });
  const body = await res.json().catch(() => ({}));
  if (!res.ok) {
    const detail = JSON.stringify(body).split(key).join("[redacted]").slice(0, 300);
    const error = new Error(`ImagineArt ${init.method ?? "GET"} ${path} failed (${res.status}): ${detail}`);
    error.status = res.status;
    throw error;
  }
  return body.data !== undefined && body.pagination === undefined ? body.data : body;
}

export async function generate(opts, { base, key, fetchImpl = fetch, sleep, pollMs, timeoutMs = 600_000 } = {}) {
  const models = [];
  let cursor;
  for (let page = 0; page < 10; page++) {
    const catalog = await api(base, key, `/models?limit=100${cursor ? `&cursor=${encodeURIComponent(cursor)}` : ""}`);
    models.push(...(Array.isArray(catalog) ? catalog : catalog.data ?? []));
    cursor = catalog.pagination?.has_more ? catalog.pagination.next_cursor : undefined;
    if (!cursor) break;
  }
  const model = models.find((m) => m.id === opts.model);
  if (!model) throw new Error(`unknown model "${opts.model}", see GET ${base}/models`);
  checkInput(model, opts.kind, opts.input);

  let generation = await api(base, key, `/${opts.kind}/generate`, {
    method: "POST",
    body: JSON.stringify({ model: opts.model, input: opts.input }),
  });
  const wait = sleep ?? ((ms) => new Promise((r) => setTimeout(r, ms)));
  const interval = pollMs ?? (opts.kind === "image" ? 3_000 : 5_000);
  const deadline = Date.now() + timeoutMs;
  while (generation.status !== "completed" && generation.status !== "failed") {
    if (Date.now() > deadline) throw new Error(`generation ${generation.id} still ${generation.status} after ${timeoutMs / 1000}s`);
    await wait(interval);
    try {
      generation = await api(base, key, `/generations/${generation.id}/status`);
    } catch (err) {
      // A transient poll failure must not lose a generation that is
      // already running (and paid for) upstream; keep polling to deadline.
      if (err.status !== 429 && !(err.status >= 500)) throw err;
    }
  }
  if (generation.status === "failed") throw new Error(`generation ${generation.id} failed: ${generation.error ?? "no error detail"}`);
  const outputs = opts.kind === "image" ? generation.images : generation.videos;
  const url = outputs?.[0]?.url;
  if (!url) throw new Error(`generation ${generation.id} completed without an output URL`);
  const file = await fetchImpl(url, { signal: AbortSignal.timeout(120_000) });
  if (!file.ok) throw new Error(`downloading the output failed (${file.status})`);
  await mkdir(dirname(opts.out), { recursive: true });
  await writeFile(opts.out, Buffer.from(await file.arrayBuffer()));
  return { id: generation.id, model: opts.model, out: opts.out };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const key = process.env.IMAGINE_API_KEY || process.env.CLAUDE_PLUGIN_OPTION_IMAGINE_API_KEY;
  if (!key) {
    console.error("Set IMAGINE_API_KEY first (Claude Code: the ImagineArt API key plugin option). Get one at https://platform.imagine.art");
    process.exit(2);
  }
  try {
    const result = await generate(parseArgs(process.argv.slice(2)), {
      base: process.env.IMAGINE_API_BASE || "https://api.imagine.art/v1",
      key,
    });
    console.log(JSON.stringify(result));
  } catch (err) {
    console.error(err.message);
    process.exit(1);
  }
}
