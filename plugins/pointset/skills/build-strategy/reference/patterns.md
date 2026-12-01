# Worked funnels

Generic shapes that work in production. Adapt names, sizes and questions to the user's thesis; look up every feature id with `search_features` first.

## A. Daily discovery scan (off-the-radar names)

Goal: every weekday morning, surface a short list of names the market is not watching, each judgement cited. Nothing trades.

1. **Universe**: `save_universe` `market: "US"`, `where` a size floor (`platform.market.market_cap` min, e.g. 10,000,000) and a liquidity floor (look up a traded-value or volume feature). Without floors, tiny foreign listings dominate the top.
2. **Score**: `save_composite` from the thesis features (e.g. low coverage, quality, cheapness), `scale: "percentile"`, `peers: "sector"`.
3. **Questions**:
   - "Off the obvious": `levels`, worst first, e.g. `Obvious` (widely covered, consensus story) → `Somewhat` → `Off the radar` (little coverage, story not priced), each with a `means`.
   - "Regulatory exposure": `yes_no` (reads back "Yes"/"No").
   - "Theme": `categories`, each label with its `means`.
   - `max_age_days` to match how often a view can change (e.g. 7), so the daily run only re-asks stale names.
4. **Screens** (same universe each time):
   - `Scan: top 60`: `rank_by` the score, `top: {"n": 60}`.
   - `Scan: survivors`: same cuts and rank, plus `where` "Off the obvious" `levels: ["Somewhat","Off the radar"]` and "Regulatory exposure" `levels: ["No"]`, both `keep_null: true`; `sort_by` the score or market cap.
5. **Workflow**: `fill_screen` on `Scan: top 60` with the three questions, `refresh: "stale"`, `limit: 60` → `read_screen` on `Scan: survivors`. Schedule `{"every":"weekday","at":"06:30","timezone":"America/Sao_Paulo"}`, armed only after the user agrees to the monthly cost.
6. **Cost**: worst case 60 × 3 × 8.66 ≈ 1,559 credits ≈ $15.60/run, ≈ $343/month on 22 weekdays (less when answers are still current). Show this; offer a smaller top N or fewer daily questions. `max_credits` ≈ 1.5 × estimate.
7. **Read**: `read_answers` on the survivors with `reasons` and `sources`; flag any `uncited` answer.

## B. Weekly thesis check of holdings (US + B3)

Goal: every week, check each holding against its analyst's thesis, and say what changed. Data trust matters most.

1. **Universe**: `save_universe` with `companies`: the ~20 holdings, US and B3 tickers mixed. Report any `OUTSIDE_COVERAGE` names.
2. **Theses**: one `save_memory` per company, `kind: "belief"`, `scope: {"company": "<ticker>"}`, the analyst's thesis **verbatim**. Optionally a firm-wide memory for house view and answer language.
3. **Questions** (all `max_age_days: 7`):
   - "Thesis status": `levels`, e.g. `Broken` → `Weakened` → `Intact` → `Strengthened`, each with `means` tied to the thesis memory.
   - "What changed": `text`, the change since the last filing or call, cited.
   - "What kills the company": `text`, the main risk to survival or the thesis.
   - "Action for the analyst": `levels` or `categories` (e.g. `Re-underwrite`, `Watch`, `No action`). Research prompts only; never an order.
4. **Screen**: one screen on the holdings universe, `top: null` (keep all), columns the four questions plus key figures; `sort_by` "Thesis status" so broken theses come first.
5. **Workflow**: `fill_screen` with the four questions, `refresh: "stale"` (required, or it never re-asks) → `read_screen`. Weekly, e.g. Monday 06:30 local.
6. **Cost**: 20 × 4 × 8.66 ≈ 693 credits ≈ $6.93/run, ≈ $30/month weekly.
7. **Read**: `read_answers` `as_of` last week's date and again now; show per company the old and new "Thesis status" and "What changed", with sources. Prefer PointSet's own filing-derived figures; flag vendor figures; flag `uncited` answers.

## C. Multi-track small-cap funnel (gates, deep questions, routes)

Goal: every Monday, a shortlist of under-$1B US names the market mispriced, found along several kinds of opportunity, each judged and cited.

1. **Universe**: `US` rule, market cap max 1,000,000,000 and a liquidity floor (about two thousand names).
2. **Tracks**: one composite per kind of opportunity, each ranked against the track's own population or the sector, for example:
   - *Cash-backed*: net cash to market cap (weight 2), free-cash-flow yield (1).
   - *Quality on sale*: gross margin and return on capital, a multiple against its own history (negative weight).
   - *Cheap on assets*: book to price, EV/EBITDA against its own range (negative weight).
   One screen per track on the same universe, `rank_by` its composite, `top: {"n": 50}`.
3. **Gates** (cheap, `levels` or `yes_no`, asked of every track's top 50): "Within the mandate" (`yes_no`: a business the team can underwrite), "Cause of the discount" (`Structural` → `Unclear` → `Temporary`). Per track a gate screen: the track's cuts plus `where` keeping "Yes" and `Temporary`/`Unclear`, both `keep_null: true`.
4. **Deep questions** on the gate survivors only: "Franchise strength" (`levels`), "Catalyst" (`levels`), "Route to value" (`categories`: a sale, a buyback, a spin-off, an operational fix, none), with `builds_on` "Cause of the discount".
5. **Conviction**: a composite of the deep answers (`scale: "none"`, franchise and catalyst weighted most); a final screen per track ranked by it.
6. **Workflow**: per track `fill_screen` gates (`limit: 50`) → `fill_screen` deep questions on the gate screen → `read_screen` the final screen; or merge the tracks into one list first (workflows.md, "One merged list"). Top N per route: one `read_screen` per route label. Weekly, Monday 06:30 in the user's timezone. Answers in the user's language via a firm memory.
7. **Cost**: first run, 3 tracks × 50 × 2 gates ≈ 2,598 credits, plus deep questions on, say, 30 survivors × 3 ≈ 779: ≈ 3,377 credits ≈ $33.77. Reruns with `max_age_days: 30` on the gates and 7 on the deep questions cost far less; show the worst case per month (≈ 4.3 × the first run) beside it.
8. **Check**: the calibration names' track ranks, each gate's spread (a gate passing 95% is not a gate), and a few full reasons per route before arming the schedule.

## D. Growth thesis: numbers first, judgement second

Goal: a monthly-refreshed shortlist of fast growers that turn growth into cash, without overpaying.

1. **Memories**: the user's beliefs as firm memories (holding period, what they pay for, what they avoid).
2. **Universe**: `US` rule with a large-cap floor; a growth floor set loose (a stated 20% as a universe cut at 15%).
3. **Score**: *Quality of growth*: forward growth, gross margin, free cash flow after stock-based pay, return on new capital, sales efficiency; ranked against the universe's own rule (`peers: {market, where}`), so each weight means what it says among growers. A separate *Entry price* composite of multiples against the industry, read beside it, not folded in.
4. **Second track** for banks and lenders, where gross margin means nothing: growth and return on equity, its own screen.
5. **Questions**: "Growth runway" and "Competitive barriers" asked of all sourced names (`levels`); "Cash conversion of growth", "Valuation risk" (builds on runway) and "Accounting red flags" only of names that clear both. Make sure the barriers rubric credits both owned infrastructure and holding asset-light advantages, or one kind piles onto the middle level.
6. **Decision screen**: ranked by a conviction composite (runway and barriers 3, the rest 1), "Accounting red flags" `exclude` its worst level.
7. **Lesson**: the numbers alone punish heavy reinvestment (margin and cash flow fall while building); a judged barriers question restores what the figures miss. Expect it, and tune the rubric on known names before the wide run.

## E. Numbers only

A quantitative process needs no questions: universe → composites → screens, read with `read_screen` on demand or in a workflow of `read_screen` steps. It costs nothing to run. Offer it when the user's thesis is all measurable, and add a question only where judgement adds what no figure holds.

## When to use the strategy builder instead

`build_strategy` fits pattern A-like asks described as a thesis in words, with one score, a gate or two, and a few deep questions. It does not fit pattern B (fixed list, per-company memories), C (tracks with different scores), asks that already name every part, or a cadence above the plan's screen runs a month: build those by hand.
