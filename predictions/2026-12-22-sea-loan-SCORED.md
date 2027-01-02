# Scoring: the sea loan of the deeds beside the *comanda*, 2026-12-22

This file scores the predictions in `2026-12-22-sea-loan.md`. That file was committed and pushed in `d7151a6`, with both forecast rows, before `scripts/sea_loan.jl` was written.

The figures come from the script's first full run, on Linux (`julia -t 2`, 583 s), written to `reference/sea_loan.csv` (11,760 rows): M = 10,000, seed 20261222, Julia 1.13.5. No trial run showed a survival figure beforehand. Standard errors are binomial. Scored by ai (claude-opus-5-6).

**Checks.** The equal-return premium in closed form agrees with 10⁶ draws to within 0.0004 at one ship. Under K the traveller never loses goods of his own in any of the K rows, as he must not.

## Results

All with one ship, λ = 0.03 and nothing recovered. Survival is the traveller's, with the investor replaced on ruin.

### Q1 — no

> At equal return, the sea loan is safe for the traveller (run A; model-only). At R = 2, σ = 0.20 and T = 25, his survival under L is at least 0.9 at 5% growth and at 10% growth alike.

0.505 at 5% growth and 0.439 at 10% (s.e. 0.005). Under K it is 1 by construction.

### Q2 — yes

> At equal return, a small sea loan is safe (run A; model-only). At R = 0.5, σ = 0.20, T = 25 and 5% growth, his survival under L is at least 0.9.

0.911 (s.e. 0.003). At 10% growth it is 0.796.

### Q3 — no, narrowly

> At the recorded premium and profits, the sea loan is safe for the ordinary traveller (run B). At R = 2, π = 0.25, mean 46%, spread 29 and 25 voyages, his survival under L is at least 0.9.

0.881 (s.e. 0.003). Over ten voyages it is 0.930. **This verdict rests on an assumption about the lender: see "After the fact".**

### Q4 — yes, by a hair

> A very large loan ruins him in at least one life in three (run B). As Q3 with R = 14: his survival under L is at most 2/3.

0.6649 against a line of 0.6667 (s.e. 0.005). The distance is 0.4 standard errors: another seed could have reversed it.

### Q5 — no

> With profits twice as uneven, he still survives in at least half of all lives (run B, variant). As Q3 with spread 58: his survival under L is at least 0.5.

0.327 (s.e. 0.005).

### Q6 — yes

> Over ten voyages the typical traveller ends richer with the sea loan (run B). At R = 2, π = 0.25, mean 46%, spread 29 and 10 voyages, B's median final wealth, ruined histories included, is higher under L than under K.

6.05 under L against 4.95 under K, in units of the investor's first capital (investor replaced; without replacement 7.11 and 5.88). Over 25 voyages the order reverses: 75 against 160.

### Q7 — yes

> The sea loan is more dangerous to him than bearing a quarter of every loss, wrecks included (run B). As Q3: his survival under L is lower than under G.

0.881 against 0.999.

## Tally

|             | Q1   | Q2   | Q3   | Q4   | Q5   | Q6   | Q7   | Brier     |
|-------------|------|------|------|------|------|------|------|-----------|
| Outcome     | 0    | 1    | 0    | 1    | 0    | 1    | 1    |           |
| ai (code)   | 0.02 | 0.50 | 0.55 | 0.40 | 0.50 | 0.80 | 0.93 | **0.173** |
| MS (record) | 0.40 | 0.50 | 0.60 | 0.75 | 0.40 | 0.60 | 0.65 | **0.182** |

Answering 0.5 throughout scores 0.25. With MS's first answers to Q1 and Q2 (0.60 and 0.40) his score would be 0.226. With seven items, and Q4 decided by a hair, the two scores cannot be told apart: had Q4 gone the other way, ai would have 0.144 and MS 0.254.

## Read by the four-case table

| Case                      | Items                        | Reading                                                                                              |
|---------------------------|------------------------------|------------------------------------------------------------------------------------------------------|
| Both right                | Q1, Q6, Q7                   | Q1 is model-only and says nothing about the record.                                                  |
| Record right, code wrong  | Q4                           | Too close to the line to read.                                                                       |
| Both wrong                | Q3                           | Both expected the historical loan to be safe. The verdict depends on how the lender behaves (below). |
| A forecast of exactly 0.5 | Q2 (both), Q5 (ai; MS right) | Not placed.                                                                                          |

## What the run shows

- **Who bears a poor sale matters, at the same price.** In run A both partners expect the same income under either contract. Under the *comanda* the traveller is never ruined while there is an investor. Under the sea loan about half are, within 25 years. The averages are equal and the lives are not. This is the difference between the ensemble and the time average, carried by one clause.
- **Even with one ship, bearing a quarter of every loss is safer for him than bearing every poor sale and no wreck** (0.999 against 0.881 in run B; 0.976 against 0.505 in run A at 5%). With 14 times his own goods the gap in run B remains, 0.857 against 0.665.
- **The premium decides.** At the western 25% the traveller survives 25 voyages in 88 lives out of 100, at the eastern 33% in 41, on the same profits. The two are not a like comparison of trades: the profits are pooled over destinations, and the eastern ones may have been higher.
- **So does the average profit.** If the true mean is 30% and not 46%, survival at 25% falls to 0.15. The six recorded profits come from partnerships that survived, so the true mean is probably below 46%.
- **Several ships help.** At R = 2 and 25% survival is 0.881 with one ship, 0.993 with two and 1.000 with four. The deeds name one.
- **More growth is not more safety.** In run A survival is lower at 10% growth than at 5%. The lender's capital grows faster, he lends all of it, and the debt outruns the traveller's goods.

## After the fact

**Not pre-registered, and not scored.** The last point made ai ask how much depends on the lender always lending all he has, which the predictions file fixes so that L and K employ the same sum. The predicted cells were rerun with `MaritimeLoan(π, R)` in place of λ = 10⁶, same seeds: the lender never lends more than R times what the traveller owns at that moment.

| Cell           | Lends all he has | Lends in proportion |
|----------------|------------------|---------------------|
| Q1, 5% growth  | 0.505            | 0.711               |
| Q1, 10% growth | 0.439            | 0.711               |
| Q2             | 0.911            | 1.000               |
| Q3             | 0.881            | **0.985**           |
| Q4             | 0.665            | 0.658               |
| Q5             | 0.327            | 0.380               |
| Q3 at 33%      | 0.411            | 0.844               |
| Q3 at mean 30% | 0.150            | 0.429               |

- **Q3 turns round.** With a lender who keeps the loan in proportion, the historical loan at 25% is safe for the ordinary traveller. The scored outcome stands; the reading "the historical sea loan was unsafe" does not.
- Q1, Q4 and Q5 keep their verdicts, and so does the main result: at equal return the loan ruins about three travellers in ten, and the *comanda* none.
- The rise in ruin with growth disappears, so that finding belongs to the assumption.
- A lender who watches the borrower's means is therefore part of what made the contract survivable, in the model. Whether lenders did so is a question for the deeds.

## What the run does not show

- **It is not a test against deeds.** The values come from Scriba, and Scriba cannot test the result.
- **It does not explain the choice of contract.** A traveller who dislikes risk, or an investor who wants the larger share, would also prefer the *comanda*.
- It says nothing about survival under K beyond what is built in: his goods stay at home and nobody can claim them.
- Repayment out of later income, default by flight, and lenders with many borrowers are not modelled.
- Wealth over 25 voyages is not to be read as history: voyage profits are compounded without idle years.
