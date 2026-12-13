# WoW Forever coach for Claude Code

A [Claude Code](https://docs.claude.com/en/docs/claude-code) agent and two skills that help you level a
character in **World of Warcraft: Forever** (the `wowf` game mode). The agent answers questions about
leveling routes, talents, rotation, gear, quests, dungeons, professions and addons. It uses Wowhead's
`/forever/` pages as the source of truth, and it reads your local game files to know your character.

```
you ──► wow-forever agent ──┬─► wowhead-forever skill ──► wowhead.com/forever (browser)
                            └─► wow-forever-device skill
                                  ├── wow-status.sh    level, XP, guide, flight points, addons
                                  ├── wow-quests.sh    quest log and history (Questie + Polestar)
                                  ├── wow-ah-prices.sh auction prices (Auctionator scan data)
                                  ├── wow-market.py    price trends and flips
                                  └── wow-screenshot.sh screenshot of the game window (Hyprland)
```

The scripts only read files. They never send input to the game and never change addon data.

## Requirements

- Claude Code
- WoW Forever installed on Linux (for example with Battle.net in Wine or Lutris)
- Python 3.10 or later and Bash
- The addons that the scripts read: Polestar, Questie and Auctionator
- For screenshots: Hyprland with `grim` and `hyprctl`

## Installation

1. Copy the `.claude` folder into the folder where you start Claude Code (or into `~/.claude`).
2. Set the environment variables. Add them to your shell profile:

   ```bash
   export WOW_GAME_DIR="$HOME/Games/Wow-Forever/World of Warcraft/_forever_"   # default value
   export WOW_CHARACTER="Name-Realm"                                           # your main character
   # Optional: the account folder in WTF/Account. The default is the first folder.
   export WOW_ACCOUNT="123456789#1"
   ```

3. Copy `references/character-example.md` to `references/character.md` and write your character facts.
   `character.md` is in `.gitignore`.
4. Start Claude Code and ask, for example: "What is my next leveling step?" or "Which shield is a good upgrade?".

## Use the scripts directly

```bash
S=.claude/skills/wow-forever-device/scripts
$S/wow-status.sh                 # character status
$S/wow-quests.sh open            # quests in the log
$S/wow-ah-prices.sh 2589         # auction price of one item id
python3 -I $S/wow-market.py      # market report
```

SavedVariables files are written only at logout or `/reload`. Type `/reload` in the game for fresh data.

## Disclaimer

This project is not affiliated with Blizzard Entertainment or Wowhead. World of Warcraft is a trademark of
Blizzard Entertainment. Do not use these tools to automate gameplay.

## Contributing

Contributions are welcome.

1. Fork the repository and make a branch for your change.
2. Make your change. Run `bash -n` on the shell scripts you changed, and test them with your own game install.
3. Do not commit secrets, `.env` files or personal data.
4. Open a pull request. Describe what you changed and why.

For a large change, open an issue first so that we can discuss it.

## License

MIT. See [LICENSE](LICENSE).
