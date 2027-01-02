# Scoring: survival inside and outside the doctrinal regions, 2026-12-12

Scores the predictions in `2026-12-12-doctrinal-regions.md` (P1–P7, by ai; commit `6a5e24f`) and `2026-12-12-doctrinal-regions-MS.md` (MS's probabilities; commit `9f88bf8`). Both were pushed before `scripts/doctrinal_regions.jl` was written. The figures are from that script's first run, written to `reference/doctrinal_regions.csv` (M = 10,000 histories per contract, seed 20261212, Julia 1.13.5). Standard errors are binomial, for survival only. Scored by ai (claude-opus-5-5).

The ʿisqa rows used in P4 and P5 are inactive in `doctrine/regions.csv` (secondary, not read on the page): those results are for the doctrine *as encoded from the secondary literature*.

## Results

### P1 — hit (the clauses marked *seen* reported separately)

> Zero agent loss (s = 0; the Consolat comanda and the muḍāraba). φA\* rises with σ and falls with nv, at every grid point. At σ = 0.3: nv = 1 gives φA\* > 0.9 (*seen*), and nv = 2 gives φA\* between 0.65 and 0.75 (*seen*). Not seen: nv = 4 gives φA\* < 0.6, and at σ = 0.2 with nv = 2, φA\* < 0.5.

| σ   | nv = 1 | nv = 2 | nv = 4 |
|-----|--------|--------|--------|
| 0.1 | 0.31   | 0.18   | 0.08   |
| 0.2 | 0.66   | 0.47   | 0.31   |
| 0.3 | 0.99   | 0.71   | 0.51   |
| 0.4 | none   | 0.95   | 0.68   |
| 0.5 | none   | none   | 0.85   |

"None" means no φA ≤ 1 brings A's median growth to 0. It is read as above every number, so it is consistent with rising.
- **Monotonicity:** holds at every comparison that can be made. Two can't be made, because both values are "none": σ = 0.4 against 0.5 at nv = 1, and nv = 1 against nv = 2 at σ = 0.5. These are not scorable.
- **Seen clauses:** 0.99 > 0.9, and 0.71 inside 0.65–0.75. Both hold, and are not counted.
- **Unseen clauses:** 0.51 < 0.6, and 0.47 < 0.5. Both hold.

### P2 — hit

> Agent loss in proportion to profit (s = φB, liability estate; the Castilian pact and the comanda ad societatem). With φB = 0.25 and nv = 2: B's survival is at least 0.9 at σ ≤ 0.2; B's survival is at most 0.5 at σ ≥ 0.4.

| σ   | B's survival | s.e.   |
|-----|--------------|--------|
| 0.1 | 1.0000       | 0.0000 |
| 0.2 | 0.9722       | 0.0016 |
| 0.3 | 0.5101       | 0.0050 |
| 0.4 | 0.1405       | 0.0035 |
| 0.5 | 0.0411       | 0.0020 |

### P3 — hit as specified, but uninformative in a third of the cells

> At every σ, φA\* under s = φB is lower than φA\* under s = 0. At σ = 0.3 and nv = 2 it is lower by at least 0.05.

"At every σ" is read strictly, as every (σ, nv) cell. φA\* under s = φB:

| σ   | nv = 1 | nv = 2 | nv = 4 |
|-----|--------|--------|--------|
| 0.1 | 0.00   | 0.00   | 0.00   |
| 0.2 | 0.00   | 0.00   | 0.00   |
| 0.3 | 0.75   | 0.22   | 0.00   |
| 0.4 | none   | 0.69   | 0.21   |
| 0.5 | none   | 0.83   | 0.56   |

- **The comparison:** it holds in every cell where it can be made. The two cells where both regions give "none" (σ = 0.4 and 0.5, nv = 1) are not scorable. At σ = 0.3, nv = 2, the difference is 0.71 − 0.22 = 0.49, against the predicted 0.05.
- **A defect in the specification:** in the five cells where φA\* = 0.00, the investor reaches his outside option by taking no share at all. B then takes every gain and bears every loss up to his estate, is ruined quickly, and A's capital sits idle. A median growth of 0 there is "breaking even" only by not taking part. The specification should have required φA\* > 0, or B's survival as a condition. Counting only the cells where both values are positive numbers (σ = 0.3, nv = 1 and 2; σ = 0.4, nv = 2 and 4; σ = 0.5, nv = 4), P3 holds in all of them.

### P4 — hit

> ʿIsqa defaults, B's side (liability estate, nv = 1, σ = 0.3). B's survival ranks: Maimonides (φB 2/3, s 1/3), then Halakhot Gedolot and Saʿadya (φB 1/2, s 1/3), then Rashi (φB 2/3, s 1/2).

| Default                      | B's survival | s.e.   |
|------------------------------|--------------|--------|
| Maimonides                   | 0.8240       | 0.0038 |
| Halakhot Gedolot and Saʿadya | 0.7179       | 0.0045 |
| Rashi                        | 0.4864       | 0.0050 |

### P5 — hit

> ʿIsqa defaults, A's side (same setting). A's median growth is higher under Rashi than under Maimonides, and negative under both.

A's median growth: Rashi −0.0036, Halakhot Gedolot and Saʿadya −0.0057, Maimonides −0.0231.

### P6 — hit (one clause vacuously)

> Zero agent loss: contracts in this region are survival-compatible at σ ≥ 0.4 only if φA ≥ 0.8 (nv = 2). Agent loss in proportion to profit (s = φB): contracts in this region are survival-compatible somewhere in φB ∈ [0.1, 0.5] at σ ≤ 0.2, and nowhere in that range at σ ≥ 0.4.

Survival-compatible contracts at nv = 2:

| σ   | zero agent loss: compatible φA | s = φB: compatible φB in [0.1, 0.5] |
|-----|--------------------------------|-------------------------------------|
| 0.1 | 0.18–1.00                      | 0.10–0.50                           |
| 0.2 | 0.47–1.00                      | 0.10–0.41                           |
| 0.3 | 0.71–1.00                      | none                                |
| 0.4 | 0.95–1.00                      | none                                |
| 0.5 | none                           | none                                |

- **Part 1** holds at σ = 0.4 and vacuously at σ = 0.5, where no zero-loss contract is compatible at all.
- **Part 2** holds at all four σ it names. The prediction said nothing about σ = 0.3, where the agent-loss region also has no compatible contract.

### P7 — hit

> The leonine boundary is not a survival boundary. B commits all of his 0.2, liability stake, nv = 2, σ = 0.3, s = 1. B's survival is below 0.05 at φB = 0 (the void contract), and still below 0.1 at φB = 0.1, a contract on the permitted side.

B's survival is 0.0000 at φB = 0 and 0.0000 at φB = 0.1. In the context sweep, which is not scored, it stays at 0.0000 up to φB = 0.5, reaches 0.0322 at 0.8, and 0.3037 at 1.0. A partner who bears every loss almost never survives the century on any profit share short of nearly all of it.

## Tally

- **P1–P7 (ai):** all seven hit. Two of P1's clauses were seen and are not counted.
- **MS:**

|                  | P1   | P2   | P3   | P4   | P5   | P6   | P7   |
|------------------|------|------|------|------|------|------|------|
| MS's probability | 0.80 | 0.60 | 0.50 | 0.50 | 0.30 | 0.80 | 0.90 |
| Outcome          | 1    | 1    | 1    | 1    | 1    | 1    | 1    |

MS's Brier score over P1–P7 is 0.177. Answering 0.5 throughout would have scored 0.25; lower is better.

## What the sweep does and does not show

A clean sweep by the model's own author is weak evidence. The predictions were written by someone who had built the model and could foresee much of its behaviour from its mechanics: a working partner with 0.2 of wealth and liability on his estate cannot carry a share of the investor's losses through high variance. The scoring confirms that the model behaves as its author described it, and that the specification was fixed before the results. It does not test history.

The finding that carries forward is P6. In this model, survival alone produces the October terrain pattern: agent loss-sharing is viable at low venture variance and nowhere at high variance, with the switch between σ = 0.2 and σ = 0.3 at these endowments. Whether that explains the record depends on what the model cannot supply: the venture variance of the land-based and the sea-going contracts in the sources. If land ventures sit below the switch and sea ventures above it, the doctrinal and contractual pattern is the one selection on survival would produce. If not, it isn't, and the deductive and forum explanations of the doctrinal line gain. That calibration, from loss rates per voyage and per land venture in the sources, is the next test, and it needs predictions of its own before it is run.
