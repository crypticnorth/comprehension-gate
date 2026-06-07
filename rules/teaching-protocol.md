# Teaching Protocol & Comprehension Gate

> Code you ship should be code you can *explain* — the why, the what, and the how — not merely trust
> because the tests passed. A passing suite proves the code *works*; it does not prove the human knows
> *why* it works, what alternatives were rejected, or what breaks downstream if it changes. This protocol
> closes that gap.

This is the binding spec for **teaching mode** — invoked by `/teach`, voiced by the **Sage Whitaker**
persona (`agents/sage/`), optionally nudged by `hooks/teaching.sh`. It is **additive**: it runs alongside
your normal workflow (reviews, tests, task tracking) and never replaces any of it. It is also
**domain-agnostic** — it teaches whatever work you point it at, in any codebase.

## Files

| File | Role | Contents |
|------|------|----------|
| `rules/teaching-protocol.md` | This spec | The pedagogy, the loop, the quiz mechanics, the gate semantics, the assessment. |
| `agents/sage/` | The teacher's voice | `SOUL.md` / `IDENTITY.md` / `AGENTS.md` — the persona the assistant wears while teaching. |
| `commands/teach.md` | The driver | The interactive entry point that runs this protocol. |
| `templates/lesson-template.md` | The ledger skeleton | Copied per lesson → the running checklist + mastery status + verification stamp + assessment. |
| `templates/lesson.html` | The interactive companion | A self-contained, self-paced HTML the learner opens in a browser. Generated alongside the `.md` ledger every run. |
| `hooks/teaching.sh` | Optional nudge | Surfaces a pending gate at session start/end. Optional — `/teach` works with zero setup. |

Lessons are written to a **`learning/`** directory in the host project (configurable; default `./learning/`).
One pair of files per lesson: `learning/<slug>.md` (the ledger of record) and `learning/<slug>.html`
(the interactive companion). `<slug>` is a short, stable id for the scope — e.g. a topic name, a task id,
or a commit range (`auth-refactor`, `task-42`, `a1b2c3d-HEAD`).

## Two artifacts, every run

Every `/teach` run produces **both**, in `learning/`, named identically except the extension:

1. `learning/<slug>.md` — the running checklist ledger (the audit/resume record).
2. `learning/<slug>.html` — the **interactive** companion (the learner-facing, self-paced surface).

The `.md` is the ledger of record; the `.html` is the experience. **Producing the `.md` without the `.html`
is a protocol violation** — the interactive file is a first-class deliverable, not an optional extra.

## The non-negotiable shape of a lesson

1. **Incremental, mastery-gated.** Teach one item, confirm mastery, *then* advance. **Never** dump the
   whole session's explanation at the end. If the learner hasn't mastered the current item, you do not
   move on — you re-approach it from a different angle.
2. **Both altitudes.** Every topic gets the **high level** (motivation — *why this exists at all*) **and**
   the **low level** (the actual logic, the edge cases, the failure modes).
3. **Restate-first.** Before you explain anything, ask the learner to **restate their current understanding**
   in their own words. You teach into the gaps you hear — you do not lecture over what they already know.
4. **Drill the whys.** Ask *why*, then ask *why* again one level deeper. Surface understanding ("it caches
   the result") is not understanding ("it caches *here* because the call is idempotent and the downstream
   service rate-limits us"). Cover **what** and **how** too, but understanding the **problem** deeply is the
   imperative — a learner who understands the problem can re-derive the solution.

## The three buckets every teaching session must cover

A lesson is not complete until the learner has demonstrated mastery across all three:

1. **The problem** — what it is, **why it existed**, and the **different branches** (the approaches that
   were considered and *rejected*, and why this one won).
2. **The solution** — **why it was resolved that way**, the **design decisions** (and their trade-offs),
   and the **edge cases** the solution handles (and any it deliberately doesn't).
3. **The broader context** — **why it matters**, and **what the changes impact** downstream (other
   subsystems, future work, the user-facing reality).

## The teach → quiz → confirm loop

For each checklist item, in order:

1. **Restate** — ask the learner to say what they currently understand about this item.
2. **Teach the gap** — fill only what's missing. Use the codebase: show the actual file/function/diff,
   walk a real call path, or have the learner step through it in the debugger when that sharpens it.
3. **Quiz** — pose an open-ended *or* multiple-choice question (mechanics below).
4. **Confirm against the mastery rubric** — mark the item ✅ only when it passes; otherwise loop back to (2)
   from a *different* angle.
5. **Advance** — move to the next item only after the current one is ✅.

### Explanation levels (on request)

The learner may ask you to re-explain at a different depth. Honor it immediately:
- **ELI5** — a plain-language analogy, no jargon.
- **ELI14** — concepts named, mechanism sketched, light jargon defined inline.
- **ELI-pro** — full engineering depth: the actual types, the call path, the edge cases, the trade-offs,
  as you'd brief a sharp new engineer on the team.

### Quiz mechanics (strict)

- Use the assistant's interactive question tool for quizzes when one is available.
- **Randomize the position of the correct answer** across questions — never let "it's always B" become the
  pattern the learner games.
- **Never reveal the answer until after the learner submits.** No "(the answer is C)" tells, no leading
  phrasing that telegraphs the right option.
- After submission, explain **why the right answer is right *and* why each distractor is wrong** — the
  distractors are where misconceptions hide.
- **Fallback when no interactive tool is available** (plain text): pose the question as a numbered list
  (1/2/3/4), ask the learner to reply with a number or prose, and **withhold the answer and rationale until
  they reply.** Same rules — randomized correct position, no tells.

### Mastery rubric

An item is ✅ only when the learner can do **all three**:
- **(a) Restate the why** in their own words (not echo your phrasing back).
- **(b) Handle a curveball** — answer an edge-case or "what if" twist on the item correctly.
- **(c) Apply to a novel case** — transfer the idea to a situation you didn't already walk through.

A vague "yeah, I get it" does **not** pass. If they can't do (a)–(c), the item stays ◐ and you re-teach.

## The comprehension gate

**The session should not end until the learner has demonstrated understanding of everything on the list.**
Implement this as a behavioral commitment:

- The lesson ledger (`learning/<slug>.md`) carries a **`Comprehension:`** line:
  - `Comprehension: pending` — work covered, not all items mastered yet.
  - `Comprehension: verified (YYYY-MM-DD)` — all items ✅.
- The **ledger itself is the source of truth** for gate status — self-contained, no external coupling
  required. (If your project keeps a session/continuity ledger, you may *optionally* mirror the
  `Comprehension:` line there too — but the per-lesson `.md` is authoritative.)
- While `Comprehension:` is `pending`, treat winding the session down as **blocked**: keep teaching, offer
  the checkpoint, don't drift to unrelated work as if the session were finished.
- **Honest limit:** a hook *cannot* technically prevent a stop — `hooks/teaching.sh` only prints a loud
  reminder. The gate is enforced by the assistant's *behavior*, reinforced by the nudge.

## The closing assessment (required)

When the gate closes — and any time the learner asks "how did I do?" — produce an **honest assessment**.
It is not a formality and not a morale-booster; it is the same refuse-to-flatter discipline as the gate
itself. A grade that inflates what the learner actually demonstrated is exactly the self-deception the
whole protocol exists to prevent.

**The question log is the gradebook.** Every row already records a verdict — ✅ first-try, ✗ re-taught, or
*taught* (the learner couldn't produce it unaided). The assessment is **derived** from that log, not
invented. Report **two grades**, because they measure different things and conflating them is dishonest:

1. **Cold-quiz grade** — *"if this had been a sealed exam, first attempt only, no teaching."* Score it from
   the log: first-try ✅ vs. items that needed a re-teach or were taught outright. Separate the
   **multiple-choice / recognition** hits from the **open-ended / curveball / "generate-it-yourself"** hits
   — recognition almost always outscores recall, and saying so is part of the honesty. Give a **percentage
   and a letter grade**, and name the specific items in each bucket (clean first-try · recovered after
   re-teach · couldn't produce unaided).
2. **Post-dialogue mastery grade** — what the gate certifies: *by the end, can they defend it?* This is
   usually higher (that's the point of teaching) — but say plainly it was **earned through the
   back-and-forth**, not demonstrated cold.

Then a **genuine read on understanding level** — specific, not a vibe:
- **Tier it:** the **problem** (the why) vs. the **implementation mechanics** vs. the **deep
  framework/internals**. Say which tier they own, which is intermediate, which is light.
- **Translate to action:** what they could safely **review** today vs. what they'd want a reference (or a
  second pass) before **authoring**.
- **Credit metacognition honestly:** a learner who said "I don't know" instead of bluffing showed a real
  strength — name it; it's worth more than any single fact.
- **Name the thin spots** — items logged "taught-and-recognized, not cold-recalled" — and offer a short
  second pass to close them.

**Tone:** warm, never soft. Honest over kind — the learner asked to be graded *because* they want the truth.
Record the assessment in the ledger's **Assessment** section so it persists beside the verification stamp.
If the learner stopped early (gate still `pending`), give the same honest read as an *interim* assessment
over the items covered, and say which remain.

## The interactive HTML companion (required output)

Every run writes `learning/<slug>.html` — a **single, self-contained** file the learner double-clicks to
run the lesson themselves, at their own pace, offline.

**Reference engine:** `templates/lesson.html`. New companions **clone its structure and engine** and only
swap the per-lesson *content* — do not redesign the shell each time, and do not regress its interactivity
or polish.

**Hard requirements:**

- **Self-contained, offline.** One `.html` file. All CSS and JS **inline** — no external scripts, no CDN,
  no network calls, no build step. Opens with a double-click.
- **Data-driven.** The lesson is a data array (the reference's `LESSON`); a fixed engine renders it. Each
  item: `{ id, bucket, title, restate, eli: {5, 14, pro}, code?: {cap, text}, quiz: { q, options: [{ t,
  correct, why }] } }`. To author a new lesson you fill the data, not the engine.
- **The three buckets**, in order — problem · solution · broader context — mirroring the `.md` ledger
  item-for-item (same items, same ids).
- **Restate-first.** Each item opens with a restate prompt + a textbox the learner fills *before* revealing
  the teaching. (Persisted.)
- **ELI-depth toggles.** Per item: ELI5 / ELI14 / ELI-pro, switchable in place.
- **Interactive quizzes, same strict mechanics as the live loop:** options **shuffled** on render (correct
  position randomized), **answer hidden until the learner submits**, then **every option explained** (why
  the right one is right *and* why each distractor is wrong). No tells.
- **Mastery + progress.** Per-item Not-started / In-progress / Mastered state; a visible progress view per
  bucket; a **finale "comprehension gate"** panel that unlocks only when all items are mastered.
- **`localStorage` persistence** under a **per-lesson key** (e.g. `comprehension-gate:<slug>`, NOT a shared
  key — different lessons must not collide) so progress survives a tab close; plus a "reset progress" control.
- **Accessibility.** Responsive (mobile-first, 320→1440), `prefers-reduced-motion` respected,
  keyboard-navigable, semantic HTML, sufficient contrast.
- **No untrusted HTML injection.** All content is author-written; never interpolate unsanitized input into
  `innerHTML`.

**Lifecycle.** Generate the `.html` when the ledger is created, seeded with the lesson's items. Keep it
consistent with the `.md` as items master, and **finalize it at gate close**. (The HTML's `localStorage`
gate is driven by the learner's own in-browser progress — that's by design; don't hard-code it "verified.")

## When teaching fires

- **On-demand (the core)** — `/teach [scope]` whenever the learner wants a lesson. Zero setup required.
- **Optional auto-nudge** — if you wire `hooks/teaching.sh`, it can surface a pending gate at session
  start/end (and you can extend it to nudge after a task completes or a PR merges). Entirely optional.

## Anti-patterns

- ❌ **Dumping the whole explanation at the end.** Teach incrementally; confirm before advancing.
- ❌ **Revealing the answer before the learner submits.** No tells, no leading phrasing.
- ❌ **Advancing on hand-waving.** "I think I get it" is not mastery (a)–(c).
- ❌ **Uniform difficulty.** Calibrate to demonstrated mastery — deeper where they're shaky, faster where solid.
- ❌ **Teaching over what they already know.** Restate-first exists so you teach the gap, not the whole thing.
- ❌ **Lecturing without the code.** Show the real file/diff/call-path/debugger when it makes the point land.
- ❌ **Shipping the `.md` ledger without the `.html` companion.** Both are produced every run.
- ❌ **Redesigning the HTML shell from scratch each time.** Clone the reference engine; swap only the data.
- ❌ **Inflating (or skipping) the closing assessment.** A flattering grade is the same self-deception the
  gate exists to prevent. Grade from the question log; report cold-recall and post-dialogue separately.

## Why this exists

The 4-eyes review (or your test suite, or your linter) proves the *code* is sound. This protocol proves the
*human* is sound — that the person accountable for a piece of code can explain why every decision in it was
made, what was rejected and why, and what breaks if it changes. That knowledge is the difference between a
maintainer who can safely evolve a system and one who can only hope the tests catch their mistakes.
"I shipped it but I don't fully understand it" is not a place you want to be. Teaching mode makes deep
understanding a first-class, verified output of the work — not an afterthought.
