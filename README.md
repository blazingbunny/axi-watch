# axi-watch

A universal watcher for [AXI](https://github.com/kunchenguid/axi)-convention CLI status commands.

AXI tools ([`no-mistakes`](https://github.com/kunchenguid/no-mistakes)'s `axi` subcommand family,
[`gh-axi`](https://github.com/kunchenguid/gh-axi), [`chrome-devtools-axi`](https://github.com/kunchenguid/chrome-devtools-axi),
and any future `<tool>-axi` build) share a design convention: token-efficient
TOON-ish output, `gate:`/`outcome:`/`error:` markers for state, and structured
exit codes. `axi-watch.sh` polls any such tool's status command, emits its
output only when it changes, and stops on a completion marker or a non-zero
exit — so an agent (or you) can watch a long-running AXI operation without
hand-rolling a polling loop for every tool.

## Usage

```sh
axi-watch.sh [--interval N] [--until REGEX] -- <status-command...>
```

- `--interval N` — poll interval in seconds (default: `15`)
- `--until REGEX` — regex that marks completion, checked against the full
  output on each poll (default: `^(gate|outcome|error):`, matching
  `no-mistakes`'s `axi status` convention)
- Everything after `--` is the actual status command to run and re-run

The script also stops immediately if the wrapped command exits non-zero
(AXI principle #6: structured errors & exit codes) — most AXI tools signal a
real failure this way, so there's no need to pattern-match every tool's
specific error text.

## Examples

```sh
# Watch a no-mistakes pipeline run until it hits a gate or terminal outcome
axi-watch.sh -- no-mistakes axi status

# Slower poll interval
axi-watch.sh --interval 30 -- no-mistakes axi status

# A different tool with a different completion marker
axi-watch.sh --until '^issues:' -- gh-axi
```

### With an agent harness's background-task tooling

Point your harness's polling/monitor primitive at the script instead of
hand-writing the loop inline — each emitted block becomes one notification:

```
Monitor({ command: "bash axi-watch.sh -- no-mistakes axi status", ... })
```

## Why this exists

Watching a long-running AXI pipeline (e.g. `no-mistakes axi run`, which can
take many minutes per step) means polling its status command repeatedly.
Doing that inline, per-call, is where mistakes creep in — wrapping a
polling loop in a shell `timeout` that fires mid-operation and corrupts
state, forgetting to detect a specific tool's completion marker, or just
re-deriving the same loop with a subtly different bug each time. One small,
tested script removes that repeated risk.

## License

MIT
