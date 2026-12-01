# Questions, levels, gates, skills, memories

A question is the contract: what is judged, the answer kind and what each level means. A skill is the method: where to look, what to weigh, what normal looks like. A memory is what the firm believes, and reaches every answer in its scope. Keep the three apart.

## Does it earn a question

Every answer costs 8.66 credits per company per pass; a feature costs nothing.

- Ask a question only for what needs judgement from filings, calls or news: a moat's mechanism, whether a discount's cause is temporary, a maturity wall, a governance fight.
- What a feature, sector, index or list decides goes in the universe or a screen. A question whose answer mostly reproduces a number should be the number.
- Two questions that move together are one question: merge them, keeping both angles.
- Never hand a number to a question to work out: a missing measure is a gap to report, not a longer question.

## Writing the question

- **One judgement per question.** "Is the cause of the discount temporary?", not "Is it cheap and well run?".
- **Plain words a portfolio manager would ask**, about "the company" (a question is asked of every member, so never name a ticker in it).
- **Point at the problem, not a procedure.** No feature lists or step-by-step instructions in `ask`; the method goes in a skill.
- **The user's voice.** Answers are read by their people. Nothing that could land in an answer should mention tools, feature ids or "the platform". For answers in another language, say so in a firm memory (below), and check the first answers came back in it.

## Choosing the answer kind

| Use | When | Read back as |
|---|---|---|
| `levels` | Better or worse on one scale, and you will rank, gate or score on it | its label; usable as a composite operand |
| `yes_no` | A must-pass bar only judgement can check ("Does it sell its own brand?") | "Yes" / "No" |
| `categories` | Kinds with no order, to group by (a route to value: a sale, a buyback, a spin-off, none) | its label |
| `number` | A figure the documents hold that no feature serves | a number; usable as an operand |
| `text` | Prose for the reader: what changed, what would break the thesis | text |

## Writing levels

- **Worst first**, each `{label, means}`. `means` is the rubric every answer is held to: write it so two readers would pick the same level from the same evidence.
- **Each level describes a company**, not a score: "the business is in structural decline", "a cycle, a one-off or a fixable capital structure".
- **Three to five levels.** The scale ranks thousands of companies against each other, so keep the top and bottom for the ones that stand out.
- **A level for "cannot tell"** ("Unclear: the sources do not settle it") when evidence is often thin, so the model does not guess. Do not gate it out: "we could not tell" is not "it failed".
- **Check it ranks what matters.** Rubrics that read well can score backwards: one marked companies down for a large home market when the risk was dependence on one customer, supplier or permit; one treated any debt as failure when the risk is leverage past what the business carries against its industry; one counted a market with a few incumbents who all own the barrier as contested. Read every level and ask whether it orders companies the way the user would.
- **Cover the shapes the thesis allows.** If the user prizes both asset-heavy and asset-light advantages, a level set that only recognises one will pile the other onto a middle level.
- **Show the levels to the user before any run** and ask them to confirm the wording. A later change makes a new version and stales every answer.

## Gates and staged questions

- **Gate** = the next stage's screen keeping a question's passing `levels` (or `yes_no` "Yes"), `keep_null: true` until the names are asked. The levels must exist on the question, or the save is refused: copy them from `get_object`.
- **Cheap gates first.** Ask one to three questions that decide most names (is it within the mandate, is the discount's cause temporary, is there room for us) of everyone in the sourced set; ask the deeper questions only of the survivors.
- **Must-pass vs scored.** A `yes_no` or a minimum level cuts; the rest are scored and blended into a conviction composite that ranks the shortlist, the questions that decide weighted most.
- **A question that separates nothing earns no place in a score.** If one level takes nearly every name, reword it, ask it only of the shortlist as background, or drop it.
- **Chains.** `builds_on` names up to five of your questions whose answers this one starts from ("Route to value" building on "Cause of the discount"). The earlier answer is asked first and a new one stales the later. Chain judgements, never numbers.

## Staleness

- Answers are kept and reused: a fill skips any answer that is current and charges nothing for it.
- `max_age_days`: an answer older than this is stale. Match it to how fast the view can change: 7 for a weekly thesis check, 30–90 for a slow structural judgement. A daily run with a 7-day age re-asks only the names whose answers aged out.
- `stale_when`: events that stale an answer: `filing.published` (with `forms`), `price.moved` (with `pct`), `value.crossed` (with `feature` and `level`), `answer.changed`. Left out, a new periodic filing (10-K, 10-Q and their foreign and Brazilian (CVM) equivalents) stales it.
- Only `refresh: "stale"` re-asks stale answers; the default `"missing"` never does. `"all"` re-asks everything: only when the user asks, after an estimate.
- A new question version stales its answers. A changed skill or memory stales nothing: re-ask with `refresh: "all"` where it matters, priced first.

## Skills

- `save_skill` with a Markdown `method`, named in the question's `skills` (or set `method` on the question for one question only). One skill can serve many questions.
- `sector` routes a skill to every question asked of that sector. PointSet's own sector specialists already route on their own.
- `copy_of` starts from one of PointSet's skills or questions instead of a blank page.
- **Judgement, not rules.** One sentence of judgement beats a checklist: a model fills every slot it is given, so "list two signs each way and the one open question" yields a generic slot-filler in every answer. Cut each instruction the model would follow anyway. Prescribe structure (named sections, fixed order) only where the reader needs it, and then give each part room.
- **Close with what would change the view** only when the answer rests on testable claims: the plausible developments, tied to this company's drivers, that would overturn it. One line saying nothing plausible would beats three generic ones.

## Memories

- **Firm beliefs**: `save_memory` `kind: "belief"`, `scope: "firm"`: holding period, style, what they think markets get wrong, the language answers are written in. A belief repeated in every skill is a memory.
- **Sector or industry**: `scope: {"sector": "...", "industries": [...]}` for a view that holds for one part of the market.
- **Per-company theses**: `scope: {"company": "<ticker>"}`, the analyst's thesis **verbatim**, one memory per holding. Do not summarise or improve it: the thesis-status question is judged against these words.
- **Dated facts**: `kind: "knowledge"` for something checked on a date that will go stale.
- Memories reach every answer in scope; there is no memory for a single question (that is a skill).

## Test on a few names first

A new version re-asks every name, so tune small before a wide run.

1. Ask the questions of ten to thirty known names (the calibration names plus a few the user would reject): `ask_questions` with `companies`, `estimate_only` first.
2. Read with `reasons: true, sources: true` and `spread: true`. Do the names land where the user expects, for the reasons they would give? Are the levels used, or does one take everything? Are answers cited and in the right language?
3. Reword, save a new version (`save_question` with its `id`), and re-ask the same names with `refresh: "stale"`. Compare with the first pass's reasons, kept from your earlier read (`as_of` reads the end of a day, so it separates passes only on different days).
4. Watch for overfitting: a rubric rewritten to fix three names, or one that lists the user's examples as rules, will misjudge the rest.
5. Only then run the full stage.
