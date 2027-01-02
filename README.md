# HistorEE_models

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25125926.svg)](https://doi.org/10.5281/zenodo.25125926)

Simulation models for the project HistorEE: how the terms of a cooperative arrangement (pooling, profit shares, fixed claims, sea loans, the *societas leonina*) distribute variability between partners, and what that does to the survival of each partner, of the partnership, of the institution and of the community.

The models are written in Julia, using only its standard library. They are the reference implementation for HistorEE's public widgets: any browser version of a model must reproduce the summary statistics committed in `reference/`.

## How this repository is organised

```
HistorEE_models/
├── src/sharing_core.jl           parameters, venture returns, one `settle` method per sharing rule, and the general Contract
├── src/doctrine.jl               reads doctrine/regions.csv: which contracts each tradition permits, and how it enforces the rest
├── src/second_start.jl           one investor with several travellers, and what happens to a traveller who has lost his goods
├── src/shared_disaster.jl        a rare disaster that strikes every ship in one place, and an investor who spreads his money
├── src/compare.jl                compares stated accounts on the same coded deeds (predictions/METHOD-comparing-accounts.md)
├── doctrine/regions.csv          provisional doctrinal regions, with locators; only rows read on the page are active
├── calibration/                  sources for calibration (premiums and losses at sea), with page locators; data only
├── predictions/                  predictions committed before an analysis is run, their scoring, and the method for comparing accounts
├── test/                         the Contract reproduces the special rules; the equal pool grows as Peters and Adamou say; the doctrine file parses and says what the notes say; the comparison reproduces Jeffreys's table; the second start and the shared disaster agree with cases worked by hand
├── scripts/
│   ├── pooling_peters_adamou.jl  illustration of Peters & Adamou, apart from the core: time-average growth of N pooled agents
│   ├── sharing_rules.jl          two partners under each rule: individuals, institution, brother/stranger communities
│   ├── communities.jl            communities of members: a finite supply of strangers; ostracism of defectors
│   ├── endowments.jl             the commenda situation: unequal endowments, a minimum capital for trading
│   ├── doctrinal_regions.jl      survival inside and outside the doctrinal regions (predictions/2026-12-12-*)
│   ├── calibrated_regions.jl     the regions under mean-preserving total-loss jumps (predictions/2026-12-13-calibrated-jumps*)
│   ├── recalibrated_hazard.jl    the same at the loss rate of the Antwerp claims (predictions/2026-12-13-recalibrated-hazard*)
│   ├── savings_settings.jl       what the working partner does with his savings during the partnership (predictions/2026-12-13-savings-settings*)
│   ├── same_ship.jl              his own goods at home, on the comanda's ship, or under a sea loan (predictions/2026-12-13-same-ship*)
│   ├── capital_in_venture.jl     his own capital in the joint venture, under two loss rules (predictions/2026-12-13-capital-in-venture*)
│   ├── own_goods_test.jl         test against the record: own goods and a share of the loss in deeds coded blind (predictions/2026-12-14-own-goods-record-test*)
│   ├── lanfranco_census.jl       test against the record: who bears the loss in Lanfranco's partnerships (predictions/2026-12-14-lanfranco-census*)
│   ├── sea_loan.jl               the sea loan of the deeds beside the comanda (predictions/2026-12-22-sea-loan*)
│   ├── second_start.jl           a ruined traveller dropped, lent his share again, or carrying for a quarter (predictions/2026-12-23-second-start*)
│   ├── shared_disaster.jl        an investor who spreads his money, and a disaster that strikes every ship at once (predictions/2026-12-29-shared-disaster*)
│   ├── shared_disaster_horizon.jl  its fourth question at horizons from 1 to 500 years (exploration after scoring)
│   ├── burgos_loss_rates.jl      yearly loss rates at Burgos, 1566–77, and how far they vary beyond chance (calibration, not a test)
│   └── check_tables.py           pads Markdown tables to equal column widths; not a model (Python, needs markdown-it-py)
├── reference/                    the results each script writes, committed; CI checks that they still reproduce
├── onboarding/                   a self-guided slide deck for newcomers, in Markdown (Marp); not for anyone who may soon code blind
├── AGENTS.md                     rules for any agent working here; CLAUDE.md is a one-line pointer to it
├── Project.toml, Manifest.toml   the Julia environment, pinned
├── .github/workflows/reference.yml   CI: rerun every script, fail if any reference file changes
├── .github/workflows/style.yml   CI: check that Markdown tables are aligned
├── .githooks/pre-push            research-ledger hook (git config core.hooksPath .githooks)
└── .marprc.yml, .vscode/settings.json   register the slide theme for Marp
```

## Running a model

Install Julia 1.13.5 (`juliaup add 1.13.5`), then, from the repository root:

```
julia --project=. scripts/sharing_rules.jl
```

Each script prints its tables and rewrites its files in `reference/`. The short ones, such as this one, take a few seconds, about a third of it compilation. The long ones (`capital_in_venture.jl`, `same_ship.jl`, `sea_loan.jl` and `savings_settings.jl` among them) take several minutes or more, and a CI run of every script two to three and a half hours (December 2026). The two tests against the record read coded deeds from `HistorEE_codebooks`, expected beside this repository or at the path in the environment variable `HISTOREE_CODEBOOKS`.

## Reference results and reproducibility

Every script fixes its random seed, so a run reproduces its reference files byte for byte. This has been checked across machines: the same Julia version gives identical results on Apple-silicon macOS and on x86 Linux. Julia does not promise the same random stream across versions, however, so the version is pinned (in `Manifest.toml` and in CI), and moving to a new Julia version means regenerating the reference files deliberately, in a commit of its own.

One trap: `sum` and `mean` on an array of decimals add in an order that depends on the processor, so the last digit can differ between machines. Counts and medians are safe. A script that writes a sum of decimals to `reference/` must add in a fixed order, as `total` does in `scripts/second_start.jl`.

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

## How we test

The method is pre-registered simulation with scored forecasts. Each analysis goes through four steps:

1. **Forecast.** Yes/no predictions are written down with a probability for each, then committed and pushed before the analysis script exists. Two forecasters answer from different evidence. *ai* (Claude, the assistant that writes the code) forecasts from the logic of the model. *MS* (Michael Schiltz) forecasts from the historical record, reading a practice that held as a sign that it could be survived.
2. **Run.** The script runs. In a model analysis, it puts contract terms through thousands of random histories and reports each partner's survival and growth. **These are Monte Carlo simulations**: each history is one random sample path, and ruin along it is final. In an analysis against the record, it counts deeds that were coded blind in `HistorEE_codebooks`.
3. **Score.** Each forecast gets a Brier score: the mean squared gap between the stated probabilities and the outcomes (1 for yes, 0 for no). Lower is better, and answering 0.5 throughout scores 0.25.
4. **Diagnose.** The two forecasts are read together, by which side of 0.5 each fell on:

| Forecast from the record | Forecast from the code | Reading                                                                                         |
|--------------------------|------------------------|-------------------------------------------------------------------------------------------------|
| right                    | right                  | The model agrees with the record as MS reads it, and its author foresaw the result.             |
| wrong                    | right                  | Model and record part. The model has a defect, the record has a gap, or the record was misread. |
| right                    | wrong                  | The record anticipated something in the model that its author did not foresee.                  |
| wrong                    | wrong                  | Nobody foresaw the result, and it says nothing about agreement.                                 |

The procedure settled over the first rounds. The first has probabilities from MS alone, and the paired forecasts from code and record begin with the fourth (`predictions/2026-12-13-savings-settings.md`).

### Averages across histories and along one

Wealth that grows by multiplication has two different growth rates. The *ensemble average* gives the rate at which mean wealth grows, taken across many parallel histories. The *time average* is the rate at which wealth grows along a single history in the long run; a history of finite length estimates it. Where the two differ, wealth is non-ergodic, and its average across histories says little about what any one partner lives through. The growth rate itself is ergodic as long as there is no ruin: its average across histories equals its value along one history in the long run.

Take a venture whose expected value grows at 5% a year, with yearly swings of 20% and no total losses. After a century:

- average wealth across histories has multiplied about 148 times;
- the median history has multiplied about 20 times, which is growth of 3% a year;
- only about one history in six ends above the average.

The average is carried by a few very fortunate histories, and no merchant can live in several at once. A merchant has one career, in which each year starts from what the last one left. Ruin sharpens the difference: an average across histories can keep growing while many of the partners in it are already ruined.

The analyses therefore report two things: the share of histories in which a partner survives, and the median of the growth rates measured along each history. Both use many histories, but only to estimate what happens to a single partner. Neither averages wealth across histories. The distinction and its application to pooling are those of Peters and Adamou (see "Related work" below), and `test/pooling.jl` checks the core against their result.

**Ruin is not part of their model.** An absorbing barrier breaks ergodicity in a second way, even where gains merely add. For that the project relies on Vanhoyweghen, Verbeken and Ginis (2026), who rank risky courses by growth, by the probability of reaching the barrier and by the time it takes. The share of histories in which a partner survives estimates one of these quantities: the probability of not having reached ruin by a given horizon. It is a share across histories, and no single history has one. It is reported because long-run growth alone cannot rank contracts when a ship can be lost with nothing saved. A partner whose whole wealth is in one venture then loses everything sooner or later, and so does a pool of any fixed number of ventures settled once a year, since all of them can be lost in the same year. Their long-run growth rates are all minus infinity, but their chances of surviving a working life are far apart.

### What the scores do and do not show

- **A Brier score grades the forecaster.** It does not test a hypothesis about history, and it does not measure the model's fit to the sources.
- **Two kinds of outcome are scored.** In the rounds on the model (the first six analyses, the ninth, the tenth and the shared disaster) the outcome is the model's own output, so a hit shows that the model was understood. In the seventh (own goods) and eighth (Lanfranco) the outcome is a count of deeds, and only these two test the model's implications against the record. The company rounds put a question to account books and run no model.
- **The method is not Bayesian updating (or, at least not yet).** The probabilities are degrees of belief, but no prior is set over rival hypotheses, no likelihood is computed and no posterior results. A Bayesian comparison would give the survival account and a rival, such as Williamson's information rents, explicit probabilities for the same deeds, then update the odds between them as deeds are read (this is on the project's agenda). The method for it is fixed in `predictions/METHOD-comparing-accounts.md` and applies from the ninth analysis; it has not yet been used on deeds.
- **The forecasters are not independent.** MS helped to design the model. *ai* assembles the brief of evidence from which MS forecasts, and also does the scoring. The predictions, scripts and results are public so that others can check them.
- **Evidence is not used twice without notice.** Sources that informed a forecast cannot later serve as an independent test, and any overlap is declared in the predictions file.

### Where the method comes from

Historians and archaeologists infer past events from evidence that survives in the present. Tucker (2004, 96–99) argues that a form of Bayesian reasoning explains best what historians do in practice: they ask which of several rival hypotheses makes the surviving evidence most likely. Jaynes (2003, 62) uses the archaeologist to show that inference can run backwards in time. Comparing rival hypotheses formally is the step this project has still to take (see above). Jeffreys (1961, 390–391) says why it matters: rejecting a hypothesis is of little use until there is a stated alternative to put in its place. Newton's law of gravitation never fitted all the observations, and was dropped only when Einstein's made predictions that could be checked against it. What the project does now draws on four narrower ideas:

- **Belief can be scored.** For de Finetti (2008, 3–8), a probability has meaning only relative to what a given person knows, and Brier's rule makes it pay to state one's actual belief. He prefers such rules to bets, in which a person may shade the odds against a better-informed opponent (29), and he requires that an event be verifiable (156). Ramsey (1931, 172, 195–197), writing in 1926 and independently of de Finetti (Galavotti 2008, xvii), measures belief by the odds a person will accept, and judges a habit of forming opinions by how closely its degrees of belief match the proportion of cases in which it leads to truth. Jeffreys (1961, 15–16) likewise makes every probability depend on the data it is judged on, so two people with different information may rightly differ. Hence two forecasters with different evidence, each scored.
- **Forecasts come first.** Spencer Brown (1957, 21–23, 144) insists that an induction must be able to fail, distrusts observations that are reclassified afterwards, and warns that results weaken as more questions are put to the same data.
- **New evidence counts most.** Tucker's example (2004, 134–136) is Mommsen's conjecture about the voting units of the Roman centuriate assembly, which most historians rejected until a bronze tablet found in 1947 bore it out. The project likewise puts its forecasts to deeds it has not yet read.
- **Mistakes must be findable.** Jeffreys (1961, 411) asks for results to be presented so that errors, when they are made, can be found out. Hence the public predictions, scripts, outputs and errata.

These authors do not form a school. Spencer Brown (1957, 138) objects to using "probability" for the credibility of a hypothesis, naming Jeffreys; Jaynes and Tucker rely on the same use. Spencer Brown's objection is to the word, not to the observer: he holds that randomness has meaning only in relation to an observer (105), and that prior knowledge must be weighed with the statistics (38–39). For Jeffreys (1961, 37) there is one reasonable degree of belief on given data, where de Finetti's is personal. Jeffreys (1961, 385) also criticises significance tests based on *p*-values, which the seventh and eighth analyses use. Jaynes (2003, 531–532) argues that randomised methods, with Monte Carlo integration as his example, can be bettered by non-random ones. Ramsey's theory also uses mathematical expectation, but of value as each person's choices reveal it; expectations in money he rejects as a guide to conduct (1931, 183). The project takes from him the measurement and judging of belief, and no assumption that merchants maximised an expected sum. It takes a tool from each of these authors.

References: B. de Finetti, *Philosophical Lectures on Probability*, ed. A. Mura (Springer, 2008); M. C. Galavotti, "De Finetti's Philosophy of Probability", in the same volume, xv–xxii; H. Jeffreys, *Theory of Probability*, 3rd ed. (Clarendon Press, 1961); E. T. Jaynes, *Probability Theory: The Logic of Science* (Cambridge University Press, 2003); F. P. Ramsey, "Truth and Probability", in *The Foundations of Mathematics and Other Logical Essays*, ed. R. B. Braithwaite (Kegan Paul, Trench, Trubner, 1931), 156–198; G. Spencer Brown, *Probability and Scientific Inference* (Longmans, Green, 1957); A. Tucker, *Our Knowledge of the Past: A Philosophy of Historiography* (Cambridge University Press, 2004).

### Where this stands at the end of December 2026

Fourteen rounds have been opened. Twelve are scored. The Burgos round (`predictions/2026-12-29-burgos-shared-losses.md`) is sealed and waits for a second reader, and the round on the English East India Company (`predictions/2026-12-30-company-reserves.md`) stopped at its trial and has no score. The scored rounds, each with its result, are listed in `onboarding/models-2026-12-31.md`.

**Scores.** Over the 63 predictions on the model or on deeds that both forecasters gave and that were scored (analyses two to ten and the shared disaster), the mean Brier score is 0.145 for *ai* and 0.238 for MS. Three points on reading them:

- With so few predictions, MS's score cannot be told apart from the 0.25 of answering 0.5 throughout.
- The sixth analysis weighs on it. MS reported having misread its setting, and these figures use his first answers, the only ones given before he saw *ai*'s. Without that analysis the scores are 0.150 and 0.223 over 57 predictions. With his revised answers, which are not independent of *ai*'s, his score over all 63 is 0.212. The order of the two forecasters is the same in each case.
- In the shared-disaster round *ai* had worked out rough values by formula beforehand, so its 0.033 there is no measure of judgement. Without that round it scores 0.155 over 58.

**What the later model rounds found.** Each result holds at the settings of its round, given in its scoring file.

- *Sea loan* (ninth). When the investor expects the same from both contracts, a sea loan of twice the traveller's own goods ruins him in about half of all 25-year lives, and the *comanda* never does while he has an investor. If the lender keeps the loan in proportion to those goods, about three in ten are ruined.
- *Second start* (tenth). The share of travellers who end with at least half their first share rises from 46 in 100 to 61 when the ruined are lent their share again, and to 67 when they carry for a quarter of the profit.
- *Shared disaster*. The average investor ends with the same whether ships are lost separately or together, while the share who lose more than half their fortune rises from 3 to 22 in 100.

**The Dutch East India Company** (`predictions/2026-12-30-voc-reserves-SCORED.md`) is kept apart, because no model was run. The question was whether a body that outlives its members sets money apart against loss. None is set apart in any of the sixteen closings read, between 1660 and 1763, so all ten answers are no; *ai* scored 0.034 and MS 0.451. It is one company, and does not show that lasting bodies keep no reserve.

The two tests against the record do not yet confirm the model. The own-goods test had too few loss acts at sea to decide anything. In Lanfranco's cartulary the agent bears or shares the loss in 1 of 363 sea acts and 7 of 34 land acts, the direction the survival account predicts. Most acts, though, say nothing about loss: 361 of the sea acts and 27 of the land acts. Of the two sea acts that do, one shares the loss and one puts it on the investor; all seven land acts that do put some or all of it on the agent. Six of the seven land acts, however, turn on guarantee clauses or a promise to repay, so the kind of contract may explain the pattern as well as the risk does.

Each scoring file in `predictions/` (`-SCORED.md`) quotes its predictions verbatim, reports the misses, and carries any later erratum. Readings that did not hold up are withdrawn there, and the scores stand.

## Relation to HistorEE_codebooks

The models are kept out of `HistorEE_codebooks` on purpose. That repository's blind bundles are cut from its whole tree, and these models state hypotheses about which contract forms ruin which partner, which is the kind of prior a blind coder must not hold. Nothing from this repository goes into a blind bundle, and a blind coder does not consult this repository during a batch. In the other direction, when the models come to read coded forms, they will read a pinned release of the codebooks, cited by its DOI.

## Related work, and what is and is not new here

A literature check in December 2026 (a web search and a deep search of the scholarly literature) found no study that combines historical partnership rules with simulated partner-level survival and time-average growth. Each ingredient has precedents:

- **Ergodicity economics of pooling and insurance.** Peters and Adamou, "The ergodicity solution of the cooperation puzzle" (*Phil. Trans. R. Soc. A*, 2022), and "Insurance makes wealth grow faster" (arXiv 1507.04655), which treats a shipowner and an insurer analytically, with illustrative parameters.
- **Ruin in ergodicity economics.** Vanhoyweghen, Verbeken and Ginis, "Ergodicity economics beyond asymptotics: a time-average decision framework for dynamics with absorbing boundaries" (*Phil. Trans. R. Soc. A* 384, 2026, 20250167, [doi:10.1098/rsta.2025.0167](https://doi.org/10.1098/rsta.2025.0167)). A decision criterion for processes that can end in ruin; it has no contracts between partners.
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
- In the core, jumps are independent across ventures. A storm or a war that takes several ships together is modelled only in `src/shared_disaster.jl`, for an investor alone: what it does to working partners and to communities is not modelled, and the part of the danger that is shared is chosen, not measured.
- Fault, breach of the contract's conditions and the timing of a loss within a term (Cino's distinction) are outside the model.

## Releases

Releases are archived on Zenodo; see `CHANGELOG.md`. The concept DOI [10.5281/zenodo.25125926](https://doi.org/10.5281/zenodo.25125926) always resolves to the latest release; each release also has a DOI of its own.

## Licence

Code under the MIT licence (`LICENSE`).
