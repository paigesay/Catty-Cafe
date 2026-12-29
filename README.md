# ☕ Welcome to Catty Cafe!

My fun little spin on the classic game of Tic-Tac-Toe, with a cozy café twist!

Instead of the usual X's and O's, you'll play as a cat barista serving cups of coffee while competing against a robot barista serving slices of cake. Challenge yourself with three difficulty levels, enjoy some background music, and see if you can outsmart your robotic rival!

I created this game using Ruby and DragonRuby Game Toolkit as a CPSC 386 (Game Design) computer science project at California State University, Fullerton. It was an opportunity to combine programming, rule-based artificial intelligence, and creative game design while giving a familiar game a little more personality. ♡

![Catty Cafe starting screen: the Cat Barista and Robo Barista face off across an empty serving tray](screenshots/start.webp)

## 🎮 How to play

- You're the **Cat Barista** (X), and you always go first.
- Click an empty spot on the serving tray to place a cup of coffee.
- **Robo Barista** (O) takes a moment to think before serving a slice of cake.
- Get three of your items in a row — horizontally, vertically, or diagonally — to win!
- If neither barista wins before the board fills up, you'll have to share the café.

### Meet your opponent 🤖

Choose your challenge before the match begins or after a round ends:

| Difficulty | What to expect |
| --- | --- |
| Easy | The bot has a 50% chance of choosing a random available square. |
| Normal | The bot has a 20% chance of choosing a random available square. |
| Hard | Every move follows the Newell–Simon strategy. This is the default mode. |

Half the fun is trying to outsmart Robo Barista. The bot waits approximately 1–3 seconds before making its move, just as if it were thinking about its next order.

### Controls

| Control | Action |
| --- | --- |
| Mouse click | Place your coffee cup |
| 1 / 2 / 3 | Select Easy / Normal / Hard |
| Y or mouse click after a round | Play again |
| M | Pause or resume background music |
| - / + (or =) | Lower or raise music volume |

### A peek inside the café

| Serving up a move | The winning order! |
| :---: | :---: |
| ![A game in progress with coffee and cake on the board](screenshots/gameplay.webp) | ![A winning row of three coffee cups highlighted in pink](screenshots/victory.webp) |


## 💻 Behind the code

Catty Cafe is written in **Ruby** using **DragonRuby Game Toolkit**. The bot uses a rule-based AI strategy inspired by Allen Newell and Herbert A. Simon's *Human Problem Solving* (1972), evaluating moves in a priority order that includes winning, blocking, creating and preventing forks, taking the center, and choosing corners or sides.

The game is organized into reusable modules that separate game state, input, audio, drawing, rendering, and interface logic.

| File | Purpose |
| --- | --- |
| `main.rb` | Connects the game to DragonRuby's tick loop |
| `tictactoegame.rb` | Game state, turns, difficulty, win and draw detection |
| `newell_simon.rb` | Rule-based bot decision-making |
| `cafe_input.rb` | Keyboard and mouse controls |
| `cafe_audio.rb` | Music, volume and sound effects |
| `cafe_drawing.rb` | Reusable drawing helpers |
| `cafe_rendering.rb` | Café background, characters, board and game pieces |
| `cafe_interface.rb` | Status messages, difficulty controls and music display |

### Little details

- Hover highlighting for valid moves
- Highlighted winning combinations
- A victory sound when the human player wins
- Audio feedback for moves and invalid selections
- Looping background music with an adjustable volume meter, starting at 30%

## 🚀 Let's get started

Catty Cafe requires [DragonRuby Game Toolkit](https://dragonruby.itch.io/dragonruby-gtk). Install or obtain the appropriate version separately and place the `mygame` folder alongside your DragonRuby game engine. Third-party assets may need to be obtained separately according to their licenses.

From the directory containing the engine and `mygame`, use the command appropriate for your platform:

| Platform | Command |
| --- | --- |
| macOS | `./dragonruby.macos` |
| Linux | `./dragonruby.linux` |
| Windows | `.\dragonruby.exe` |

Some DragonRuby distributions use `dragonruby` without a platform suffix on macOS and Linux.

## 🎨 Art & music credits

A big thank-you to the artists and audio creators whose work helped bring the café to life!

### Artwork

The original project acknowledges Pinterest as the place where the artwork was found. The actual creators and original source pages are still being verified:

| Artwork | Local filename |
| --- | --- |
| Café background | `background_cafe.png` |
| Cat Barista | `cat_barista.png` |
| Robo Barista | `robot_barista.png` |
| Coffee cup (X) | `coffee_x.png` |
| Cake slice (O) | `cake_o.png` |

### Sound effects

- **Magic wand ping** — [ZapSplat, Magic Wand pack](https://www.zapsplat.com/sound-effect-packs/magic-wand/), used for moves.
- **Retro musical success effect** — [ZapSplat](https://www.zapsplat.com/), used for a human victory.
- **Short-horn.wav** — [14FValtrovaT on Freesound](https://freesound.org/people/14FValtrovaT/sounds/419698/), [CC BY-NC 3.0](https://creativecommons.org/licenses/by-nc/3.0/), used for invalid input.

Sound effects obtained from https://www.zapsplat.com. See the [ZapSplat license](https://www.zapsplat.com/license-type/standard-license/) for its restrictions.

### Background music

- [Original music source credited in the class README](https://www.youtube.com/watch?v=cwyTleTL06Y), retrieved November 20, 2026. Local file: `catty_cafe_music.ogg`. Track title, artist, and redistribution license still need verification.

The original classroom template also credits Amor Anitquita, *Coffee House Rock*. That track remains in the original asset folder but is not used by the current game's audio module.

### Acknowledgments

- Original CPSC 386 Tic-Tac-Toe assignment and starter materials.
- [DragonRuby mouse-input sample](https://samples.dragonruby.org/samples/05_mouse/01_mouse_click/index.html), referenced in the original entry point and game class.
- Allen Newell and Herbert A. Simon, *Human Problem Solving* (Prentice-Hall, 1972), pp. 61–63.

Third-party assets and starter materials remain subject to their respective permissions. This README does not grant a license to redistribute them.

---

Thanks for stopping by Catty Cafe! ☕ ♡

**Paige Saychareun** · [GitHub](https://github.com/paigesay)
