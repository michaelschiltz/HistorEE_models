# Working on this repo

Simulation models for HistorEE, and the forecasts that are scored against them. These rules govern any assistant work here, whichever agent or model does it. They gather what `README.md`, `predictions/METHOD-comparing-accounts.md` and the predictions files already lay down. Where this file and one of those disagree, that file wins and the discrepancy should be reported.

## Before you read further

**A session that is coding blind for `HistorEE_codebooks`, or may be asked to, must not open this repository.** Its files state which contract forms ruin which partner, and that is the kind of prior a blind coder must not hold. Nothing from here goes into a blind bundle (`README.md`, "Relation to HistorEE_codebooks").

## The order of a round

1. **Predictions first.** Yes/no questions with a probability for each, the settings, and what has already been seen. *ai* writes its row before MS gives his, and MS is asked not to read it first.
2. **The seal.** The maintainer commits and pushes the predictions file. Do not write the analysis script, and do not open a source the round depends on, before that push.
3. **The run.** The script runs, and the scoring file says which run its figures come from.
4. **The scoring.** A separate `-SCORED.md` quotes every prediction, gives its outcome, both Brier scores and the misses.

- **A sealed file is not edited.** A rule that has to change goes into a dated amendment that says what was known when it was written.
- **What was seen does not count.** Declare it, and leave it out of the score.
- **Evidence is not used twice without notice.** Sources that set a value or informed a forecast cannot later serve as an independent test.
- **Scores stand.** A mistake found later is recorded as an erratum in the scoring file. A reading can be withdrawn; a score cannot. A miss may carry a footnote on what it does and does not show.
- **A test between rival accounts** follows `predictions/METHOD-comparing-accounts.md`.

## Code and reference files

- **`reference/` moves only on purpose.** A change that alters results commits the new files in the same commit, with the reason in the message. A change that should not alter results leaves them byte for byte as they were.
- **A new option in the core defaults to the old behaviour,** and draws nothing from the random stream unless it is chosen.
- **Fix every seed, and add decimals in a fixed order.** `sum` and `mean` on decimals can differ in the last digit between processors; `total` in `scripts/second_start.jl` is the pattern to follow.
- **Julia stays at the pinned version.** Moving it regenerates every reference file, in a commit of its own.
- **Standard library only** for the Julia code. `scripts/check_tables.py` is the one Python script, and no model depends on it.
- **Before handing over a change,** run the six files in `test/` and every script the change can reach, and say what was run and what it printed.

## Doctrine and evidence

- **A row of `doctrine/regions.csv` is active only if its source has been read on the page.** A study's summary or quotation is `secondary` and inactive.
- **Doctrine and practice stay apart.** A deed outside a doctrinal region is a norm–deed conflict, recorded and not resolved.
- **The coded record is read, not rewritten.** Scripts that read `HistorEE_codebooks/records/` refuse any file whose hash differs from the one they were written for.
- **Calibration data carry page locators,** and say whether the page was read.

## Saying what a result shows

- **Give the settings with the result.** A figure from a model round is a statement about the model at those settings, and says nothing about how many merchants were ruined.
- **A Brier score grades the forecaster.** It does not measure the model's fit to the sources.
- **Silence is not a no.** Count silent deeds and report them; a source that leaves things out cannot carry a negative answer.
- **Survival does not explain adoption.** That a rule keeps people solvent in the model does not show why anyone wrote it.
- **"Hazard" here is the statistician's hazard rate,** a yearly rate of loss. In `HistorEE_codebooks` and `HistorEE_vault` a hazard is a peril conceived as an event, set against a priceable risk. Say which is meant.

## Markdown tables

- **Pad every table to equal column widths.** `python3 scripts/check_tables.py` checks this, `--fix` does it, and CI runs the check. It needs `markdown-it-py`.
- **Align a predictions file before it is sealed.** Everything in `predictions/` except the method and the `-SCORED.md` files is excluded, because it is never re-aligned once committed. Before the first commit, run `python3 scripts/check_tables.py --fix --new-record predictions/<file>.md`; the script refuses a file that Git already tracks.
- **The script is a copy.** Change its logic in `HistorEE_codebooks` first.

## Git and records

- **Commits and pushes are the maintainer's.** Do not run `git` from a sandbox on his clone; it leaves `index.lock` files that block his client. Give the commit message in the chat.
- **Every push is publication,** and is anchored in the public research-ledger. A force push is refused by `.githooks/pre-push`.
- **Record each change in `CHANGELOG.md`,** and say there whether any reference file moves.

## Contributions from others

- **Work on a branch, open a pull request, and merge only after the maintainer's review.** CI must pass first. This is the rule of `HistorEE_codebooks` (`ONBOARDING.md` §7 there), ruled for this repository on 31 December 2026.
- **A predictions file is sealed by the maintainer's push, not by a pull request.** The research-ledger anchors pushes from his clone only, so propose the questions on a branch, and write no script until he has pushed them.
