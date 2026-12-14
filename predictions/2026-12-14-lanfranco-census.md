# Predictions: who bears the loss in Lanfranco's partnerships, a blind census, 2026-12-14

The replication proposed in `2026-12-14-own-goods-record-test-SCORED.md`. The first test against the record was exploratory because only five acts with the loss on the agent were voyages. Its clearest pattern, noticed after the key was joined, was that such acts sit on land. This round tests that pattern, and three things that separate the readings of it, on a corpus no HistorEE pass has read.

**This file is committed and pushed before the operator brief, the bundle or the coding chat exists.** It is not edited after that commit. The scoring goes in `2026-12-14-lanfranco-census-SCORED.md`.

ai (claude-opus-5-5) forecasts from the code, and MS from the record. ai's probabilities were written in before MS gave his.

## The corpus

Krueger & Reynolds, *Lanfranco (1202–1226)*, Notai liguri VI, Genova 1951–1953 (Zotero 7QVXYALL): tomi I–II, acts 1–1799. One Genoese notary. The Italian regests name about 300 accomendationes and 16 societates. Only structure has been read (`claude/replication-holdings-check-2026-12-14.md`).

## What the model predicts, and the readings

From the rounds of 2026-12-13:
- with his savings safe, a labour-only partner survives a loss share up to 0.45–0.50 on land, but only up to about 0.19–0.25 at the Antwerp hazard;
- loss following contribution makes his capital in the joint stock safe at sea;
- goods of his own aboard and a share of loss are survivable apart and lethal together.

**The survival reading** (`myfoamrepo`, "Where the working partner bears the loss the venture stays on land"): formularies that put sea peril on capital-poor agents did not last. It predicts:
- loss on the agent rarer at sea than on land;
- almost never on a labour-only agent at sea;
- at sea, more often where he has capital in the stock.

**The rival readings:**
- **Genre.** The promissory form was chosen for enforcement. It predicts no terrain or capital pattern beyond where the form is used.
- **Fault.** Liability follows control. It predicts no capital gradient, and that outside losses of any size are excused.

**The size of loss.** Whether a peril clause treats total loss and partial loss differently is the time-average signature. The fault reading has no use for the distinction.

## The coding

A blind chat codes every act it finds to be a partnership (commenda, societas or a mixed form) in tomi I–II. It does not see this file, the hypotheses or any earlier coding. It codes, with quote and locator:

- **LN1, who bears the loss of the capital entrusted to the trading party:** `investor | agent | shared | not-stated | .IL`.
  - `agent`: the act obliges him to restore the capital whatever befalls it, for instance an unconditional promise to repay, or *salvum in terra*.
  - `shared`: loss divided between the parties, pro rata or in fixed shares.
- **PC, whether the act treats total loss and partial loss or damage differently:** `yes | no | no-clause`.
- **PCT and PCP, where PC = `yes`: who bears total loss, and who bears partial loss or damage:** each `investor | agent | shared | not-stated`.
- **OG1, the trading party's own capital:** `joint-stock | alongside | both | none-carried | not-stated | .IL`, as defined in the first test (`HistorEE_codebooks/records/BUNDLE-README-own-goods-2026-12-14.md`).
- **OG2, terrain:** `sea | land | not-stated`, as in the first test.
- **Flags:** `not-a-partnership`, `duplicate` and the rest as in the first test.

The operator brief uses these definitions verbatim.

## The analysis, fixed here

`scripts/lanfranco_census.jl`, written after the coding is frozen. It reads the coder's instance file and nothing else.

- **Sample.** Every coded act, except those flagged `not-a-partnership`. Duplicates count once. An act coded `.IL` on a variable drops out of the tests using that variable.
- **The loss on the agent (A).** LN1 ∈ {`agent`, `shared`}.
- **Contributes.** OG1 ∈ {`joint-stock`, `both`}. **Labour-only.** OG1 ∉ {`joint-stock`, `both`}.
- **Alongside.** OG1 ∈ {`alongside`, `both`}.
- **Tests.** One-sided Fisher exact tests.
- **Counts each question needs.** Below them the question is not scored and the result is reported as exploratory. Fixed before any count is known.

## Predictions

**Q1. Enough acts put loss on the agent.** At least 15 acts in the sample have A. (Scored always.)

**Q2. Less often at sea.** The share of acts with A is lower among `sea` acts than among `land` acts. (Scored if there are at least 20 sea and 20 land acts.)

**Q3. Clearly so.** As Q2, with p < 0.05. (Same condition.)

**Q4. Almost never on a labour-only agent at sea.** Among `sea` acts with a labour-only agent, fewer than 1 in 20 have A. (Scored if there are at least 20 such acts.)

**Q5. At sea, more often where he contributes.** Among `sea` acts, the share with A is higher where the agent contributes than where he is labour-only. (Scored if there are at least 5 sea acts where he contributes.)

**Q6. Total and partial loss told apart.** At least one act is coded PC = `yes`. (Scored always.)

**Q7. Goods alongside avoided where he bears loss at sea.** Among `sea` acts, the share alongside is lower where A than where not A. This is the first test's question. (Scored if there are at least 8 sea acts with A.)

**Q8. Where total and partial loss are told apart, total loss stays off the agent.** In every act coded PC = `yes`, PCT = `investor`. (Scored if at least one act is coded PC = `yes`. Added on 2026-12-14, before the commit, after ai pointed out that Q6 scores the distinction whatever its direction; the time-average signature is the direction.)

## Probabilities

| | Q1 | Q2 | Q3 | Q4 | Q5 | Q6 | Q7 | Q8 |
|---|---|---|---|---|---|---|---|---|
| ai (code) | 0.60 | 0.75 | 0.50 | 0.60 | 0.65 | 0.35 | 0.50 | 0.70 |
| MS (record) | 0.70 | 0.85 | 0.65 | 0.50 | 0.50 | 0.80 | 0.65 | 0.75 |

Q8 was added after MS had given Q1–Q7, and after ai's Q1–Q7 had been shown to him; ai's Q8 was written before MS gave his.

**ai's row is not blind to the record.** It was written after the first test, whose exploratory finding (loss on the agent on land, 6 of 24 at sea) this round tests. It was also written after reading Balard 1973, pp. 37–41 and 51, on Caffa: the societas maris reserved for large sums and prominent families, and the land "accomendacio sive societas" read as disguised loans. ai has read nothing of Lanfranco beyond its structure.

## Declarations

- The same Genoese tradition (Giovanni Scriba, Cassinese) set MS's forecasts in earlier rounds and produced the first test's exploratory finding. This round is out of sample in its acts, not in its tradition.
- The coder is expected to be of the same model family as ai. It is blind to the hypotheses, the readings and the first test.
- A question that is not scored is reported with its counts, as exploratory.

## Scoring

The scoring file quotes each prediction verbatim. It reports the counts behind every question, the p-values, the excluded acts with their reasons, and both Brier scores over the scored questions.
