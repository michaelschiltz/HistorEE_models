# Changelog

Versions follow semantic versioning: a change of minor version may move reference results, and the release notes say which; a patch release never does.

Each release has a DOI of its own, given under its heading. The concept DOI [10.5281/zenodo.25125926](https://doi.org/10.5281/zenodo.25125926) resolves to the latest release.

## Unreleased

Nothing yet.

## 0.3.0 — 2027-01-02

Zenodo: [10.5281/zenodo.25900754](https://doi.org/10.5281/zenodo.25900754).

Adds eight pre-registered analyses (the third to the tenth, the seventh and eighth being the first tests against deeds), the shared-disaster round, two rounds on company accounts, and a method for comparing rival accounts. A round on the Burgos insurance judgments (`predictions/2026-12-29-burgos-shared-losses.md`) is sealed and not yet scored. **No reference result of 0.2.0 moves:** with every new option at its default, each 0.2.0 reference file reproduces byte for byte, and the thirteen reference files added are new. A JavaScript port that reproduces 0.2.0 needs no change; the new files need the new settings, `MaritimeLoan` and the two new model files.

**Core and models**

- `src/sharing_core.jl`: two options in `Params` for what a trader does with capital he runs alone.
  - `b_outside` (`:trades`, the default, or `:idle`): whether the working partner's wealth outside a partnership runs alone or sits in the safe store while the partnership lasts.
  - `solo_ventures` (`:one`, the default, or `:by_capital`): whether a solo trader runs one venture, or one for each `kmin` he owns up to `nv`.
  - With the defaults the draws are those of 0.2.0. Every reference file reproduces byte for byte; seven were rerun to check. `test/equivalences.jl` gains a test set for both options.
- `src/sharing_core.jl`: `b_outside` gains `:same_ship` and `:sea_loan`, with `b_ride` and `sea_loan_load`.
  - **`:same_ship`.** A share `b_ride` of the working partner's savings rides as goods of his own on the partnership's first venture, the comanda's ship. It takes that venture's diffusion step and its total loss. This is correlated loss between his goods and the comanda.
  - **`:sea_loan`.** He ships goods bought with a sea loan of `b_ride` times his savings. The lender bears the wreck. On arrival he repays with `sea_loan_load` times the fair premium.
  - The new branches draw nothing unless chosen. All reference files reproduce byte for byte: the five short scripts were rerun on macOS, and `savings_settings.jl` on Linux. `test/equivalences.jl` gains a test set.
- `src/sharing_core.jl`: `MaritimeLoan`, the sea loan of the Venetian deeds. The lender bears shipwreck and seizure; if the ship arrives the borrower owes the full sum, however the goods sell. `SeaLoan`, which lets the lender share poor sales, is unchanged, and its description now says that it is not the historical contract. No existing rule or draw changes. `test/equivalences.jl` gains a test set. No survival result has been computed with the new rule.
- `src/second_start.jl` and `test/second_start.jl`: one investor with several travellers under the Genoese *societas* (two thirds and one third, profit halved), and what happens to a traveller who has lost his goods: he is dropped, lent his share again, or carries for a quarter of the profit. The terms come from Giovanni Scriba, with deed numbers in the file. Travellers spend half of their gains, a fitted figure. The core is unchanged and no reference file moves. CI runs the tests.
- `src/shared_disaster.jl` and `test/shared_disaster.jl`: a rare disaster that strikes every ship in one place at once, with each ship's own danger held equal across cases. It is a file of its own; `src/sharing_core.jl` and every reference file are unchanged. Predictions: `predictions/2026-12-29-shared-disaster.md`.

**Analyses of the model**

- `scripts/recalibrated_hazard.jl` and `reference/recalibrated_hazard.csv`: the third pre-registered analysis (`predictions/2026-12-13-recalibrated-hazard.md`, `9dfbc7b`), at the hazard implied by the Antwerp claims (λ = 0.03 central, grid 0–0.05). No existing reference file moves; the cells at λ = 0 and 0.05 reproduce `reference/calibrated_regions.csv` exactly. Scored in `-SCORED.md`: four of seven hit; Brier ai 0.131, MS 0.175.
- `scripts/savings_settings.jl` and `reference/savings_settings.csv` (29,496 rows): the fourth pre-registered analysis (`predictions/2026-12-13-savings-settings.md`, `56813d9`). It is the first round with a forecast from the record (MS) beside one from the code (ai).
  - Three settings for the working partner's savings: the 0.2.0 construction, savings idle during the partnership, and solo ventures set by capital.
  - The S0 cells reproduce `reference/recalibrated_hazard.csv` exactly, across machines (macOS run, Linux reference).
  - Scored in `-SCORED.md`: four of seven hit; Brier ai 0.236, MS 0.273.
  - Main result: with his savings safe, outright loss narrows the share of loss a working partner can survive at sea (up to 0.19–0.25 at λ = 0.03, against up to 0.45–0.50 on land). It does not close it.
  - The investor's break-even shares barely move across the settings and are reinstated for these cells.
  - Running every script in `scripts/`, as CI does, took about 40 minutes on two cores at this point. By the end of December a CI run takes two to three and a half hours.
- `scripts/same_ship.jl` and `reference/same_ship.csv` (49,160 rows): the fifth pre-registered analysis (`predictions/2026-12-13-same-ship.md`, committed in `e88bb9b` and `df618c5`).
  - The working partner's own goods at home, on the comanda's ship (half or all of his savings), or shipped under a sea loan at the fair premium or three times it.
  - The H0 cells reproduce the S1 rows of `reference/savings_settings.csv` exactly.
  - Scored in `-SCORED.md`: six of seven hit; Brier ai 0.174, MS 0.202.
  - Main result: goods on board and a share of loss are survivable apart and lethal together.
  - A non-pre-registered diagnostic, given in the scoring file, finds that after the partnership dissolves the solo rule favours a poorer partner. That is added to open item 6.
- `scripts/capital_in_venture.jl` and `reference/capital_in_venture.csv` (41,328 rows): the sixth pre-registered analysis (`predictions/2026-12-13-capital-in-venture.md`, `dc16a9f`).
  - The working partner's capital committed to the joint venture, half or all of his savings. Two loss rules: loss following contribution (Venetian, *societas maris*) and loss following the profit share out of his estate (Catalan *ad societatem*). Benchmarks: savings at home and half his savings aboard.
  - Horizons of 25 and 100 years. New measures: B's median growth, and B's survival with the investor replaced on ruin.
  - The benchmarks reproduce the earlier reference files exactly.
  - Scored in `-SCORED.md`: five of six hit. Brier ai 0.098; MS first reading 0.386, revised 0.110.
  - Main results: loss following contribution makes the agent's capital safe in the venture. Under the Catalan rule, where his capital sits does not help. Carrying his own goods aboard pays the typical agent over 25 years and leaves him poorer over a century.
- `scripts/sea_loan.jl` and `reference/sea_loan.csv` (11,760 rows): the ninth pre-registered analysis (`predictions/2026-12-22-sea-loan.md`, `d7151a6`), the model side of the commercial-loss clause. It sets the sea loan of the deeds beside the *comanda* at a quarter, at equal return and at the premium and profits recorded by Giovanni Scriba.
  - Scored in `-SCORED.md`: Brier ai 0.173, MS 0.182 over seven predictions. Q4 was decided by 0.4 standard errors.
  - Main result: when the investor expects the same from both contracts, a sea loan of twice his goods ruins the traveller in about half of all 25-year lives (one ship, σ = 0.20). The *comanda* never does while there is an investor.
  - At the recorded 25% the loan is survivable in 0.881 of lives over 25 voyages. A check made after the fact gives 0.985 when the lender keeps the loan in proportion to the borrower's goods, so that verdict rests on the lender's behaviour.
  - No existing reference file moves. The script adds about a quarter of an hour of processor time to CI.
- `scripts/second_start.jl` and `reference/second_start.csv` (4,536 rows): the tenth pre-registered analysis (`predictions/2026-12-23-second-start.md`, `8a67af3` and `1fa7a74`).
  - Scored in `-SCORED.md`: all six answers were yes. Brier ai 0.129, MS 0.165 over the five items both answered.
  - Main result: a second start raises the share of travellers who end with at least half their first share from 0.459 to 0.606 (lent his share) or 0.673 (carries for a quarter). Taking a man back for a quarter costs the investor almost nothing; lending to him costs about a tenth of his median final money.
  - Whether the loan sinks more men than it saves depends on the settings: it does in the main case, and in only 37 of 324.
  - Erratum in `-SCORED.md`: of the two men behind the loan, one (Pulpo) was already on his investor's credit in 1157, and the money of 1160 came from third parties. The scores stand.
  - No existing reference file moves.
  - Correction: `reference/second_start.csv` was not the same on every machine, and CI failed on `8b7827d`, `5df36b4` and `18341b5`. The script used `sum` and `mean` on decimals, which add in an order that depends on the processor. It now adds them one after another. The four standard errors and `mean_owed` move by at most 3 parts in 10¹³; every other column, every printed result and every score is unchanged. The new file is byte-identical on ARM and Intel.
- `scripts/shared_disaster.jl` and `reference/shared_disaster.csv` (13,056 rows): the analysis of those predictions (`177db84`, `6b80127`, amendment `9123c19`). No existing reference file moves.
  - Scored in `-SCORED.md`: four of six are yes. Brier over the five historical items: ai 0.033, MS 0.245. ai had worked out rough values by formula beforehand.
  - Main result: the average over all investors is the same whether ships are lost separately or together, while the share who lose more than half their fortune rises from 3 to 22 in 100. Over the long run a fortune then grows fastest with 40 % kept at home, against nothing when ships are lost separately.
- `scripts/shared_disaster_horizon.jl` and `reference/shared_disaster_horizon.csv`: the fourth question at horizons from 1 to 500 years. An exploration after scoring, prompted by MS; it scores nothing. The scored no turns to a yes after about 32 years.

**Tests against deeds**

- `scripts/own_goods_test.jl`, `reference/own_goods_test.csv` and `reference/own_goods_test_acts.csv`: the seventh pre-registered analysis (`predictions/2026-12-14-own-goods-record-test.md`, `a2a1ecc`), and the first against the record rather than the model. It reads a blind coding of 91 items (90 acts) in HistorEE_codebooks (`records/INSTANCES-own-goods-2026-12-14.csv`) and the key that assigns them to the loss group and the comparison group. It refuses other bytes. No core change and no reference file moves.
  - Scored in `-SCORED.md`: Brier ai 0.133, MS 0.172.
  - Only five loss acts are at sea, so the pre-registered result is exploratory. Among sea acts, the agent's own goods travel alongside in 1 of 5 loss acts and 9 of 44 comparison acts (p = 0.73).
  - Exploratory, not pre-registered: loss acts are mostly on land (shops, fixed premises, sums kept "salvas in terra"), 6 of 24 at sea where the terrain is stated against 46 of 49 comparison acts. This agrees with the model's land–sea division, but the frames may build it in. A pre-registered replication on unread acts is proposed in the scoring file.
  - The input check accepts the LF form of the two input files when its CRLF form has the quoted hash: they were written with CRLF and the codebooks store LF, so CI, which checks the codebooks out fresh, had refused them since this script was added (fixed 2026-12-15; HistorEE_codebooks `records/CORRECTIONS-lanfranco-census-line-endings-2026-12-15.md`). No count changes.
- `scripts/lanfranco_census.jl`, `reference/lanfranco_census.csv` and `reference/lanfranco_census_acts.csv`: the eighth pre-registered analysis (`predictions/2026-12-14-lanfranco-census.md`, `69367fc`), the second against the record and the replication the own-goods test proposed. It reads the blind census of Lanfranco's partnership acts in HistorEE_codebooks: three instance files (tomo I, tomo II, and a supplement of 96 acts the first frame left out, `records/CORRECTIONS-lanfranco-census-frame-2026-12-15.md`), 485 items, 457 in the sample. It refuses other bytes.
  - Scored in `-SCORED.md`: Q2–Q5 hit, Q1 and Q6 miss, Q7 and Q8 not scored. Brier ai 0.180, MS 0.296.
  - Main result: the loss falls on the agent in 13 of 455 acts. That is 1 of 363 sea acts and 7 of 34 land acts (p = 1.4 × 10⁻⁷), the land acts being shops and local trade under a guarantee formula. No act in the sample tells total loss from partial loss; only the two sea loans do, and they are not partnerships.
  - OG1 is scored as coded. The readings R1 and R2 of the codebooks' rulings are reported beside Q5 and Q7 and move no outcome.
  - The input check accepts the LF form of the three instance files when its CRLF form has the quoted hash. The coders wrote CRLF, the codebooks store LF, and CI checks out LF (HistorEE_codebooks `records/CORRECTIONS-lanfranco-census-line-endings-2026-12-15.md`). No count changes.

**Rounds on company accounts, without a model**

- `predictions/2026-12-30-company-reserves.md`: did the East India Company keep money back against loss, under a stock for a term (1617–1621) and under its permanent stock (1664–1667)? Seven questions on the printed calendars of its minutes. No model is run.
  - Trial (`-PILOT.md`): at most 2 of 20 entries of 1614–1616 state a reason, against 10 required. The round is stopped; neither window has been read.
  - Second trial, by amendment (`da7fc11`), on the volumes for 1622–1624 and 1660–1663 (`-TRIAL-2.md`): 1 and 3 of 10 state a reason, against 5 required of each. The round ends unscored.
- `predictions/2026-12-30-voc-reserves-TRIAL.md`: rules of a reading trial on the yearly statements of the Dutch East India Company (Nationaal Archief 1.04.02, inv. 4583, 4585, 4590), fixed before any page was opened. Test years ruled by MS: 1662 and 1737.
  - Result (`-TRIAL-RESULT.md`, readings in `-TRIAL-readings.csv`): by the letter 4583 passes on its figures, 4585 and 4590 fail. The causes lie in the archive and in the rules (two pages not photographed, a clerk's sums that do not add up, too few lists), not in any misreading found. MS decides.
  - Amendment (`-TRIAL-AMENDMENT.md`), after the result was known: MS passes the words of all three volumes; the trial goes on in 4585 and 4590 with complete lists only, under the same mark.
  - Second result (`-TRIAL-2-RESULT.md`, readings in `-TRIAL-2-readings.csv`): all three volumes pass. 1662, 1737 and the quiet years may be tested.
- `predictions/2026-12-30-voc-reserves.md`: did the Dutch East India Company set money apart after the losses of 1662 and 1737, and was it still there a generation later? Five questions for each, on the closings of its yearly statements. No balance has been read. No model is run.
  - Scored in `-SCORED.md` (cash in `-cash.csv`): all ten answers are no. No money is held back in any of sixteen closings; cash is 6 % higher after 1662 and 32 % lower after 1737. Brier: ai 0.034, MS 0.451. Half of volume 4584 could not be loaded.

**Method and tests**

- `predictions/METHOD-comparing-accounts.md`: the method for testing the survival account against stated rivals on the same deeds, fixed before any such test is designed. It replaces the Fisher tests of the seventh and eighth analyses from the ninth on; those two stand as scored. No deed has been scored with it.
  - Amended before any test was designed: "loss on the working partner" is split into peril and commercial loss, tested separately. The information account explains the second; it puts the first on the investor throughout.
  - Second amendment: deeds that are silent on the clause are reported but not scored. The README now says how many of Lanfranco's acts are silent.
  - Third amendment: the favoured account must beat the open account (K above 1 as stated), no longer by 10 in every version, which a true account could hardly ever do. `src/compare.jl` gains `verdict()`, which applies every rule, and `design()` now uses it. The peril claim is credited to González de Lara.
  - Fourth amendment: the unit is the voyage, no longer the act, since a traveller's contracts on one voyage look like one decision. A voyage whose contracts answer differently is read both ways, and the verdict must be the same. A traveller's own stake is coded as present, stated to be none, or not stated. `src/compare.jl` gains `voyages()`, `read_mixed()` and a form of `verdict()` for mixed voyages; existing calls give the same results.
- `src/compare.jl` and `test/compare.jl`: the arithmetic, with a design check that simulates whether a planned corpus could decide. The test reproduces the seven exact values of *K* printed in Jeffreys 1961, p. 433. CI runs it. No reference file changes.
- `test/pooling.jl`: the first check of the core itself against Peters and Adamou (2022, eq. 4.1). `history` and `settle(::Pool)` are run without a ruin floor for 1, 2, 5 and 10 ventures. It also shows that a lone trader with two ventures grows as fast as the pool: in the core the gain comes from the number of ventures. CI runs it. `scripts/pooling_peters_adamou.jl`, which the README had described as this check, never loaded the core; it is now described as an illustration, and its header cites the published paper under its right title.

**Calibration data**

- `calibration/premium_sources.csv`: four rows from Puttevils and Deloof 2017 (Antwerp, 1562–63), the first source with claims beside premiums. The mean premium was 7.70 % (n = 1,471); total losses fell on 2.6 % of policies (33 of 1,259); damage claims averaged 7.26 % of insured value; and claims paid came to about 58 % of premiums. The calibration README notes that premiums read as total-loss probabilities overstate them by about three times.
- `calibration/burgos_yearly.csv`, `scripts/burgos_loss_rates.jl` and `reference/burgos_loss_rates.csv`: what the consulate of Burgos ordered to be paid, set against the sums insured, 1566–77. It replaces a calculation by hand of 29 December that was never committed (8.1 % and 0.02) and that set payments against policies mostly taken out after them.
  - Payments are added up again from the account book (ADPB, CM 35; `HistorEE_codebooks/records/`). The printed total for 1571/72 leaves out one of two accounts.
  - Main cell: 8.1 % of the sums insured, and a correlation of 0.027 between two insured ducats of the same year. Over all choices of payments, partial awards and lag: 7.3–8.5 % and 0.025–0.035. Allowing for chance among 100 to 900 independent risks lowers the correlation to 0.015–0.034.
  - A description for calibration. No prediction is scored, and no model reads it yet.
- `calibration/voc/`: every recorded voyage of the Dutch East India Company (Petram 2026, CC BY 4.0), with a coded list of the 313 voyages on which the ship was lost, seven doubtful ones, and a table by year. Data only, for choosing the years of a test; no model reads it.

**Errata and withdrawn readings**

- Errata to `predictions/2026-12-13-calibrated-jumps-SCORED.md` and `-recalibrated-hazard-SCORED.md`. The closing of the agent-loss region at sea is produced by the working partner's savings running as a single venture of his own (`alone` in `settle(::Contract)`), not by the loss rule. Under the *Consolat* rule, which has no loss share, his survival falls with the hazard in the same way. The readings that rested on it are withdrawn, among them the investor's break-even shares, since the partner's ruin leaves the investor's capital idle. The scores stand.
- Erratum to `predictions/2026-12-13-capital-in-venture-SCORED.md`: the reversal between 25 and 100 years comes from rare total loss and ruin, and is not the time-average reversal of ergodicity economics. The scores stand.
- Erratum to `predictions/2026-12-29-shared-disaster-SCORED.md`: Shimai's testament asks for thrift, not for a reserve, so Q6 had no historical counterpart. Verdicts and scores stand.

**README, rules and onboarding**

- README: a section on related work and on what is and is not new here, from the literature check of December 2026.
- README: a section "How we test". It sets out the two forecasters, the Brier scores and the four-case reading, explains the Monte Carlo runs and the difference between ensemble and time averages, says what the scores do and do not show (the method is not Bayesian updating), and gives the state of the evidence after eight analyses. No code or reference file changes.
- README: "How we test" gains a subsection on where the method comes from (Jeffreys, de Finetti, Spencer Brown, Jaynes, Tucker), with page references and the points on which these authors disagree.
- README: "Where the method comes from" adds Ramsey, on belief measured by odds and on judging a habit of opinion by its record, and says that his use of mathematical expectation is not taken over. It also says what Spencer Brown objects to in Jeffreys: the word "probability", not the observer. De Finetti is cited further, for preferring scoring rules to bets and for requiring that an event be verifiable.
- README, "Averages across histories and along one": it is wealth that is non-ergodic, not growth. Ruin is credited to Vanhoyweghen, Verbeken and Ginis (2026), who are added to the related work, and the section says why survival, a share across histories, is reported.
- README brought up to date: the script list is complete, running times are given for the short and the long scripts, "What the scores do and do not show" covers the later rounds, and the section on the state of the evidence covers all fourteen rounds opened by 30 December. The pooled Brier scores now run over 63 predictions (ai 0.145, MS 0.238) and leave out the Dutch East India Company round, in which no model was run. The earlier figures, 0.155 and 0.254 over 46, were correct.
- `AGENTS.md`, with `CLAUDE.md` as a pointer: the rules for any agent working here, gathered from the README, the method file and the predictions files. One rule is new: contributors other than the maintainer work on a branch and open a pull request, and merge after his review.
- `onboarding/models-2026-12-31.md`: a self-guided slide deck for newcomers, with three exercises, a self-check and facilitator notes. It opens by asking anyone who may soon code blind to stop, since it reports results.
  - It is a Marp deck that also reads on GitHub. The theme, `onboarding/marp/historee.css`, is a copy of the one in HistorEE_codebooks; `.vscode/settings.json` and `.marprc.yml` register it.
  - Its facilitator notes were revised with the README on 31 December. No code or reference file changes.
- Markdown tables in `README.md`, `predictions/METHOD-comparing-accounts.md` and the twelve scoring files (`-SCORED.md`) are padded to equal column widths, as in HistorEE_codebooks: 47 tables, in the layout that repository's `scripts/check_tables.py` enforces, with the indent of a table inside a list item kept. Only spacing changed; no word, figure or score did. The sealed predictions files, their amendments and the trial files keep their bytes, ragged tables included. No reference file moves.
- `scripts/check_tables.py` and `.github/workflows/style.yml`: the table check of HistorEE_codebooks, run by CI on every push. It leaves out everything in `predictions/` except the method and the scoring files; a new predictions file is aligned once, before its first commit (`--new-record`). Rules in `AGENTS.md`. No reference file moves.

## 0.2.0 — 2026-12-13

Zenodo: [10.5281/zenodo.25130479](https://doi.org/10.5281/zenodo.25130479).

Adds total-loss jumps to the core, the calibration sources for loss at sea, a second pre-registered analysis, and nine doctrine rows read on the page. No reference result of 0.1.0 moves: with `jump_rate = 0` every 0.1.0 reference file reproduces byte for byte. One reference file is new (`reference/calibrated_regions.csv`). The JavaScript port must add the jump to reproduce it.

**Core**

- `src/sharing_core.jl`: total-loss jumps. `Params` gains `jump_rate` (hazard of a venture's total loss per unit time) and `recovery` (fraction saved), with checks on both. Each venture, B's or not, is lost with probability 1 − exp(−jump_rate Δt) per period, after its diffusion step. With `jump_rate = 0` nothing is drawn. `test/equivalences.jl` checks the unchanged stream, the size of a loss and its frequency. README: the jump, its relation to netting over a Contract's term, and correlated losses as a known limit.

**Doctrine read on the page** (`doctrine/regions.csv`; nine of seventeen rows active; `test/doctrine.jl` covers each)

- Roman law, in Krueger and Mommsen, *Corpus iuris civilis* I (1889) and Seckel and Kübler, *Gai Institutiones* (1903):
  - `roman-equal-default` (Inst. 3.25.1, 3; Gai. 3.150; D. 17.2.29 pr.);
  - `roman-servius` (Gai. 3.149; Inst. 3.25.2; D. 17.2.29.1, 30), widened from s = 0 to s ≤ φ;
  - `roman-leonina` (D. 17.2.29.2).
- Ḥanafī law, in Sarakhsī, *Mabsūṭ* (Cairo 1324–31 H.):
  - `hanafi-inan` (11:156–157; 22:28), whose `on_breach` changes from `void` to striking the loss term (a fāsid condition outside the essence of the contract does not invalidate a sharika or a muḍāraba);
  - `hanafi-mudaraba` (22:28; 11:157).
- Maimonides, *Mishneh Torah*, Sheluḥin ve-shutafin 6–7 (Vilna 1900, vol. 4):
  - `isqa-default-maimonides` (6:3) confirmed;
  - a new row, `isqa-maimonides-labour` (6:2, 6:4): a larger share of profit than of loss, or a wage;
  - `isqa-no-exemption` stays secondary.
- Hevia Bolaños, *Curia filípica*, 2.ª parte (Valladolid 1629), I.3.13:
  - `castile-hevia`;
  - `castile-pact` stays secondary.

**Calibration**

- `calibration/premium_sources.csv` and its README: 49 observations of premiums, underwriting results, shipwreck frequency and recovery, with page locators. Sources: Heers 1959 on the 1485 Genoese register; Ceccarelli 2021 on Florence in the 1390s and 1524–26; Iodice 2023; Piccinno 2016; Gil 2008; Soldani 2001. Each row is marked for calibration, as a bound, as context or as excluded.

**Analysis**

- `predictions/2026-12-13-calibrated-jumps.md` (`0a7142e`), committed before the script existed, with MS's probabilities.
- `scripts/calibrated_regions.jl` and `reference/calibrated_regions.csv`: the doctrinal regions under mean-preserving jumps (λ 0–0.20 a year, recovery 0 or 0.5).
- The scoring is in `-SCORED.md`. Eight of nine items hit and Q6 (netting) missed. Q4a was seen and is not counted. Brier scores: ai 0.128, MS 0.273.
- Main result: at equal mean and equal diffusion, total-loss jumps with no recovery close the agent-loss region at every σ tested.
- The new script adds about six minutes to CI.

## 0.1.0 — 2026-12-12

Zenodo: [10.5281/zenodo.25125927](https://doi.org/10.5281/zenodo.25125927).

First release. The core is frozen at this version for the JavaScript port of the public widgets, which must reproduce `reference/` within simulation error.

- `src/sharing_core.jl`: parameters, venture returns and one `settle` method per sharing rule (solo, pool, profit share, leonine, fixed claim, sea loan), and the general `Contract`, of which pool, profit share and leonine are special cases. Endowments (`xA0`, `xB0`), a minimum capital for trading (`kmin`), a capital-holder who cannot trade (`a_trades`), idle capital's rate (`r0`), ventures per partnership (`nv`), and the working partner's labour: a skill premium on the ventures he manages (`δ`) and an outside wage while his capital is idle (`w_out`). Every parameter's default reproduces the symmetric model.
- `src/doctrine.jl` and `doctrine/regions.csv`: provisional doctrinal regions with locators; only rows read on the page are active (at this release, the *Consolat* comanda).
- `scripts/`: the Peters–Adamou pooling check; two partners under each rule, for individuals, institutions and brother/stranger communities; communities with a finite supply of strangers and with ostracism of defectors; the commenda endowment scenarios; survival inside and outside the doctrinal regions.
- `predictions/`: the predictions for the doctrinal-regions analysis (committed before the analysis existed) and their scoring.
- `test/`: the `Contract` reproduces the special rules history by history; the labour terms act as documented; the doctrine file parses and says what the reading notes say.
- CI reruns every model on Julia 1.13.5 and fails if any reference file changes.
