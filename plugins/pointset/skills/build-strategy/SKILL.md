---
name: build-strategy
description: Build, price, run and read an equity research strategy with the PointSet MCP tools (US and Brazil/B3). Use when the user wants to turn an investment thesis into a universe, scores, a funnel of screens, questions with levels, gates, and a scheduled workflow, or to run one and read its cited answers. Covers the strategy-builder shortcut (build_strategy, save_strategy), estimating cost before every run, and following a run to its answers.
---

# Build a strategy with PointSet

You turn a thesis into a PointSet strategy that runs: universe → scores → funnel screens → questions with levels → gates → workflow with a schedule → estimate → run → follow → read cited answers. Every part lives in the user's PointSet workspace and is built with the PointSet MCP tools (server `pointset`).

Nothing in PointSet can place an order, connect to a broker or move money. Answers are research, not advice. Say so if asked.

## 0. Check access first

Call `list_objects` (any kind) once.

- **Tools missing, or `API_KEY_MISSING` / `API_TOKEN_INVALID`**: the key is not set. Tell the user to create one and restart their agent (Claude Code, or Codex and then `/new`):
  1. Create a key (steps: developers.pointset.tech/docs/quickstart; console at platform.pointset.tech; on a firm workspace, **Settings → API keys**). Turn on **Can save** to save parts and **Can run** to run them (optionally a monthly budget). Scopes cannot be changed later; make a new key instead.
  2. `export POINTSET_API_KEY=pst_...` in the shell that launches Claude Code or Codex (or a secrets manager). Never paste the key into the chat or a file in a repo.
- **In the Claude app or ChatGPT** the tools come from the PointSet connector (sign-in). Until sign-in can save and run, it reads, prices and reads answers only: build the plan and the estimate, and say that saving and running need a key in Claude Code, Codex or the API.
- **`SCOPE_MISSING`**: the error names the switch to turn on. Read-only keys and a sign-in (OAuth: a Claude or ChatGPT connector, `codex mcp login`) can read, price (`estimate_only`) and read answers, but not save or run.
- **`NOT_SUPPORTED` on a start**: PointSet API plans (Free/Builder/Team) save and estimate; runs need a firm workspace with credits (contact@pointset.tech). Finish the build and the estimate anyway.

## 1. Ask only what matters

Ask in one message, with a sensible default for each, and skip what the user already said. If they gave enough to build (a thesis and a universe), do not ask: build with defaults and say which you took. A missing budget is not a reason to stop: the estimate is the answer, and the cap defaults to 1.5× it.

1. **Thesis**: what they look for and why, in their words.
2. **Universe**: market(s), size/liquidity floor, or a list of holdings.
3. **Cadence**: one-off, daily, weekly; time and timezone.
4. **Budget**: credits or dollars per run or per month.

Do not ask about feature ids, scales or step tools; decide those yourself and show the result.

## 2. Shortcut or by hand

**Shortcut, when the user describes a thesis in words and wants PointSet to design it** (one score → gates → a few deep questions on one track):
`build_strategy` with `description` (and `universe`). It may answer `asking` with clarifying `questions`. Answer yourself what the user already said and the measure choices (`null` takes the suggestion); relay only a question that changes what they get or pay, and then still show the draft with the suggestion. Call again with `strategy_id` + `answers` or `instruction` to change the draft.

A builder strategy on a plan that counts screen runs (the builder says "N runs of a screen a month") runs only that many times a month. If the user's cadence needs more (a weekday schedule is ≈22), build by hand instead: a hand-built workflow is limited by credits only. Say so in one line. Drafting is free. When `state` is `draft`, show the brief, the recipe and the **estimate of the first run and of a rerun** (the first run can be large). On approval, `save_strategy` (needs save and run). It returns every part and a `workflow_id`. Then go to step 8.

**By hand, when the user already named the parts** (the measures, the top N, the questions and their answer types, the cadence), **when tracks differ per score, the universe is a fixed list, or the builder's run count is below the cadence.** Steps 3–7. Mention the builder in one line when it would have fit.

## 3. Universe

`save_universe` with either:
- a rule: `market` (`US` or `BR`) + `where`, e.g. `platform.market.market_cap` min 10000000 ($10M). A broad US scan needs a size/liquidity floor, or tiny foreign listings dominate.
- a list: `companies` (tickers, `MIC:TICKER` or entity ids). US and B3 names mix in one list.

`OUTSIDE_COVERAGE` lists the covered markets: tell the user which names were refused (e.g. Europe, Canada, Japan) and continue without them.

## 4. Features and scores

- Find every measure with `search_features`. **Never invent a feature id**; use only ids it returned.
- `save_composite`: `operands` (feature, composite or rated question, each with a `weight`; negative = lower is better), `scale` (`zscore` default, `percentile` among `peers`, `none` for raw values already on one scale), `peers` (`universe`, `sector`, `industry`…).
- A leg per group: an operand with `only_for` / `not_for` saved universes (e.g. banks on ROE, the rest on ROIC). Composites can blend composites.

## 5. Funnel screens

Every stage is a `save_screen` on the **same universe** that repeats the earlier cuts and adds its own:
- `rank_by` a composite, `top: {"n": N}` keeps the best N; `sort_by` lists them by something else.
- `where` cuts on features/composites (`min`/`max`) and on answers (`question` + `levels` or `exclude`).
- On answer cuts set `keep_null: true` while names are not yet asked, so the gate does not drop them.
- There is no union of screens and no top-N-per-group: use one screen per track, or a workflow with several `read_screen` steps.

## 6. Questions and gates

`save_question`: `name`, `ask`, and `answer`:
- `levels`: ordered, **worst first**, each `{label, means}`; `means` is the rubric every answer is held to.
- `yes_no`: read back as "Yes"/"No".
- `categories`: unordered labels, each with `means`.

For a recurring check set `max_age_days` (7 for weekly) and ask with `refresh: "stale"`; the default `refresh: "missing"` answers once and never again. Saving a new version of a question makes its answers stale.

A **gate** is the next stage's screen cutting on a question's `levels`. Gate levels must exist on that question, or the save is refused.

**Memories** steer answers: `save_memory` with `kind: "belief"` and `scope: {"company": "..."}` binds an analyst's thesis verbatim to one company; `scope: "firm"` reaches every answer (house view, answer language).

Send `preview: true` before every save to catch refusals. Saving is free and can be archived: when the user asked you to build it, save after a clean preview without asking again; when they only asked for a plan, show the previews and save on their yes. Spending is different: a run or an armed schedule always needs an explicit yes on the amount (step 8). Use `get_object` to read a part back.

## 7. Workflow

`list_step_tools` shows the step tools and their arguments. Typical: per stage `fill_screen` (asks the stage's questions of the screen's top names, `refresh: "stale"` when recurring) then `read_screen` on the gate screen.

Give each `fill_screen` a `limit` equal to the screen's top N: without one the estimate prices the top 100.

`save_workflow` with `steps`, `max_credits` and an optional `schedule`: `every` is `day`, `weekday`, `week` (with `on`) or `month`, plus `at` and a `timezone` (UTC when left out, so always name it), e.g. `{"every":"weekday","at":"06:30","timezone":"America/Sao_Paulo"}`. `schedule: null` clears it. A schedule spends on its own, so it is armed only after the yes in step 8: preview the workflow **with** the schedule (it checks it and returns the estimate), save it **without** one, and arm it with `save_workflow` `id` + `schedule` once the user agrees to the monthly amount. Set `max_credits` ≈ **1.5× the estimate**. `WORKFLOW_REFUSED "needs about N"` means the cap is below the estimate or a screen is unknown: fix and resave. A schedule needs the run scope.

## 8. Money: estimate before every start

Always call `run_workflow` (or `ask_questions`) with `estimate_only: true` first; it needs only the read scope.

- Price: **8.66 credits per answer** (1 credit = $0.01), so one question on one company ≈ $0.087. The estimate is the ceiling; answers already current cost nothing.
- Show **cost per run and per month** before arming any schedule: per month = per run × runs (≈22 for weekdays, ≈30 daily, ≈4.3 weekly). A full daily scan gets expensive: e.g. top 60 × 3 questions ≈ 1,559 credits ≈ $15.60/run, ≈ $343/month on weekdays.
- Get an explicit yes on the amount before starting or scheduling. When the user said to stop before running, end here: list what was saved (names and ids), the cost per run and per month, and the one step left (arm the schedule, or run now).

## 9. Run and follow

- `run_workflow` (or `ask_questions`) with an `idempotency_key` (any unique string; reuse it on retry so nothing starts twice).
- Poll `get_run` every ~15 s until `succeeded`, `failed` or `cancelled`. Report progress per step ("step 2 of 3, 40 of 60 answers") and `credits.spent` vs `cap`. Stop with `cancel_run` if the user asks.
- `BUDGET_REACHED`: the run hit its cap; what it wrote stays. `BUDGET_EXCEEDED`: the key or workspace budget cannot cover the start (details say which and what is left): ask less or wait.

## 10. Read cited answers

`read_answers` with `questions`, the final `screen` (or `companies`), `reasons: true`, `sources: true` (50 companies per call).

- Show per company: level, a one-line reason, and its sources (citation, document, section, quote, SEC link/accession).
- **An answer with `uncited: true` has no source: flag it as uncited, never hide or smooth it over.**
- Figures carry provenance: prefer PointSet's own filing-derived numbers; flag vendor figures as vendor.
- What changed: read twice, `as_of` a past day (e.g. last week) and now, and show the differences.
- Show `spread` (count per level) for the whole funnel.

## Cleaning up tests

Archive what you made in a test with `archive_object`, `preview: true` first. Archiving a screen deletes it for good; say so before you do.

See [reference/patterns.md](reference/patterns.md) for two worked funnels (a daily discovery scan and a weekly thesis check) and [reference/errors.md](reference/errors.md) for refusals and what to do.
