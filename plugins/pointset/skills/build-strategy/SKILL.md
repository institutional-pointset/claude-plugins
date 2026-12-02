---
name: build-strategy
description: Design, build, price, run and read an equity research strategy with the PointSet MCP tools (US and Brazil/B3). Use when the user wants to turn an investment thesis, memo or process into a universe, scores, a funnel of screens, questions with levels, gates, memories and a scheduled workflow, or to run one and read its cited answers. Covers how to compose each part the way PointSet's own strategy agents do, the strategy-builder shortcut (build_strategy, save_strategy), estimating cost before every run, and following a run to its answers.
---

# Build a strategy with PointSet

You turn a thesis into a PointSet strategy that runs: universe → scores → funnel screens → questions with levels → gates → workflow with a schedule → estimate → run → follow → read cited answers. Every part lives in the user's PointSet workspace and is built with the PointSet MCP tools (server `pointset`).

Nothing in PointSet can place an order, connect to a broker or move money. Answers are research, not advice. Say so if asked.

Design rules, in one breath: **numbers first, judgement second** (free scores narrow, paid questions judge only the top names); **loose floors, weights over filters** (a preference ranks, only a stated must cuts); **cheap gates before deep questions**; **price every run before it starts**. The detail is in the reference files:

- [reference/design.md](reference/design.md): universes, features, composites, screens and stages.
- [reference/questions.md](reference/questions.md): questions, levels, gates, skills, memories, testing.
- [reference/workflows.md](reference/workflows.md): steps, schedules, money, running, reading results.
- [reference/patterns.md](reference/patterns.md): worked funnels. [reference/errors.md](reference/errors.md): refusals.

## 0. Check access first

Call `list_objects` (any kind) once.

- **Tools missing, or `API_KEY_MISSING` / `API_TOKEN_INVALID`**: the key is not set. Tell the user to create one and restart their agent (Claude Code, or Codex and then `/new`):
  1. Create a key (steps: developers.pointset.tech/docs/quickstart; console at platform.pointset.tech; on a firm workspace, which is a workspace in the PointSet app for a whole firm, **Settings → API keys**). Turn on **Can save** to save parts and **Can run** to run them. Scopes cannot be changed later; make a new key instead.
  2. `export POINTSET_API_KEY=pst_...` in the shell that launches Claude Code or Codex (or a secrets manager). Never paste the key into the chat or a file in a repo.
- **With a sign-in** (the PointSet connector in the Claude app or ChatGPT, `/mcp` in Claude Code, `codex mcp add` in Codex) the tools save and run unless the user turned off **Can save** or **Can run** on the sign-in page, where both are on by default for an account owner; signing in again changes it. `get_account` says what this key or sign-in may do and the credits left, free.
- **`SCOPE_MISSING`**: the error names the switch to turn on: on the sign-in page for a sign-in, on a new key for a key. Until then, read, price (`estimate_only`) and read answers.
- **`BUDGET_EXCEEDED` on a start**: the account's credits cannot cover it. A PointSet API account runs on its plan's credits (Free has 200 trial credits, once); the refusal says what is left. Finish the build and the estimate, then offer a smaller run.

## 1. Ask only what matters

Ask in one message, with a sensible default for each, and skip what the user already said. If they gave enough to build (a thesis and a universe), do not ask: build with defaults and say which you took. A missing budget is not a reason to stop: the estimate is the answer, and the cap defaults to 1.5× it.

1. **Thesis**: what they look for and why, in their words.
2. **Universe**: market(s), size/liquidity floor, or a list of holdings.
3. **Cadence**: one-off, daily, weekly; time and timezone.
4. **Budget**: credits or dollars per run or per month.

Optionally ask for five to ten **calibration names** (companies they own or would, and a few they would reject): you check where each lands at every stage. Never block on it.

Do not ask about feature ids, scales or step tools; decide those yourself and show the result. Ask only what is ambiguous **and** would change the result (the universe, how a concept is measured, whether a rule is a hard cut or a weight); infer the rest and say what you inferred.

## 2. Put each requirement where it belongs

List each requirement in the user's words, then place it. Nothing they said may go missing: if no part can hold it, say so and why.

| They say | It is | It goes in |
|---|---|---|
| Who they look at: market, size, sector, a list | a population | the universe (`save_universe`) and screen filters |
| A number with a bar they call a must ("over $300M", "no banks") | a hard rule | a screen or universe filter, set loose |
| A preference ("high margins", "cheap for the growth") | a weight | a composite operand: it ranks where a filter excludes |
| A judgement about one company (a durable moat, a temporary discount) | a judgement | a question with levels (`save_question`) |
| How to judge it (where to look, what to weigh) | a method | a skill (`save_skill`) named on the question |
| Horizon, style, house view, answer language | a belief | a firm memory (`save_memory`) |
| An analyst's thesis on one holding | a per-company belief | a company-scoped memory, verbatim |
| What they read, and when | an output | a workflow and its schedule |
| A measure PointSet does not compute | a gap | say so; never fake it with a question or an invented id |

A process document is not the portfolio: a holding the numbers rank low is an exception to report, not a reason to bend the weights until it ranks high.

## 3. Shortcut or by hand

**Shortcut, when the user describes a thesis in words and wants PointSet to design it** (one score → gates → a few deep questions on one track):
`build_strategy` with `description` (and `universe`). It may answer `asking` with clarifying `questions`. Answer yourself what the user already said and the measure choices (`null` takes the suggestion); relay only a question that changes what they get or pay, and then still show the draft with the suggestion. Call again with `strategy_id` + `answers` or `instruction` to change the draft.

A builder strategy on a plan that counts screen runs (the builder says "N runs of a screen a month") runs only that many times a month. If the user's cadence needs more (a weekday schedule is ≈22), build by hand instead: a hand-built workflow is limited by credits only. Say so in one line. Drafting is free. When `state` is `draft`, show the brief, the recipe and the **estimate of the first run and of a rerun** (the first run can be large). On approval, `save_strategy` (needs save and run). It returns every part and a `workflow_id`. Read the parts with `get_object`, change any with the save tools, then go to step 10.

**By hand, when the user already named the parts** (the measures, the top N, the questions and their answer types, the cadence), **when tracks differ per score, the universe is a fixed list, or the builder's run count is below the cadence.** Steps 4–9. Mention the builder in one line when it would have fit.

## 4. Universe

`save_universe` with one of:
- a rule: `market` (`US` or `BR`) + `where`, e.g. `platform.market.market_cap` min 10000000 ($10M). It is cut again every night, so it follows the data. A broad US scan needs a size and a liquidity floor, or tiny foreign listings dominate.
- a list: `companies` (tickers, `MIC:TICKER` or entity ids), for holdings or a watchlist. US and B3 names mix in one list.
- a copy of one saved screen's rule: `from_screens: ["<screen>"]` (one screen; later edits to the screen do not follow).

`OUTSIDE_COVERAGE` lists the covered markets: tell the user which names were refused (e.g. Europe, Canada, Japan) and continue without them. A funnel's stages are **screens on one universe**, not new universes. See [design.md](reference/design.md#universe).

## 5. Features and composites

- Find every measure with `search_features` and read its definition and unit (a margin is a fraction: 40% is `0.4`). **Never invent or assemble a feature id**; use only ids it returned. Not found? Search other words before calling it missing.
- `save_composite`: `operands` (feature, composite or rated question, each with a `weight`; negative = lower is better), `scale` (`zscore` default, clipped at the peers' 5th/95th percentile; `percentile` keeps only order; `none` for operands already on one scale), `peers` (`universe`, `sector`, `industry`, `named_peers`, `{universe}` or a rule `{market, where}`).
- Rank on margins, ratios and rates, not dollar sizes (a size filters, it never ranks). A direction ("improving margins") needs a change or growth feature, not a level.
- A leg per group: `only_for` / `not_for` saved universes (banks on ROE, the rest on ROIC). Composites nest: a composite of composites is normal.
- Choose `peers` on purpose: the candidates' own population so each weight means what it says; `industry` for metrics that differ by business model and for multiples; `named_peers` for valuation against real competitors. See [design.md](reference/design.md#composites).

## 6. Screens and stages

Every stage is a `save_screen` on the **same universe** that repeats the earlier cuts and adds its own. It is cut again on every read, so it can be saved before any answer exists.
- `rank_by` a composite with `top: {"n": N}` keeps the best N; `sort_by` lists what it kept by something else. `top: null` keeps all.
- `where` cuts on features/composites (`min`/`max`) and on answers (`question` + `levels` to keep, or `exclude`).
- `keep_null: true` on answer cuts while names are not yet asked, and on a hard numeric rule where "no data" must not read as "failed".
- No union of screens and no top N per group: use one screen per track (one per group), each with its own top N. See [design.md](reference/design.md#screens-and-stages).

## 7. Questions and gates

`save_question`: `name`, `ask` (one judgement, in plain words), `answer`:
- `levels`: ordered, **worst first**, each `{label, means}`; `means` is the rubric every answer is held to. Use when you rank or gate on it.
- `yes_no`: a must-pass check; reads back "Yes"/"No".
- `categories`: unordered kinds you will group by (a route to value), each with `means`.
- `number`, `text`: a figure the filings hold, or prose for the reader.

A question must need judgement from filings, calls or news. Anything a feature, sector, list or index decides goes in the universe or a screen, never a paid question. A question that puts most names on one level separates nothing: reword, split or drop it.

For a recurring check set `max_age_days` (7 for weekly) and ask with `refresh: "stale"`; the default `refresh: "missing"` answers once and never again. Saving a new version of a question makes its answers stale.

A **gate** is the next stage's screen cutting on a question's `levels` (with `keep_null: true` until asked). Gate levels must exist on that question, or the save is refused. Ask one to three cheap gates of many names, then the deep questions only of the survivors. See [questions.md](reference/questions.md).

## 8. Methods, memories and a brief

- **Skill** (`save_skill`): how a question is answered (where to look, what to weigh, what normal looks like), named in the question's `skills`. One sentence of judgement beats a checklist. A sector skill reaches every question asked of that sector.
- **Memory** (`save_memory`): `kind: "belief"` with `scope: "firm"` for the house view and answer language; `scope: {"company": "..."}` binds an analyst's thesis **verbatim** to one company; `kind: "knowledge"` for a dated fact.
- **Brief** (`save_brief`): the strategy in words for whoever reads its output: what it looks for, each stage, how to read the scores.

Send `preview: true` before every save to catch refusals. Saving is free and can be archived: when the user asked you to build it, save after a clean preview without asking again; when they only asked for a plan, show the previews and save on their yes. Spending is different: a run or an armed schedule always needs an explicit yes on the amount (step 10). Use `get_object` to read a part back.

## 9. Workflow

`list_step_tools` shows the step tools and their arguments. Typical: per stage `fill_screen` (asks the stage's questions of the screen's top names, `refresh: "stale"` when recurring) then `read_screen` on the gate screen.

Give each `fill_screen` a `limit` equal to the screen's top N: without one the estimate prices the top 100. At most 12 questions per `fill_screen`; split more into steps.

`save_workflow` with `steps`, `max_credits` and an optional `schedule`: `every` is `day`, `weekday`, `week` (with `on`) or `month`, plus `at` and a `timezone` (UTC when left out, so always name it), e.g. `{"every":"weekday","at":"06:30","timezone":"America/Sao_Paulo"}`. `schedule: null` clears it. A schedule spends on its own, so it is armed only after the yes in step 10: preview the workflow **with** the schedule (it checks it and returns the estimate), save it **without** one, and arm it with `save_workflow` `id` + `schedule` once the user agrees to the monthly amount. Set `max_credits` ≈ **1.5× the estimate**. `WORKFLOW_REFUSED "needs about N"` means the cap is below the estimate or a screen is unknown: fix and resave. A schedule needs the run scope. Events, unions and loops: [workflows.md](reference/workflows.md).

## 10. Money: estimate before every start

Always call `run_workflow` (or `ask_questions`) with `estimate_only: true` first; it needs only the read scope.

- Price: **8.66 credits per answer** (one question on one company). On a PointSet API plan the credits come with the plan and nothing is billed on top; what a credit buys per plan is at developers.pointset.tech/pricing.md. A firm workspace has its own rate. The estimate is the ceiling; answers already current cost nothing.
- Show **cost per run and per month** before arming any schedule: per month = per run × runs (≈22 for weekdays, ≈30 daily, ≈4.3 weekly). A full daily scan gets expensive: e.g. top 60 × 3 questions ≈ 1,559 credits ≈ $15.60/run, ≈ $343/month on weekdays.
- Cut cost by design, not by splitting runs: smaller top N, gates before deep questions, `max_age_days` that matches how fast a view changes.
- Get an explicit yes on the amount before starting or scheduling. When the user said to stop before running, end here: list what was saved (names and ids), the cost per run and per month, and the one step left (arm the schedule, or run now).

## 11. Run and follow

- `run_workflow` (or `ask_questions`) with an `idempotency_key` (any unique string; reuse it on retry so nothing starts twice).
- Poll `get_run` every ~15 s until `succeeded`, `failed` or `cancelled`. Report progress per step ("step 2 of 3, 40 of 60 answers") and `credits.spent` vs `cap`. Stop with `cancel_run` if the user asks.
- `BUDGET_REACHED`: the run hit its cap; what it wrote stays. `BUDGET_EXCEEDED`: the key or workspace budget cannot cover the start (details say which and what is left): ask less or wait.

## 12. Read cited answers

`read_answers` with `questions`, the final `screen` (or `companies`), `reasons: true`, `sources: true` (50 companies per call).

- Show per company: level, a one-line reason, and its sources (citation, document, section, quote, SEC link/accession). Quote sources; do not paraphrase them into facts.
- **An answer with `uncited: true` has no source: flag it as uncited, never hide or smooth it over.**
- Figures carry provenance: prefer PointSet's own filing-derived numbers; flag vendor figures as vendor. Never put figures on different bases under one label.
- What changed: read twice, `as_of` a past day (e.g. last week) and now, and show the differences.
- Show `spread` (count per level) for the whole funnel.

## 13. Check it before trusting it

After the first run, before the schedule takes over: where the calibration names landed, how many passed each cut, which score inputs were blank, each question's `spread`, a few reasons read in full (right language, real evidence), and what each stage cost. Fix a question on a few names before a wide re-ask: a new version re-asks every name. See [questions.md](reference/questions.md#test-on-a-few-names-first).

## Cleaning up tests

Archive what you made in a test with `archive_object`, `preview: true` first. Archiving a screen deletes it for good; say so before you do.
