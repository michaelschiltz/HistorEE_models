# Scoring: who bears the loss in Lanfranco's partnerships, a blind census, 2026-12-15

This file scores the predictions in `2026-12-14-lanfranco-census.md`, committed and pushed in `69367fc` with both forecast rows, before the operator brief, the bundle or the coding chat existed.

The sequence in HistorEE_codebooks:
- **Before the coding:**
  - the operator records (`8f308aa`);
  - the coder's priors, committed before it opened `sources/` (`5b44a2d`).
- **The coding, frozen:**
  - tomo I (`aa85010`);
  - tomo II (`cc4ac23`).
- **After the coding, before this scoring:**
  - the OG1 rulings (`e8ff18a`);
  - the frame correction and supplement brief (`bd1b00f`);
  - the supplement coder's priors (`ca48eee`);
  - the frozen supplement (`bdd89ba`);
  - the OG1 figures over the whole census (`f031bdb`).

The figures come from `scripts/lanfranco_census.jl`, written on 2026-12-15 after all three coding files were frozen and run by MS on his Mac (Julia 1.13.5, macOS). The script writes `reference/lanfranco_census.csv` and `reference/lanfranco_census_acts.csv`, and refuses inputs whose sha256 differs from those it was written for. Scored by ai (claude-opus-5-5).

**Three points fixed after the pre-registration, none after a count was seen by the scoring:**

1. **Three instance files, not one.** The frame left out 96 partnership acts. They were coded blind in a supplement under the same rules (`HistorEE_codebooks/records/CORRECTIONS-lanfranco-census-frame-2026-12-15.md`). The analysis reads T1, T2 and T2S. The supplement contains no act with the loss on the agent, so it changes no outcome below; it adds 90 sea acts and one land act to the denominators.
2. **OG1 is scored as coded** (`records/CORRECTIONS-lanfranco-census-rulings-scoring-2026-12-15.md`). The readings R1 (*etcetera* expanded) and R2 (the trader's own capital named in the act) are reported beside Q5 and Q7, not scored.
3. **Fixed in the script's header.** A blank OG2 (1772, 1773) counts as neither sea nor land. Both acts are LN1 `.IL` and drop out of every test anyway. No row is flagged `duplicate`.

## The sample

- **Items:** 485, of which 389 are from the first bundle (354 frame acts and 35 check items) and 96 from the supplement.
- **Not partnerships:** 28 excluded.
  - Tomo I: 45, 83, 272, 307, 409, 455, 463, 466, 471, 550, 629, 630, 649, 690, 806, 817, 827, 833, 837, 838, 839.
  - Tomo II: 1013, 1327, 1419, 1424, 1685, 1740, 1781.
- **Sample:** 457 acts; 455 with LN1 legible (1772 and 1773 are `.IL`).
- **Terrain:** 363 sea, 34 land, 58 not stated.

**The thirteen acts with A** (LN1 ∈ {`agent`, `shared`}):

| Act  | LN1    | OG2        | OG1         | The deciding words                                                                         |
|------|--------|------------|-------------|--------------------------------------------------------------------------------------------|
| 32   | shared | land       | not-stated  | *si de predictis mulis aliquod dampnum … medietatem totius dampni tibi restituere spondeo* |
| 253  | agent  | land       | not-stated  | *dictos soldos semper salvos debent manere*; work *in terra ista*                          |
| 383  | agent  | land       | not-stated  | the capital promised at a term (*debt*); work *in cordoanaria*                             |
| 435  | agent  | land       | not-stated  | *salvo tamen semper dicto capitali*                                                        |
| 662  | agent  | land       | not-stated  | *semper … debent manere salvas … ab omnibus periculis salvas*                              |
| 834  | agent  | land       | not-stated  | the same formula                                                                           |
| 886  | agent  | land       | not-stated  | the same formula                                                                           |
| 224  | shared | sea        | joint-stock | half of any loss; to Sardinia                                                              |
| 288  | shared | not stated | not-stated  | *quarum tercia pars porto ad meam fortunam*; to "Brancagnanum"                             |
| 633  | shared | not stated | alongside   | the investor's goods share the fate of *alie que portamus*                                 |
| 873  | agent  | not stated | not-stated  | the capital to be returned at Easter (*debt*)                                              |
| 1016 | shared | not stated | alongside   | *decem quarum porto ad fortunam meam et alias decem ad tuam*; voyage to Marseille          |
| 1071 | shared | not stated | not-stated  | *ad fortunam tuam atque meam*; along the Riviera to Antibes                                |

## Results

| Question | Scored                          | Counts                             | p (one-sided Fisher) | Outcome     |
|----------|---------------------------------|------------------------------------|----------------------|-------------|
| Q1       | yes                             | 13 acts with A of 455              |                      | no          |
| Q2       | yes                             | sea 1/363, land 7/34               | 1.4 × 10⁻⁷           | yes         |
| Q3       | yes                             | the same                           | 1.4 × 10⁻⁷           | yes         |
| Q4       | yes                             | 0 of 358 labour-only sea acts      |                      | yes         |
| Q5       | yes                             | contributes 1/5, labour-only 0/358 | 0.014                | yes         |
| Q6       | yes                             | 0 of 457 acts PC = `yes`           |                      | no          |
| Q7       | no (1 sea act with A; 8 needed) | alongside: A 0/1, not A 197/362    | 0.457                | exploratory |
| Q8       | no (no act PC = `yes`)          |                                    |                      | not scored  |

The script rounds p to four places, so the CSV shows 0.0 for Q2 and Q3. The value given is the same hypergeometric tail, computed exactly.

### Q1: no

> Enough acts put loss on the agent. At least 15 acts in the sample have A.

Thirteen. Nine are tomo I, two are tomo II and none is from the supplement. The loss falls on the agent in under 3% of Lanfranco's partnerships.

### Q2: yes

> Less often at sea. The share of acts with A is lower among `sea` acts than among `land` acts.

There is 1 sea act with A out of 363 (0.3%), against 7 out of 34 land acts (21%). Both counts clear the threshold of 20.

### Q3: yes

> Clearly so. As Q2, with p < 0.05.

p = 1.4 × 10⁻⁷.

### Q4: yes

> Almost never on a labour-only agent at sea. Among `sea` acts with a labour-only agent, fewer than 1 in 20 have A.

None of 358. Not much of the result is specific to this question: A is under 3% of the whole sample, so any large stratum was likely to fall below 1 in 20.

### Q5: yes

> At sea, more often where he contributes. Among `sea` acts, the share with A is higher where the agent contributes than where he is labour-only.

There are exactly five sea acts where the agent contributes (224, 452, 454, 815, 1642), the minimum for scoring. One of them has A: 224, a half share of loss in a venture to Sardinia with joint stock. That gives 1 of 5 against 0 of 358, p = 0.014. The outcome rests on one act. R1 and R2 leave it unchanged, since neither moves a contributing act out of the stratum (R2 turns 815 from `both` into `joint-stock`).

### Q6: no

> Total and partial loss told apart. At least one act is coded PC = `yes`.

None of the 457. The only acts in the census coded PC = `yes` are the two sea loans, 649 and 838 (*sana eunte nave … vel maiore parte rerum*). Both have PCT `investor`. Both are flagged `not-a-partnership` and fall outside the sample under the pre-registration.

### Q7: not scored

> Goods alongside avoided where he bears loss at sea. Among `sea` acts, the share alongside is lower where A than where not A.

One sea act has A (224), and the question needs eight. As coded, alongside is 0 of 1 against 197 of 362, p = 0.457. Under R1 it is 0/1 against 325/362 (p = 0.105), and under R2 0/1 against 13/362 (p = 0.964). Exploratory under every reading.

### Q8: not scored

No act in the sample has PC = `yes`.

## Scores

Scored questions: Q1–Q6.

|             | Q1   | Q2   | Q3   | Q4   | Q5   | Q6   | Brier |
|-------------|------|------|------|------|------|------|-------|
| Outcome     | 0    | 1    | 1    | 1    | 1    | 0    |       |
| ai (code)   | 0.60 | 0.75 | 0.50 | 0.60 | 0.65 | 0.35 | 0.180 |
| MS (record) | 0.70 | 0.85 | 0.65 | 0.50 | 0.50 | 0.80 | 0.296 |

MS's larger loss is Q6 (0.80 on a distinction no partnership draws). ai's is Q1 (0.60 on enough loss acts).

## What the record shows (exploratory, not pre-registered)

**The direction the survival reading predicts is there, and it is strong.** Where Lanfranco's agent answers for the capital, the venture is a shop or local trade. This holds for seven acts:

- six with the work *in terra ista*, *in cordoanaria* or the like (253, 383, 435, 662, 834, 886);
- one muleteer's venture (32).

Of the 363 sea acts, 361 say nothing about who bears the loss, one (841) puts it on the investor, and one (224) shares it. This is the own-goods test's exploratory pattern, found again on acts no earlier pass had read.

**What it cannot separate.**

- **The genre reading.** The seven land acts are guarantee clauses of one family: *semper salvos debent manere … ab omnibus periculis salvas*, plus one promise to pay. Read with the LN1 convention ruled before the coding, these clauses are `agent`. A safe-keeping clause belongs to capital that stays in a shop. So the terrain difference may partly be what the guarantee formula selects, the caution the own-goods scoring already recorded. The genre reading predicts no terrain pattern beyond where the form is used. Here the form and the terrain coincide almost perfectly, so the record does not decide between the two readings.
- **The fault reading.** It is neither helped nor hurt. The two fault-only clauses (326, 338) are LN1 `not-stated` under T1 convention 3.
- **The capital gradient (Q5)** rests on one act.
- **Total against partial loss (Q6, Q8).** In this cartulary the distinction is drawn only in sea loans. That is where the time-average signature would sit, and it sits in the instrument that is not a partnership.

**The shape of the cartulary.** Lanfranco's partnerships are overwhelmingly bring-back commendas at sea: FORM `bring-back` 402 of 457, OG2 `sea` 363 of 457, and LN1 `not-stated` 441 of 455. A census of one Genoese notary had few loss acts to offer. The pre-registered count for Q1 was set with that risk in view, and it failed by two.

**The supplement mattered to the frame, not to the result.** The 96 acts it added are all bring-back or short-form commendas with no loss clause. Without them every outcome above is the same.
