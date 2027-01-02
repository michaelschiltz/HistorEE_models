# Scoring: doctrinal regions under total-loss jumps, 2026-12-13

This file scores the predictions in `2026-12-13-calibrated-jumps.md`: Q1–Q7 by ai, and MS's probabilities, all committed in `0a7142e` and pushed before `scripts/calibrated_regions.jl` was written.

The figures come from that script's first run, written to `reference/calibrated_regions.csv`: M = 10,000 histories per contract, seed 20261213, Julia 1.13.5, run time 370 s. Standard errors are binomial and are given for survival only. Scored by ai (claude-opus-5-5).

All jumps are mean-preserving. In every cell a venture's expected one-year factor is exp(0.05), as without jumps.

## A clause that should have been marked *seen*

Q4a (the Maimonidean default at λ = 0, σ = 0.20, nv = 2) rests on a cell that was already in `reference/doctrinal_regions.csv`, under seed 20261212, where B's survival was 0.9933. The specification said that clauses resting on those cells would be marked *seen*, but Q4a was not marked. It is scored here and **not counted** in either Brier score.

## Results

### Q1 — hit

> Jumps cost the investor at equal mean (Z, r = 0). At every σ ∈ {0.15, 0.20, 0.30} and nv ∈ {2, 4}, φA\* at λ = 0.10 is greater than φA\* at λ = 0.

| σ    | nv = 2, λ = 0 | nv = 2, λ = 0.10 | nv = 4, λ = 0 | nv = 4, λ = 0.10 |
|------|---------------|------------------|---------------|------------------|
| 0.15 | 0.33          | none             | 0.20          | 0.66             |
| 0.20 | 0.47          | none             | 0.31          | 0.69             |
| 0.30 | 0.71          | none             | 0.51          | 0.76             |

"None" counts as above every number, as specified. The effect is large. At equal mean, a one-in-ten yearly chance of losing a venture outright raises the investor's break-even share by 0.25–0.46 with four ventures. With two ventures, no share lets him break even.

### Q2 — hit

> A single venture cannot carry total loss (Z, r = 0, nv = 1). At λ = 0.10, φA\* is "none" at every σ.

φA\* is "none" at every σ, at λ = 0.05, 0.10 and 0.20 alike.

### Q3 — both parts hit

> (a) On land (σ = 0.15, λ = 0), some contract in the region is survival-compatible. (b) At sea at the same σ (σ = 0.15, λ = 0.10), none is.

- **(a)** At σ = 0.15, λ = 0, compatible contracts run across φB 0.10–0.50.
- **(b)** At σ = 0.15, λ = 0.10, r = 0, no contract is compatible. B's survival is at most 0.389 (s.e. 0.005), at φB = 0.10, so it is B's survival that fails. A's median growth there is still positive (0.008).

Beyond the prediction (not scored): with r = 0 the region is closed at every σ and every λ > 0, down to λ = 0.05 and σ = 0.10. With r = 0.5 it stays open at low σ and moderate λ: φB 0.10–0.36 at σ = 0.15, λ = 0.05, and 0.10–0.28 at σ = 0.10, λ = 0.10.

### Q4 — Q4a hit (*seen*, not counted); Q4b hit

> At λ = 0, B's survival is at least 0.9. At λ = 0.10, it is below 0.5.

MT at σ = 0.20, nv = 2, r = 0: B's survival is 0.9925 (s.e. 0.0009) at λ = 0 and 0.0855 (0.0028) at λ = 0.10. At sea the half-loan construction leaves the working partner fewer than one chance in ten of surviving the century.

### Q5 — hit

> The Roman equal default and the labour-only partner (R, σ = 0.20, nv = 2, r = 0). At λ = 0.10, B's survival is below 0.1.

B's survival is 0.0022 (s.e. 0.0005). Even at λ = 0.05 it is 0.039.

### Q6 — miss

> Netting helps the partner who shares loss (G with φB = 0.25, σ = 0.20, nv = 2, λ = 0.10, r = 0). B's survival with a contract term of 4 years exceeds his survival with a term of 1 year by at least 0.05.

B's survival is 0.0090 (s.e. 0.0009) with a term of 1 and 0.0206 (0.0014) with a term of 4, a difference of +0.0116.

What produced the miss: at λ = 0.10, B is ruined under either term. Netting more than doubles a survival that is already near zero, but it cannot add five points to it. The difference reaches +0.07 to +0.08 at λ = 0.05 for σ ≤ 0.20 (+0.03 at σ = 0.30), and +0.08 at λ = 0 with σ = 0.30. At λ = 0.20, netting lowers survival slightly (−0.006 to −0.008), because a four-year term keeps B in the venture through several losses before anything is divided.

### Q7 — hit, by the "none" convention

> Recovery halves the effect (Z, σ = 0.20, nv = 2). The rise in φA\* from λ = 0 to λ = 0.10 is at most half as large with r = 0.5 as with r = 0.

- With r = 0, φA\* goes from 0.47 to "none". Under the specified convention the rise exceeds 0.53, so half of it exceeds 0.26.
- With r = 0.5, φA\* goes from 0.47 to 0.63, a rise of 0.16.

The prediction holds, but only by the convention, since the rise at r = 0 is unbounded.

## Tally

|         | Q1   | Q2   | Q3a  | Q3b  | Q4a\* | Q4b  | Q5   | Q6   | Q7   |
|---------|------|------|------|------|-------|------|------|------|------|
| Outcome | 1    | 1    | 1    | 1    | 1     | 1    | 1    | 0    | 1    |
| ai      | 0.90 | 0.95 | 0.90 | 0.55 | 0.90  | 0.55 | 0.55 | 0.55 | 0.70 |
| MS      | 0.20 | 1.00 | 0.80 | 0.70 | 0.70  | 0.40 | 0.90 | 1.00 | 0.80 |

\* *Seen*: not counted.

Brier scores over the eight counted items (lower is better; 0.25 for answering 0.5 throughout):

- **ai: 0.128.** The largest costs are Q6 (0.30) and the three items at 0.55 that hit (0.20 each).
- **MS: 0.273.** The largest costs are Q6 (1.00), Q1 (0.64) and Q4b (0.36).

## What the run shows

- **Lumpiness alone closes the agent-loss region.** At equal mean and equal diffusion, total-loss jumps with no recovery make every contract in which the working partner shares loss non-survivable for him, at every σ tested. The October terrain pattern (agent loss tolerated on land, shed at sea) therefore does not need the sea to be more volatile. It is enough that losses at sea come all at once. The 2026-12-12 result needed σ above 0.2–0.3 at sea; this one needs only λ ≥ 0.05 with little recovery. Heers' hull rates put λ at about 0.08–0.12.
- **At sea, the defaults that put loss on the worker are lethal to him.** The Maimonidean half-loan leaves B 0.08–0.21 survival at λ ≥ 0.05. The Roman equal default leaves 0.00–0.09. The zero-agent-loss contracts (the *Consolat* comanda, the muḍāraba, Hevia's default, the Servian permission at its limit) are the only ones in which the labour partner survives at sea.
- **The investor's answer is diversification, and it is a condition, not an option.** With one venture a year, no share lets him break even at any λ > 0 with r = 0. With two ventures, none does at λ ≥ 0.10. With four, his break-even share at λ = 0.10 is 0.66–0.76.
- **A post hoc observation, not a prediction.** At λ = 0.10 and nv = 4, the investor's break-even share (0.66–0.76) brackets the three-to-one division common in the Barcelona comandas (agent a quarter, φA = 0.75). This was not predicted and is not evidence. It is a candidate for a pre-registered test.
- **Netting is no protection against total loss.** Striking gains against losses over the whole partnership helps when losses are moderate. It cannot save a working partner exposed to the loss of a whole venture.

## What the run does not show

As in the first round, this is the model behaving as specified, not a test of history. The calibration of λ rests on premiums read as loss probabilities, which makes it an upper bound. The land contrast rests on an assumed σ. The equal-mean construction is a modelling choice that isolates the shape of the risk. It does not say that sea and land trade earned the same.

## Erratum, 2026-12-13 (after the third round, `2ac9d97`)

The scores above stand: they were forecasts of the model's output, and the output is as reported. Two readings in "What the run shows" are withdrawn: the first bullet ("Lumpiness alone closes the agent-loss region"), and the clause of the second that only the zero-agent-loss contracts keep the labour partner alive at sea.

**What produces the closing.** In `settle(::Contract)` the working partner's wealth outside the partnership runs with `alone`. Once it reaches `kmin` = 0.5, it is traded as a single venture of his own each period, exposed to the same total-loss jump as the pool. With recovery 0, one loss of that venture ruins him. Under Z (no loss share, `stake` liability, labour only), that venture is the only route to his ruin, and his survival still falls with the hazard. At σ = 0.20, nv = 2, r = 0, φB = 0.10:

| λ    | Z (no loss share) | G (loss as profit share) |
|------|-------------------|--------------------------|
| 0    | 1.000             | 0.985                    |
| 0.05 | 0.367             | 0.362                    |
| 0.10 | 0.409             | 0.413                    |

With recovery 0.5, Z keeps him alive in every history at every hazard. The agent-loss region's best cells lie at φB = 0.10, where G and Z coincide. So the region closes because of how the model invests the partner's savings, not because of the loss rule. No contract tested, Z included, keeps him at 0.9 or above at sea with r = 0.

**What survives.** A loss share still costs him survival beyond that ceiling, and more as the share grows:
- At φB = 0.25 and λ = 0.10 (σ = 0.20), his survival is 0.009 under G against 0.314 under Z.
- Under the Maimonidean default it is 0.086 against 0.30 under Z at the same profit share.
- Under the Roman default it is 0.002 against 0.29.

These comparisons, not the closing of the region, are what the run shows about loss rules. They too are bounded by the savings mechanism.

**Also affected: the investor's break-even shares.** When the working partner is ruined, the partnership dissolves (no replacement), and the investor's capital sits idle for the rest of the century (`a_trades = false`, `r0 = 0`). Every φA\* at nv ≥ 2 therefore also reflects the partner's ruin through his own venture. The break-even tables and the bracketing of the three-to-one division are withdrawn as statements about the loss rule, pending the rerun. The single-venture result (no break-even at nv = 1 with r = 0) does not depend on this mechanism. It follows from the investor's own capital being lost outright.

**Next.** The core gains an option that holds the partner's outside wealth idle during a partnership. The fourth pre-registered round reruns these contracts under it. Handoff item 6 (`alone` against `aloneB` in `settle(::Contract)`) concerns this same line.
