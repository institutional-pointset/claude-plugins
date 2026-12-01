# Universes, features, composites, screens

How PointSet's own strategy agents choose and compose the numeric half of a strategy. Everything here is free: computed on read, never charged. Only answers cost.

## Universe

The universe is every company the strategy may ever consider. Keep it broad and cheap; the screens narrow it.

- **A rule for a population** ("US listings over $300M", "B3 names above a traded-value floor"): `save_universe` with `market` and `where`. It is cut again every night, so it follows the data with nothing to maintain. A rule that keeps no company, or more than 5,000, is refused: tighten it.
- **A list for a hand-picked set** (holdings, a watchlist, an index the user pastes): `companies`. Lists keep their order; US and B3 names mix. Report every name refused `OUTSIDE_COVERAGE`.
- **A copy of a screen's rule**: `from_screens` with exactly one screen. It copies the rule and the filters at save time, not the screen's later edits.
- **Floors.** A broad US rule needs a market-cap floor (`platform.market.market_cap`, in dollars) and a liquidity floor (search "traded value" or "dollar volume"), or the smallest foreign listings crowd the top of every ranking. Put the size floor in the universe so nothing downstream ranks a company it should never see.
- **Loose, not exact.** Set floors below the user's stated bar ("over $1B" → a universe at $700M, the $1B cut in a screen). A preference written as a hard filter narrows the mandate without anyone noticing.
- **Coarse labels.** A sector or industry holds companies the user would not count and misses some they would. When they name a *kind* of company (consumer brands, founder-led, family-owned), take the closest sector or industry as the cheap cut, then make a must-pass `yes_no` question test the kind itself ("Does it sell its own brand to consumers?").
- **Exclusions are filters**: "no banks" is an industry exclude, "no utilities" a sector exclude, "not these names" a list exclude. Never a paid question.
- **Watch what a base implies.** "The 1,500 largest" carries a hidden size floor (whatever the 1,500th is worth); a country field is domicile, not where the business operates. Say so when it matters to the thesis.
- **One population, many screens.** A funnel's stages are screens on one universe, not one universe per stage.

## Features

- Find every measure with `search_features` (words in, ids, names, definitions and units out). Copy ids exactly; **never invent or assemble one**. Not found under one wording? Try two or three others before saying PointSet lacks it. Never infer a feature is missing from a partial list.
- **Read the unit.** A `[fraction]` is 0.4 for 40%, so "gross margin above 40%" is `min: 0.4`. A `[USD]` feature grows with the company: use it to filter (a size floor), never to rank.
- **A change is not a level.** "Expanding margins", "recovering", "accelerating" need a feature measuring the change in that quantity over a matching window (a change, a revision, a growth rate). A high margin is not an expanding one, and a three-year growth rate misses a one-year rebound.
- **Sign hazards.** A growth rate is blank when either year is at or below zero, so a filter on it drops loss-to-profit turnarounds unseen: read the change in margin points instead. A ratio with a negative denominator flips sign: net debt / EBITDA with negative EBITDA passes a `max: 3` cut and ranks "best". Pair such a ratio with a guard (EBITDA or earnings yield above zero) or use a measure that cannot flip.
- **Gaps.** When PointSet does not compute a measure the thesis needs, say so plainly. Do not ask a question to look up a fact a feature should hold unless the user accepts it, labelled as judgement on a factual matter.
- Before you build on a measure, read it for the calibration names (`read_features` or `read_screen` with those `companies`): a number that looks wrong is worth raising before it ranks anything.

## Composites

A composite blends features, other composites and rated questions into one score. Use it wherever the user states a preference.

- **Operands**: `{feature | composite | question, weight}`. A negative weight means lower is better (debt, leverage, multiples). Weight what the user says matters most (2 vs 1, or 3 vs 1 for the questions that decide).
- **Scale**: `zscore` (default) puts each operand in standard deviations from its peers, each value first clipped at the peers' 5th and 95th percentile so one outlier does not flatten the rest; `percentile` keeps only order and reads the same however skewed the metric; `none` blends raw values, for operands already on one scale (rated answers, other scores).
- **Peers** (what each company is ranked against):
  - `universe`: the population of whichever screen reads it, so a company can score differently on two screens. Fits a score meant to compare across everything.
  - `{market, where}`: the companies one rule keeps, cut afresh on every read and the same on every screen. Best for a sourcing track: rank candidates against each other so each weight means what it says. Against a whole market, a growth track's forward growth spans only a sliver of the range while its gross margin spans most of it, so margin swings the score past its weight.
  - `sector` / `industry`: for metrics that differ by business model (a retailer's gross margin beside software's) and for multiples.
  - `named_peers`: each company against the competitors its filings name; for valuation. A company naming fewer than three with figures is left blank, never ranked in a wider set.
  - `{universe}`: one saved list, for a hand-picked comparison set.
- **Missing operands are skipped**: the rest carry the score. So a metric meaningless for part of the population (gross margin for a bank) makes that group rank on what remains. Fix it with a leg per group (`only_for` / `not_for` saved universes: banks on ROE, the rest on ROIC), a separate track (screen and score) for that group, or leave the metric out and let a question cover it.
- **Composites of composites.** Build axes first (value, quality, momentum, compression), each scored against its own peers, then blend the axes. Nest a single metric ranked within its industry as an operand of a wider score.
- **Answers as operands.** Only `levels` and `number` questions can be operands (text, yes/no and category answers have nothing to average). A conviction score blends the deep questions' answers with `scale: "none"`; use `percentile` when mixing answers with features.
- **Price beside quality.** A price score ranks multiples against the company's own industry and is read beside the quality score, not folded into it, so a cheap weak business and an expensive great one stay visible as such. Implied-growth measures (a reverse DCF) are blank or misleading where cash flow is negative, thin or carries customer money (lenders, payments floats, heavy builders): read them beside the multiples, never alone.

## Screens and stages

A screen is a cut of the universe: filters, columns, what it ranks by and how many it keeps. It is cut again every time it is read, so it can be saved before any answer exists and always reflects the latest answers.

- **Every stage on the same universe, repeating the earlier cuts.** Stage 2 holds stage 1's filters plus its own, so reading it never depends on another screen being read first.
- **`rank_by` vs `sort_by`.** `rank_by` decides who is kept by `top: {"n": N}`; `sort_by` only decides the order of what was kept (keep the top 100 on a score, list them by an answer). A fill over a screen takes its top names in the screen's own order, so give the fill a `limit` equal to N.
- **Top N, not a fixed threshold, on a moving score.** A cut at "score above 1.2" moves with every refill and every night's data; "top 40 by score" asks a known number of names and keeps the cost known.
- **Size the cut to the budget.** Each kept name costs every question asked of it: top N × questions × 8.66 credits per run is the ceiling.
- **`keep_null`.** On an answer cut, `keep_null: true` keeps names not yet asked, so a gate saved before the first run does not empty the next stage. On a hard numeric rule, decide on purpose: dropping blanks turns "we could not load the data" into "it failed the rule"; keeping them lets the questions see the gap. Say which you chose.
- **`exclude` vs `levels`.** `levels` keeps only those answers; `exclude` leaves out those answers and keeps a company with none.
- **Tracks.** When the user looks for several kinds of opportunity, give each its own composite and screen with its own top N. There is no union of screens and no top N per group in one screen: run the tracks as parallel stages (a name in two tracks is asked once; the second fill finds its answers current and costs nothing), or merge them in a workflow (see workflows.md).
- **Cut before you pay.** A purely numeric exclusion belongs in a screen, never a question: a screen is free, and a question would pay to reject a name the numbers already rejected.
- **Check the counts.** Read each screen once (`read_screen` with the screen) before wiring it into a workflow: how many pass, whether the calibration names are in, which operands are blank.
