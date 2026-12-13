# Predictions: the working partner's savings, held idle or spread by capital, 2026-12-13

Written before any history has been run with `b_outside = :idle` or `solo_ventures = :by_capital`. **This file is committed and pushed, so that the research-ledger anchors it, before `scripts/savings_settings.jl` exists.** It is not edited after that commit. The scoring goes in `2026-12-13-savings-settings-SCORED.md`.

This is the first round under the method in the vault note "A forecast from the record pitted against a forecast from the code locates where model and history part". ai (claude-opus-5-5) forecasts from the logic of the code. MS forecasts from the historical record, from a brief given in conversation on 2026-12-13. ai's probabilities were written into this file before MS gave his, and shown to him only afterwards.

## Why this round

The errata of 2026-12-13 to the second and third rounds traced the closing of the agent-loss region to `settle(::Contract)`, not to the loss rule. There, the working partner's wealth outside the partnership runs with `alone`. Above `kmin` = 0.5, it is a single venture of his own each year, and with recovery 0 one total loss of it ruins him. The core now has two options (`src/sharing_core.jl`), each with a default that reproduces every existing reference file:

- **`b_outside = :idle`.** His outside wealth sits in the safe store while the partnership lasts. After it dissolves, he trades alone as before.
- **`solo_ventures = :by_capital`.** A trader running alone spreads his capital over one venture for each `kmin` he owns, up to `nv`. So with less than twice `kmin` the working partner still has one venture, and he can spread only as his capital grows. The option applies to every solo trader. In this setting the investor never trades alone.

The round asks two questions:

1. With his savings out of the way, what do the loss rules do to the working partner?
2. How much of his ruin under the old construction came from his being unable to diversify on his own?

## Settings, grid and measures

- **Three settings:**
  - **S0**, the defaults (`:trades`, `:one`);
  - **S1**, `b_outside = :idle`;
  - **S2**, `solo_ventures = :by_capital` with `b_outside = :trades`.
- **Everything else as in the third round:**
  - `xA0 = 1`, `xB0 = 0.2`, `kmin = 0.5`, `a_trades = false`, `r0 = 0`, ρ = 0.1, Δt = 1, T = 100;
  - B is labour-only;
  - ruin is absorbing, with no replacement;
  - M = 10,000 histories per cell, seed 20261213, common random numbers;
  - mean-preserving jumps.
- **Grid.** σ ∈ {0.10, 0.15, 0.20, 0.30} × λ ∈ {0, 0.01, 0.03, 0.05} × r ∈ {0, 0.5} × nv ∈ {1, 2, 4}. λ = 0 is run once. With nv = 1, S2 is S0 by construction, since the cap is `nv`.
- **Contracts and measures** as in the third round:
  - contracts Z, G (φB 0.10–0.50), MT and R, and G with φB = 0.25 at terms 1 and 4;
  - measures: B's survival, A's median growth, φA\*, and survival-compatible (B ≥ 0.9 and A's median growth ≥ 0).
- **Reproduction check.** The S0 cells must reproduce `reference/recalibrated_hazard.csv` exactly. If any differs, the run stops and nothing is scored.
- **Output.** `reference/savings_settings.csv`, and for each contract B's survival in S0, S1 and S2 side by side.

## What has already been seen

- Every file in `reference/` at the commit before this one, in particular all S0 cells.
- The figures quoted in the errata, read from those files. Under S0 at σ = 0.20, nv = 2, r = 0, λ = 0.03, B's survival is:

  | Contract | B's survival |
  |---|---|
  | Z, φA = 0.75 | 0.382 |
  | Z, φA = 0.90 | 0.447 |
  | G, φB = 0.10 | 0.423 |
  | G, φB = 0.25 | 0.190 |
  | MT | 0.246 |
  | R | 0.122 |

  At λ = 0 the same cells give 1.000, 1.000, 0.985, 0.970, 0.9925 and 0.862.
- The tests of the two options in `test/equivalences.jl`. They read no outcome of a history.

No history has been run under S1 or S2.

## Predictions

All at λ = 0.03 (the Antwerp central value), r = 0, nv = 2, contract term 1, unless stated.

**Q1. With his savings idle, sharing loss no longer sinks him** (S1, G, φB ∈ [0.10, 0.50]). At σ = 0.10, 0.15 and 0.20 alike, some contract in the region is survival-compatible.

**Q2. With his savings idle and no share of loss, he survives** (S1, Z, φA = 0.75, σ = 0.20). B's survival is at least 0.95.

**Q3. The Maimonidean default with his savings idle** (S1, MT, σ = 0.20). B's survival is at least 0.9.

**Q4. The Roman equal default with his savings idle** (S1, R, σ = 0.20). B's survival is at least 0.5.

**Q5. Netting with his savings idle** (S1, G with φB = 0.25, σ = 0.20). B's survival with a contract term of 4 years exceeds his survival with a term of 1 year by less than 0.05.

**Q6. Spreading by capital does not save him** (S2, Z, φA = 0.75, σ = 0.20). B's survival is below 0.9.

**Q7. Most of his ruin is the want of capital to diversify** (Z, φA = 0.75, σ = 0.20). S2 recovers less than half of the survival that S1 recovers over S0: (S2 − S0) < ½ (S1 − S0).

## Probabilities

| | Q1 | Q2 | Q3 | Q4 | Q5 | Q6 | Q7 |
|---|---|---|---|---|---|---|---|
| ai | 0.75 | 0.85 | 0.40 | 0.60 | 0.55 | 0.80 | 0.55 |
| MS | 0.80 | 0.80 | 0.65 | 0.80 | 0.45 | 0.80 | 0.65 |

MS first gave Q1 0.25, Q5 0.80, Q6 0.65 and Q7 0.80. He revised them to 0.80, 0.45, 0.80 and 0.65 before the commit, and before ai's probabilities were shown to him.
- **Q1 and Q5:** revised after ai restated what a yes means. On Q1 MS said he had read the direction the other way round.
- **Q6 and Q7:** revised after ai pointed out that a yes on Q7 forces a yes on Q6, so that P(Q6) cannot be below P(Q7).

The revised figures are scored.

## Evidence behind MS's probabilities

MS set his probabilities from the record brief of 2026-12-13, tagged by source in the conversation. It drew on:
- the Madurell & García Sanz 1973 census (peril on the investor in 199 of 202 comandas; non-quarter splits; doc. 201);
- Martínez Gijón 1966 (Vic 1230, 1231, 1239);
- the Geniza deeds 1774, 2981, 3168 and 3524;
- the *Consolat* caps. 88 and 209–211;
- Sarakhsī 22:28;
- *Sheluḥin* 6:3 and the Geonic defaults (Gamoran 2008);
- the Roman defaults with Servius (Gai. 3.149);
- netting rules (Vic 1273, Geniza 3168, D. 17.2.30, Inst. 3.25.2);
- diversification practice (Madurell docs. 132, 133, 139, 187, 204);
- the agent's own goods on the same ship (docs. 203, 222).

**Double use.** A later pre-registered test of the model against the same evidence, in particular open item 3 (the Madurell census), must declare that this evidence also set MS's probabilities here.

## Scoring

The scoring file quotes each prediction verbatim. It records the reproduction check, the figure obtained with its standard error, hit or miss, and for a miss what produced it. It gives the Brier scores of ai (forecast from the code) and of MS (forecast from the record), and reads them by the four-case table of the vault note.

## Not tested here

- Correlated loss between the partner's own goods and the comanda on the same ship (docs. 203, 222). That needs correlated jumps (open item 5).
- `alone` against `aloneB` inside `settle(::Contract)` (handoff item 6). B's outside venture still carries no skill premium.
