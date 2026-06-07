# Contributing to Comprehension Gate

Thanks for your interest! This project is small and prompt-driven, so contributions are approachable.

## Ways to help

- **Worked example lessons** — author a new `templates/`-style HTML lesson (or a `.md` ledger) teaching a
  common, domain-neutral concept (idempotency, retries with backoff, an N+1 query fix, a race condition).
  These double as documentation and as test material for the engine.
- **HTML engine** — accessibility (screen-reader labels, focus order, contrast), keyboard navigation,
  reduced-motion polish, and resilience. Keep it **self-contained and offline** — no external scripts, no
  build step, all CSS/JS inline.
- **The pedagogy** (`rules/teaching-protocol.md`) — sharpen the loop, the rubric, or the assessment. Keep it
  domain-agnostic; resist coupling to any one toolchain.
- **Installers** — broaden environment coverage; keep `install.sh` and `install.ps1` behavior in lockstep.

## Ground rules

1. **Keep it domain-agnostic.** This plugin should teach *any* codebase. No project-specific assumptions.
2. **The HTML stays self-contained.** One file, inline everything, opens with a double-click, no network.
3. **No untrusted HTML injection** in the engine — content is author-written and rendered as text.
4. **Honesty over flattery.** The whole point of the gate and the assessment is to refuse to wave a learner
   through. Don't soften that.

## Local checks

- Open `templates/lesson.html` in a browser and click through the worked example end to end.
- Validate the engine parses: `node -e 'new Function(require("fs").readFileSync("templates/lesson.html","utf8").match(/<script>([\s\S]*?)<\/script>/)[1])'`
- If you have Claude Code: `claude plugin validate . --strict`.

## Submitting

Open an issue to discuss anything substantial first. For PRs: keep them focused, describe the *why*, and —
fittingly — be ready to explain every decision. 🧭
