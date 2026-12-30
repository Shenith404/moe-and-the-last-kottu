# Moe and the Last Kottu

It is midnight at the market. One plate of legendary kottu is left, and Moe is number 200 in the queue.
Pick a plan. It will go wrong. That is the good part.

![The main menu](publishing/screenshots/menu.png)

A short, silly choice comedy for Windows. Watch the scene, pick a card, and see what happens.
A few choices work. Most of them fail, and every fail is worth seeing.

- 2 missions, 15 scenes, 49 choices and 6 endings
- A gallery with 41 things to collect
- Fully voiced, with subtitles
- Slapstick only: no blood, no gore, no swearing

## Play

1. Download the zip from the [Releases](../../releases) page.
2. Unzip it and run `MoeAndTheLastKottu.exe`. There is nothing to install.

The game is not signed, so Windows may show "Windows protected your PC". Choose "More info", then "Run anyway".

**Controls:** mouse, or keys 1 to 5. Esc pauses. Hold Space to skip a scene you have already seen.
Click a character while you are choosing and see what happens.

**System:** Windows 10 or 11, 64-bit. No internet needed. No accounts, ads or data collection.

![A choice](publishing/screenshots/choice_m1_s2.png)

## Build it yourself

The game is made with [Godot 4.8](https://godotengine.org). Open the folder in Godot and press Play.
The story is in `data/story_source.txt`, and every spoken line is listed in `data/voice_lines.csv`.

## How it was made

The code, art, animation, script, music and sound effects were made with the help of an AI assistant.
The art is drawn by the game's own code. The spoken lines are computer voices made with the Kokoro-82M voice model.
No AI content is created while the game is running.

Everything from outside the project (engine, font, voice model) is listed with its licence in [CREDITS.md](CREDITS.md).
