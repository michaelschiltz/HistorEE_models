# Scoring: the 0.2.0 findings at the hazard implied by the Antwerp claims, 2026-12-13

This file scores the predictions in `2026-12-13-recalibrated-hazard.md`: Q1–Q7 by ai, with MS's probabilities, all committed in `9dfbc7b` and pushed before `scripts/recalibrated_hazard.jl` was written.

The figures come from that script's first run, written to `reference/recalibrated_hazard.csv` (18,256 rows): M = 10,000 histories per contract, seed 20261213, Julia 1.13.5 on Linux x86-64 with two threads, run time 667 s. Standard errors are binomial and are given for survival only. Scored by ai (claude-opus-5-5).

All jumps are mean-preserving. In every cell a venture's expected one-year factor is exp(0.05), as without jumps.

## Reproduction check

Every row at λ = 0 or λ = 0.05 was compared, field by printed field, with `reference/calibrated_regions.csv` (0.2.0, run on macOS). **4,216 rows were compared. None was missing and none differed.** The seen cells reproduce exactly across machines and thread counts, so the new cells were scored.

## Results

### Q1 — hit

> The terrain finding at the central hazard (G, nv = 2, r = 0, φB ∈ [0.10, 0.50]). At λ = 0.03, no contract in the region is survival-compatible at σ = 0.10, 0.15 or 0.20.

No contract is compatible at any of the three σ. B's highest survival in the region is 0.452 (σ = 0.10), 0.426 (0.15) and 0.423 (0.20), each at or near φB = 0.10. It is B's survival that fails: A's median growth there is positive (0.019–0.023).

### Q2 — hit

> The threshold lies below any plausible hazard (as Q1, σ = 0.15). At λ = 0.01, no contract in the region is survival-compatible.

None is. B's highest survival is 0.702 (s.e. 0.005).

Beyond the prediction (not scored): the region is closed at every λ > 0 on the grid, down to λ = 0.005, at every σ. That hazard is one voyage lost in 200, a quarter of the lower end of the Antwerp interval. At λ = 0.005, B's highest survival is 0.86 at σ = 0.10 and 0.84 at σ = 0.15.

**The warning attached to Q2 applies.** A result that holds at every hazard tested says more about the model's construction than about the sea. At r = 0 the region does not close at some calibrated hazard; it closes as soon as total loss is possible at all. The construction is a labour-only partner whose own capital sits idle, who bears his share of a total loss out of everything he owns, with nothing recovered. Why one rare loss is enough to sink him is not established here. The likeliest mechanism is that the pool he is liable for grows faster than his savings, so that within a few decades his share of a single lost venture exceeds what he owns. This should be checked, not assumed.

### Q3 — hit

> The Maimonidean default at the central hazard (MT, σ = 0.20, nv = 2, r = 0). At λ = 0.03, B's survival is below 0.5.

B's survival is 0.246 (s.e. 0.004). It is already 0.765 at λ = 0.005 and 0.594 at λ = 0.01.

### Q4 — miss

> The Roman equal default at the central hazard (R, σ = 0.20, nv = 2, r = 0). At λ = 0.03, B's survival is below 0.1.

B's survival is 0.122 (s.e. 0.003). It falls below 0.1 only at λ = 0.04 (0.069).

What produced the miss: under the Roman default, survival declines steadily with λ (0.86, 0.61, 0.44, 0.23, 0.12, 0.07, 0.04 across the grid). It does not flatten the way the profit-share contracts do. The prediction put the crossing at the central hazard, but it lies one step above it.

### Q5 — hit

> Netting at the central hazard (G with φB = 0.25, σ = 0.20, nv = 2, r = 0). At λ = 0.03, B's survival with a contract term of 4 years exceeds his survival with a term of 1 year by at least 0.05.

The term-1 survival is 0.190 (s.e. 0.004) and the term-4 survival 0.316 (0.005), a difference of +0.126. The gain from netting peaks at λ = 0.01–0.02, at +0.15 to +0.17 for σ ≤ 0.15. It falls to +0.07 at λ = 0.05 and to about +0.01 at λ = 0.10 (second round). The second round's Q6 missed because of the hazard it was asked at. At the hazard the claims imply, striking gain and loss over the whole partnership raises the working partner's survival by about two-thirds. It still leaves him far below 0.9.

### Q6 — miss

> Where the three-to-one division falls (Z, r = 0, σ = 0.20, nv = 2). At λ = 0.03, φA\* lies in [0.70, 0.80].

φA\* is 0.68. It enters the interval at λ = 0.04 (0.73).

What produced the miss: at two ventures a year, φA\* rises by about 0.06–0.07 for each 0.01 of hazard. The interval was crossed between λ = 0.03 and 0.04.

Beyond the prediction (not scored): at λ = 0.03, r = 0, nv = 2, φA\* across σ = 0.10, 0.15, 0.20, 0.30 is 0.53, 0.59, 0.68, 0.86. It passes 0.75 between σ = 0.20 and 0.30.

### Q7 — miss

> Recovery at the central hazard (G, nv = 2, σ = 0.20, r = 0.5). At λ = 0.03, the region is open, and its upper end (the largest compatible φB) is at least 0.25.

The region is open, at φB 0.10–0.24. At φB = 0.25, B's survival is 0.893 (s.e. 0.003), two standard errors below the 0.9 line. The first clause holds and the second fails by one grid step. The item is a miss.

### Implied by seen cells: scored, not counted

- **S1 — holds.** Z, r = 0, nv = 4, λ = 0.03: φA\* is 0.37, 0.41, 0.47 and 0.61 across σ, all below 0.75. φA\* is monotone in λ in every row of the grid (σ × r × nv), so the seen cells did imply this.
- **S2 — holds.** Z, r = 0, nv = 1: φA\* is "none" at every σ for λ ≥ 0.01. At λ = 0.005, a break-even share exists at σ ≤ 0.20 (0.35, 0.58, 0.79) and not at σ = 0.30.

## Tally

|         | Q1   | Q2   | Q3   | Q4   | Q5   | Q6   | Q7   |
|---------|------|------|------|------|------|------|------|
| Outcome | 1    | 1    | 1    | 0    | 1    | 0    | 0    |
| ai      | 0.85 | 0.65 | 0.85 | 0.55 | 0.65 | 0.45 | 0.35 |
| MS      | 0.90 | 0.80 | 0.80 | 0.65 | 0.50 | 0.65 | 0.20 |

Four of seven hit. Brier scores over Q1–Q7 (lower is better; 0.25 for answering 0.5 throughout):

- **ai: 0.131.** The largest costs are Q4 (0.30) and Q6 (0.20).
- **MS: 0.175.** The largest costs are Q4 and Q6 (0.42 each) and Q5 (0.25).

MS was the better forecaster on Q1, Q2 and Q7, and ai on Q3–Q6. Both missed the same three items.

## Threshold table (reported, not predicted)

B's highest survival in the G region (agent loss as profit share, estate, nv = 2):

| σ \ λ       | 0     | 0.005 | 0.01  | 0.02  | 0.03  | 0.04  | 0.05  |
|-------------|-------|-------|-------|-------|-------|-------|-------|
| **r = 0**   |       |       |       |       |       |       |       |
| 0.10        | 1.000 | 0.863 | 0.742 | 0.565 | 0.452 | 0.378 | 0.338 |
| 0.15        | 1.000 | 0.839 | 0.702 | 0.528 | 0.426 | 0.373 | 0.340 |
| 0.20        | 0.987 | 0.820 | 0.690 | 0.521 | 0.423 | 0.380 | 0.362 |
| 0.30        | 0.759 | 0.651 | 0.580 | 0.500 | 0.454 | 0.436 | 0.432 |
| **r = 0.5** |       |       |       |       |       |       |       |
| 0.10        | 1.000 | 1.000 | 1.000 | 1.000 | 0.999 | 0.996 | 0.992 |
| 0.15        | 1.000 | 1.000 | 0.999 | 0.994 | 0.989 | 0.981 | 0.969 |
| 0.20        | 0.987 | 0.979 | 0.973 | 0.957 | 0.939 | 0.922 | 0.903 |
| 0.30        | 0.759 | 0.736 | 0.739 | 0.717 | 0.702 | 0.682 | 0.670 |

With r = 0, survival falls steeply at the smallest hazards and levels off at 0.34–0.43 by λ = 0.05. That is the near-flat stretch from 0.05 to 0.10 seen in the second round. With r = 0.5 it barely moves: the region stays open at σ ≤ 0.20 across the whole band.

## What the run shows

- **The second round's main result survives the recalibration, but its weight shifts from the hazard to recovery.** With nothing recovered from a lost venture, the working partner's share of loss is non-survivable for him at every hazard from 0.005 to 0.20 and every σ. With half recovered, it is survivable at σ ≤ 0.20 over the whole Antwerp band (φB up to 0.50 at σ = 0.10, up to 0.36–0.50 at σ = 0.15, up to 0.19–0.28 at σ = 0.20). The parameter that now decides the terrain finding is r, and r is the one the sources do not give. Antwerp's 98 % payout on total losses records what the insured received, not what partners in an uninsured comanda could salvage.
- **The defaults that put loss on the worker remain dangerous to him at the claims-implied hazard, though less lethal than at λ = 0.10.** At λ = 0.03 and σ = 0.20, his survival is 0.25 under the Maimonidean half-loan and 0.12 under the Roman equal default, against 0.09 and 0.002 at λ = 0.10.
- **Netting matters at this hazard.** It adds 0.13 to the working partner's survival at the central cell, and up to 0.17 at λ = 0.02. The Roman and Ḥanafī rule of striking gain and loss before division is protective at the hazard the claims imply. It is not enough on its own to make a share of loss safe for him.
- **The three-to-one division no longer falls at four ventures.** At λ = 0.03 the investor's break-even share is 0.37–0.61 with four ventures a year, and 0.53–0.86 with two. 0.75 is reached with two ventures at σ between 0.20 and 0.30, or at σ = 0.20 with λ between 0.03 and 0.04. The model's break-even share passes through 0.75 under small changes in λ, σ and nv. A test of the division against the Madurell census (open work item 3) therefore discriminates only if nv and σ are fixed from the sources before it is run.
- **Diversification is still a condition at the claims-implied hazard.** With one venture a year and nothing recovered, no share lets the investor break even at λ ≥ 0.01.

## What the run does not show

This is the model behaving as specified, not a test of history. The hazard transfers a sixteenth-century Antwerp frequency to fourteenth-century Barcelona, at an assumed one voyage a year. Recovery, now the deciding parameter, is uncalibrated, and so is land σ. Losses are independent across ventures. The mechanism behind the region closing at the smallest hazards is a conjecture until it is checked.

## Erratum, 2026-12-13 (after this file's commit, `2ac9d97`)

The scores above stand. Two readings are withdrawn:
- the mechanism offered under Q2 (the pool outgrowing the partner's savings);
- the first bullet of "What the run shows" (the main result survives, with its weight shifted to recovery).

**What produces the closing.** The working partner's outside wealth runs with `alone` in `settle(::Contract)`. Once it reaches `kmin` = 0.5, it is a single venture of his own each period, and with recovery 0 one total loss of it ruins him. This explains, without the loss rule, each pattern reported above:
- **Closing at every hazard above zero.** Under Z, which has no loss share, his survival at σ = 0.20, nv = 2, φB = 0.10 is 0.851 at λ = 0.005, 0.721 at 0.01, 0.447 at 0.03 and 0.367 at 0.05. Under G it is 0.820, 0.690, 0.423 and 0.362.
- **Recovery 0.5 opening the region.** A lost venture of his own then halves his savings and does not ruin him. Z keeps him alive in every history at every hazard with r = 0.5.
- **The flat stretch from λ = 0.05 to 0.10.** More losses in the pool slow the growth of his savings, so fewer of them reach `kmin`.

The Q2 warning therefore applied in a stronger form than stated. The result followed from the construction, and specifically from how the partner's savings are invested.

**What survives.** The loss rule still matters above a 10 % share. At λ = 0.03, σ = 0.20, his survival is:

| Contract            | His survival | Z at the same profit share |
|---------------------|--------------|----------------------------|
| G, φB = 0.25        | 0.190        | 0.382                      |
| Roman default       | 0.122        | 0.328                      |
| Maimonidean default | 0.246        | 0.30                       |

The netting result (Q5) compares two terms of the same loss-sharing contract, so it is not withdrawn. It is still bounded by the same ceiling.

**Also affected: the investor's break-even shares.** When the working partner is ruined, the partnership dissolves (no replacement), and the investor's capital sits idle for the rest of the century (`a_trades = false`, `r0 = 0`). Every φA\* at nv ≥ 2 therefore also reflects the partner's ruin through his own venture. The break-even tables and the bracketing of the three-to-one division are withdrawn as statements about the loss rule, pending the rerun. The single-venture result (no break-even at nv = 1 with r = 0) does not depend on this mechanism. It follows from the investor's own capital being lost outright.

**Next.** As in the erratum to the second round: an idle-savings option in the core, and a fourth pre-registered round under it.
