# Predictions: the 0.2.0 findings at the hazard implied by the Antwerp claims, 2026-12-13

Written before any history has been run at a jump hazard below 0.05. **This file is committed and pushed, so that the research-ledger anchors it, before `scripts/recalibrated_hazard.jl` exists.** It is not edited after that commit. The scoring goes in `2026-12-13-recalibrated-hazard-SCORED.md`, which quotes each prediction and records hit, miss or not scorable.

Predictions Q1–Q7 are by ai (claude-opus-5-5), the model's author, each with the author's probability. MS's probabilities are written in below before the commit.

## Why a third round

The second round (`2026-12-13-calibrated-jumps.md`, scored in `-SCORED.md`) took λ = 0.10 a year as central, from Heers' 1485 hull time rates read as total-loss probabilities. That reading was an upper bound. Puttevils and Deloof (JEH 77, 2017) give claims beside premiums for Antwerp in 1562–63, and they put the total-loss frequency at about a third of the premium (`calibration/premium_sources.csv`, rows `putt-*`). This round asks one question: **which of the 0.2.0 findings survive at the hazard those claims imply?**

## What has already been seen, and so cannot count as predicted

- Every file in `reference/` at `af643f0`. In particular, `reference/calibrated_regions.csv` gives every result of this design at λ ∈ {0, 0.05, 0.10, 0.20}, r ∈ {0, 0.5}, σ ∈ {0.10, 0.15, 0.20, 0.30} and nv ∈ {1, 2, 4}. **λ = 0.05, the upper end of the Antwerp band, is therefore seen.** Every clause that rests on those cells is marked *seen*.
- ai read the following seen figures from that file before setting the probabilities below, and they are stated here so the reader can judge how much the probabilities lean on them:
  - G (agent loss as profit share), nv = 2, r = 0: B's highest survival in the region (φB 0.10–0.50, always at or near φB = 0.10) is 1.00 at λ = 0 for σ ≤ 0.15, then 0.34–0.43 at λ = 0.05 and 0.37–0.49 at λ = 0.10. **It barely changes between λ = 0.05 and 0.10, and even rises slightly.** The mean-preserving drift grows with λ, so B's gains in good years grow with his losses. Survival in this block is therefore not a simple decreasing function of λ, and interpolating between λ = 0 and 0.05 is unsafe.
  - MT (Maimonidean default), σ = 0.20, nv = 2, r = 0: B's survival 0.99 at λ = 0, 0.14 at 0.05, 0.09 at 0.10. R (Roman equal default), same cell: 0.86, 0.039, 0.002.
  - Netting, G with φB = 0.25, σ = 0.20, nv = 2, r = 0: term 4 minus term 1 is +0.011 at λ = 0 and +0.072 at λ = 0.05.
  - Z (zero agent loss), r = 0, φA\*: at nv = 2 it rises from 0.18–0.71 (λ = 0) to 0.71–0.80 (λ = 0.05; none at σ = 0.30); at nv = 4 from 0.08–0.51 to 0.49–0.66.
- The arithmetic in the next section, done by ai on 2026-12-13 from rows already in `calibration/premium_sources.csv`.

No history has been run at λ ∈ {0.005, 0.01, 0.02, 0.03, 0.04}.

## From the Antwerp claims to a hazard

All figures are from Puttevils and Deloof 2017 (Zotero 5JDWP8PX), read on the page. The arithmetic is ai's.

- **Frequency per voyage.** 33 total losses among 1,259 policies signed before the 22 May 1563 cutoff (p. 820): q = 0.0262 per policy. An exact Poisson 95 % interval on 33 events gives q ∈ [0.0180, 0.0368].
  - The interval is too narrow if anything. The count is per policy, and several policies can cover one ship, so the 33 losses are fewer than 33 independent events.
- **Per year.** The model's period is a year, and each venture slot is one venture a year, as in the second round. At one voyage a year, λ = −ln(1 − q) = **0.027** (interval 0.018–0.038). At two voyages a year it is 0.053 (0.036–0.075), which is the seen cell at 0.05.
  - The sources give no voyages-per-year figure for the Barcelona comandas. One voyage a year is an assumption, kept from the second round. The two-voyage reading is covered by the seen λ = 0.05 cells.
- **Cross-check (not independent).** Heers' median hull time rate (11 % a year, 1485), divided by the Antwerp ratio of premium to total-loss frequency (7.70 / 2.62 = 2.94), gives 0.037 a year. It uses the Antwerp ratio, so it is a transfer of that ratio to Genoa and not a second estimate.
- **Central value: λ = 0.03**, the one-voyage figure rounded. The band is 0.02–0.04, which is roughly the Poisson interval.
- **Recovery.** Antwerp total losses were paid at 98.2 % of insured value. Under abandonment, salvage went to the underwriter, so this says how total a "total loss" was for the insured. It does not measure what partners in an uninsured comanda could recover. Recovery stays r ∈ {0, 0.5}, with 0 central, as in the second round.
- **Transfer.** These are sixteenth-century Antwerp policies, mostly on Iberian and North Sea routes. Applying them to fourteenth-century Barcelona comandas in the Mediterranean is an assumption, and it is labelled as one.
- **A loose end, not resolved here.** Expected claims per policy, from the per-policy figures (0.0262 × 0.982 for total loss plus 0.093 × 0.0726 for damage), come to 0.032 of insured value. That is 0.42 of the mean premium of 0.077. The ratio computed earlier from table 8's underwriter means is 0.58. The two differ in weighting (per policy against per underwriter portfolio, by value). The difference does not move the frequency estimate. It does mean that larger policies may have carried more risk, which would make the per-policy frequency an underestimate of the value-weighted hazard. One year of 33 losses also cannot settle whether the underwriters' margin was large or small.

## Partial loss: not added to the model

Damage claims (avería) were paid on 117 of 1,259 policies (9.3 %), at a mean of 7.26 % of insured value. This round does not add a partial-loss component to the core, for the following reason, which is arithmetic and not a result.

- At equal mean (the drift raised to compensate, as for total loss), a loss of fixed size d with probability p a year adds p(1 − p)(ln(1 − d))² to the variance of a venture's log factor. With p = 0.093 and d = 0.0726 this is 0.00048. It raises σ = 0.15 to 0.1516, σ = 0.10 to 0.1024 and σ = 0.20 to 0.2012.
- The claim sizes are skewed (0.21–90.59 % of insured value). If 5 % of damage claims had been for half the value, σ = 0.15 would rise to 0.159. That is still well inside the gap between the σ values of the grid.
- Partial damage is therefore absorbed in σ, which is an assumed parameter on land and at sea alike, and it does not justify a new parameter. The case should be reopened if the claim-size distribution turns out to have a heavy tail of near-total damage. Claims at 90 % of value are total losses in all but name.

## The analysis to be run

`scripts/recalibrated_hazard.jl`, written after this file is committed. It reuses `scripts/calibrated_regions.jl` unchanged in everything but the grid.

- **Setting.** As in the second round: `xA0 = 1`, `xB0 = 0.2`, `kmin = 0.5`, `a_trades = false`, `r0 = 0`, ρ = 0.1, Δt = 1, T = 100. B is labour-only. Ruin is absorbing, with no replacement. M = 10,000 histories per cell. Mean-preserving jumps, μ = 0.05 − ln(1 − (1 − e^(−λ))(1 − r)). Common random numbers across contracts.
- **Seed 20261213, as in the second round.** Every call reseeds the generator, so the cells at λ = 0 and λ = 0.05 must reproduce `reference/calibrated_regions.csv` exactly. **This is a check, not a prediction.** If any reproduced cell differs, the run stops and the difference is reported before anything is scored.
- **Grid.** σ ∈ {0.10, 0.15, 0.20, 0.30} × λ ∈ {0, 0.005, 0.01, 0.02, 0.03, 0.04, 0.05} × r ∈ {0, 0.5} × nv ∈ {1, 2, 4}. λ = 0 is run once. Contract term 1 unless a prediction says otherwise.
- **Contracts and measures** exactly as in the second round: Z, G (φB 0.10–0.50, estate), MT, R; G with φB = 0.25 at terms 1 and 4; B's survival, A's median time-average growth, φA\* on a 0.01 grid, survival-compatible (B's survival ≥ 0.9 and A's median growth ≥ 0). Cells where φA\* = 0 are degenerate and not scored. "None" counts as above every number.
- **Output.** `reference/recalibrated_hazard.csv`. In addition, for each σ and r, a table of B's highest survival in the G region against λ, so that the threshold at which the region closes can be read off. That table is reported, not predicted.

## Predictions

**Q1. The terrain finding at the central hazard** (G, nv = 2, r = 0, φB ∈ [0.10, 0.50]). At λ = 0.03, no contract in the region is survival-compatible at σ = 0.10, 0.15 or 0.20. *P = 0.85.*
- σ = 0.30 is left out: the region is already closed there at λ = 0 (*seen*).
- If Q1 holds, the second round's main result (lumpy loss alone closes the labour partner's share of loss at sea) survives the recalibration. If it fails at σ = 0.10 or 0.15, the result depends on the hazard being nearer the premium-based upper bound than the claims allow.

**Q2. The threshold lies below any plausible hazard** (as Q1, σ = 0.15). At λ = 0.01, no contract in the region is survival-compatible. *P = 0.65.*
- λ = 0.01 is below the lower end of the Antwerp interval (0.018). If Q2 holds, the closing of the region does not depend on calibration at all: any non-trivial lumpiness closes it.
- If Q2 holds, that is also a warning. A result that holds at every hazard says more about the model's construction (a labour-only partner whose own capital sits idle, under estate liability) than about the sea. The scoring should say so.

**Q3. The Maimonidean default at the central hazard** (MT, σ = 0.20, nv = 2, r = 0). At λ = 0.03, B's survival is below 0.5. *P = 0.85.*

**Q4. The Roman equal default at the central hazard** (R, σ = 0.20, nv = 2, r = 0). At λ = 0.03, B's survival is below 0.1. *P = 0.55.*

**Q5. Netting at the central hazard** (G with φB = 0.25, σ = 0.20, nv = 2, r = 0). At λ = 0.03, B's survival with a contract term of 4 years exceeds his survival with a term of 1 year by at least 0.05. *P = 0.65.*
- This is the second round's Q6, which missed at λ = 0.10, asked again at the recalibrated hazard. If it holds, striking gain and loss over the whole partnership (Inst. 3.25.2; D. 17.2.30; Sarakhsī) protects the working partner at the hazard the claims imply, though not at the hazard the premiums imply.

**Q6. Where the three-to-one division falls** (Z, r = 0, σ = 0.20, nv = 2). At λ = 0.03, φA\* lies in [0.70, 0.80]. *P = 0.45.*
- In the second round, φA\* at λ = 0.10 and nv = 4 (0.66–0.76) bracketed the Barcelona comandas' common φA = 0.75. Q7 says that bracket does not survive at nv = 4. Q6 asks whether it moves to two ventures a year. Either way, this is the model's break-even share, not a test of the record. The test against the Madurell census is open work item 3, and it must name the hazard and nv it uses before it is run.

**Q7. Recovery at the central hazard** (G, nv = 2, σ = 0.20, r = 0.5). At λ = 0.03, the region is open, and its upper end (the largest compatible φB) is at least 0.25. *P = 0.35.*
- Seen: at λ = 0 the compatible range is 0.10–0.40; at λ = 0.05 it is 0.10–0.10.

### Implied by seen cells: scored, not counted

- **S1.** Z, r = 0, nv = 4: at λ = 0.03, φA\* < 0.75 at every σ. This follows from the seen cells (φA\* ≤ 0.66 at λ = 0.05) if φA\* does not fall and then rise between λ = 0.03 and 0.05. The scoring reports whether φA\* is monotone in λ across the grid.
- **S2.** Z, r = 0, nv = 1: φA\* is "none" at every σ for λ ≥ 0.01. With r = 0, a single venture survives a century with probability e^(−100λ), which is at most 0.37 at λ = 0.01. The median history is then one in which the investor has lost everything. At λ = 0.005 the probability is 0.61, so a break-even share may exist there. That cell is reported, not predicted.

## MS's predictions

MS's probabilities, given in conversation on 2026-12-13 in answer to the questions restated in plain terms, and written in by ai before the commit.

| | Q1 | Q2 | Q3 | Q4 | Q5 | Q6 | Q7 |
|---|---|---|---|---|---|---|---|
| MS | 0.90 | 0.80 | 0.80 | 0.65 | 0.50 | 0.65 | 0.20 |
| ai | 0.85 | 0.65 | 0.85 | 0.55 | 0.65 | 0.45 | 0.35 |

MS first gave Q1 0.10, then revised it to 0.90 before the commit. When ai pointed out that 0.10 sat oddly beside his 0.80 for Q2, MS said he had read the direction of Q1 the other way round. The revised figure is scored.

## Scoring

The scoring file quotes each prediction verbatim and records:

- the reproduction check (λ = 0 and 0.05 against `reference/calibrated_regions.csv`);
- the figure obtained, with its standard error where one applies;
- hit, miss or not scorable;
- for a miss, what in the model produced it;
- the Brier scores of ai and of MS over Q1–Q7;
- S1 and S2, scored and not counted;
- the threshold table for the G region, reported without a verdict.

## Not tested here

- Whether the Antwerp frequency transfers to the fourteenth-century Mediterranean.
- The number of voyages a year.
- The value-weighting question in the loose end above.
- Partial damage, for the reason given above.
- Correlated losses, land volatility and the rival informational account (open work items 2, 4 and 5).
