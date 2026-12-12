# Predictions: survival inside and outside the doctrinal regions, 2026-12-12

Written before any survival analysis by doctrinal region has been run. **This file is committed and pushed, so that the research-ledger anchors it, before `scripts/doctrinal_regions.jl` exists.** It is not edited after that commit: the scoring goes in a separate file, `2026-12-12-doctrinal-regions-SCORED.md`, which quotes each prediction and records hit, miss or not scorable.

Predictions P1–P7 are by ai (claude-opus-5-5), the model's author. MS's predictions go in the section reserved for them, and are committed with this file.

## What has already been seen, and so cannot count as predicted

The author has seen these results, and any prediction they inform is marked *seen*:

- the investor's break-even profit share in a one-period calculation with all losses on the investor (μ = 0.05, σ = 0.3): about 0.95 with one venture and 0.70 with two;
- `reference/endowments.csv`: B with 0.2 and unable to trade alone, under pool, profit share, leonine, fixed claim and sea loan, with B committing all his wealth;
- every file in `reference/` as committed at `59cde69`.

No contract with `b_commits = 0` (labour only) has been run through a full history, and no region has been evaluated for survival. The tests call `settle` on labour-only contracts to check properties (that B's wealth cannot fall under a zero loss share, that it can under estate liability); they read no outcome.

## The analysis to be run

`scripts/doctrinal_regions.jl`, written after this file is committed:

- **Endowments (the commenda situation):** `xA0 = 1`, `xB0 = 0.2`, `kmin = 0.5`, `a_trades = false`, `r0 = 0`, ruin floor ρ = 0.1 of each role's start. B is labour-only (`b_commits = 0`) unless a prediction says otherwise.
- **Grid:** μ = 0.05; σ ∈ {0.1, 0.2, 0.3, 0.4, 0.5}; nv ∈ {1, 2, 4}; Δt = 1; T = 100; contract term 1; M = 10,000 histories per cell; seed fixed.
- **Measures**, from `summarise` (ruin absorbing, no replacement):
  - B's survival over the century;
  - A's median time-average growth rate.
- **Definitions:**
  - A's **break-even share** φA\* is the smallest φA = 1 − φB, searched on a grid of 0.01, at which A's median growth is at least his outside option, 0 (idle capital).
  - A contract is **survival-compatible** if B's survival is at least 0.9 and A's median growth is at least 0.

## Predictions

**P1. Zero agent loss** (s = 0; the *Consolat* comanda and the muḍāraba).
- φA\* rises with σ and falls with nv, at every grid point.
- At σ = 0.3: nv = 1 gives φA\* > 0.9 (*seen*), and nv = 2 gives φA\* between 0.65 and 0.75 (*seen*).
- Not seen: nv = 4 gives φA\* < 0.6, and at σ = 0.2 with nv = 2, φA\* < 0.5.

**P2. Agent loss in proportion to profit** (s = φB, liability `estate`; the Castilian pact and the comanda *ad societatem*). With φB = 0.25 and nv = 2:
- B's survival is at least 0.9 at σ ≤ 0.2;
- B's survival is at most 0.5 at σ ≥ 0.4.

**P3. The investor's gain from sharing loss.** At every σ, φA\* under s = φB is lower than φA\* under s = 0. At σ = 0.3 and nv = 2 it is lower by at least 0.05.

**P4. ʿIsqa defaults, B's side** (liability `estate`, nv = 1, σ = 0.3). B's survival ranks:
- Maimonides (φB 2/3, s 1/3), then
- Halakhot Gedolot and Saʿadya (φB 1/2, s 1/3), then
- Rashi (φB 2/3, s 1/2).

**P5. ʿIsqa defaults, A's side** (same setting). A's median growth is higher under Rashi than under Maimonides, and negative under both.

**P6. Regions and venture risk: the learning test.** Two parts:
- **Zero agent loss:** contracts in this region are survival-compatible at σ ≥ 0.4 only if φA ≥ 0.8 (nv = 2).
- **Agent loss in proportion to profit** (s = φB): contracts in this region are survival-compatible somewhere in φB ∈ [0.1, 0.5] at σ ≤ 0.2, and nowhere in that range at σ ≥ 0.4.

If both parts hold, the October hypothesis (agent-borne loss tolerated where a venture's variance is low, shed where it is high) is the pattern that selection on survival would produce. If the agent-loss region is also survival-compatible at σ ≥ 0.4, survival does not explain the terrain pattern, and the deductive or forum explanation of the doctrinal line gains.

**P7. The leonine boundary is not a survival boundary.** B commits all of his 0.2, liability `stake`, nv = 2, σ = 0.3, s = 1. B's survival is below 0.05 at φB = 0 (the void contract), and still below 0.1 at φB = 0.1, a contract on the permitted side. If so, Roman law draws its line at the all-or-nothing extreme, not at the point where the working partner's survival fails. If B's survival jumps above 0.3 between those two contracts, the line does fall where survival fails.

## MS's predictions

*(To be written by MS before the commit: agreement or disagreement with P1–P7, with a probability where useful, and any predictions of his own.)*

## Scoring

The scoring file quotes each prediction verbatim and records:
- the figure obtained, with its standard error where one applies;
- hit, miss, or not scorable (for instance, a grid point the analysis could not reach);
- for a miss, what in the model produced it.

Predictions marked *seen* are scored but reported separately and not counted.
