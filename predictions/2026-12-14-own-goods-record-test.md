# Predictions: where the agent's own capital sits, tested against the record, 2026-12-14

This is the first round that tests HistorEE_models against the record rather than against itself. It is written before the coding chat of `HistorEE_codebooks/records/SELECTION-own-goods-2026-12-14.md` opens a source. **This file is committed and pushed before that chat starts.** It is not edited after that commit. The scoring goes in `2026-12-14-own-goods-record-test-SCORED.md`.

ai (claude-opus-5-5) forecasts from the code, and MS from the record. ai's probabilities were written in before MS gave his.

## What the model predicts, and why

From the fifth and sixth rounds (`same-ship`, `capital-in-venture`), at the Antwerp hazard:
- goods of the agent's own aboard the comanda's ship cost a loss-free agent nothing;
- a share of the investor's loss alone is survivable at small shares;
- **the two together are lethal at any share.**

If practices that held were survivable, then **acts that put a share of the investor's loss on the agent should rarely also show the agent's own goods travelling alongside the commended capital, compared with acts in which the investor bears the peril.** The model makes no comparable prediction about the agent's capital in the joint stock: under a loss share proportional to profit it neither helps nor harms, so that cell is described, not tested.

## The data

The blind coding of 91 acts (`_blind-own-goods-2026-12-14`):
- **Frame L (31):** acts in which the agent bears loss on the investor's capital.
- **Comparison N (60):** a stratified random sample of acts in which the investor bears the peril.

The coder assigns OG1 (the trading party's own capital: `joint-stock | alongside | both | none-carried | not-stated | .IL`) and OG2 (terrain: `sea | land | not-stated`), without the hypothesis or the group labels. The groups come from the existing loss coding and are joined to the coding afterwards by the key held in `HistorEE_codebooks/proposed-of/`.

## The analysis, fixed here

`scripts/own_goods_test.jl`, written after the coding is frozen. It reads the coder's `INSTANCES-own-goods-2026-12-14.csv` and the key, and nothing else.

- **Sample.** Acts coded OG2 = `sea`, in both groups. Acts coded `land` or `not-stated` are excluded. Acts flagged `not-a-partnership` by the coder are excluded too, and reported.
- **Exposure.** "Alongside" means OG1 ∈ {`alongside`, `both`}. `.IL` acts are excluded and reported.
- **Statistics.**
  - aL = the share alongside among sea acts in L;
  - aN = the same share in N;
  - p = a one-sided Fisher exact test of aL < aN.
- **Power condition.** If aN < 0.15, the test is declared uninformative and Q2–Q4 are not scored. Q1 is scored either way.
- **Empty loss group.** If no act in L is coded `sea`, aL is undefined and Q2–Q4 are not scored.

## Predictions

**Q1. The comparison acts often carry the agent's own goods.** aN ≥ 0.15, so the test is informative.

**Q2. The direction.** aL < aN.

**Q3. Clearly so.** aL < aN with p < 0.10.

**Q4. None at all.** No sea act in L is coded `alongside` or `both`.

**Q5. Enough loss acts by sea.** At least 8 acts in L are coded `sea`.

## Probabilities

| | Q1 | Q2 | Q3 | Q4 | Q5 |
|---|---|---|---|---|---|
| ai (code) | 0.80 | 0.60 | 0.35 | 0.30 | 0.50 |
| MS (record) | 0.65 | 0.75 | 0.50 | 0.35 | 0.55 |

**ai's row is not blind to the record.** As operator, ai read marginal findings on commingling in two of the corpora (`SELECTION-own-goods-2026-12-14.md`, §6). They bear on Q1, and somewhat on Q2. They were not passed to MS.

**MS's row was revised before he saw ai's.** He first gave Q1 0.65, Q2 0.75, Q3 0.75, Q4 0.85, Q5 0.55. ai pointed out that, when Q2–Q4 are scored, a yes to Q4 entails a yes to Q2 (zero is below any aN ≥ 0.15) and a yes to Q3 entails one to Q2, so neither can be more probable than Q2. Q2 and Q4 were restated in plain terms; MS kept Q2 at 0.75 and revised Q4 to 0.35 and Q3 to 0.50. The revised row is scored.

## Declarations

- The same corpora set MS's forecasts in the rounds of 2026-12-13. This round tests the model against the record, and MS's forecast here is a prior about the record, not an independent test.
- The coder is expected to be of the same model family as ai. It is blind to the hypothesis.
- If the frame yields fewer than 8 sea acts (Q5 fails), the result is reported as exploratory whatever Q1–Q4 show.

## Scoring

The scoring file quotes each prediction verbatim. It reports aL, aN, the counts, p, the excluded acts with their reasons, and both Brier scores. It also reports the cross-check of the coder against the existing `CI1`/`CI5` codings where both exist. The check is not scored.
