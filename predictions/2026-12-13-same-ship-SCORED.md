# Scoring: the working partner's goods on the comanda's ship, at home, or under a sea loan, 2026-12-13

This file scores the predictions in `2026-12-13-same-ship.md`. The predictions file was committed and pushed in two steps a minute apart, both before `scripts/same_ship.jl` was written:
- `e88bb9b` (22:30:57) carried ai's probabilities with MS's row blank;
- `df618c5` (22:31:55) added MS's row.

The figures come from the script's first full run on MS's Mac (`julia -t auto`, 517 s), written to `reference/same_ship.csv` (49,160 rows): M = 10,000, seed 20261213, Julia 1.13.5. Standard errors are binomial. Scored by ai (claude-opus-5-5).

## Reproduction check

All 9,832 H0 rows were compared, field by printed field, with the S1 rows of `reference/savings_settings.csv`. None was missing and none differed.

## Results

All at λ = 0.03, r = 0, nv = 2, σ = 0.20, term 1, unless stated.

| Setting                            | Z, φA = 0.75  | MT            |
|------------------------------------|---------------|---------------|
| H0 (at home)                       | 0.909 (0.003) | 0.892 (0.003) |
| H1a (half on the ship)             | 0.947 (0.002) | 0.795 (0.004) |
| H1b (all on the ship)              | 0.052 (0.002) | 0.049 (0.002) |
| H2a (fair sea loan)                | 0.904 (0.003) | 0.875 (0.003) |
| H2b (sea loan at three times fair) | 0.947 (0.002) | 0.870 (0.003) |

### Q1 — hit

> Half his savings on the comanda's ship cost him little (H1a, Z, φA = 0.75). B's survival is at least 0.9.

0.947 (s.e. 0.002). It is higher than at home (0.909). The diagnostic below shows why: the excess arises after the partnership has dissolved, not during it.

### Q2 — hit

> All his savings on the comanda's ship are lethal to him (H1b, Z, φA = 0.75). B's survival is below 0.2.

0.052 (s.e. 0.002), close to e^(−100λ) = 0.050, the chance that one ship is never lost in a century.

### Q3 — hit

> A fair sea loan restores the safety of goods at home (H2a, Z, φA = 0.75). B's survival is within 0.05 of his survival in H0.

0.904 against 0.909: a difference of −0.005.

### Q4 — hit

> So does a sea loan at three times the fair premium (H2b, Z, φA = 0.75). B's survival is within 0.05 of his survival in H0.

0.947 against 0.909: a difference of +0.038. The excess has the same post-dissolution cause as Q1's.

### Q5 — miss

> With half his savings on the ship, sharing loss still leaves him a survivable share (H1a, G, φB ∈ [0.10, 0.50]). At σ = 0.10, 0.15 and 0.20 alike, some contract in the region is survival-compatible.

No contract is compatible at any of the three. B's highest survival is 0.694, 0.643 and 0.572, each at φB = 0.10. On land (λ = 0) the region is open at all three, up to 0.50, 0.50 and 0.30.

What produced the miss: the same wreck takes his own goods and charges him his share of the investor's loss. With a low profit share his savings rebuild too slowly to absorb repeated double blows.

### Q6 — hit

> So it does under a fair sea loan (H2a, G). At σ = 0.10, 0.15 and 0.20 alike, some contract in the region is survival-compatible.

Compatible up to φB = 0.32, 0.25 and 0.16.

### Q7 — hit

> Maimonides' default with half his savings on the ship (H1a, MT). B's survival is at least 0.5.

0.795 (s.e. 0.004). It is lower than at home (0.892), and the diagnostic shows the loss is genuine: 0.93 against 0.80 while the partnership lasts.

## Diagnostic (not pre-registered)

Run after the scoring, to explain Q1 and Q4. It uses the same cells and seed, with the investor replaced on ruin (`replaceA = true`), so that the partnership never dissolves:

| Setting | Z: investor not replaced | Z: investor replaced | MT: investor not replaced | MT: investor replaced |
|---------|--------------------------|----------------------|---------------------------|-----------------------|
| H0      | 0.909                    | 1.000                | 0.892                     | 0.929                 |
| H1a     | 0.947                    | 1.000 (0.9997)       | 0.795                     | 0.802                 |
| H1b     | 0.052                    | 0.050                | 0.049                     | 0.047                 |
| H2a     | 0.904                    | 1.000                | 0.875                     | 0.912                 |
| H2b     | 0.947                    | 1.000                | 0.870                     | 0.882                 |

Code, run from the repository root:

```julia
include("scripts/same_ship.jl")
for st in SETTINGS, c in (Z(0.75), MT), rA in (false, true)
    p = calib_params(st, 0.20, 0.03, 0.0, 2); rng = Xoshiro(SEED)
    println(st, " ", rA, " ", mean(history(c, rng, p; replaceA = rA, replaceB = false).aliveB for _ in 1:M))
end
```

- **Under Z, the partner is never ruined while the partnership lasts,** in H0, H2a and H2b, and almost never in H1a. Every ruin comes after the investor's ruin has dissolved the partnership. From then on he trades alone on one ship (`aloneB` with `solo_ventures = :one`), as in every round.
- **That rule favours the poorer partner.** Savings below `kmin` sit idle and are safe; savings above it ride on one ship. Goods on the comanda's ship (H1a) and a dear sea loan (H2b) keep his savings smaller, so after dissolution they more often stay idle. That is the whole of the excess over H0 in Q1 and Q4.
- **The excess is an artefact of the post-dissolution rule, not a benefit of carrying goods.** What he does after the partnership ends should follow the same setting as what he does during it. This is added to open item 6.

## Tally

|             | Q1   | Q2   | Q3   | Q4   | Q5   | Q6   | Q7   |
|-------------|------|------|------|------|------|------|------|
| Outcome     | 1    | 1    | 1    | 1    | 0    | 1    | 1    |
| ai (code)   | 0.20 | 0.75 | 0.75 | 0.70 | 0.15 | 0.70 | 0.50 |
| MS (record) | 0.35 | 0.85 | 0.70 | 0.55 | 0.35 | 0.75 | 0.30 |

Six of seven hit. Brier scores (0.25 for answering 0.5 throughout):

- **ai (from the code): 0.174.** The largest cost is Q1 (0.64).
- **MS (from the record): 0.202.** The largest costs are Q7 (0.49) and Q1 (0.42).

## Read by the four-case table

| Case                     | Items                               | Reading                                                                                                                                                                   |
|--------------------------|-------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Both right               | Q2, Q3, Q4, Q5, Q6                  | Q5: both leaned to no, and the region closes.                                                                                                                             |
| Record wrong, code right | Q7 (and, by direction, Q1 for both) | Q7: the double blow is real (0.93 to 0.80 while the partnership lasts), but a partner on two thirds of the profit rebuilds fast enough to survive four centuries in five. |
| Record right, code wrong | none                                |                                                                                                                                                                           |
| Both wrong               | Q1                                  | Both expected goods on board to cost the loss-free partner something. While the partnership lasts, they cost him nothing.                                                 |

## What the run shows

- **Goods on board and a share of loss are survivable apart and lethal together.** Each exposure alone is survivable; both together are not. At the Antwerp hazard, while the partnership lasts:

  | His goods                  | His share of loss            | Result                                                  |
  |----------------------------|------------------------------|---------------------------------------------------------|
  | On the comanda's ship      | none                         | survival 1.000                                          |
  | At home                    | profit share up to 0.19–0.25 | survivable                                              |
  | Half on the comanda's ship | any share from 0.10          | no survivable share at any swing level (best 0.57–0.69) |

  The Barcelona record shows goods on board (docs. 203, 222) in a census that puts the peril on the investor in 199 of 202 comandas. Whether docs. 203 and 222 themselves do so is still to be checked. The *Consolat*'s model case has neither exposure: commendataries carry nothing of their own and owe nothing for a comanda lost without fault (caps. 209–211). These are the combinations the model finds survivable. That is a reading beside the model, not a test. The test would be in the census, pre-registered: whether any act that requires the agent's goods aboard also puts a share of the loss on him.
- **A fair sea loan restores the safety of goods at home, and a dear one does not** for a partner who shares loss. With the premium at three times fair, the region closes at every swing level (best 0.48 at σ = 0.20), because the premium drains savings that a low profit share cannot rebuild. Historical sea-loan premiums were far above the fair rate (Harris 2023), so as a remedy the sea loan cost most where it was needed most.
- **All his savings on board is lethal under every contract** (about 0.05, the chance that one ship survives a century).
- **The post-dissolution rule needs revising.** See the diagnostic.

## What the run does not show

- The riding share is assumed.
- Premiums carry no interest.
- Why investors wanted the agent's goods on their ship is an incentive question, the rival account of open item 2. The model only shows that the clause cost a loss-free agent nothing while the partnership lasted.
