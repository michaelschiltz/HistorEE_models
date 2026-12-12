# Predictions: doctrinal regions under total-loss jumps, 2026-12-13

Written before any history has been run with `jump_rate > 0`. **This file is committed and pushed, so that the research-ledger anchors it, before `scripts/calibrated_regions.jl` exists.** It is not edited after that commit. The scoring goes in `2026-12-13-calibrated-jumps-SCORED.md`, which quotes each prediction and records hit, miss or not scorable.

Predictions Q1–Q7 are by ai (claude-opus-5-5), the model's author. Unlike the first round, each carries the author's own probability, so that the author's Brier score can be set beside MS's. The first round's clean sweep (7 of 7) showed mainly that the author can foresee his own model; the probabilities here are meant to say where he cannot.

## What has already been seen, and so cannot count as predicted

- Every file in `reference/` at `0108717`. In particular, `reference/doctrinal_regions.csv` gives every result of this design at `jump_rate = 0` for σ ∈ {0.1, 0.2, 0.3, 0.4, 0.5}. The runs at `jump_rate = 0` here reproduce it, and any clause that rests on those cells is marked *seen*.
- The jump tests in `test/equivalences.jl`: the loss frequency, the size of a loss, the unchanged stream. They read no outcome of a history.
- `calibration/premium_sources.csv` and the arithmetic in the project note `claude/calibration-sources-loss-at-sea-2026-12-13.md`. That note includes the survival of a single venture with no recovery: e^(−λT).

No contract has been run through a history with `jump_rate > 0`, and σ = 0.15 has not been run at all.

## Calibration choices, fixed here

- **A period is a year,** and each of the `nv` venture slots is one venture a year.
- **Jump hazard per venture per year,** λ ∈ {0, 0.05, 0.10, 0.20}, with 0.10 central.
  - 0.10 is the hull time rate for large ships at Genoa in 1485 (Heers: 8–12 % a year, median 11), read as a total-loss probability with no recovery and no margin.
  - 0.05 allows for the part of a premium that pays for partial loss, capture with ransom, and margin.
  - 0.20 is the small-craft and short-voyage end (annualised 16 % median, cargo at 5–8 % for two or three voyages a year).
- **Recovery** r ∈ {0, 0.5}, with 0 central. Recovery after a total loss is undocumented as a rate.
- **Mean-preserving jumps.** For each λ and r, the drift is raised so that a venture's expected one-year factor is the same as without jumps: μ = 0.05 − ln(1 − (1 − e^(−λ))(1 − r)). Jumps then change the shape of the risk and not its ensemble mean. Every difference a jump makes is a difference between the time average and the ensemble average.
- **Land contrast.** σ ∈ {0.10, 0.15} with λ = 0. No source in hand gives the volatility of land ventures. These two values are assumptions, below the σ = 0.2–0.3 switch found on 2026-12-12, and are labelled as such.
- **Sea.** σ ∈ {0.15, 0.20, 0.30} with λ > 0.

## The analysis to be run

`scripts/calibrated_regions.jl`, written after this file is committed:

- **Setting.** The commenda situation of 2026-12-12: `xA0 = 1`, `xB0 = 0.2`, `kmin = 0.5`, `a_trades = false`, `r0 = 0`, ρ = 0.1, Δt = 1, T = 100. B is labour-only (`b_commits = 0`). Ruin is absorbing, with no replacement. M = 10,000 histories per cell. Seed 20261213. Common random numbers across contracts.
- **Grid.** σ ∈ {0.10, 0.15, 0.20, 0.30} × λ ∈ {0, 0.05, 0.10, 0.20} × r ∈ {0, 0.5} × nv ∈ {1, 2, 4}. Contract term 1 unless a prediction says otherwise.
- **Contracts.**
  - **Z**, zero agent loss: s = 0 (the *Consolat* comanda, the muḍāraba, Hevia's default).
  - **G**, agent loss in proportion to profit: s = φB, liability `estate` (the Castilian pact; the edge of the Servian region).
  - **MT**, the Maimonidean default: φB = 2/3, s = 1/3, liability `estate`.
  - **R**, the Roman equal default applied to a labour-only partner: φB = s = 1/2, liability `estate`.
- **Measures** as on 2026-12-12:
  - B's survival over the century;
  - A's median time-average growth;
  - φA\*, the smallest φA on a 0.01 grid at which A's median growth is at least 0;
  - survival-compatible: B's survival at least 0.9 and A's median growth at least 0.
- **Fix to the first round's defect.** A cell where φA\* = 0 is reported as degenerate and not scored: the investor then breaks even only by taking nothing. "None" (no φA ≤ 1 brings A to 0) counts as above every number.

## Predictions

**Q1. Jumps cost the investor at equal mean** (Z, r = 0). At every σ ∈ {0.15, 0.20, 0.30} and nv ∈ {2, 4}, φA\* at λ = 0.10 is greater than φA\* at λ = 0. *P = 0.90.*

**Q2. A single venture cannot carry total loss** (Z, r = 0, nv = 1). At λ = 0.10, φA\* is "none" at every σ: no profit share lets the investor break even with all his capital in one venture a year. *P = 0.95.*
- If so, spreading capital over several ventures is not an option to the investor but a condition of the contract's existing at all. Compare Francesc Cisa's 271 lb spread across three voyages in 1374 (Madurell docs. 132, 133, 139).

**Q3. Jumps close the agent-loss region: the terrain test** (G, nv = 2, r = 0, φB ∈ [0.1, 0.5]). Two parts:
- **(a)** On land (σ = 0.15, λ = 0), some contract in the region is survival-compatible.
- **(b)** At sea at the same σ (σ = 0.15, λ = 0.10), none is.

*P(a) = 0.90; P(b) = 0.55; P(both) = 0.50.*

If both hold, total-loss risk alone, at equal mean and equal diffusion, moves a contract that survival permits on land outside what survival permits at sea. The pattern then does not need the sea to be more volatile, only lumpier. If (a) holds and (b) fails, jumps of this size do not close the region, and the terrain pattern needs higher σ at sea (the 2026-12-12 switch at σ = 0.2–0.3), or another explanation.

**Q4. The Maimonidean default at sea** (MT, σ = 0.20, nv = 2, r = 0).
- At λ = 0, B's survival is at least 0.9. *P = 0.90.*
- At λ = 0.10, it is below 0.5. *P = 0.55.*

**Q5. The Roman equal default and the labour-only partner** (R, σ = 0.20, nv = 2, r = 0). At λ = 0.10, B's survival is below 0.1. *P = 0.55.*
- If so, the default that Servius' view displaced is lethal to a working partner at sea. The Servian permission (a smaller share of loss for valuable *opera*) and Ulpian's partner who *solus naviget* then answer a survival problem. If B survives above 0.3, they do not, at these endowments.

**Q6. Netting helps the partner who shares loss** (G with φB = 0.25, σ = 0.20, nv = 2, λ = 0.10, r = 0). B's survival with a contract term of 4 years exceeds his survival with a term of 1 year by at least 0.05. *P = 0.55.*
- If so, the Roman and Ḥanafī rule that gain and loss are struck over the whole partnership before division (Inst. 3.25.2; D. 17.2.30; Sarakhsī) protects the working partner against lumpy loss.

**Q7. Recovery halves the effect** (Z, σ = 0.20, nv = 2). The rise in φA\* from λ = 0 to λ = 0.10 is at most half as large with r = 0.5 as with r = 0. *P = 0.70.*

## MS's predictions

MS's probabilities, given in conversation on 2026-12-13 in answer to the questions restated in plain terms, and written in by ai. MS added no predictions of his own.

| | Q1 | Q2 | Q3a | Q3b | Q4a | Q4b | Q5 | Q6 | Q7 |
|---|---|---|---|---|---|---|---|---|---|
| MS | 0.20 | 1.00 | 0.80 | 0.70 | 0.70 | 0.40 | 0.90 | 1.00 | 0.80 |
| ai | 0.90 | 0.95 | 0.90 | 0.55 | 0.90 | 0.55 | 0.55 | 0.55 | 0.70 |

MS first gave Q3a 0.00 and Q3b 0.20, then revised them to 0.80 and 0.70 before the commit, after the question was restated with the direction of each part made explicit and with the seen results at σ = 0.10 and 0.20 (`2026-12-12-doctrinal-regions-SCORED.md`, P6) pointed out. The revised figures are scored. Q4 is scored as two parts, Q4a (λ = 0) and Q4b (λ = 0.10), for both forecasters; ai's probabilities above are those stated with Q4.

## Scoring

The scoring file quotes each prediction verbatim and records:

- the figure obtained, with its standard error where one applies;
- hit, miss, or not scorable;
- for a miss, what in the model produced it;
- the Brier scores of ai and of MS over the scorable predictions, Q3 counted as its two parts.

Clauses marked *seen* are scored but not counted.

## Not tested here

- Whether doctrines that exempt the working partner from loss belong, in the sources, to maritime rather than land contracts. That is a test of the record, not of the model. It is to be scored against the HistorEE_codebooks census once routes are coded.
- The volatility of land ventures (no source yet).
- Correlated losses (a storm or war taking several ventures at once).
