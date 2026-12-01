# Workflows, schedules, money, runs, results

A workflow is the funnel as a script: step tools run in order on PointSet, with a credit cap per run and an optional schedule. Each step waits for the answers it started before the next begins, so every gate screen is cut on the answers the stage before just wrote. No single ask does that; run a staged funnel as one workflow.

## Steps

| Kind | Does |
|---|---|
| `tool` | Calls a step tool (`list_step_tools` lists them; name some in `tools` to get their argument schemas). |
| `foreach` | Runs `do` for each item of an earlier step's list (`over: {"$ref": ...}`, `as`, `max_items` up to 100). |
| `if` | Branches on a value an earlier step answered. |
| `wait` | Waits a number of minutes, or until a time. |
| `agent` | One bounded model turn with read-only tools, answering in a JSON shape you give; it has its own credit cap and spends. |

A step reads an earlier one with `{"$ref": "steps.<id>.output.<path>"}` (`rows[].listing` maps a list of rows to companies). The save preview checks every step and ref, and prices the run.

The step tools a funnel needs:

- `fill_screen`: asks `columns` (questions, at most 12 per step) of a saved `screen`'s top names in the screen's own order, `limit` of them (100 when left out), or of named `tickers` (at most 25). `refresh`: `missing` (default), `stale`, `all`. Set `limit` to the screen's top N.
- `read_screen`: reads a saved screen (or a population) with columns, at most 50 rows a step: the stage's output, or the list the next step loops over.
- `manage_universe`: replaces a fixed list's members, e.g. with the rows an earlier step read.
- `mark_stale`: marks questions' answers out of date for named companies (at most 25 and 12), so the next `refresh: "stale"` re-asks them. Free.

## Shapes

- **Two-stage funnel**: `fill_screen` the gate questions on the sourcing screen (`limit` = its top N) → `fill_screen` the deep questions on the gate screen → `read_screen` the final screen.
- **Several tracks**: one `fill_screen` per track screen, then gates per track. A name in two tracks is asked once: the second fill finds the answers current and charges nothing.
- **One merged list** (when the next stage must rank all tracks together): `read_screen` each track → an `agent` step that merges and de-duplicates the rows into a list → `manage_universe` replacing a fixed list's members → later stages are screens on that list. Mind the 50 rows per `read_screen`.
- **Top N per group** (top 3 per route to value): one `read_screen` per group, each with the group's level as a filter and its own limit; or one screen per group.
- **Monitor**: one `fill_screen` over the holdings screen (`top: null`) with `refresh: "stale"` → `read_screen` sorted by the status question, worst first.

A workflow keeps questions by id, so renaming a question is safe. Screens and composites are kept by name: renaming one breaks the step (`WORKFLOW_REFUSED` names the unknown screen). Resave the workflow after a rename.

## Schedules and events

- `schedule`: `every` `day` | `weekday` | `week` (with `on`, e.g. `monday`) | `month`, `at` local `HH:MM` (06:00 when left out), `timezone` IANA (`America/New_York`, `America/Sao_Paulo`; UTC when left out, so always name it). `schedule: null` clears it.
- Pick a time after the data the run needs lands: a morning run in the user's timezone before their market opens reads the previous close and overnight filings.
- Arm a schedule only after the user agreed to the monthly amount: preview with the schedule, save without it, then `save_workflow` `id` + `schedule`.
- **Reacting to events.** There is no event trigger in `save_workflow`. Get the same effect with staleness: set the question's `stale_when` (a filing, a price move past a percentage, a feature crossing a level) and schedule a daily or weekday run with `refresh: "stale"`. A run with nothing stale asks nothing and costs nothing; the estimate still shows the worst case.
- One run of a workflow goes at a time.

## Caps and money

- `max_credits` per run (up to 50,000): the run stops there, keeps what it wrote, and ends `failed` with `BUDGET_REACHED`. Set it ≈ 1.5× the estimate. Each step is held to what is left less the price of the steps after it, so an early fill cannot spend a later step's share.
- **Estimate first, always**: `run_workflow` or `ask_questions` with `estimate_only: true` (read scope only). It answers the answers it would ask, those already current (free), and the credits.
- **Arithmetic**: 8.66 credits per answer; quote credits, and dollars only at the account's own rate (developers.pointset.tech/pricing.md for API plans). Ceiling per run = Σ over fill steps of (limit × questions) × 8.66. Per month = per run × runs (≈22 weekdays, ≈30 daily, ≈4.3 weekly, 1 monthly).
- **Worst case vs likely.** With `refresh: "stale"` and a `max_age_days` longer than the cadence, most runs re-ask only what aged out or what an event staled. Show the worst case as the commitment and the likely case as context, never the reverse.
- **Cheaper by design**: a smaller top N; cheap gates before deep questions; fewer daily questions and the rest weekly (two workflows); `max_age_days` matched to how fast the view changes. Do not split a run to slip under a budget refusal: report it.
- The first run of a new strategy costs the most (nothing is on file); say "first run" and "rerun" separately.

## Running and following

- Start with an `idempotency_key`; reuse it on a retry so nothing starts twice.
- `get_run` every ~15 s: state, each step's progress ("step 2 of 3, 40 of 60 answers"), `credits.spent` vs `cap`, and on failure the step and its reason. A scheduled run is followed by its own id (`get_object` on the workflow lists them).
- A run is not done until `get_run` says `succeeded`, `failed` or `cancelled`. Check each stage's counts: a stage whose answers came back empty or mostly failed has failed whatever its state says, and the next stage read nothing.
- `cancel_run` stops it and what it started; answers already written stay and are the only ones charged.

## Reading results

- `read_answers` with `questions`, the final `screen` (or `universe`, or `companies`), `reasons: true`, `sources: true`: per company the level, the reasoning, when it was answered, the question version, whether it is stale, and each source (citation id, document, section, quote, accession and SEC page for a filing). 50 companies per call.
- **Uncited**: `uncited: true` means the answer cites no document at all. Flag it; never present it as sourced. Where every answer must cite, filter them out and say how many.
- **Spread**: `spread: true` counts companies per level, `missing` included, per question. Show it for every stage: it tells the user how the funnel cut and whether a question separates anything.
- **What changed**: read `as_of` a past day and again now; show the level moves and the new reasons.
- **Provenance**: prefer PointSet's own filing-derived figures; flag vendor figures as vendor; report each figure with the measure and basis its result states, and never put different bases under one label.
- **Report back**: the shortlist in rank order, each name's levels with a one-line reason and one source, the spread per stage, uncited and stale counts, and credits spent vs estimate.
