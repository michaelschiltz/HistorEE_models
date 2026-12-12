# HistorEE_models

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25125926.svg)](https://doi.org/10.5281/zenodo.25125926)

Simulation models for the project HistorEE: how the terms of a cooperative arrangement (pooling, profit shares, fixed claims, sea loans, the *societas leonina*) distribute variability between partners, and what that does to the survival of each partner, of the partnership, of the institution and of the community.

The models are written in Julia, using only its standard library. They are the reference implementation for HistorEE's public widgets: any browser version of a model must reproduce the summary statistics committed in `reference/`.

## How this repository is organised

```
HistorEE_models/
├── src/sharing_core.jl           parameters, venture returns, one `settle` method per sharing rule, and the general Contract
├── src/doctrine.jl               reads doctrine/regions.csv: which contracts each tradition permits, and how it enforces the rest
├── doctrine/regions.csv          provisional doctrinal regions, with locators; only rows read on the page are active
├── calibration/                  sources for calibration (premiums and losses at sea), with page locators; data only
├── predictions/                  predictions committed before an analysis is run, and their scoring
├── test/                         the Contract reproduces the special rules; the doctrine file parses and says what the notes say
├── scripts/
│   ├── pooling_peters_adamou.jl  check against Peters & Adamou: time-average growth of N pooled agents
│   ├── sharing_rules.jl          two partners under each rule: individuals, institution, brother/stranger communities
│   ├── communities.jl            communities of members: a finite supply of strangers; ostracism of defectors
│   ├── endowments.jl             the commenda situation: unequal endowments, a minimum capital for trading
│   ├── doctrinal_regions.jl      survival inside and outside the doctrinal regions (predictions/2026-12-12-*)
│   └── calibrated_regions.jl     the regions under mean-preserving total-loss jumps (predictions/2026-12-13-*)
├── reference/                    the results each script writes, committed; CI checks that they still reproduce
├── Project.toml, Manifest.toml   the Julia environment, pinned
├── .github/workflows/reference.yml   CI: rerun every script, fail if any reference file changes
└── .githooks/pre-push            research-ledger hook (git config core.hooksPath .githooks)
```

## Running a model

Install Julia 1.13.5 (`juliaup add 1.13.5`), then, from the repository root:

```
julia --project=. scripts/sharing_rules.jl
```

Each script prints its tables and rewrites its files in `reference/`. A run takes a few seconds; about a third of that is compilation.

## Reference results and reproducibility

Every script fixes its random seed, so a run reproduces its reference files byte for byte. This has been checked across machines: the same Julia version gives identical results on Apple-silicon macOS and on x86 Linux. Julia does not promise the same random stream across versions, however, so the version is pinned (in `Manifest.toml` and in CI), and moving to a new Julia version means regenerating the reference files deliberately, in a commit of its own.

The rule that follows: **a change to a model that alters its results commits the new reference files in the same commit, and the commit message says why the numbers moved.** A change that should not alter results (a refactor, a new parameter whose default reproduces the old model) must leave `reference/` untouched, and CI enforces it.

## The general contract

`Contract` describes an arrangement between a capital-holder A and a working partner B by the terms the doctrines regulate: how much of his wealth B commits (none, for a partner who brings only labour), B's share of a gain, B's share of a loss (pro rata to capital, fixed, or the same as his gain share), whether that share can reach beyond his stake into his estate, a wage, and the term over which capital stays invested before profit is divided. Pool, profit share and the leonine partnership are special cases, and `test/equivalences.jl` checks that the Contract reproduces them history by history.

The working partner's labour enters in two ways: a skill premium `δ` on every venture he manages, so that a pool he runs earns more than the capital-holder's money could alone, and an outside wage `w_out`, earned while his capital sits idle outside a partnership, which is what he gives up by bringing his labour in. With both at zero the model is the one in which labour has no price, and equal pooling then looks like the fair benchmark; it is not one where labour has value.

Ventures can also be lost outright. `jump_rate` is the hazard rate of a total loss (shipwreck, capture), applied to each venture every period on top of its diffusion, and `recovery` is the fraction of a lost venture's value that is saved. This is the risk that marine insurance premiums priced, and a diffusion alone cannot produce it: under geometric Brownian motion losses come gradually. The jump is not compensated in the drift, so it lowers a venture's expected return. With `jump_rate = 0` no jump is drawn, the random-number stream is unchanged, and every reference result reproduces byte for byte. A Contract's `term` already nets gains and losses over the whole partnership before division, as Inst. 3.25.2, D. 17.2.30 and Sarakhsī require; jumps are where netting and settlement venture by venture part company.

## Doctrine and practice

Doctrine enters as regions: what each tradition permits the terms of a contract to be, and what it puts in place of a term it does not permit (the contract as drafted, struck down, or the term set aside). Practice enters as points: the terms of individual deeds. A point outside a region is a norm–deed conflict, recorded and not resolved, and a deed can be run both as drafted and as each doctrine would enforce it.

`doctrine/regions.csv` is provisional. A row counts as doctrine (`active = yes`) only if its source has been read on the page; rows resting on a study's summary or quotation are kept, with their locators, as `secondary` and inactive. Doctrinal regions are coded evidence, and their proper home is `HistorEE_codebooks`, as `primary-normative` evidence; once the census codes the same material, this file gives way to a pinned codebooks release.

## Predictions before analysis

An analysis that tests a hypothesis about doctrine (for instance, that a tradition's permitted region is the one compatible with survival at its trade's venture risk) is preceded by a predictions file in `predictions/`, committed and pushed before the analysis script exists, so that the research-ledger anchors it. The file is not edited afterwards; the scoring goes in a separate file. Results the author had already seen are disclosed and not counted.

## Relation to HistorEE_codebooks

The models are kept out of `HistorEE_codebooks` on purpose. That repository's blind bundles are cut from its whole tree, and these models state hypotheses about which contract forms ruin which partner, which is the kind of prior a blind coder must not hold. Nothing from this repository goes into a blind bundle, and a blind coder does not consult this repository during a batch. In the other direction, when the models come to read coded forms, they will read a pinned release of the codebooks, cited by its DOI.

## Related work, and what is and is not new here

A literature check in December 2026 (a web search and a deep search of the scholarly literature) found no study that combines historical partnership rules with simulated partner-level survival and time-average growth. Each ingredient has precedents:

- **Ergodicity economics of pooling and insurance.** Peters and Adamou, "The ergodicity solution of the cooperation puzzle" (*Phil. Trans. R. Soc. A*, 2022), and "Insurance makes wealth grow faster" (arXiv 1507.04655), which treats a shipowner and an insurer analytically, with illustrative parameters.
- **Simulation of historical risk-sharing institutions and growth.** Greif, Iyigun and Sasson, "Risk, Institutions and Growth: Why England and Not China?" (SSRN 1801664, 2011). This is an overlapping-generations model of the Poor Law and lineage insurance; it has no merchant contracts and no ruin.
- **Cooperative rules compared by simulated survival, outside commerce.** Aktipis et al., *Human Ecology* 44 (2016), on Maasai need-based transfers.
- **Agent-based models of historical trading societies**, on cheating and incentives rather than ruin:
  - Frantz, Purvis and Nowostawski, *Social Science Computer Review* (2014), on the Genoese and Maghribi traders;
  - Afshar Sedigh et al., MABS 2018, on the EIC and New-Julfa;
  - Ewert and Sunder, *Historical Social Research* 43 (2018), on Hanseatic trade.
- **Formal models of the commenda, sea loan, ʿisqa and muḍāraba**, through enforcement and information:
  - González de Lara (2001–2008);
  - Williamson (1999, 2002);
  - Callen (2010).

  Williamson's Venetian evidence that riskier ventures saw *less* commercial risk-sharing is the main alternative explanation that the survival account has to meet.

What this repository adds is the combination:

- historically specified gain-and-loss rules from several legal traditions;
- doctrine coded only from texts read on the page and kept apart from deeds;
- repeated stochastic histories of each partner's wealth, with both absorbing ruin and time-average growth as outcomes;
- maritime risk calibrated from historical premiums and claims (`calibration/`);
- predictions anchored before each run (`predictions/`).

It does not claim to be the first to:

- model historical risk-sharing;
- simulate its growth effects;
- apply growth-optimal reasoning to shipping insurance;
- compare cooperative rules by survival.

A result that a permitted rule improves survival under stated assumptions is kept distinct from the historical claim that lawmakers adopted the rule for that reason.

## Known limits of the current models

- In `communities.jl`, partnerships last until a partner is ruined or expelled, so two defectors who pair early are never detected; this caps expulsion at about 77%.
- The brother community in `sharing_rules.jl` has no rematching; `communities.jl` has it.
- Detection of a defector is a fixed probability per period.
- Communities are made of equal members; unequal endowments (`xA0`, `xB0`, `kmin`, `a_trades`) and the labour terms (`δ`, `w_out`) are so far used only for two-partner histories, and `communities.jl` refuses the labour terms.
- Communities settle every period: a Contract with a longer term is not yet supported there.
- Jumps are independent across ventures. A storm or a war that takes several ships of one season together is not modelled.
- Fault, breach of the contract's conditions and the timing of a loss within a term (Cino's distinction) are outside the model.

## Releases

Releases are archived on Zenodo; see `CHANGELOG.md`. The concept DOI [10.5281/zenodo.25125926](https://doi.org/10.5281/zenodo.25125926) always resolves to the latest release; each release also has a DOI of its own.

## Licence

Code under the MIT licence (`LICENSE`).
