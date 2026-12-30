# Progress: Moe and the Last Kottu

Last update: 31 December 2026, 00:45

## Where we are

The project is on GitHub (public): https://github.com/Shenith404/moe-and-the-last-kottu
Release v0.1.0 has the Windows zip. After a change: commit, `git push`, and make a new release with the new zip.

All 10 phases are built. The game is in `builds/release/`. **Next: you play it and tell me what to change.**

| Phase | State |
|---|---|
| 1 Setup | Done |
| 2 Script, 3 Style, 4 Scene 1.1 | Done. **Waiting for your review** (you chose "continue until 2:30") |
| 5 Mission 1, 6 Mission 2 | Done, tested |
| 7 Menus, saves, settings, gallery | Done, tested |
| 8 Testing | Done, see the checklist |
| 9 Windows release | Done. **Waiting for your playthrough** |
| 10 Publishing pack | Done, in `publishing/`. **Waiting for your review** |

## "More fun" pass (31 December, after your first playthrough)

You said the game was not funny enough, the music was boring, and it needed to be more creative. Added:

- **Music:** 11 new tunes (kazoo, tuba, honking goose, slide whistle, sudden stops). Each scene has its own. Made by `tools/make_music.py`.
- **Music reacts:** it speeds up as the timer runs out, runs faster during a result, and winds down like a tired record on a fail. Four different "fail" stingers and a kazoo fanfare.
- **Comic words** (BONK! BOOM! HONK!!) on loud effects, with objects flying out of big bangs.
- **Fail screen:** four cat judges hold up score cards, a big word slams down, a fail counter with a teasing line, and now and then a giant goose leans in.
- **Running joke:** Moe gets one more plaster on his hat every 3 fails (up to 4).
- **While choosing:** a goose with a sign, a penguin or a parrot wanders past. A parrot may tow a banner during a result.
- **Click a character** while choosing and they jump and make a noise.
- **Cartoon voices:** `data/voice_style.json` sets how high or low each character speaks. You can edit it.

All of this is in `scripts/ui/chaos.gd`, `scripts/core/sound.gd` and `scripts/core/main.gd`.

**Not done yet:** the story and the spoken jokes are the same as before. If they still feel flat, the next step is to rewrite scenes. I need to know which scenes and what kind of jokes you like.

## Checklist (section 13 of the plan)

| Check | Result |
|---|---|
| 49 options and 5 "too slow" results play and go to the right place | Pass, in the project and in the finished `.exe` |
| 6 endings, 41 gallery entries | Pass |
| Mission 2 openings (3 and the default) | Pass |
| Fast clicking, keys, pausing, restarting | Pass, 1,573 random rounds after the "more fun" pass |
| Last instant of the timer gives one result | Pass, 4 orders in each of the 5 timed scenes |
| Progress kept; missing and damaged saves | Pass |
| Every line has a voice file and a subtitle | Pass, 252 of 252 |
| Text at 1280x720, 1920x1080, 2560x1440, 3440x1440 | Pass |
| No errors or warnings in a full playthrough | Pass |
| 60 fps on this PC | Average 92 to 133 fps in the busiest results at 1920x1080. 99% of frames took under 19 ms. Single slower frames (26 to 142 ms) happen, mostly when the picture changes scene |
| `.exe` runs from another folder | Pass |
| Outside items in `CREDITS.md` | Pass |

## Known bugs

None known.

## Not checked

- Nobody has listened to the voices, the new music and the effects yet. I cannot hear. I only measured length, loudness, gaps and clipping. The new tunes may have notes that sound wrong.
- Fullscreen and the volume sliders were not tried by hand.
- The game was only run on this PC.

## For you to review

1. The script: `data/story_source.txt`
2. The style pictures: `art/source/review/`
3. Scene 1.1 and then the whole game: play it
4. The store text: `publishing/`

## How to

- **Run the game from the project:** `bash tools/checks/godot.sh` (or open the folder in `tools/godot`).
- **Change a line:** edit `data/story_source.txt`, then run `python tools/build_story.py`.
- **Replace a voice, sound or music file:** put your file over the old one with the same name in `audio/`, open the project once in Godot, then export again. No code changes. `data/voice_lines.csv` shows which file belongs to which line.
- **Make missing voice lines:** `tools/venv/Scripts/python.exe tools/make_voices.py` (it never overwrites a file unless you add `--redo`).
- **Export:** `bash tools/checks/export.sh`

## Tests (all in `scripts/tests/`)

| Test | What it proves |
|---|---|
| `compile.gd` | Every script loads |
| `play_all.gd` | Every intro, choice, ending and opening plays and goes to the right place |
| `rules.gd` | Saves, damaged saves, the last instant of the timer, unlocking, gallery |
| `mash.gd` | Random fast clicks, keys, pauses, skips and restarts |
| `text.gd` | No text is cut off, at one window size |
| `fps.gd`, `fps_play.gd` | Drawing speed |
| `poke.gd` | Clicking on characters, passers-by, judges |
| `tools/checks/play_all.sh` | The whole game in parts; any warning is a failure |
| `tools/checks/voice_check.py` | Every voice file: length, loudness, gaps, clipping |
| `leave.gd` | The game closes with no warnings |
| `film.gd`, `shots.gd` | Pictures of any scene |
