# Predictions: ships lost together in the Burgos judgments, 2026-12-29

Written before any page of the source has been opened. **This file is committed and pushed, so that the research-ledger anchors it, before the PDF is opened and before any script exists.** It is not edited after that. The scoring goes in `2026-12-29-burgos-shared-losses-SCORED.md`.

*ai* (claude-opus-5-6) and MS both forecast from the published record. ai's probabilities were written in before MS gave his, and MS was asked not to read them first.

## Why this round

The models give every venture its own chance of being lost. Ships, however, were also lost together: one storm, one squadron, one port closed. If shared losses matter, spreading protects less than the models say, and the claim that the investor can bear the peril because he can spread it needs a limit. The core would then need a rare common event on top of each venture's own hazard. This round asks how often losses were shared, and how large the shared ones were.

It is a **measurement**, the eleventh pre-registered analysis. It does not test the survival account against a rival, so `METHOD-comparing-accounts.md` does not govern the scoring, though its rules on silence and on the voyage as unit are kept.

## The source

*Libros de sentencias, desembolsos y averías del Prior y Cónsules*, 18 November 1561 to 26 September 1597. Archivo de la Diputación Provincial de Burgos, Consulado del Mar, CM 35, 174 folios. One PDF, `ADPBU-CM-035.pdf`, from the archive's catalogue: 58,116,689 bytes, 166 landscape images, SHA-256 `1cfb71729311bdc22a5ed10aeb7eb23874a697488dc1ea8872722db23e7fbaab`. If each image is one opening, 174 folios would need about 175, so some leaves may be blank, missing or not photographed. Casado Alonso (2021, 43, 146, 348–349) counts 3,023 judgments and says that each gives a very brief summary of the policy, the route and the loss.

## What is read

| Part | Consular years | Judgments (Casado Alonso, cuadro 50) |
|---|---|---|
| Pilot, not scored | the first 20 entries of 1561/62 | 20 |
| Window A | 1565/66 and 1566/67 | 115 + 181 = 296 |
| Window B | 1571/72 and 1572/73 | 202 + 402 = 604 |

Each window is read whole, because related judgments may stand far apart. A lies before the revolt at sea in the Low Countries, B in its first years. A judgment belongs to the year under which the book enters it. The seizure of the wool fleet in February 1574 is left out: it is already known.

**The pilot decides whether to go on.** ai transcribes the 20 entries, and a second reader who knows the hand checks them against the images. The round goes ahead if ship or master, and the sum, are read correctly in at least 16 of 20. If not, it stops until a competent reader is found, and nothing is scored. If the pilot shows that the entries lack a field used below, the coding rules may be adapted before window A is opened. The change is committed first, and the questions stay as they are. If a window has leaves missing, that is reported and the rest is scored.

## The coding

- **The unit is one ship on one voyage.** Judgments with the same ship or master, the same route and no sign of a second voyage are one unit. Several policies on one ship are usual (Casado Alonso 2021, 148).
- **Cause**, as stated: capture or seizure; storm or wreck; other damage; not stated.
- **Total or partial loss**, as stated.
- **Same event.** Two ships belong to one event if either holds:
  1. the book says so: taken together, the same fleet, the same storm, or named in one judgment as lost together;
  2. the same cause at the same named place, with loss dates at most 7 days apart.
- Cases that meet neither rule but look related are listed as doubtful. They count as separate in the main reading and as joined in the second.
- **Classed ships** are those whose entry states a cause and also a place or date of loss. Q3 to Q6 use classed ships only. A window with fewer than 30 of them is not scored on these questions.
- **Lost alone** means that no other ship in the window belongs to the same event.
- Coding is by ship, from transcriptions, before any count is made. The coded file goes to HistorEE_codebooks and the script reads it from there.

## What has already been seen

- **Cuadros 17, 49 and 50 of Casado Alonso 2021**: judgments, payments and sums insured by year. Payments come to about 8% of sums insured in 1565–77, 4.7% to 9.6% a year in 1565–67, 7.0% and 15.4% in 1572 and 1573. They imply a weak link within a year, about 0.02. His cuadro 49 misprints the payments and is not used.
- **He says** that 1572–73 stands out for war and piracy (147, 350), and that partial loss was the commonest claim (82).
- **One event in window B is known in part.** On 12 July 1572 a risk on 16 hulks was reinsured at 80% on news that they were held at Flushing (85 n. 149). How it ended is not stated.
- **The wool fleet at Middelburg, 1574**: 147 insurers ruined, 83 claimants (338).
- **Elsewhere:** Geniza letters with 3 of 4, 3 and 2 of 14 ships lost together (Gil 2008, 268–270); Mexican merchants of 1774 who thought two losses rarer than one (Baskes 2013); 249 ships taken in 1647–48 (Costa and Albuquerque 2025).
- All of this is in the project note `joint-losses-sources-2026-12-29.md`. From the PDF only the file name, size, page count and image dimensions have been seen.

## Predictions

**Q1. The judgments say what happened.** In windows A and B together, at least half of the judgments state a cause.

**Q2. A lost ship usually brought more than one claim.** In A and B together there are at least two judgments for every ship.

**Q3. In quieter years most ships were lost alone.** In window A at least three in four classed ships were lost alone.

**Q4. In the bad years one event stands out.** In window B a single event accounts for at least one in ten classed ships.

**Q5. Men, not weather, caused the largest shared loss.** The event with the most ships, over both windows, is a capture or seizure. If two events tie, it counts as yes only if both are.

**Q6. More ships were lost in company in the bad years.** The share of classed ships not lost alone is higher in B than in A.

**Q7. A storm took at least three insured ships.** In either window, some event caused by storm or wreck has three ships or more. All ships with a stated cause count here, classed or not.

## Probabilities

| | Q1 | Q2 | Q3 | Q4 | Q5 | Q6 | Q7 |
|---|---|---|---|---|---|---|---|
| ai | 0.62 | 0.50 | 0.72 | 0.45 | 0.88 | 0.84 | 0.55 |
| MS | 0.85 | 0.55 | 0.50 | 0.75 | 0.75 | 0.75 | 0.40 |

**MS revised Q4, Q5 and Q6 before the commit and before seeing ai's numbers.** He first gave 0.60, 0.50 and 0.60, not knowing whether there was war at sea in these years. ai's brief had left that out, although it is in the published record listed above. Told of it, he gave 0.75 for all three. The revised figures are scored.

If a question cannot be scored under the rules above, it is reported as such and left out of both forecasters' scores.

## Declarations

- **Every item is historical.** None is a counterfactual of the model.
- **Losses only.** The book shows ships that were lost or damaged, not those that arrived. It gives the shape of the losses, not the yearly chance of one. The chance needs the policy registers, which are a later round.
- **Claims, not losses.** Losses that were settled without a judgment are missing (349 n. 16), as are ships insured elsewhere. A shared event looks smaller here than it was.
- **The windows were chosen with the yearly totals known.** B was taken because it was bad. Q6 therefore says something about these years, not about war in general.
- **These judgments will set values in the model.** They cannot later test it.
- **Four years cannot show how often such events strike** (MS's point). War is a rare and heavy event, and one of them can settle Q4, Q5 and Q6 at once. The results describe these years, and the seven answers are not seven independent pieces of evidence.
- **Reading is a source of error.** Doubtful readings are marked, and the counts are given with and without them.

## Not tested here

- Whether insurers or merchants with many ventures were ruined by shared events.
- How a common event changes the model's results. That is the next round, with its own predictions.
- Land trade.
