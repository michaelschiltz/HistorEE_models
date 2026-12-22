# Predictions: a second start for the ruined traveller, 2026-12-23

Written before any life has been run with `src/second_start.jl`. **This file is committed and pushed, so that the research-ledger anchors it, before `scripts/second_start.jl` exists.** The rule, its tests and this file with ai's probabilities were committed together in `8a67af3`; MS's probabilities were added in the next commit. It is not edited after that. The scoring goes in `2026-12-23-second-start-SCORED.md`.

*ai* (claude-opus-5-6) forecasts from the code, and MS from the record brief given in conversation on 2026-12-23. ai's probabilities were written in before MS gave his, and MS was asked not to read them first.

## Why this round

In the nine analyses so far, a traveller who loses his goods is out for good, and one investor sends everything with one man. In Giovanni Scriba's cartulary neither holds. Guglielmo Vento financed two partners who had fallen into debt and sent them out again (1160), and one of them was still his partner four years later. Guglielmo Scarsaria had his money with some nine men (1162). This round asks what a second start does for the traveller, and what it costs the investor. It is not a test against deeds.

## The contract and the three cases

The *societas* of Scriba, as `societas()` in `src/second_start.jl`: the investor puts in two thirds and the traveller one third, profit is halved, and each bears the loss on his own money. What the investor sends beyond two thirds goes at a quarter, and the quarter is profit of the partnership (CLXXXI, DCCXXI).

| Case | When a man is wiped out | Basis |
|---|---|---|
| Dropped | he is out, and a new man with a first share of his own takes his place | the rule until now |
| Lent his share | the investor lends him his share again, without interest, for as long as it takes; the debt survives a wreck | Vento, 1160 (DCCXIX–DCCXXI) |
| Carries for a quarter | he carries the investor's money for a quarter of the profit until he owns his first share again | Ansaldo Baialardo, 1156 |

"Wiped out" means that less than a tenth of his first share is left. The loan is never more than half of what the investor then has for one man.

## Settings

| Setting | Main case | Also run |
|---|---|---|
| Men per investor, `n` | 5 | 1, 2, 10 |
| Men per ship | 1 | 2 (not for `n` = 1) |
| Investor's money over the man's first share, `size` | 2 | 3, 7 |
| Wreck, λ per voyage | 0.03 | 0.01, 0.05 |
| Saved from a wreck | 0 | 0.5 |
| Expected yearly growth after wrecks | 0.05 | 0.10 |
| σ | 0.20 | 0.15, 0.30 |
| Share of his gains a traveller spends, `living` | 0.5 | 0 |

- One voyage a year, 25 voyages. ρ = 0.1, `a_trades = false`, `nv = 1`. The drift is raised to offset the wrecks, as in run A of the ninth analysis.
- M = 10,000 lives, seed 20261223, one generator per life, so that the three cases meet the same luck.
- If the investor is ruined, his men trade on alone, and nobody is funded again.
- Basis for the values: `size` 2 is the contract, and Vento in 1160 had £185 behind two men who put in £57. Scarsaria's placings spread his risk about as well as five equal ones. `living` = 0.5 is **fitted**: with it a stake grows by 3.5% a year (growth 0.05) or 7.7% (0.10), wrecks left out, against 3 to 7% for 21 travellers followed in Scriba.

## Measures

A man's **net money** is what he owns less what he owes.

- **Back on his feet:** ten voyages after he was first wiped out, his net money is at least half his first share. The viscount is the basis: last seen with £21½ of his own in trade, 64% of his first £33⅓. Counted over the first men wiped out at voyage 15 or earlier while the investor was in business.
- **Under water:** at the same moment he owes more than he owns.
- **At the end:** the share of all first men whose net money after 25 voyages is at least half their first share. A dropped man counts as having nothing.
- **The investor:** his final money, whether he is still in business, and what is still owed to him.
- Standard errors allow for men of one house sharing a life. Output: `reference/second_start.csv`.

## What has already been seen

- The rule's own arithmetic, in `test/second_start.jl`. Its tests print passes and failures, never how many survive.
- **By arithmetic, so not asked:** at λ = 0.03, 47 men in 100 go 25 voyages without a wreck, so at least 53 in 100 are wiped out at some point in every case. For the same reason an investor with a single man, sending everything, is himself ruined in at least 53 lives in 100. With five ships he loses all at once in about 2 voyages in 100 million.
- One-voyage calculations, made to fit `living` and while drafting.
- **ai's probabilities rest on hand estimates** built from the average result and spread of one voyage. No life was run for them.
- The questions differ from those in the draft shown to MS on 2026-12-23. That draft measured recovery by a full first share free of debt. The viscount himself would have failed that measure, so it was replaced before any run.

## Predictions

All with five men, one to a ship, λ = 0.03, nothing saved, growth 0.05, σ = 0.20, `living` 0.5, and `size` 2 unless stated.

**Q1. The loan puts at least one man in four back on his feet** (historical: Vento's two men). Among men lent their share, the share back on their feet after ten voyages is at least 0.25.

**Q2. More of them are under water than back on their feet** (historical: the same). Among men lent their share, the share under water after ten voyages is larger than the share back on their feet.

**Q3. With more of the investor's money behind him, carrying for a quarter works better than the loan** (historical: Baialardo's start against Vento's loans). At `size` 3, the share back on their feet is higher for men who carry for a quarter than for men lent their share.

**Q4. The investor who lends again does not grow poor by it** (historical: Vento, still investing in 1164). After 25 voyages he has at least the money he began with in at least half of his lives.

**Q5. Lending again is cheap for the investor** (**model-only**: the record does not show an investor who dropped his men). His median final money is at least 0.8 of that of the investor who takes a new man each time.

**Q6. With a second start, most men come through** (historical in part: 21 travellers followed in Scriba, all of them survivors of the record). At the end, the share of all first men with at least half their first share is above 0.5 in the case "lent his share".

## Probabilities

| | Q1 | Q2 | Q3 | Q4 | Q5 | Q6 |
|---|---|---|---|---|---|---|
| ai (code) | 0.42 | 0.93 | 0.50 | 0.82 | 0.75 | 0.85 |
| MS (record) | 0.50 | 0.65 | 0.70 | 0.60 | — | 0.55 |

MS skipped Q5, which is model-only, as he was told he could. The two forecasters are compared on the other five; ai's score is also given over all six.

## Declarations

- **Evidence used to set values.** Everything here comes from Giovanni Scriba, vols. I–II, and MS forecasts from the same record. None of it can later test the model. `METHOD-comparing-accounts.md` already excludes Scriba.
- **Two men, one investor.** The loan rests on the viscount and Baldo Pulpo. That the money borrowed on 17 August 1160 was the share they put in on the 18th is an inference from dates and sums.
- **The deeds of 1160 set a term of about a year and a penalty of double.** The model lets the debt run without either, and without interest. That favours the traveller.
- **All travellers are equally able, and a new man with money is always at hand.** Both make dropping a man look cheaper than it was.
- **The record hides ruin.** A man who lost everything signs no second partnership.

## Not tested here

- Why Vento did it: kinship, habit and the hope of recovering an old debt would look the same.
- Whether a second start was usual.
- The sea loan with a second start. That is a later round.
