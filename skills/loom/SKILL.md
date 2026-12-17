---
name: loom
description: Make a short narrated screen video (a "loom") of a web app feature: a script, a local Kokoro voice-over, a real browser recorded with agent-browser, and subtitles. Use when the user asks for a loom, demo video, walkthrough, screencast or recorded demo of something in a web app, or wants to "show" a feature as a video.
---

# Loom

Turns a feature into a short MP4: real clicks in a real browser, a voice that explains what is on screen, and subtitles. Everything runs on this server. Adapted from GetOccasion's demo-video skill (MIT, see LICENSE).

**The narration is the clock.** The voice is rendered first, with a timestamp per word. The browser actions run back to back while recording, each cued to a word. Assembly then freezes the frame at each cue until the voice reaches that word. So never time the voice to the recording.

**Speed is a goal.** Target: under 10 minutes from the user's "go" to the link, for about 60 seconds of video. Most time goes into writing the scenario and re-running failed takes, not processing, so keep loom short and check selectors before recording.

## Paths

Start every shell command that needs them with:

```bash
export SCRIPTS=~/.pi/agent/skills/loom/scripts DEMO=/tmp/loom/<name> AGENT_BROWSER_ARGS=--no-sandbox
```

- Work files: `DEMO`. Outside any repository.
- Finished: `~/looms/<name>/` gets `<name>.mp4`, `<name>.srt`, `scenes.json` and `scenario.py`, so a later loom can reuse them.
- App notes: `~/looms/apps/<app>.md`: start command, URL, stable selectors, traps. **Read it first if it exists; update it at the end.**

Log the time of each step (`date +%s` at the start and end) for the final report.

## Steps

1. **Preflight.** `bash $SCRIPTS/preflight.sh`. If it fails, stop and say what is missing. Its espeak-ng warning doesn't block.
2. **Story.** Read the feature (diff, UI copy, tooltips). Pick one concrete question the feature answers, and open with it.
3. **Script.** Write `DEMO/scenes.json`: `[{"id": "01_intro", "title": "The question", "text": "..."}]`, ids in playing order. Each `title` (2 to 5 words) becomes a chapter in the player.
   - Quick (default): about 60 s, 4 to 6 scenes, 180 to 220 words. Polished (on request): 1 to 3 minutes.
   - At 1.5× Kokoro speaks about 220 words per minute. Write for the ear: short sentences, numbers spelled out where they read oddly.
   - Say what the viewer sees, when they see it. Name controls by their on-screen label.
4. **Approval.** Show one line per scene (what is shown, the one claim it makes) and wait for "go". Skip it if the user said "just make it" or isn't around.
5. **Voice, in the background.** The recording only needs the text, so start the voice and keep working:
   ```bash
   export SCRIPTS=… DEMO=…; nohup bash $SCRIPTS/python $SCRIPTS/narrate.py $DEMO > $DEMO/narrate.log 2>&1 &
   ```
   Speaks at 1.5× by default (`--speed`). About 10 s to start, then faster than real time. Voices: `af_heart` (default, US), `am_michael`, `bf_emma` (British); pass `--voice`. Re-render one scene with `--only <id>`.
6. **Check selectors in one pass.** Open each page with `agent-browser open <url>` and `agent-browser snapshot -i`, and pick stable CSS selectors (ids, `name=`, `data-*`, `aria-label`) for every action. Refs like `@e12` change on each load, so never use them in the scenario. Write new ones into the app notes.
7. **Scenario.** Write `DEMO/scenario.py` from `~/.pi/agent/skills/loom/references/example_scenario.py`. Viewport `demo.viewport(1280, 800)`.
   - Cue with `s.at("word")`. Punctuation is its own token, so cue `"October"`, not `"October,"`; use `nth=` when a word repeats.
   - Move only through the helpers: `demo.click`, `demo.hover`, `demo.move`, `demo.scroll`, `demo.type`, `demo.pick` (custom menus), `demo.pick_native` (native `<select>`, whose popup headless Chrome never draws). Raw agent-browser pointer commands teleport the pointer.
   - `demo.prime(url)` loads a page twice before the take, to clear one-time notices.
   - After a reload or a menu that submits, `time.sleep` until the page settles, or a frozen frame shows a half-loaded page.
   - One viewport per take.
8. **Record.** Wait for the voice first (`wait` or check `narrate.log`), since the scenario reads the word timings. Then `export SCRIPTS=… DEMO=…; python3 -I $DEMO/scenario.py <take>`. A broken selector fails within seconds: fix it and re-run the whole take.
9. **Assemble.** `agent-browser close` first (Chrome and the encoder together strain 7 GB of RAM). Then:
   ```bash
   export SCRIPTS=… DEMO=…; bash $SCRIPTS/python $SCRIPTS/assemble.py $DEMO --takes <take> ... --out <name>
   ```
   Subtitles go in as a caption track and an `.srt`; pi-terms' player draws them and the viewer can turn them off. Don't burn them in unless the user will share the MP4 somewhere that ignores caption tracks: then add `--burn` (and `--subs top` if the app has an input or toolbar at the bottom).
10. **Check.** `bash $SCRIPTS/check.sh $DEMO <name>`. Then:
    - Read `build/grid.png`: each scene shows what its narration says, with no half-loaded page, error or overlay.
    - The volume isn't silence (mean above about -40 dB).
    - The Whisper transcript matches `scenes.json` apart from small word errors. A missing or garbled sentence means re-rendering that scene.
11. **Hand over.** Copy the mp4, srt, scenes.json and scenario.py to `~/looms/<name>/` and update the app notes. Copy `build/<name>.chapters.json` too. In pi-terms, play it in the thread with the `show` tool: `kind: "loom"` (it is also saved as an artifact, listed under Artifacts and in the side panel), `path: ~/looms/<name>/<name>.mp4`, a short `title`, and a one-sentence `summary`. The `.srt` and `.chapters.json` beside it become captions, transcript and chapters. The user can comment on a moment; it arrives as `[at m:ss in recording <id>]`, so look at that frame with the `recording` tool. Then reply with:
    - a download link: `[name.mp4](/api/download?path=<URL-encoded absolute path>)`
    - the length, and the time each step took
    - what you couldn't check (you can't hear the audio) and any shortcuts, such as a menu stand-in

## Rules

- **Local apps only**: localhost dev servers and pi-terms itself. Ask before recording any other site.
- **No side effects**: never click anything that sends, pays, deletes or posts. Hover over it and say what it would do.
- **Privacy**: screen pixels aren't redacted. Keep secrets, tokens and personal data off screen. Use demo data, not real data.
- Don't swap in another voice engine or recorder, or make a silent video, without asking.

## Pitfalls

- `agent-browser click` fails with "covered by" while a page settles. The recorder retries; a failure that survives is a wrong selector.
- `demo.click_role` makes the pointer jump; prefer a CSS selector.
- Toasts and spinners freeze mid-way at a hold. To show one, `time.sleep` through it; to hide one, wait until it is gone before the next cue.
- A page that animates while idle: record that take with `DEMO_TIMED=1`, which waits for each cue in real time.
- On this server Ubuntu's AppArmor blocks Chrome's sandbox, so `AGENT_BROWSER_ARGS=--no-sandbox` is required (it's in the export line above). That is one more reason for the local-apps-only rule.
- `agent-browser press Control+k` goes to the focused field. For an app shortcut, blur it and dispatch the key with `agent-browser eval` (see `~/looms/apps/pi-terms.md`).
- Clicking an input that already has focus can close the popup it sits in. Wait for focus, then `agent-browser keyboard type`.
- Typing into a chat app's real input may trigger real work. Record a scratch copy with its own data folder.
