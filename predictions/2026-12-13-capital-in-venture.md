# Predictions: the working partner's capital in the joint venture, over a century and over a working life, 2026-12-13

Written before any history has been run with `b_commits > 0` and total-loss jumps, and before any history has been run with T = 25. **This file is committed and pushed, so that the research-ledger anchors it, before `scripts/capital_in_venture.jl` exists.** It is not edited after that commit. The scoring goes in `2026-12-13-capital-in-venture-SCORED.md`.

This is the third round under the vault forecasting method. ai (claude-opus-5-5) forecasts from the code, and MS from the record brief given in conversation on 2026-12-13. ai's probabilities were written in before MS gave his.

## Why this round

The fourth and fifth rounds ran two places for the working partner's own capital: at home (S1/H0), and aboard the comanda's ship as separate goods (H1a). This round runs the third, which the record shows: **his capital committed to the joint venture**, spread with the investor's over the partnership's ventures. The counterparts are:
- the Venetian acts where the remainder after loss is shared as contributed (`INSTANCES-venetian-pass`, 4 acts);
- the *societas maris* (van Doosselaere 2009, 65);
- the Catalan *comanda ad societatem* (Madurell doc. 201; Vic 1239, Martínez Gijón 1966, 386, 388).

It tests MS's reading of 2026-12-13: that the partnership's pool was the one spread-out position open to a man without capital.

It adds a **second horizon, T = 25 years**. MS's remark of 2026-12-13 prompted it: over a working life rather than a century, carrying one's own goods may have been a gamble that paid for most agents. **The 25-year horizon is an assumption** standing for a working life. The project's sources give no career lengths.

## Settings

All of these use the existing `Params` and `Contract`; there is no change to the core.

| Setting | His capital | Counterpart |
|---|---|---|
| C0 | at home: `b_commits = 0`, `b_outside = :idle` (= S1/H0), rerun as a reproduction check | *Consolat* cap. 211 |
| C1 | half his savings committed to the pool each period (`b_commits = 0.5`), the rest at home (`b_outside = :idle`) | Venetian *societas maris* acts; *ad societatem* |
| C2 | all his savings committed (`b_commits = 1.0`) | as C1 |
| H1a | half his savings aboard the comanda's ship as separate goods (`b_commits = 0`, `b_outside = :same_ship`, `b_ride = 0.5`), as in the fifth round, rerun as a reproduction check at T = 100 | Madurell docs. 203, 222 |

**Two loss rules for C1 and C2,** with a fixed profit share φB scanned over 0.10–0.50:
- **P, loss follows contribution.** `loss_rule = :prorata` (B bears his capital share cB of a net loss) and `liability = :stake`. This is the Venetian "remainder shared as contributed" and the *societas maris*.
- **K, loss follows the profit share, out of everything he owns.** `loss_rule = :as_gain` and `liability = :estate`. This is the Catalan *ad societatem*, and the fifth round's G with his capital in.

C0 and H1a carry the fifth round's G (`b_commits = 0`, `:as_gain`, `:estate`).

## Setting, grid, measures

- **As before:**
  - `xA0 = 1`, `xB0 = 0.2`, `kmin = 0.5`, `a_trades = false`, `r0 = 0`, ρ = 0.1, Δt = 1;
  - ruin absorbing, no replacement;
  - M = 10,000, seed 20261213, mean-preserving jumps.
- **Horizon:** T ∈ {25, 100}.
- **Grid:** σ ∈ {0.10, 0.15, 0.20, 0.30} × λ ∈ {0, 0.01, 0.03, 0.05} × r ∈ {0, 0.5} × nv ∈ {1, 2, 4}.
- **Measures, as before:** B's survival, A's median growth, and survival-compatible (B ≥ 0.9 and A's median growth ≥ 0), with the region of compatible φB in [0.10, 0.50].
- **New measures:**
  - **B's median time-average growth** (`med_gB`);
  - **B's survival with the investor replaced on ruin** (`survB_keep`), so that the partnership never dissolves. That was the diagnostic of the fifth round, now pre-registered as a measure.
- **Reproduction check.** At T = 100, C0 must reproduce the S1 G rows of `reference/savings_settings.csv`, and H1a the H1a G rows of `reference/same_ship.csv`, in every field the earlier files carry.
- **Output.** `reference/capital_in_venture.csv`.

## What has already been seen

At T = 100, λ = 0.03, r = 0, nv = 2, σ = 0.20:
- C0 (G at home): compatible φB up to 0.19 (0.25 and 0.22 at σ = 0.10 and 0.15); B's survival at φB = 0.10 is 1.000.
- H1a (G, half aboard): no compatible φB at any σ; B's survival at φB = 0.10 is 0.572.

No history has been run with `b_commits > 0` and jumps, or with T = 25.

## Predictions

All at λ = 0.03, r = 0, nv = 2, σ = 0.20, T = 100, term 1, unless stated.

**Q1. Loss following contribution leaves him a survivable share** (C1, rule P). At σ = 0.10, 0.15 and 0.20 alike, some φB in [0.10, 0.50] is survival-compatible.

**Q2. So does loss following the profit share, with his capital in the venture** (C1, rule K). At σ = 0.10, 0.15 and 0.20 alike, some φB is survival-compatible.

**Q3. In the venture beats aboard on his own** (rule K at φB = 0.10). B's survival in C1 exceeds his survival in H1a (0.572) by at least 0.20.

**Q4. Over a working life, the lethal combination is survivable** (H1a, G at φB = 0.10, T = 25). B's survival is at least 0.9.

**Q5. Over a working life, carrying his own goods pays for the typical agent** (G at φB = 0.10, T = 25). B's median growth in H1a is higher than in C0.

**Q6. All his capital in the venture is still safe under loss following contribution** (C2, rule P, φB = 0.25). B's survival is at least 0.9.

## Probabilities

| | Q1 | Q2 | Q3 | Q4 | Q5 | Q6 |
|---|---|---|---|---|---|---|
| ai (code) | 0.85 | 0.70 | 0.85 | 0.30 | 0.45 | 0.75 |
| MS, first reading (record) | 0.35 | 0.20 | 0.60 | 0.20 | 0.30 | 0.25 |
| MS, revised after a misreading (record) | 0.80 | 0.65 | 0.90 | 0.20 | 0.40 | 0.70 |

**MS's first reading.** His first answers were Q1 0.25 and Q6 0.50. He revised them to 0.35 and 0.25 after ai pointed out that a yes on Q6 all but forces a yes on Q1. That was before ai's probabilities were shown to him, so this row is independent of ai's.

**MS's revised row.** After seeing ai's probabilities, MS said he had misunderstood the round. ai restated it, describing the three places for the partner's savings and the two loss rules in plainer terms, and MS gave this row. **It was set after ai's probabilities had been shown, and is not independent of them.**

Both MS rows are scored, each with its own Brier score.

## Evidence behind MS's probabilities

The record brief of 2026-12-13 in conversation. It cites:
- `INSTANCES-venetian-pass-2026-11-05-ii` (loss rules only);
- van Doosselaere 2009;
- Martínez Gijón 1966;
- Madurell docs. 201, 203, 222;
- the Geniza deeds 1774, 2981, 3168, 3524 (worker's capital and loss shares);
- *Consolat* cap. 211.

The cross-tabulation of where the agent's capital sits against who bears loss is a later pre-registered round. It must declare that this brief drew on the same corpora.

## Not tested here

- Exit, the agent who stops carrying goods once he is rich enough, and replacement of ruined agents by new ones.
- The incentive account (open item 2).
- Behaviour after dissolution (open item 6), which `survB_keep` sidesteps but does not fix.
