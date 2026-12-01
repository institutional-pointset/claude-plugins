# Two worked funnels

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

## When to use the strategy builder instead

`build_strategy` fits pattern A-like asks described as a thesis in words, with one score, a gate or two, and a few deep questions. It does not fit pattern B (fixed list, per-company memories), funnels whose tracks use different scores, asks that already name every part, or a cadence above the plan's screen runs a month: build those by hand.
