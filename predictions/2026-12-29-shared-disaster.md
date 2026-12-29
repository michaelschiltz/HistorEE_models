# Predictions: a rare disaster that strikes every ship at once, 2026-12-29

Written before any life has been run with `src/shared_disaster.jl`. **This file is committed and pushed, so that the research-ledger anchors it, before `scripts/shared_disaster.jl` exists.** The rule, its tests and this file with ai's probabilities are committed together; MS's probabilities are added in the next commit. It is not edited after that. The scoring goes in `2026-12-29-shared-disaster-SCORED.md`.

*ai* (claude-opus-5-6) forecasts from the code, and MS from the record brief given in conversation on 2026-12-29. ai's probabilities were written in before MS gave his, and MS was asked not to open this file first.

## Why this round

In every analysis so far ships are lost independently of each other, so an investor with five ships is all but safe. The README lists this as a known limit. The record shows two different things. Ships that merely sail in the same year are weakly linked: a correlation of 0.027 at Burgos (`reference/burgos_loss_rates.csv`). Ships caught by one event go together: in February 1574 the whole Castilian wool fleet was taken at Middelburg, and 147 underwriters were ruined (Casado Alonso 2021, 337–338). This round asks what such an event does to an investor who spreads his money, and which of the remedies found in the record help him. It is not a test against deeds.

## The investor and his exposure

He puts equal sums on several ships each year. He takes three quarters of the profit and bears the whole of any loss, as in the *commenda* of Scriba and the three-to-one *comanda* of Barcelona. Each ship has the same chance of being lost in every case. Only the way in which losses fall together differs: a part `s` of a ship's danger comes from a disaster that strikes the place where it sails.

| Case | What differs | Basis |
|---|---|---|
| Separate | no shared disaster | the rule until now; the Mexican merchants of 1774 (Baskes 2013) |
| Shared | one place; the disaster takes every ship | Middelburg, 1574 |
| A third at home | the same, a third of his money kept out of trade each year | Bava Metzia 42a; *Qābus-nāma* |
| Two places | half the ships in each, with separate disasters | Genesis 32:8–9; Shimai Sōshitsu, 1610, art. 4 |
| Both | two places and a third at home | Shimai, art. 4 (he holds back about half) |
| Half reach | the disaster comes twice as often and takes each ship with an even chance | Brazil fleet, 1647–48: about half taken; raided caravans (Lydon 2009, 405–407) |
| Convoy | a ship is half as likely to be lost, but every loss takes the whole fleet; no charge | compulsory convoys from Castile, 1568; Brazil, 1649 |

## Settings

| Setting | Main case | Also run |
|---|---|---|
| Ships | 6 | 12 |
| Loss of a ship, λ a year | 0.03 | 0.01, 0.05, 0.08 |
| Part of the danger that is shared, `s` | one third | 0, one thirtieth, one tenth, all |
| Expected yearly growth of a venture after losses, separate case | 0.05 | 0.10 |
| σ | 0.20 | 0.15, 0.30 |
| Kept at home | 0 or one third | one quarter, one half |
| Places | 1 or 2 | 3 |
| Reach | 1 or one half | none |
| Convoy: what is left of the danger | one half | one quarter, three quarters |

- **`s` = one third is chosen, not measured.** One thirtieth is about what the correlation at Burgos would mean if every insured ship shared one disaster. Within a single fleet the part must be larger, and nobody has measured it. Window B of the Burgos judgments, once scored, may.
- One year is one round of voyages; 25 years. A lost ship brings back nothing. Money at home earns nothing. Below a tenth of his first fortune he is out of business and keeps what is left.
- M = 40,000 lives, seed 20261229, one generator per life, the same draws for all cases with the same number of ships.
- In convoy the drift is that of the separate case, so the losses avoided are the investor's gain.

## Measures

- **Loses more than half:** after 25 years he has less than half of what he began with.
- **Keeps his fortune:** after 25 years he has at least what he began with.
- **The middle investor:** the median final money.
- **The best reserve:** over one life of 1,000,000 years without a floor, the share kept at home, in steps of 5%, at which the fortune grows fastest. This is the time average, not the average over many investors.
- Output: `reference/shared_disaster.csv`.

## What has already been seen

- The tests in `test/shared_disaster.jl`. They work with settled outcomes and with the rate at which ships are lost, never with what becomes of an investor.
- **By arithmetic, so not asked.** In the shared case the disaster comes at least once in 22 lives of 100 and ruins the man who has everything at sea, however many ships he has. At `s` one tenth it is 7 in 100, at one thirtieth 2, and if all the danger is shared 53. In convoy it is 31. Lost separately, all six ships go in the same year about once in 1.5 billion years.
- **ai worked out rough values for every question** from the average and spread of one year, a bell curve for the logarithm, and a count of disasters. No life was run. The rough values: loses more than half, 0.11 with a third at home, 0.08 with two places, 0.02 with both, 0.12 at half reach, 0.22 shared; keeps his fortune, 0.69 in convoy and 0.76 separate; middle investor, 1.58 shared and 1.43 separate; best reserve 40%. So ai's row tests that approximation as much as its judgement of the model.
- The loss rates of Burgos, the sources in the project document `joint-losses-sources-2026-12-29`, and the transcriptions of CM 35. No ship in them has been coded.

## Predictions

All with six ships, λ = 0.03, `s` one third, growth 0.05, σ = 0.20.

**Q1. Two places protect better than a third at home** (historical: Jacob's two camps and Shimai against the Talmud's third in hand). Fewer investors lose more than half with everything at sea in two places than with two thirds at sea in one place.

**Q2. The best reserve is at least a quarter** (historical: the third of Bava Metzia, the third of the *Qābus-nāma*, the quarter of the *Sigālovāda*, Shimai's half). In the shared case the fortune grows fastest over the very long life with at least 25% kept at home.

**Q3. Convoy keeps more fortunes whole than sailing separately** (historical: the convoys of 1568 and 1649). With everything at sea, more investors keep their fortune in convoy than in the separate case.

**Q4. A disaster that takes about half the ships is at most half as dangerous as one that takes them all** (historical: raided caravans and the Brazil fleet against Middelburg). The share of investors who lose more than half is, at half reach, at most half of what it is in the shared case.

**Q5. The middle investor sees nothing of it** (**model-only**: no record compares the two worlds). The median final money in the shared case is at least that in the separate case.

**Q6. Both remedies together make him nearly safe** (historical: Shimai, art. 4). With two places and a third at home, fewer than 1 investor in 20 loses more than half.

## Probabilities

| | Q1 | Q2 | Q3 | Q4 | Q5 | Q6 |
|---|---|---|---|---|---|---|
| ai (code) | 0.87 | 0.92 | 0.06 | 0.36 | 0.91 | 0.92 |
| MS (record) | 0.50 | 0.70 | 0.65 | 0.65 | 0.50 | 0.80 |

MS answered all six, Q5 included, though he was told he could skip it as model-only. The two forecasters are compared on the other five; scores over all six are also given.

**MS's doubt on Q4, stated after he had seen ai's row; his 0.65 is unchanged.** He found it hard to judge, because two things pull against each other: disasters come twice as often, which he takes to mean more variability and so more peril, while each one takes only about half.

## Declarations

- **Evidence used.** The rules of reserve and the cases named above suggested the questions, and MS forecasts from the same record. None of it can later test the model.
- **The rules of reserve were not written for this.** The *Qābus-nāma* sets its share aside for old age and heirs. The Talmud's other thirds are land and merchandise, so only one third is in trade, not two.
- **How much a convoy saved is not known here.** One half is assumed, and Q3 depends on it.
- **The investor never spends and never learns.** He goes on as before after a disaster.
- **An event hits prices and credit too.** The model has only the loss of ships.

## Not tested here

- What the disaster does to the working partners.
- A pool of many investors, compulsory or not, which is where the record points after 1568 and 1649.
- Whether merchants saw the danger.
