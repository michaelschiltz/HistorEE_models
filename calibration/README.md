# Calibration sources

`premium_sources.csv` collects what the sources say about the price and frequency of losses at sea, before any calibrated run of the models. It is data, not a result: no model reads it yet. The calibration that will use it, and the predictions it will test, are to be committed in `predictions/` first.

One row per observation or summary statistic. Columns:

- `id`, `source`, `zotero` (item key), `locator` (printed page, with the PDF page in brackets), `page_read` (whether the figure was read on the page in this session).
- `period`, `place`, `object`.
- `kind`: `cargo_voyage` (premium for one voyage of goods); `hull_time` (premium for a ship insured for a period); `sea_loan` (bottomry premium, interest and risk together); `conditional` (a price set on bad news); `underwriter_result` (claims against premiums); `shipwreck_frequency`; `recovery`; `partial_damage`; `land`; `excluded`.
- `n`, `low`, `central`, `high`, `unit`: blank where the source gives no figure.
- `use`: `calibrate` (an unconditional premium usable for the jump hazard), `bound`, `context` or `exclude`.

Points to keep in mind when mapping premiums to `jump_rate` and `recovery`:

- A premium is a price per voyage (cargo) or per period (hull). Converting a voyage premium to a rate per year needs the number of voyages a year, which the premiums do not give.
- Premiums cover partial losses (damage, jettison, general average) as well as total loss, and capture as well as shipwreck, and they include the underwriter's margin. Read as total-loss probabilities, they are upper bounds.
- The evidence on the margin points to its being small: Iodice calls Genoese underwriting a zero-sum game, and Bracci's ledgers show outgoings of 0.91 and 1.66 times income in two runs of years.
- Hull time policies (Heers 1485) give a rate per year directly, which avoids the voyages-per-year problem.
- Puttevils and Deloof (Antwerp, 1562–63) give claims beside premiums: total losses on 2.6 % of policies against a mean premium of 7.7 %, and claims paid at about 58 % of premiums. A premium read as a total-loss probability overstates it by a factor of about three.
- Recovery after a total loss is thinly documented; the one Geniza case (8 of 13 loads raised by divers) is not a rate. Madurell doc. 97 (about 17 % recovered) concerns an agent's death and flight, not a sea loss, and is excluded.

## Yearly payments at Burgos

`burgos_yearly.csv` holds the sums insured at Burgos each year (Casado Alonso 2021, 143, cuadro 17) and the payments the consulate ordered (ibid. 348–349, cuadro 50), beside the same payments added up again from the account book. `scripts/burgos_loss_rates.jl` reads it. Points to keep in mind:

- The rate is the share of the sums insured that was paid **by judgment**. Claims settled without one are missing, so it is a lower bound on what insurers paid. It is not the chance that a ship was lost.
- The timing is not known. Payments of October to September fell mostly on policies of the year before; the script varies the lag. Claims from one event were judged over several years, which spreads it out and lowers the correlation.
- The correlation is for sums insured in the same year. It says nothing about ships that sailed together or were caught in one event.
- Eleven years, with a war beginning among them, are few.

## Ship losses of the Dutch East India Company

`voc/das_voyage.csv` and `voc/das_documentation.pdf` (there `dataset-documentation.pdf`) are unchanged copies from L. Petram, *Dutch-Asiatic Shipping (DAS) – Enriched Dataset*, DataverseNL, version 1.0, 7 April 2026, [10.34894/RJ7UEA](https://doi.org/10.34894/RJ7UEA), CC BY 4.0 (Zotero LBF634AS). It rests on the database of Bruijn, Gaastra and Schöffer. The other two files are made from it:

- `voc/voc_ship_losses.csv`: one row for each voyage between the Netherlands and Asia, from 1602, on which the ship was lost (`cause`: `sea`, `enemy`, or `doubtful`), with the remark of the source. The cause was coded by ai (claude-opus-5-6) from the remarks. `year_basis` says whether the year is `stated`, was `read` by hand where the program chose the wrong date, or is `estimated` from the dates of departure and of the call at the Cape.
- `voc/voc_losses_by_year.csv`: the same by year, without the doubtful cases, beside the ships that left and the invoices of the homeward cargoes.

Points to keep in mind:

- Ships that reached Asia, stayed and were lost there later are not counted. The source mentions many, but not systematically.
- 36 voyages have neither an arrival nor a remark. They are not counted as losses.
- **The invoices are written in two ways.** `475.06` is 475,060 guilders: the point marks thousands and final zeros have dropped off. `237,436 28,438 28,494` is three sums in guilders, added here. The documentation does not say so. Check: the eight ships of 21 May 1737 add up to 1,921,532, the total that the source gives in a remark.
- An invoice is the cost of the cargo in Asia, not its price in the Netherlands. The ship and the money sent out are not in it.
