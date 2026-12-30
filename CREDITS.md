# Credits

The story, jokes, characters, art, animation, sound effects and music were made from scratch for this game.
The art is drawn by the game's own code. The effects are made by `tools/make_audio.py`. The music and the joke stingers are made by `tools/make_music.py`: every tune was written for this game.
Honks, penguin noises and snores are also made by code, not by a voice model.

## Outside items inside the game

| Item | Author | Source | Licence | Where it is used |
|---|---|---|---|---|
| Godot Engine 4.8 | Juan Linietsky, Ariel Manzur and Godot Engine contributors | https://godotengine.org | MIT | The game engine. Its notice ships in `LICENCES.txt` |
| Open Sans font (built into Godot) | The Open Sans Project Authors | https://github.com/googlefonts/opensans | SIL Open Font Licence 1.1 | All text in the game. Its notice ships in `LICENCES.txt` |
| Voice recordings made with Kokoro-82M v1.0 | Model by hexgrad | https://huggingface.co/hexgrad/Kokoro-82M | Apache 2.0 (model and voices) | Files in `audio/voice/`. The model itself is not in the game |

### Kokoro voices used

All are part of the Kokoro-82M repository, under its Apache 2.0 licence. `VOICES.md` in that repository lists extra
conditions (CC BY) only for some Japanese voices, and none of those is used.

| Voice | Characters |
|---|---|
| am_puck | Moe |
| bm_george | Narrator |
| am_fenrir | Chef Clang, small chef |
| bf_emma | Amma |
| bm_lewis | Inspector Mild |
| am_echo | Spoon-Bot |
| bm_daniel | Baron Bland |
| am_onyx | Cat, giant |
| af_sarah | Crowd |
| bf_isabella | Passenger, diner |
| bf_alice | Grandmother |
| am_adam | Door, large man |
| bm_fable | Stranger, waiter |
| af_bella | Announcer |
| am_eric | Driver |
| am_michael | Postal worker |
| am_liam | Parrot |
| am_santa | The bridge |

## Tools used while making the game (not in the game)

| Item | Author | Source | Licence | Where it is used |
|---|---|---|---|---|
| kokoro and misaki (Python) | hexgrad | https://github.com/hexgrad/kokoro | Apache 2.0 | Run the voice model |
| en_core_web_sm 3.8.0 | Explosion | https://github.com/explosion/spacy-models | MIT | English helper that misaki needs |
| PyTorch, spaCy, NumPy, SoundFile (Python) | Their authors | https://pypi.org | BSD / MIT | Used by the voice and audio scripts |
