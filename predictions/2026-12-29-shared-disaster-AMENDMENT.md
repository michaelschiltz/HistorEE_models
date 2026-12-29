# Amendment to the shared-disaster predictions, 2026-12-29

To `2026-12-29-shared-disaster.md` (`177db84`, `6b80127`), which is not edited. Written **before `scripts/shared_disaster.jl` exists and before any life has been run**. The six questions, both rows of probabilities and the scoring stay as they are.

Drafted by ai (claude-opus-5-6) after a question from MS: is Q4 not also a matter of the average over many investors (ensemble average) against the average over one long life (time average)?

## Why

It is, and the first file does not measure the first of the two. Every ship has the same chance of being lost in the separate, shared, two-place and half-reach cases. So the average over all investors is the same in each: by formula 1.62 after 25 years at the main setting with everything at sea, leaving aside the rule that a man below a tenth stops. Whatever separates these cases is invisible in that average.

## Added measures, reported and not scored

1. **The average investor:** the mean final money over all lives, beside the median, for every case.
2. **The long-run rate of growth** for all cases, not only the shared one, on the same steps of 5% kept at home and over the same very long life.

## What is already known, by formula

- In the shared case 78 lives in 100 meet no disaster. Those investors end with 2.07 on average, and the others lose everything: 0.78 × 2.07 = 1.62.
- With everything at sea, one year in which every ship is lost ends the growth for good, so the long-run rate is minus infinity in every case where that can happen. It can be compared between cases only with something kept at home.
- With a third at home, one total disaster costs the long-run rate more than two that take exactly half the ships: ln 3 = 1.10 against 2 ln 1.5 = 0.81. The model's half-reach disaster takes half on average, not exactly half.
