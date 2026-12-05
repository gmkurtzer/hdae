# Running HDAE on Local and Non-GPT Models

HDAE instructions were developed primarily against hosted GPT models through
Codex. Local open-weight models and smaller reasoning models can run the same
workflow, but several failure modes live in the local inference stack rather
than in the skill text. Read this reference only when running HDAE on a local
or non-GPT model; it does not change the hosted Codex/GPT workflow or any gate
semantics.

## Runtime guardrails HDAE cannot enforce

Configure these in the inference server or harness before starting an
autonomous HDAE loop:

1. **Set both a reasoning budget and a per-turn output token cap.** Without
   explicit bounds, local reasoning models can spend 20k to 50k tokens planning
   in a single turn without issuing a tool call. Even with a budget enabled,
   complex architecture or debugging steps regularly approach the cap, so the
   bound prevents multi-minute stalled turns without truncating normal tool
   calls.
2. **Use a chat template that accepts mid-conversation system or developer
   messages.** Harnesses such as Codex CLI inject a system or developer message
   after context compaction. Strict templates that enforce "system message must
   be at the beginning" raise a template exception and return HTTP 500, which
   the harness may surface as a generic capacity or "high demand" error instead
   of a template failure. Verify with a synthetic request containing a
   mid-conversation system message before running long sessions.
3. **Disable reasoning preservation across turns when supported.** Replaying
   prior chain-of-thought consumes context budget quickly and triggers earlier
   compaction without improving tool execution.
4. **Watch for intent-only turns.** Smaller models occasionally end a turn by
   announcing the next edit ("Now rewriting...") without issuing a tool call.
   If an interactive or supervised loop goes idle mid-gate with no open
   question, nudge the agent to execute the stated step rather than re-planning.

## Observed behavior on 27B local models

Testing `Qwen3.8-27B` (`Q8_0`, 131,072 context, `q8_0` KV cache, `llama.cpp`
build `11429` / `d812350493`, Codex CLI `0.164.0`) against an early bare-metal
x86-64 UEFI kernel milestone (`gmkurtzer/ginux` `d3692e2` to `a2474cd`, 12
steps, unmodified `tests/qemu/gate.sh`) showed what current HDAE handles and
where human review still matters:

| Capability | HDAE v0.1.1 (`40cd3cf`) | HDAE `main` (`d2032a5`) |
|---|---|---|
| Discovery and mandatory gate alignment | Skipped interview and alignment; started coding on turn 1 | Kept working tree clean, verified baseline, proposed 13-gate map, coverage review, and checkpoint map, and stopped for explicit approval |
| Self-contained gate-bundle layout | Not present in v0.1.1 | Created 13 `GATE.md` bundles (`0` closed in `gates-done/`, `1` through `12` in `gates-todo/`); passed `tests/gate-layout.sh` |
| Mid-conversation system message on compaction | Stock Qwen template raised HTTP 500 ("System message must be at the beginning"); patched 1-line template survived 3/3 compactions unaided | Patched template verified HTTP 200 on mid-conversation `role: "system"` probe |
| Reasoning budget and output cap | Uncapped turns reached 22k to 52k reasoning tokens with no tool call | With `--reasoning-budget 8192` and `-n 32768`, 8 of 102 requests still reached >= 8,000 generated tokens (165,462 total generated tokens across 102 requests) |
| Intent-only turns | Occurred once on turn 1 (required one nudge) | 0 occurrences across a bounded 102-request run (turn 1 + 25-minute turn 2) |

## Practical human-direction adjustments

- **Review architectural details during gate alignment.** Even when a 27B model
  follows the alignment step and stops for approval, it can silently simplify a
  structural constraint from the brief (in the `d2032a5` run, proposing to put
  kernel code inside `boot/efi` despite the milestone requiring a separate
  `kernel` crate). Treat alignment as a real architecture check, not a rubber
  stamp.
- **Keep checkpoints at high-risk boundaries.** Placing checkpoints after core
  foundational gates catches flawed assumptions before hours of downstream
  iteration accumulate.
- **Pair convergence rules with a clear per-step attempt or time limit.**
  "Converge without spinning" stops repeated unchanged retries, while an
  explicit attempt cap (for example, stopping and writing `STUCK.md` after
  three failed attempts on the same defect) helps smaller models escalate
  design errors instead of looping on low-level diagnostics.
