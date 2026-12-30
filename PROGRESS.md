# Progress: Moe and the Last Kottu

Last update: 30 December 2026, 23:06

## Where we are

| Phase | State |
|---|---|
| 1 Setup | Done |
| 2 Script | Done. **Waiting for your review** |
| 3 Style | Done. **Waiting for your review** |
| 4 Test scene 1.1 | Done. **Waiting for your review** |
| 5 Mission 1 | Done, tested |
| 6 Mission 2 | Done, tested |
| 7 Menus, saves, settings, gallery | Done, tested |
| 8 Testing | Running |
| 9 Windows release | Export settings ready |
| 10 Publishing pack | Written, in `publishing/` |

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
| `fps.gd` | Drawing speed |
| `leave.gd` | The game closes with no warnings |
| `film.gd`, `shots.gd` | Pictures of any scene |
