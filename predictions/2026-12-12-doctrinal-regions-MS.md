# MS's predictions for the doctrinal-regions analysis, 2026-12-12

Predictions by MS (Michael Schiltz) for the analysis specified in `2026-12-12-doctrinal-regions.md`. Elicited by ai (claude-opus-5-5) in chat on 2026-12-12, one question per prediction asking the probability that it holds; MS's answers are recorded below as he gave them. Committed before `scripts/doctrinal_regions.jl` exists.

## A note on the commit record

`2026-12-12-doctrinal-regions.md`, with predictions P1–P7, was committed in `6a5e24f`. That commit contains only the predictions file and carries, by mistake, the message of the preceding code commit `82e18c0` ("Add the general Contract, provisional doctrinal regions and their tests"). Both were pushed before this file was written. They are left as they are: rewriting published history would break the research-ledger's anchoring. The predictions file was not edited after its commit, so MS's predictions are filed here and not in the section it reserved for them.

## Probability that each prediction holds

Each question put to MS summarised the prediction as shown. The predictions themselves, in full, are in `2026-12-12-doctrinal-regions.md`.

| | Question put to MS | MS |
|---|---|---|
| P1 | In a commenda where the investor bears all losses, the profit share he needs to break even rises with venture risk and falls with diversification; with 4 ventures at σ = 0.3 it is below 60%. | 80% |
| P2 | If the working partner (starting with 0.2, labour only) bears losses in proportion to a 1/4 profit share, he survives the century in at least 90% of histories at low risk (σ ≤ 0.2) and at most 50% at high risk (σ ≥ 0.4). | 60% |
| P3 | Letting the working partner share losses lowers the profit share the investor needs to break even, at every risk level, by at least 5 points at σ = 0.3. | 50% |
| P4 | Under the ʿisqa defaults (single venture, σ = 0.3), the manager's survival ranks Maimonides (2/3 profit, 1/3 loss) above Halakhot Gedolot/Saʿadya (1/2, 1/3) above Rashi (2/3, 1/2). | 50% ("not sure, so I am going for 50% again") |
| P5 | Under the ʿisqa defaults, the investor does better under Rashi (he bears half the loss) than under Maimonides (two thirds), and loses wealth over time under both. | 30% |
| P6 | A zero-agent-loss contract survives high risk (σ ≥ 0.4) only if the investor takes at least 80%, while a contract where the agent shares losses pro rata to profit is viable at low risk (σ ≤ 0.2) but nowhere at high risk. | 80% |
| P7 | Roman law's leonine line is not a survival line: a partner who bears all losses survives under 5% at a zero profit share (void) and still under 10% at a 10% share (permitted). | 90% |

P1's question omitted one clause of the full prediction (that φA\* < 0.5 at σ = 0.2 with two ventures). MS's 80% is scored against the clauses the question put to him.

## MS's own prediction

> I expect that the doctrine is a better record of survivability than the individual deeds, especially where surviving evidence (recorded deeds, ...) is plentiful.

The doctrinal-regions analysis does not test this; it bears on a later analysis that runs the deeds. Its operational test is to be agreed before that analysis is run, and recorded in that analysis's own predictions file.

## Scoring

Scored in `2026-12-12-doctrinal-regions-SCORED.md`, alongside P1–P7: each probability against the outcome, with a Brier score over P1–P7.
