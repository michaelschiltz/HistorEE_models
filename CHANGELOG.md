# Changelog

Versions follow semantic versioning: a change of minor version may move reference results, and the release notes say which; a patch release never does.

## 0.1.0 — 2026-12-12

First release. The core is frozen at this version for the JavaScript port of the public widgets, which must reproduce `reference/` within simulation error.

- `src/sharing_core.jl`: parameters, venture returns and one `settle` method per sharing rule (solo, pool, profit share, leonine, fixed claim, sea loan), and the general `Contract`, of which pool, profit share and leonine are special cases. Endowments (`xA0`, `xB0`), a minimum capital for trading (`kmin`), a capital-holder who cannot trade (`a_trades`), idle capital's rate (`r0`), ventures per partnership (`nv`), and the working partner's labour: a skill premium on the ventures he manages (`δ`) and an outside wage while his capital is idle (`w_out`). Every parameter's default reproduces the symmetric model.
- `src/doctrine.jl` and `doctrine/regions.csv`: provisional doctrinal regions with locators; only rows read on the page are active (at this release, the *Consolat* comanda).
- `scripts/`: the Peters–Adamou pooling check; two partners under each rule, for individuals, institutions and brother/stranger communities; communities with a finite supply of strangers and with ostracism of defectors; the commenda endowment scenarios; survival inside and outside the doctrinal regions.
- `predictions/`: the predictions for the doctrinal-regions analysis (committed before the analysis existed) and their scoring.
- `test/`: the `Contract` reproduces the special rules history by history; the labour terms act as documented; the doctrine file parses and says what the reading notes say.
- CI reruns every model on Julia 1.13.5 and fails if any reference file changes.
