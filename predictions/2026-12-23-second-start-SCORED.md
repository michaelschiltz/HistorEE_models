# Scoring: a second start for the ruined traveller, 2026-12-23

This file scores the predictions in `2026-12-23-second-start.md`. That file was pushed in `8a67af3` with ai's forecast row and in `1fa7a74` with MS's, before `scripts/second_start.jl` was written.

The figures come from the script's first full run, on MS's Mac (Linux workspace, `julia -t 4`, 44 s), written to `reference/second_start.csv` (4,536 rows): M = 10,000, seed 20261223, Julia 1.13.5. A timing check before it printed no results. Standard errors, in brackets, allow for men of one house sharing a life. Scored by ai (claude-opus-5-6).

**Checks.**
- A second run on two threads gives the same file byte for byte.
- The model was rewritten independently in Python and run on 200,000 lives per cell. The Julia code was rerun on 200,000 fresh lives. The two agree to 0.1 percentage points on Q1–Q3 and Q6, and every verdict stands. On Q1 they give 0.263 and 0.263, against 0.268 in the scored run.

## Results

Five men, one to a ship, λ = 0.03, nothing saved, growth 0.05, σ = 0.20, half of gains spent, `size` 2 unless stated.

### Q1 — yes

> The loan puts at least one man in four back on his feet (historical: Vento's two men). Among men lent their share, the share back on their feet after ten voyages is at least 0.25.

0.268 (0.003). The margin is small: 0.263 in the larger runs.

### Q2 — yes, but only in poor trade

> More of them are under water than back on their feet (historical: the same). Among men lent their share, the share under water after ten voyages is larger than the share back on their feet.

0.372 under water against 0.268 back; difference 0.105 (0.006). The other 36 in 100 lie between. **This does not hold over most of the settings: see below.**

### Q3 — yes

> With more of the investor's money behind him, carrying for a quarter works better than the loan (historical: Baialardo's start against Vento's loans). At `size` 3, the share back on their feet is higher for men who carry for a quarter than for men lent their share.

0.427 (0.004) for a quarter, 0.357 (0.004) for the loan. At `size` 2 the order is the reverse, 0.181 against 0.268.

### Q4 — yes

> The investor who lends again does not grow poor by it (historical: Vento, still investing in 1164). After 25 voyages he has at least the money he began with in at least half of his lives.

0.635 (0.005).

### Q5 — yes

> Lending again is cheap for the investor (model-only: the record does not show an investor who dropped his men). His median final money is at least 0.8 of that of the investor who takes a new man each time.

1.294 against 1.457, a ratio of 0.888. Unpaid loans are not counted in his money; on average they come to 0.12 at the end.

### Q6 — yes

> With a second start, most men come through (historical in part: 21 travellers followed in Scriba, all of them survivors of the record). At the end, the share of all first men with at least half their first share is above 0.5 in the case "lent his share".

0.606 (0.002). Without a second start it is 0.459.

## Tally

|             | Q1   | Q2   | Q3   | Q4   | Q5   | Q6   | Brier, five | Brier, six |
|-------------|------|------|------|------|------|------|-------------|------------|
| Outcome     | 1    | 1    | 1    | 1    | 1    | 1    |             |            |
| ai (code)   | 0.42 | 0.93 | 0.50 | 0.82 | 0.75 | 0.85 | **0.129**   | 0.118      |
| MS (record) | 0.50 | 0.65 | 0.70 | 0.60 | —    | 0.55 | **0.165**   |            |

Answering 0.5 throughout scores 0.25. Every answer was yes, so this round rewards whoever leaned further towards yes. Five items cannot tell the two forecasters apart.

## Read by the four-case table

| Case                      | Items                                | Reading                        |
|---------------------------|--------------------------------------|--------------------------------|
| Both right                | Q2, Q4, Q6                           |                                |
| A forecast of exactly 0.5 | Q1 (MS; ai wrong), Q3 (ai; MS right) | Not placed.                    |
| Model-only                | Q5 (ai right)                        | Says nothing about the record. |

## What the run shows

- **A second start matters to the traveller.** The share who end with at least half their first share rises from 46 in 100 to 61 with the loan and 67 with the quarter. The loan raises it in all 324 settings compared.
- **Carrying for a quarter is slower and safer.** At `size` 2 it puts fewer men back on their feet within ten voyages than the loan, but none of them can sink into debt, and more come through by the end (0.673 against 0.606).
- **Taking a man back for a quarter costs the investor almost nothing** (1.441 against 1.457 with a new man). That is mostly arithmetic: two thirds of the capital for half the profit, and all of the capital for three quarters of the profit, pay the investor the same on each pound.
- **An investor needs several men, whatever he does for them.** With one man who carries everything he is ruined in 52 lives in 100, with two in 5 to 9, with five in about 0.1 or fewer.

## How far the verdicts hold

Over the 324 settings with five or ten men and nothing saved from a wreck (ten men two to a ship repeat five men one to a ship, and are left out):

| Statement                                                    | Holds in                               |
|--------------------------------------------------------------|----------------------------------------|
| Q1: at least a quarter back on their feet                    | 306                                    |
| Q2: more under water than back                               | **37**                                 |
| Q4: the lending investor keeps his fortune in half his lives | 298                                    |
| Q5: lending costs him less than a fifth                      | 319                                    |
| Q6: more than half of all men come through                   | 312                                    |
| The quarter brings more men through to the end than the loan | 102 of 108 at `size` 2; all at 3 and 7 |

- **Q2 belongs to poor trade.** At 10% growth, 58 in 100 are back and 19 under water. If the men spend nothing it is 59 and 17. At `size` 7 it is 54 and 23. "The loan sinks more men than it saves" must not be quoted without these conditions.
- Q1 and Q6 fail where swings are 30% and trade grows by 5%: 0.213 and 0.482.
- Two men to a ship (five men) lowers recovery to 0.203 and the investor's chance of keeping his fortune to 0.548.

**Not pre-registered, and not scored:** the comparisons with the quarter at the end of life, this table and the variants beside it.

## What the run does not show

- **It is not a test against deeds.** The values come from Scriba.
- **It does not explain Vento.** In the main case the quarter would have served him and his men better by the end, so in this model the loan needs another reason: interest hidden in the sum, family, an older debt to recover, or a wish to restore a partner quickly. The model has the loan without interest, which understates what he may have earned.
- Whether a second start was usual, or whether men who were dropped could find another investor.
- `living` = 0.5 is fitted to the 21 travellers. With nothing spent, recovery more than doubles.

## Erratum, 2026-12-23 (after `8b7827d`): the historical basis of the loan

The scores above stand: they were forecasts of the model's output, and the output is as reported. What changes is what the case "lent his share" can claim from the record. The deeds are in Giovanni Scriba, vol. I; the first was found only after the run.

- **Baldo Pulpo is not a clear second start.** On 28 May 1157, three days after he put £75 into trade, he and his wife promised to repay whatever Guglielmo Vento took up to pay their debts (CLXXXII, pp. 96–97). He was already on Vento's credit, and part of the £75 may have been borrowed. His case is standing credit. Only the viscount's still reads as a man taken up again, and his earlier debts are unknown.
- **The money of 1160 came from third parties.** Vento took up goods from two sellers, £54 in all, for which the two men were to pay (DCCXIX–DCCXX, pp. 388–389). The model has the investor lend from his own money at once. In the deeds he pays only if his man fails. The cost reported under Q5 therefore falls too early, and is probably somewhat too high.
- **Withdrawn:** the remark in "What the run does not show" that a loan without interest "understates what he may have earned". No deed shows Vento earning interest from these men.

**What this does to the forecasts.** Q1 and Q2 were labelled historical on the strength of two men. They now rest on one. The brief from which MS forecast gave Pulpo's debt as beginning in 1158 and did not mention the promise of 1157, because ai had not found it. His probabilities were therefore set on an incomplete record, and are kept as given.

Not affected: the comparison of the three cases, the counts over the 324 settings, and Q3, Q4 and Q6 as results of the model. No code or reference file changes.
