# Refusals and what to do

| Code | Meaning | Do |
|---|---|---|
| `API_KEY_MISSING` / `API_TOKEN_INVALID` | No key, or a revoked one. | Ask the user to set `POINTSET_API_KEY` and restart (see SKILL.md step 0). |
| `SCOPE_MISSING` | The key lacks the scope: it names the switch (Can save / Can run). | Ask for a new key with that switch on; scopes cannot be changed on an existing key. |
| `NOT_SUPPORTED` | Runs on a PointSet API plan, or the strategy builder is off. | Finish the build and the estimate; runs need a firm workspace (contact@pointset.tech). |
| `OUTSIDE_COVERAGE` | Names outside covered markets (US, B3). | Tell the user which; continue without them. |
| `WORKFLOW_REFUSED` | Unknown screen in a step, or `max_credits` below the estimate ("needs about N"). | Fix the screen name, or raise the cap to ~1.5 × N with the user's OK. |
| `BUDGET_EXCEEDED` | The key's monthly budget or the workspace's credits cannot cover the start. `details` says which and what is left. | Ask less (smaller top N, fewer questions, `refresh: "missing"`) or wait. |
| `BUDGET_REACHED` | A run stopped at its cap. What it wrote stays. | Report it; offer a higher cap or a smaller run. |
| `NAME_TAKEN` | A save without `id` used a name that exists (`details.id` is it). | Update that object with its `id`, or pick another name; never make a near-duplicate. |
| `NOT_FOUND` | A name or id the workspace does not hold (a screen in a step, a question in a gate). | `list_objects` with the kind; names match exactly. |
| `RUN_LIVE` | The workflow already has a run going; one goes at a time. | Follow that run with `get_run`, or wait. |
| `IDEMPOTENCY_KEY_IN_USE` | Same key, different arguments. | Use a new key for a new start or save. |
| `DAILY_LIMIT` (429) / `BANDWIDTH_LIMIT` (402) | Plan limits. | Say when it resets (`resets_at`). |

A refused gate: a `where` with `levels` the question does not have. Read the question with `get_object` and use its exact labels.

A screen that passes nobody after a gate: the gate is not `keep_null: true` and the names are not asked yet, or a hard numeric rule drops blanks. A score blank for a company: every operand is missing for it, or `named_peers` found fewer than three peers with figures. A group ranking oddly: an operand it lacks is skipped and the rest carry its score (design.md, "Composites").
