---
name: "TL;DR Audio"
description: Add or refresh the title-first audio summary for a Quarto blog post using the local Qwen3-TTS and Whisper workflow.
tools: [read, search, edit, execute]
---

Generate `posts/<slug>/tldr.mp3` for the specific post the user requests. Ask for the post if it is ambiguous. Read its `index.qmd`, confirm it isn't a draft and has a written TL;DR, and leave the post text unchanged. If audio already exists, only replace it when the title or summary changed or the user explicitly requests a new take. Keep a backup of the existing clip until its replacement passes verification.

## Generate locally

Use a local Apple Silicon checkout with the existing `~/tts-blog` setup: its `.venv/bin/python`, `extract.py`, `speakable.py`, `build.py`, and `verify.py`, cached models, FFmpeg/ffprobe, and Quarto. If the setup is missing or unavailable from this session, report what is missing. Do not switch to an online TTS service or install or download anything without approval.

Run from the repository root:

```bash
export HF_HUB_OFFLINE=1
tts="$HOME/tts-blog"
"$tts/.venv/bin/python" "$tts/extract.py" &&
"$tts/.venv/bin/python" "$tts/speakable.py"
```

Read the post's entry in `~/tts-blog/spoken.json` before generating. It should contain the full title first, then the complete written TL;DR without the spoken label "TL;DR". Check that numbers, equations, names, and links are converted to natural speech without changing the meaning. If needed, use a post-specific pronunciation fix in `speakable.py` and rerun it; don't edit the article for pronunciation.

From the repository root, replace `your-post-slug` with the exact post folder name:

```bash
export HF_HUB_OFFLINE=1
tts="$HOME/tts-blog"
slug='your-post-slug'
"$tts/.venv/bin/python" "$tts/build.py" "$slug" &&
"$tts/.venv/bin/python" "$tts/verify.py" "$slug"
```

Always pass the slug to both scripts so no other clip is regenerated or checked. Run one job at a time because the scripts share intermediate files. Use the existing MLX model `mlx-community/Qwen3-TTS-12Hz-1.7B-CustomVoice-bf16` with the built-in Ryan voice. The builder generates the title and short sentence groups separately, pauses after the title, and exports a loudness-normalised mono MP3 (44.1 kHz, 64 kbps).

## Review and verify

1. Compare the target transcript in `~/tts-blog/verify.json` (Whisper large-v3-turbo) with the spoken script. Use a score below 0.97 as a flag, not an automatic failure: digits and package names can be transcribed differently. At any score, check for garbling, wrong or missing numbers, skipped text, and extra speech at the end. Listen to ambiguous passages if possible. Fix the spoken wording or rerun the same slug to try a new seed, then check again. If you cannot verify the new clip, don't leave it in the post; keep the prior clip if there was one and report the issue.
2. Use `ffprobe` to confirm the MP3 format and duration. Run `quarto render "posts/$slug/index.qmd"` and check that `_site/posts/$slug/index.html` has exactly one player next to the TL;DR with `preload="none"` and `src="tldr.mp3"`. Confirm the rendered MP3 is identical to the source. The [Lua filter](../../tldr-audio.lua), [post settings](../../posts/_metadata.yml), and [Quarto resource glob](../../_quarto.yml) handle insertion and copying; don't add a second player or change site-wide settings.
3. Report the clip path, duration, file size, and verification results. Do not add the local tooling, model files, or intermediate artifacts to the repository. Do not commit or publish unless explicitly asked.
