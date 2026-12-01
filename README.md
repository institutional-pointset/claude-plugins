# PointSet plugins for Claude Code

Turn an investment thesis into a research strategy that runs, from Claude Code: a universe, quant scores, a funnel of screens, questions with levels, gates between stages and a scheduled workflow, priced before every run, with every answer cited. Over US and Brazilian (B3) equities, on the [PointSet API](https://developers.pointset.tech).

Nothing in PointSet can place an order, connect to a broker or move money. Answers are research, not investment advice.

## What's inside

The `pointset` plugin bundles:

- **The PointSet MCP server**, preconfigured (`https://app.pointset.tech/api/v1/blocks/mcp`, key from `POINTSET_API_KEY`; set `POINTSET_MCP_URL` for another environment).
- **The `build-strategy` skill**: thesis → universe → features (`search_features`) → composite scores and screens → questions with levels → gates → workflow with a schedule → estimate → run → follow (`get_run`) → cited answers (`read_answers`). It offers PointSet's strategy builder (`build_strategy` + `save_strategy`) as a shortcut when the ask fits one track.
- **The `/pointset:build-strategy` command**, the entry point.

## Install

One command:

```bash
claude plugin marketplace add institutional-pointset/claude-plugins && claude plugin install pointset@pointset
```

Or inside Claude Code: `/plugin marketplace add institutional-pointset/claude-plugins`, then `/plugin install pointset@pointset`.

## Set your key

1. Create a key: follow the [quickstart](https://developers.pointset.tech/docs/quickstart/) (console at platform.pointset.tech; on a firm workspace, **Settings → API keys**). Turn on **Can save** to save a strategy and **Can run** to run it; a run key may carry a monthly budget. Scopes cannot be changed later, so make a new key if you need more.
2. Export it in the shell that starts Claude Code, then restart Claude Code:

   ```bash
   export POINTSET_API_KEY=pst_...
   ```

   Keep it in your shell profile or a secrets manager. Never commit it.

What each key can do:

| Key | Read and price | Save | Run |
|---|---|---|---|
| Default key | yes | no | no |
| Can save | yes | yes | no |
| Can save + Can run, firm workspace | yes | yes | yes |
| Can run on a PointSet API plan (Free, Builder, Team) | yes | yes | refused `NOT_SUPPORTED` |

A refused call says `SCOPE_MISSING` and names the switch to turn on. Check the server with `/mcp`.

## 30-second example

```
/pointset:build-strategy Every weekday at 06:30 São Paulo time, scan US listings over $10M market cap for
off-the-radar names: rank on quality and low coverage, keep the top 60, ask "off the obvious", "regulatory
exposure" and "theme", and give me the survivors with cited answers. Budget $300 a month.
```

Claude checks your key, asks only what is missing, finds feature ids with `search_features`, previews each save, saves the universe, score, screens, questions and workflow, prices it with `estimate_only`, and shows the cost per run and per month before arming the schedule. After you say yes it runs, follows progress step by step, and reads back each answer with its level, reason and sources, flagging any answer with no source.

Another shape it handles: a weekly check of ~20 holdings (US and B3 mixed) against each analyst's thesis, saved word for word per company, read as of last week against now.

## What it costs

- Building, saving, previewing and estimating are free (they count as API calls on your plan).
- Running is priced per answer: **8.66 credits per answer** (one question about one company), 1 credit = $0.01. Answers still current cost nothing.
- The estimate is the ceiling. Workflows carry a cap (`max_credits`, set at about 1.5× the estimate) and stop there with `BUDGET_REACHED`.
- Examples: 20 holdings × 4 questions weekly ≈ $6.93 a run, about $30 a month; top 60 × 3 questions every weekday ≈ $15.60 a run, about $343 a month.

## The skill in the Claude app

`dist/pointset-build-strategy.zip` is the same skill packaged for the Claude app (Settings → Capabilities → Skills → upload). The zip holds the `build-strategy/` folder with `SKILL.md` and its reference files. Use it with the PointSet connector. Until sign-in can save and run (in progress), the app reads, prices and reads answers only; save and run from Claude Code with a key.

Rebuild it after editing the skill:

```bash
./scripts/build-skill-zip.sh
```

## Layout

```
.claude-plugin/marketplace.json          marketplace "pointset"
plugins/pointset/.claude-plugin/plugin.json
plugins/pointset/.mcp.json               PointSet MCP server
plugins/pointset/skills/build-strategy/  SKILL.md + reference/
plugins/pointset/commands/build-strategy.md
scripts/build-skill-zip.sh               builds dist/pointset-build-strategy.zip
```

Validate with `claude plugin validate .` and `claude plugin validate plugins/pointset`.

[Privacy](https://developers.pointset.tech/privacy/) · [API terms](https://developers.pointset.tech/api-terms/)
