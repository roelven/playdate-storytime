# De Verhalenmachine

A Playdate story game in Dutch for kids aged 6 to 10. The machine starts a story and asks a question. The child picks a word, grinds it up with the crank, and the word becomes a literal part of the story, however absurd. After five words there's an ending that brings every word back, and the child chooses whether the story goes on the bookshelf (which holds the last 20).

![Title](docs/img/titel.png) ![Picking a word](docs/img/kies.png)
![Story](docs/img/vertel.png) ![The end](docs/img/einde.png)

The game is complete without internet. An optional relay lets Claude write the story instead.

## Build and play

```sh
make            # build/Verhalenmachine.pdx
make run        # build and open in the Simulator
make zip        # build/Verhalenmachine.zip for sideloading
make test       # engine and relay tests (needs Lua 5.4 and Node 22+)
```

The SDK is found through `PLAYDATE_SDK_PATH`, `~/.Playdate/config` or `~/Developer/PlaydateSDK`. Sideload the zip at https://play.date/account/sideload/.

| Control | Does |
|---|---|
| Crank | Turn the word reel, grind the word, speed up the text |
| D-pad | Turn the reel |
| A | Choose, next. While text appears: show it all at once |
| B | Different words, back |

The text appears by itself; cranking makes it go faster. The machine does wait for you to crank it; pressing A ten times works too.

## The AI storyteller (optional)

The API key must never be on the Playdate, so the game talks to `relay/`, which talks to Claude.

```sh
cd relay && npm ci
ant auth login   # or set ANTHROPIC_API_KEY, ant CLI: https://platform.claude.com/docs/en/cli-sdks-libraries/cli/quickstart
node try.mjs bos zoektocht stofzuiger kaka spijkers maan vuurtoren   # one story in the terminal
RELAY_TOKEN=$(openssl rand -hex 24) npm start
```

**Is it better than the built-in stories?** `make vergelijk` writes ten AI stories next to ten built-in ones with the same words, and creates `build/vergelijk.html`, where you pick the best without knowing which is which. It also shows waiting time and cost. This calls the paid API. `make vergelijk MODEL=claude-haiku-5-5` tries the cheaper model.

**On your home network:**

```sh
make ai HOST=192.168.1.20   # address of this computer; writes the secret and settings (both gitignored)
make relay                  # keep this running
make zip                    # this build uses the AI, don't share it: the secret is inside
```

This uses plain HTTP, so only do it on a network you trust. The bottom of the title screen says how the last AI story went: "AI werkt", or what went wrong.

As a container, from the repo root: `docker build -f relay/Dockerfile -t verhalenrelay .`, then run it with `ANTHROPIC_API_KEY` and `RELAY_TOKEN`. Put it behind HTTPS, copy `Source/data/relay.example.json` to `Source/data/relay.json` (gitignored), fill in host and token, and rebuild. The token ends up readable inside your `.pdx`, so don't share a build that contains one.

| Variable | Default | |
|---|---|---|
| `MODEL` | `claude-opus-5-6` | Storyteller. `claude-haiku-5-5` is cheaper |
| `CHECK_MODEL` | `claude-haiku-5-5` | Checks typed words |
| `DAILY_TURNS` | 150 | Model calls for stories per day. Near the limit, a running story gets an early ending. Resets on restart, so set a spend limit in the Console too |

If anything fails (no wifi, timeout, bad output, budget), the game carries on with built-in text.

## Safety

- **Typed words:** a blocklist on the device and again in the relay, then a model check that runs alongside the storyteller. A rejected word makes the machine sneeze and turn it into something else. No lecture.
- **Story text:** length, category and blocklist checks, one retry, then the built-in text.
- **Privacy:** recordings never leave the Playdate. The relay keeps stories in memory for an hour and doesn't log words. Typed words do go to Anthropic.
- **Beyond your own family:** follow [Anthropic's guidelines for products minors use](https://support.claude.com/en/articles/9307344-responsible-use-of-anthropic-s-models-guidelines-for-organizations-serving-minors) and the privacy law that applies to children's data.

## Where things are

| | |
|---|---|
| `Source/tales.lua` | Themes, story shapes, every line of story. Start here to add your own |
| `Source/words.lua` | Word bank, articles and plurals for typed words |
| `Source/data/blocklist.txt` | Blocked words, shared with the relay |
| `relay/prompt.mjs` | The storyteller prompt |
| `docs/scenes.md` | Every screen and drawing, with sizes |
| `art/` | Original drawings; `tools/cut_art.sh` cuts them for the game |
| `tools/` | Turns icons and font into 1-bit assets (`npm i && npm run assets`) |

## Tests

```sh
make test
make simulate                      # all six Simulator scenarios (Linux)
lua5.4 tests/story_test.lua        # add "lees" to read sample stories
tests/simulate.sh kies             # plays the game in the Simulator; also typ, live, uitval, opname, toetsen
```

Screenshots land in `build/shots-*`. `opname` and `toetsen` need `xdotool`.

## Not tested yet

- On a real Playdate: how smoothly the new artwork animates
- A real network connection from the Playdate to the relay (the tests fake that connection, then replay the same requests against the real relay)
- The live Claude API: story quality with the final prompt, waiting time and cost
- The Docker image

## Credits

Icons: [OpenMoji](https://openmoji.org), CC BY-SA 4.0, converted to 1-bit; the converted icons in `Source/images/i64` and `i96` carry the same licence. The vacuum cleaner is our own. The machine, heroes, backgrounds and launcher art in `art/` were made for this game with Google Gemini. Font: [Andika](https://software.sil.org/andika/) by SIL, OFL 1.1, designed for beginning readers.
