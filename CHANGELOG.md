# Changelog

Versions follow semantic versioning: a change of minor version may move reference results, and the release notes say which; a patch release never does.

## Unreleased

- `scripts/calibrated_regions.jl` and `reference/calibrated_regions.csv`: the doctrinal regions under mean-preserving total-loss jumps (λ 0–0.20 a year, recovery 0 or 0.5), as specified in `predictions/2026-12-13-calibrated-jumps.md` (`0a7142e`), and the scoring in `-SCORED.md`. Eight of nine items hit and one missed (Q6, netting); Q4a was seen and is not counted; Brier scores ai 0.128, MS 0.273. The new script adds about six minutes to CI.
- `calibration/premium_sources.csv` and its README: 49 observations of premiums, underwriting results, shipwreck frequency and recovery, with page locators (Heers 1959 on the 1485 Genoese register; Ceccarelli 2021 on Florence 1390s and 1524–26; Iodice 2023; Piccinno 2016; Gil 2008; Soldani 2001), each marked for calibration, as a bound, as context or as excluded. Data only: no model reads it yet.
- `src/sharing_core.jl`: total-loss jumps. `Params` gains `jump_rate` (hazard of a venture's total loss per unit time) and `recovery` (fraction saved), with checks on both. Each venture, B's or not, is lost with probability 1 - exp(-jump_rate Δt) per period, after its diffusion step. With `jump_rate = 0` nothing is drawn and every reference file reproduces byte for byte. `test/equivalences.jl` checks the unchanged stream, the size of a loss and its frequency. README: the jump, and correlated losses as a known limit.
- `doctrine/regions.csv`: the three Roman rows read on the page and made active: `roman-equal-default` (Inst. 3.25.1, 3; Gai. 3.150; D. 17.2.29 pr.), `roman-servius` (Gai. 3.149; Inst. 3.25.2; D. 17.2.29.1, 30) and `roman-leonina` (D. 17.2.29.2), in Krueger and Mommsen, *Corpus iuris civilis* I (1889) and Seckel and Kübler, *Gai Institutiones* (1903), with page locators. `roman-servius` is widened from s = 0 to s ≤ φ, since the texts permit any smaller share of loss than of gain. No reference result moves: the analysis scripts do not read the `active` flag.
- `test/doctrine.jl`: tests for the Roman rows; four rows are now active.
- `doctrine/regions.csv`: the two Ḥanafī rows read on the page in Sarakhsī, *Mabsūṭ* (Cairo 1324–31 H.) and made active: `hanafi-inan` (11:156–157; 22:28) and `hanafi-mudaraba` (22:28; 11:157). For `hanafi-inan`, `on_breach` changes from `void` to striking the loss term (`set loss_rule=prorata`): Sarakhsī holds the loss stipulation void and the contract standing, since a fāsid condition outside the essence of the contract does not invalidate a sharika or a muḍāraba (22:28). No reference result moves.
- `test/doctrine.jl`: the ʿinān test follows the new `on_breach`; six rows are now active.
- `doctrine/regions.csv`: Maimonides, *Mishneh Torah*, Sheluḥin ve-shutafin 6–7, read on the page (Vilna 1900, vol. 4). `isqa-default-maimonides` (6:3: two thirds of the profit, a third of the loss) is confirmed and made active. A new active row, `isqa-maimonides-labour` (6:2, 6:4), requires a larger share of profit than of loss or a wage. `isqa-no-exemption` stays secondary: these halakhot do not say that a loss exemption is forbidden. No reference result moves.
- `test/doctrine.jl`: tests for the new row; seventeen rows, eight active.
- `doctrine/regions.csv`: `castile-hevia` read on the page in Hevia Bolaños, *Curia filípica*, 2.ª parte (Valladolid 1629), lib. I, cap. 3, n. 13, and made active: in a capital–labour compañía each partner bears what he lost, unless custom or an express pact communicates the loss. `castile-pact` stays secondary. No reference result moves.
- `test/doctrine.jl`: a test for the Castilian default; nine rows are now active.

## 0.1.0 — 2026-12-12

First release. The core is frozen at this version for the JavaScript port of the public widgets, which must reproduce `reference/` within simulation error.

- `src/sharing_core.jl`: parameters, venture returns and one `settle` method per sharing rule (solo, pool, profit share, leonine, fixed claim, sea loan), and the general `Contract`, of which pool, profit share and leonine are special cases. Endowments (`xA0`, `xB0`), a minimum capital for trading (`kmin`), a capital-holder who cannot trade (`a_trades`), idle capital's rate (`r0`), ventures per partnership (`nv`), and the working partner's labour: a skill premium on the ventures he manages (`δ`) and an outside wage while his capital is idle (`w_out`). Every parameter's default reproduces the symmetric model.
- `src/doctrine.jl` and `doctrine/regions.csv`: provisional doctrinal regions with locators; only rows read on the page are active (at this release, the *Consolat* comanda).
- `scripts/`: the Peters–Adamou pooling check; two partners under each rule, for individuals, institutions and brother/stranger communities; communities with a finite supply of strangers and with ostracism of defectors; the commenda endowment scenarios; survival inside and outside the doctrinal regions.
- `predictions/`: the predictions for the doctrinal-regions analysis (committed before the analysis existed) and their scoring.
- `test/`: the `Contract` reproduces the special rules history by history; the labour terms act as documented; the doctrine file parses and says what the reading notes say.
- CI reruns every model on Julia 1.13.5 and fails if any reference file changes.
