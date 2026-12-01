---
description: Build, price, run and read a PointSet research strategy from a thesis
argument-hint: "[thesis, universe, cadence, budget]"
allowed-tools: Read
---

Read `${CLAUDE_PLUGIN_ROOT}/skills/build-strategy/SKILL.md` now and follow it step by step (open its `reference/` files when it points to them). It is the PointSet build-strategy skill.

The user's request:

$ARGUMENTS

If the request is empty, ask for the thesis, the universe, the cadence and the budget in one message. Check access first, estimate before every run, and show the cost per run and per month before arming any schedule.
