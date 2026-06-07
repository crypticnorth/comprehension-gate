<div align="center">

# 🧭 Comprehension Gate

### Prove you understand the code — don't just trust that the tests passed.

[![Claude Code plugin](https://img.shields.io/badge/Claude%20Code-plugin-d97757)](https://code.claude.com/docs/en/plugins)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Version](https://img.shields.io/badge/version-0.1.0-success)
![Dependencies](https://img.shields.io/badge/dependencies-none-brightgreen)
![Offline HTML](https://img.shields.io/badge/companion-offline%20HTML-8a5cf6)

A Claude Code plugin that runs an **interactive teaching session** — in the voice of a mentor named
**Sage Whitaker** — to verify you can *defend every decision* in a change before you call it done.
It teaches the work back to you, quizzes you, and won't close the **gate** until you can explain the
*why*, handle a curveball, and apply the idea to a new case.

</div>

---

A passing test suite proves the code **works**. It does **not** prove the human knows *why* it works, what
alternatives were rejected, or what breaks downstream if it changes. Comprehension Gate closes that gap — and
leaves behind a durable learning record plus a self-paced, offline interactive lesson you can reopen anytime.

```text
You:  /teach HEAD~3..HEAD

Sage: Before I explain anything — in your own words, what problem did these
      three commits actually solve? And which approach did they reject?
...
Sage: Quiz. Reply with a number; I won't reveal the answer until you commit.
        Why is the credit and debit wrapped in one transaction?
        1) It's faster than two queries.
        2) So a failure can't leave money debited-but-not-credited — all or nothing.
        3) Because the ORM requires it.

You:  2

Sage: ✅ Correct — atomicity is the point. Now a curveball: the transaction
      commits, but two ran concurrently and a balance went wrong anyway. What
      did atomicity NOT give you that you also need here?
```

## Contents

- [What is this?](#what-is-this)
- [Why it exists](#why-it-exists)
- [Quick start](#quick-start)
- [Usage](#usage)
- [What you get](#what-you-get)
- [The method](#the-method)
- [Configuration](#configuration)
- [Author your own lesson](#author-your-own-lesson)
- [How it works](#how-it-works)
- [Who is Sage Whitaker?](#who-is-sage-whitaker)
- [FAQ](#faq)
- [Contributing](#contributing)
- [License](#license)

## What is this?

Comprehension Gate adds a `/teach` command to Claude Code. Point it at a change — a task, a commit range, a
file, or just "my latest work" — and it runs a **Socratic loop**: it asks you to restate your understanding,
teaches only the gaps, quizzes you (answer hidden until you commit, every option explained afterward), and
marks an item *mastered* only when you can restate the why, handle an edge case, and apply it somewhere new.

It's **additive** — it doesn't replace code review or tests. Those verify the *code*. This verifies the
*human* who owns it. It's also **domain-agnostic**: it teaches whatever codebase you install it in.

## Why it exists

> The difference between a maintainer who can safely evolve a system and one who can only *hope* the tests
> catch their mistakes is whether they understand *why* every guardrail is there.

"I shipped it but I don't fully understand it" is a quietly dangerous place to be — for you, for your
teammates, and for whoever inherits the code. Comprehension Gate makes deep understanding a **first-class,
verified output** of the work, with an honest grade at the end instead of a self-congratulatory "looks good."

## Quick start

### Option A — install as a Claude Code plugin (recommended)

```text
/plugin marketplace add crypticnorth/comprehension-gate
/plugin install comprehension-gate@crypticnorth
```

Then run `/teach` in any project. Pull updates later with `/plugin marketplace update crypticnorth`.

### Option B — copy-installer (no marketplace)

```bash
git clone https://github.com/crypticnorth/comprehension-gate
cd comprehension-gate

# macOS / Linux / WSL / Git Bash
./install.sh /path/to/your/project

# Windows PowerShell
.\install.ps1 -Target C:\path\to\your\project
```

This copies the command, persona, protocol, and templates into your project's `.claude/` directory.

### Try it with zero install

Open [`templates/lesson.html`](templates/lesson.html) in any browser. It ships with a complete, runnable
worked example (*"wrap a money transfer in a database transaction"*) — fully offline, double-click to run.

## Usage

```text
/teach [task-id | commit-range | topic | file]
```

| Command | What it teaches |
|---------|-----------------|
| `/teach` | Your most recent substantive change. |
| `/teach 42` | The work for task/issue 42. |
| `/teach HEAD~5..HEAD` | The last five commits. |
| `/teach src/auth/session.ts` | A specific file. |
| `/teach "rate limiting"` | A topic you name. |

**Best practices**

- **Run it at a natural seam** — after finishing a feature, before opening a PR, or when onboarding onto an
  unfamiliar subsystem. It shines most right after the work, while the decisions are fresh.
- **Be honest in the restate step.** It teaches *into the gaps it hears*. Bluffing just wastes the lesson —
  and Sage grades you on the difference between "recognized it" and "could generate it."
- **Ask for depth.** Say *"ELI5 that"* or *"give me the ELI-pro"* any time; it re-explains in place.
- **Stop whenever.** The gate stays `pending`, the ledger records exactly where you left off, and the next
  `/teach` resumes there — no lost ground.
- **Keep the lessons.** They live in `learning/` and are cheap, durable, and reviewable — a real record of
  what your team understands.

## What you get

Every run produces **two artifacts** in your project's `learning/` folder:

| Artifact | What it is |
|----------|------------|
| **`learning/<slug>.md`** | The ledger of record — the checklist (three buckets), the full question log, the verification stamp, and an **honest, log-derived assessment**. |
| **`learning/<slug>.html`** | A **self-contained, offline, interactive** companion — restate boxes, ELI5/ELI14/ELI-pro toggles, quizzes (shuffled, hidden-until-submit, every option explained), `localStorage` progress, and a finale gate. |

The honest assessment gives you **two grades**, because they measure different things: a *cold-quiz* grade
(how you'd have scored on first attempt — with recognition vs. recall reported separately) and a
*post-dialogue mastery* grade (what the gate certifies). No inflation; it's derived from your actual answers.

## The method

A lesson is not complete until you've shown mastery across **three buckets**:

| Bucket | Covers |
|--------|--------|
| **1 · The problem** | What it is, *why* it existed, and the branches that were considered and **rejected**. |
| **2 · The solution** | *Why* it was resolved this way, the trade-offs, and the edge cases. |
| **3 · Broader context** | Why it matters, and what it impacts **downstream**. |

For each item, Sage runs: **restate-first → teach only the gap → quiz → confirm**. An item passes only when
you can **(a)** restate the why in your own words, **(b)** handle a curveball, and **(c)** apply it to a novel
case. *"Yeah, I get it"* does not pass. The most time goes to the **problem** — because someone who
understands the problem can re-derive the solution.

## Configuration

- **Lessons directory.** Lessons are written to `./learning/` by default.
- **Optional nudge hook.** `/teach` needs no hooks. If you'd like a reminder when a lesson's gate is still
  pending, wire the bundled `hooks/teaching.sh` using `hooks/hooks.json.example` (as a plugin) or your
  `.claude/settings.json` (copy-install). Entirely opt-in. *(Honest limit: a hook can't technically block a
  session from ending — it prints a reminder; the gate is enforced by the assistant's behavior.)*

## Author your own lesson

The HTML companion is **data-driven**. To hand-author one, copy `templates/lesson.html` and edit only three
things — the engine below the `ENGINE` banner stays untouched:

1. the **`LESSON`** array (one entry per item):
   ```js
   {
     id: "P1", bucket: 1, title: "...",
     restate: "Ask the learner to say what they understand first.",
     eli: { 5: "analogy", 14: "mechanism", pro: "full engineering depth" },
     code: { cap: "caption", text: "optional code block" },
     quiz: { q: "...", options: [ { t: "option", correct: true, why: "why right/wrong" } ] }
   }
   ```
2. the **`STORAGE_KEY`** (unique per lesson, so progress doesn't collide), and
3. the **title / header / footer** text.

When you run `/teach`, Sage generates all of this for you — this is just for hand-crafting.

## How it works

| Path | What it is |
|------|------------|
| `commands/teach.md` | The `/teach` slash command (the driver). |
| `rules/teaching-protocol.md` | The binding pedagogy spec — the buckets, the loop, the quiz mechanics, the gate, the assessment. |
| `agents/sage/` | The **Sage Whitaker** persona (`SOUL` / `IDENTITY` / `AGENTS`) — *data the command reads* to adopt her voice. **Not** a dispatchable subagent. |
| `templates/lesson-template.md` | The ledger skeleton, copied per lesson. |
| `templates/lesson.html` | The interactive companion engine + a runnable worked example. |
| `hooks/teaching.sh` | Optional pending-gate nudge. |

## Who is Sage Whitaker?

Sage is a 47-year-old former CS professor who left tenure after concluding that *presenting* understanding
doesn't create it — understanding is something the learner **demonstrates**, not something you deliver. She's
warm but immovable on mastery: she celebrates the click and refuses the hand-wave. Encoding her as a persona
keeps the teaching consistent, Socratic, and honest — it's the mentor a good team wishes everyone had, made
reusable for any project.

## FAQ

**Does this replace code review or tests?**
No — it's additive. Reviews and tests verify the *code*; Comprehension Gate verifies the *human* who owns it.

**Is any of my data sent anywhere?**
No. The HTML companion is fully offline and stores progress only in your browser's `localStorage`. Lesson
files are plain markdown/HTML in your repo.

**Does it work outside Claude Code?**
The interactive HTML companion runs standalone in any browser. The `/teach` driver is built for Claude Code.

**Will it slow me down?**
It's deliberate, not bureaucratic — run it at seams (post-feature, pre-PR, onboarding), not on every commit.
The payoff is a maintainer who can safely change the code later.

**Can I use it to onboard teammates?**
Yes — that's a sweet spot. Point `/teach` at a subsystem and let it verify (and build) their understanding,
then keep the `learning/` ledger as a record.

## Contributing

Issues and PRs welcome — see [CONTRIBUTING.md](CONTRIBUTING.md). Good first contributions: more worked
example lessons, accessibility improvements to the HTML engine, and broader installer support.

## License

[MIT](LICENSE) © Cryptic North
