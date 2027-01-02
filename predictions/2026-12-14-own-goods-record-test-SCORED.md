# Scoring: where the agent's own capital sits, tested against the record, 2026-12-14

This file scores the predictions in `2026-12-14-own-goods-record-test.md`, committed and pushed in `a2a1ecc` with both forecast rows. That commit preceded the coding chat's first look at a source, and `scripts/own_goods_test.jl`.

The sequence in HistorEE_codebooks:
- the operator records (`eeb6f5a`);
- the coder's priors, committed before it opened `sources/` (`b4fcfd9`);
- the frozen coding (`d10015c`);
- the rulings, fixed before the key was joined (`0d852be`).

The figures come from `scripts/own_goods_test.jl` (Julia 1.13.5, Linux), written to `reference/own_goods_test.csv` and `reference/own_goods_test_acts.csv`. The script refuses inputs whose sha256 differs from those it was written for. Scored by ai (claude-opus-5-5).

**One point fixed after the pre-registration and before any count was seen.** Q5 counts the L acts in the analysis sample, after the pre-registered exclusions. The raw count is reported beside it. Both fail.

## The sample

- **Items.** 91 items, 90 acts. OG-77 duplicates OG-69 and is dropped under ruling 3; both copies are in L and coded `land` (`HistorEE_codebooks/records/CORRECTIONS-own-goods-bundle-duplicate-2026-12-14.md`).
- **Not partnerships.** Excluded: OG-79, OG-86, OG-87 (L); OG-19, OG-80 (N).
- **No .IL codings.**

|                        | L (agent bears loss) | N (investor bears peril) |
|------------------------|----------------------|--------------------------|
| Distinct acts          | 30                   | 60                       |
| Not a partnership      | 3                    | 2                        |
| Coded `land`           | 18                   | 3                        |
| Terrain not stated     | 4                    | 11                       |
| **Sea, in the sample** | **5**                | **44**                   |
| of which alongside     | 1 (OG-27)            | 9                        |

## Results

As coded (the scored analysis):
- **L:** 1 of 5 alongside, aL = 0.200.
- **N:** 9 of 44, aN = 0.205.
- **Test:** one-sided Fisher p = 0.733.

| Variant (reported, not scored)            | L   | N     | p     |
|-------------------------------------------|-----|-------|-------|
| V1: the trader's own societas not counted | 1/5 | 7/44  | 0.818 |
| V2: pro-rata clauses counted              | 1/5 | 11/44 | 0.644 |
| V1+V2                                     | 1/5 | 9/44  | 0.733 |

**The result is exploratory.** With five loss acts at sea, the test cannot detect even a large difference. Zero of five against 0.205 would have given p ≈ 0.35.

### Q1 — yes

> The comparison acts often carry the agent's own goods. aN ≥ 0.15, so the test is informative.

aN = 0.205 (9 of 44).

### Q2 — yes

> The direction. aL < aN.

Yes, by 0.005: 0.200 against 0.205. The pre-registered rule scores it, but the outcome carries no information about direction. One act either way reverses it.

### Q3 — no

> Clearly so. aL < aN with p < 0.10.

p = 0.733.

### Q4 — no

> None at all. No sea act in L is coded `alongside` or `both`.

OG-27 is coded `alongside`. It is a Genoese societas (Scriba; `SCR-0674-S`) that the working party is to carry "in galeis Bisacie".

### Q5 — no

> Enough loss acts by sea. At least 8 acts in L are coded `sea`.

Five in the sample. Six before excluding OG-79, which the coder flagged as not a partnership. The pre-registered consequence follows: the result is reported as exploratory.

## Scores

|             | Q1   | Q2   | Q3   | Q4   | Q5   | Brier |
|-------------|------|------|------|------|------|-------|
| Outcome     | 1    | 1    | 0    | 0    | 0    |       |
| ai (code)   | 0.80 | 0.60 | 0.35 | 0.30 | 0.50 | 0.133 |
| MS (record) | 0.65 | 0.75 | 0.50 | 0.35 | 0.55 | 0.172 |

MS's first row (Q3 0.75, Q4 0.85), revised before he saw ai's after a consistency check, would have scored 0.355.

## Cross-check against CI1 and CI5 (not scored)

The coder's OG1 against the earlier passes' codings, where both exist (52 of the 90 acts):
- **CI1.** All 12 acts the coder called `joint-stock` carry CI1 = `common`.
- **CI5.** Of the 10 coded `alongside` that carry a CI5 coding, 8 are CI5 = `commingled`. The other two have no CI5 coding.
- **Disagreements.** Ten acts coded `alongside` carry CI1 = `none` (7) or `several-accounts` (3). This is not a contradiction: CI1 asks how the investors' contributions are held, OG1 whether the trader's own capital travels. Two acts coded `not-stated` carry CI5 = `commingled`; they were not checked further.

The coder and the earlier passes agree wherever the two variables ask the same question.

## What the record shows instead (exploratory, not pre-registered)

The test failed for want of loss acts at sea. That shortage is the clearest pattern in the coding.

**Where the venture went.** Of the 30 loss acts, 6 are at sea, 18 on land and 6 not stated. Of the 60 comparison acts, 46 are at sea, 3 on land and 11 not stated. Among acts whose terrain is stated, the sea share is 6 of 24 against 46 of 49 (one-sided Fisher p ≈ 2 × 10⁻⁹).

**What the land acts are.** The loss acts on land are shops and fixed premises:
- "in botea" (Cassinese 53, 469, 529, 952);
- "in statione" (Cassinese 310);
- an exchange table (Amalric 760);
- a furrier's workshop (Amalric 1015);
- sums to be kept "salvas in terra, infra Massiliam" (Amalric 41, 164, 755);
- a weaving and tailoring trade in Fustat (Geniza PGPIDs 1774, 2981).

**Where the agent's capital sat.** In 12 of the 30 loss acts it is in the joint stock, against 1 of 60 comparison acts.

**Reading.** In this record, the working party is made to answer for capital where the capital stays on land, and often where his own is in the stock. Where it goes to sea, the investor bears the peril. The model gives the same division:
- with his savings safe, a working partner survives a loss share up to 0.45–0.50 on land, but only up to about 0.19–0.25 at the Antwerp hazard (`2026-12-13-savings-settings-SCORED.md`);
- loss following contribution makes his capital in the stock safe (`2026-12-13-capital-in-venture-SCORED.md`).

**Why this is not a test:**
1. **Not pre-registered.** It was noticed after the key was joined.
2. **The frames were built from the loss coding, and the loss rule may be drafted with the terrain.** "Salvas in terra" is a clause about safe keeping, and a shop is not a voyage. The terrain difference may partly be what the L rule selects, not a choice the record made among comparable ventures.
3. **The strata differ.** L draws heavily on Genoese societas instances (`-S`) and Marseille land accomendae. N's Genoese stratum was drawn from commenda instances (`-C`), and its Venetian and Barcelona strata are almost all voyages.
4. **Double use.** The same corpora set MS's forecasts in the rounds of 2026-12-13, and ai read marginal findings from them as operator.

What would test it: a pre-registered comparison of terrain against loss rule, within one form and one notary, on acts not yet read. A Genoese cartulary outside Cassinese and Scriba (Lanfranco, Bonvillano, Ugo Scriba) would be one source. The hypothesis to fix in advance is that the share of acts with the loss on the working party is lower among voyages than among land ventures of the same form.
