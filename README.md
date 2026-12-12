# HistorEE_models

Simulation models for the project HistorEE: how the terms of a cooperative arrangement (pooling, profit shares, fixed claims, sea loans, the *societas leonina*) distribute variability between partners, and what that does to the survival of each partner, of the partnership, of the institution and of the community.

The models are written in Julia, using only its standard library. They are the reference implementation for HistorEE's public widgets: any browser version of a model must reproduce the summary statistics committed in `reference/`.

## How this repository is organised

```
HistorEE_models/
├── src/sharing_core.jl           parameters, venture returns, and one `settle` method per sharing rule
├── scripts/
│   ├── pooling_peters_adamou.jl  check against Peters & Adamou: time-average growth of N pooled agents
│   ├── sharing_rules.jl          two partners under each rule: individuals, institution, brother/stranger communities
│   ├── communities.jl            communities of members: a finite supply of strangers; ostracism of defectors
│   └── endowments.jl             the commenda situation: unequal endowments, a minimum capital for trading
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

## Relation to HistorEE_codebooks

The models are kept out of `HistorEE_codebooks` on purpose. That repository's blind bundles are cut from its whole tree, and these models state hypotheses about which contract forms ruin which partner, which is the kind of prior a blind coder must not hold. Nothing from this repository goes into a blind bundle. In the other direction, when the models come to read coded forms, they will read a pinned release of the codebooks, cited by its DOI.

## Known limits of the current models

- In `communities.jl`, partnerships last until a partner is ruined or expelled, so two defectors who pair early are never detected; this caps expulsion at about 77%.
- The brother community in `sharing_rules.jl` has no rematching; `communities.jl` has it.
- Detection of a defector is a fixed probability per period.
- Communities are made of equal members; unequal endowments (`xA0`, `xB0`, `kmin`, `a_trades`) are so far used only for two-partner histories.

## Licence

Code under the MIT licence (`LICENSE`).
