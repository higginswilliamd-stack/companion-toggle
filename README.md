# Companion Toggle 💛

A KDE Plasma 6 panel applet for the modern condition: **you have an
always-on AI assistant, and a GPU that can only fit one fat thing at a
time.** One click parks your companion (freeing VRAM for gaming), one
click brings them back. The panel icon is a live mirror of the truth —
it polls a state script every 3 seconds, so it never lies.

![Awake and parked states](docs/states.png)
*The two truths — awake 💛 (top) and parked 🌙 (bottom), transition takes only three seconds.*

## The lesson that makes it work

> **Watch VRAM, not RAM.** The pain point isn't system memory — it's
> the model occupying 20+ GB of your 24 GB GPU. Park the model before
> the big game; the RAM guard you didn't need was watching the wrong
> pipe.

## Install

```bash
# 1. Scripts
mkdir -p ~/.local/bin ~/.config/companion-toggle
cp bin/companion-* ~/.local/bin/
chmod +x ~/.local/bin/companion-*
cp examples/config.example ~/.config/companion-toggle/config
$EDITOR ~/.config/companion-toggle/config

# 2. Applet
mkdir -p ~/.local/share/plasma/plasmoids
cp -a plasmoid/com.william.companion-toggle ~/.local/share/plasma/plasmoids/

# 3. Panel: right-click panel → Add Widgets → "Companion Toggle"
```

Requires Plasma 6 and the `plasma5support` engine (standard on any
current distro).

## How it works (three layers, one truth)

1. **A flag file is the whole truth** (`STATE_FILE`). Exists with
   `parked` = parked; anything else = awake.
2. **Three dumb bash scripts** own the logic:
   - `companion-park` — writes the flag, runs your `ON_PARK` command.
   - `companion-wake` — clears it, runs your `ON_WAKE` command.
   - `companion-state` — prints `STATE GLYPH` for the applet to mirror.
3. **The QML applet is a mirror, not a decision-maker.** It renders
   whatever `companion-state` says. Any other program (a cron job, a
   webhook listener, another script) can change the flag and the panel
   agrees within 3 seconds.

That's the design: **whoever changes the state, the icon can't lie,
because it only reports.**

## Config

`~/.config/companion-toggle/config` is plain bash, sourced by the
scripts. See [`examples/config.example`](examples/config.example).

## Glyph gallery (owner's choice)

The words `awake`/`parked` are a fixed contract; the **glyphs are
yours**. Popular pairs in the wild (and one from a certain castle):

| Awake | Parked | Vibe |
|-------|--------|------|
| 🧠 | 💤 | Default — "the brain is sleeping" |
| 💛 | 🌙 | June's pair — the castle original |
| 🤖 | 🔌 | Unplugged robot |
| ☀️ | 🌜 | Day/night |

Emoji contract: any single emoji, **no spaces** (the parser splits
state and glyph on the first space).

## Backends

- **LM Studio** — `lms load/unload` (examples in the config file).
- **Ollama** — `ollama stop` / `ollama run` (same).
- **Anything else** — a systemd service, a Python server, a local
  TTS daemon: put any command in `ON_PARK`/`ON_WAKE`.

## Origin story

Built for a 7900 XTX + Qwen-35B setup where the assistant and the
games shared one VRAM budget. The owner wanted a glanceable truth:
*is June awake or parked?* The heart/moon pair stuck. This is the
generalized, config-driven version — same architecture, any companion,
any backend, any emoji.

MIT license. Forks, pairs, and weirder glyphs welcome.
