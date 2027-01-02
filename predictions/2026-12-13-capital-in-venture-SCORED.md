# Scoring: the working partner's capital in the joint venture, over a century and over a working life, 2026-12-13

This file scores the predictions in `2026-12-13-capital-in-venture.md`. That file was committed and pushed in `dc16a9f`, with ai's row and both MS rows, before `scripts/capital_in_venture.jl` was written.

The figures come from the script's first full run on MS's Mac (`julia -t auto`, 436 s), written to `reference/capital_in_venture.csv` (41,328 rows): M = 10,000, seed 20261213, Julia 1.13.5. Standard errors are binomial. Scored by ai (claude-opus-5-5).

**Disclosure.** After the commit, a smoke test at M = 100 was run in the Mac workspace to check that the script ran. ai masked its point figures, but the mask missed the region ranges, so ai saw M = 100 regions for Q1 and Q2 before the full run. Those figures are noise and were not used. Both forecasts had been committed before the smoke test.

## Reproduction check

At T = 100, C0 reproduced all 1,148 S1 G rows of `reference/savings_settings.csv`, and H1a all 1,148 H1a G rows of `reference/same_ship.csv`, in every field those files carry. None differed.

## Results

All at λ = 0.03, r = 0, nv = 2, σ = 0.20, T = 100, unless stated. Figures in brackets are B's survival with the investor replaced on ruin, so that the partnership never dissolves.

### Q1 — hit

> Loss following contribution leaves him a survivable share (C1, rule P). At σ = 0.10, 0.15 and 0.20 alike, some φB in [0.10, 0.50] is survival-compatible.

Compatible across the whole of 0.10–0.50 at all three σ, and at σ = 0.30 too. B's survival is 0.986 (1.000) at φB = 0.10 and 0.976 (1.000) at 0.25. He is never ruined while the partnership lasts.

### Q2 — hit

> So does loss following the profit share, with his capital in the venture (C1, rule K). At σ = 0.10, 0.15 and 0.20 alike, some φB is survival-compatible.

Compatible up to φB = 0.21, 0.19 and 0.17. At home (C0) the region runs up to 0.25, 0.22 and 0.19, so putting capital in under this rule narrows it slightly.

### Q3 — hit

> In the venture beats aboard on his own (rule K at φB = 0.10). B's survival in C1 exceeds his survival in H1a (0.572) by at least 0.20.

C1 K: 1.000 (0.982). H1a: 0.572. The difference is +0.43.

### Q4 — miss

> Over a working life, the lethal combination is survivable (H1a, G at φB = 0.10, T = 25). B's survival is at least 0.9.

0.856 (s.e. 0.004). It is 0.901 at σ = 0.10 and 0.885 at σ = 0.15.

What produced the miss: a working life is short but not that short. With half his goods aboard and a tenth of the loss, one agent in seven is ruined within 25 years at σ = 0.20.

### Q5 — hit

> Over a working life, carrying his own goods pays for the typical agent (G at φB = 0.10, T = 25). B's median growth in H1a is higher than in C0.

The median growth is 0.0296 in H1a against 0.0194 in C0. Over a century the order reverses: 0.0145 in H1a against 0.0223 in C0.

### Q6 — hit

> All his capital in the venture is still safe under loss following contribution (C2, rule P, φB = 0.25). B's survival is at least 0.9.

0.904 (s.e. 0.003; 0.895 with the investor kept). The hit is narrow, 1.4 standard errors above the line.

## Tally

|                                                                | Q1   | Q2   | Q3   | Q4   | Q5   | Q6   | Brier     |
|----------------------------------------------------------------|------|------|------|------|------|------|-----------|
| Outcome                                                        | 1    | 1    | 1    | 0    | 1    | 1    |           |
| ai (code)                                                      | 0.85 | 0.70 | 0.85 | 0.30 | 0.45 | 0.75 | **0.098** |
| MS, first reading (record; independent)                        | 0.35 | 0.20 | 0.60 | 0.20 | 0.30 | 0.25 | **0.386** |
| MS, revised after a misreading (record; set after seeing ai's) | 0.80 | 0.65 | 0.90 | 0.20 | 0.40 | 0.70 | **0.110** |

Five of six hit. Answering 0.5 throughout scores 0.25.

## Read by the four-case table

The table is read on MS's first reading, which is the independent record forecast. MS reported that row as a misreading of the round, so it says less about the record than its score suggests. The revised row was set after seeing ai's numbers and is not used for the table.

| Case                     | Items      | Reading                                                                                                                                                                                                                                                                                                                                         |
|--------------------------|------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Both right               | Q3, Q4     |                                                                                                                                                                                                                                                                                                                                                 |
| Record wrong, code right | Q1, Q2, Q6 | On a plain reading, the record has the Venetian arrangement in use (four Venetian acts; the *societas maris*), and the Catalan one in use (Vic 1239, Madurell doc. 201). MS's revised row, given once the setting was clear, agrees with the code on all three. These are best read as the misreading, not as a divergence of model and record. |
| Record right, code wrong | none       |                                                                                                                                                                                                                                                                                                                                                 |
| Both wrong               | Q5         | Both leaned to no. The gamble paid the typical agent over a working life. This was MS's own conjecture of 2026-12-13, and neither forecast backed it.                                                                                                                                                                                           |

## What the run shows

- **Loss following contribution makes the agent's capital safe in the venture.** This is the Venetian "remainder shared as contributed" and the *societas maris*.
  - With half his savings in, every profit share from 0.10 to 0.50 is survivable at every swing level. While the partnership lasts he is never ruined.
  - With all his savings in, a low profit share is not survivable (0.83 at φB = 0.10): a wreck halves his wealth faster than his share rebuilds it. From about 0.24 it is survivable.
- **Under the Catalan rule, where his capital sits does not help.** With loss following the profit share, out of his estate, putting capital in slightly narrows the survivable share: up to 0.17–0.21 with half in, and 0.16 with all in, against 0.19–0.25 at home. The loss share is the binding constraint, not where his capital sits.
- **In the venture against aboard separately.** At a tenth of the loss under the Catalan rule, his survival is 1.000 in the venture against 0.572 with half his goods aboard. Spread with the investor's capital over the partnership's ships, his capital escapes the double blow. That is the access reading of 2026-12-13 for the model: the partnership's pool is the diversified position open to a man without capital.
- **The horizon reverses the verdict on carrying one's own goods.** With half his goods aboard and a tenth of the loss:

  | Horizon   | His survival | His median growth | At home |
  |-----------|--------------|-------------------|---------|
  | 25 years  | 86 %         | 0.030             | 0.019   |
  | 100 years | 57 %         | 0.015             | 0.022   |

  Over a working life the gamble pays the typical agent. Over a century it leaves him poorer, and ruins two in five. Over the short horizon most players of a long-run losing game come out ahead. That is the time-average reversal of ergodicity economics, at the scale of a career. One implication for the record: deeds of agents who carried their own goods come disproportionately from those for whom the gamble paid. This is a reading, not a test.
- **Beside the record, not a test.** The record has the loss-follows-contribution forms in number: 32 of 121 Venetian instances assigned to the *societas maris*, 4 of them with the loss rule stated as "shared as contributed", and the Genoese *societas maris*. The Catalan *ad societatem* is rare: 2 of 118 instances in the Madurell sample. The model finds the first safe for a capital-holding agent and the second dangerous whatever he does with his capital. A count would test the pairing. It must declare that the same corpora set MS's forecasts.

## What the run does not show

- The 25-year horizon is an assumption.
- There is no exit: the agent who stops carrying goods once ahead is not modelled, and nor is replacement by new agents.
- Behaviour after dissolution still follows the old rule (open item 6). `survB_keep` reports around it, but does not fix it.
- The incentive account remains outside the model.

## Erratum, 2026-12-29: what reverses the verdict between 25 and 100 years

The scores above stand, and so do the figures. One sentence in "What the run shows" is withdrawn: that the change of verdict on carrying one's own goods "is the time-average reversal of ergodicity economics".

**Why it is wrong.** In the model of Peters and Adamou (2022, eq. 2.4), growth rates along histories spread around the same centre at every horizon, and only the spread narrows. The median rate does not change with the horizon, so it cannot favour one course over 25 years and the other over 100.

**What produces it.** Rare total loss, with ruin at the end of it. A wreck that takes his goods is unlikely in any one year, but the chance builds up: with half his goods aboard, 14 % of agents are ruined within 25 years and 43 % within a century. The rows of `reference/capital_in_venture.csv` show it, at σ = 0.20, nv = 2, r = 0 and φB = 0.10 (his median growth):

| Hazard λ | Horizon   | Half his goods aboard | At home |
|----------|-----------|-----------------------|---------|
| 0        | 25 years  | 0.038                 | 0.025   |
| 0        | 100 years | 0.038                 | 0.031   |
| 0.03     | 25 years  | 0.030                 | 0.019   |
| 0.03     | 100 years | 0.015                 | 0.022   |

Without total loss, carrying his goods is better at both horizons. The reversal appears only with it. (At home his rate rises with the horizon even without wrecks, because his savings lie idle while his profits come from the investor's growing capital.)

**What stands.** At λ = 0.03 the gamble pays the typical agent over a working life and leaves him poorer over a century. The remark on the record, that surviving deeds over-represent those for whom it paid, does not depend on the withdrawn sentence.
