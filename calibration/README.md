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
