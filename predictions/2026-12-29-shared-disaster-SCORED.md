# Scoring: a rare disaster that strikes every ship at once, 2026-12-29

This file scores the predictions in `2026-12-29-shared-disaster.md`. That file was pushed in `177db84` with ai's forecast row and in `6b80127` with MS's, and its amendment in `9123c19`, all before `scripts/shared_disaster.jl` was written.

The figures come from the script's first and only version, run on MS's Mac (Linux workspace, `julia -t 4`, 45 s) and written to `reference/shared_disaster.csv` (13,056 rows): M = 40,000, seed 20261229, Julia 1.13.5. Standard errors in brackets. Scored by ai (claude-opus-5-6).

**Checks.**
- A second run in the cloud on two threads gives the same file byte for byte (md5 `d10db88a…`).
- The model was written again in Python from the text of the predictions file and run on 400,000 lives per case. Every verdict stands: 0.090 against 0.117 (Q1), best reserve 40% (Q2), 0.689 against 0.751 (Q3), 0.125 over 0.223 = 0.558 (Q4), 1.587 against 1.444 (Q5), 0.026 (Q6).

## Results

Six ships, λ = 0.03, a third of the danger shared, growth 0.05, σ = 0.20.

| Case                           | Loses more than half | Keeps his fortune | Middle investor | Average investor |
|--------------------------------|----------------------|-------------------|-----------------|------------------|
| Separate                       | 0.031                | 0.754             | 1.45            | 1.62             |
| Shared                         | 0.224                | 0.703             | 1.59            | 1.62             |
| Two places                     | 0.090                | 0.690             | 1.41            | 1.62             |
| Half reach                     | 0.123                | 0.693             | 1.45            | 1.62             |
| A third at home                | 0.117                | 0.716             | 1.40            | 1.38             |
| Two places and a third at home | 0.027                | 0.733             | 1.31            | 1.38             |
| Convoy                         | 0.312                | 0.688             | 2.61            | 2.36             |
| Convoy and a third at home     | 0.068                | 0.708             | 1.93            | 1.78             |

### Q1 — yes

> Two places protect better than a third at home. Fewer investors lose more than half with everything at sea in two places than with two thirds at sea in one place.

0.090 (0.001) against 0.117 (0.002).

### Q2 — yes

> The best reserve is at least a quarter. In the shared case the fortune grows fastest over the very long life with at least 25% kept at home.

40%. The growth is 0.70% a year there, 0.58% at a quarter. With ships lost separately the best reserve is nothing.

### Q3 — no

> Convoy keeps more fortunes whole than sailing separately. With everything at sea, more investors keep their fortune in convoy than in the separate case.

0.688 (0.002) in convoy, 0.754 (0.002) separate.

### Q4 — no

> A disaster that takes about half the ships is at most half as dangerous as one that takes them all. The share of investors who lose more than half is, at half reach, at most half of what it is in the shared case.

0.123 (0.002) against 0.224 (0.002), a ratio of 0.548. **A near miss, and it belongs to this setting: see below.**[^q4]

### Q5 — yes

> The middle investor sees nothing of it (model-only). The median final money in the shared case is at least that in the separate case.

1.59 against 1.45. He is richer, because in the shared case each ship is lost less often by itself.

### Q6 — yes

> Both remedies together make him nearly safe. With two places and a third at home, fewer than 1 investor in 20 loses more than half.

0.027 (0.001).

## Tally

|             | Q1   | Q2   | Q3   | Q4   | Q5   | Q6   | Brier, five | Brier, six |
|-------------|------|------|------|------|------|------|-------------|------------|
| Outcome     | 1    | 1    | 0    | 0    | 1    | 1    |             |            |
| ai (code)   | 0.87 | 0.92 | 0.06 | 0.36 | 0.91 | 0.92 | **0.033**   | 0.029      |
| MS (record) | 0.50 | 0.70 | 0.65 | 0.65 | 0.50 | 0.80 | **0.245**   | 0.246      |

Answering 0.5 throughout scores 0.25. **ai's score is not a measure of judgement:** it had worked out rough values for every question by formula, and says so in the predictions file. MS's score says that, on these questions, forecasting from the record did about as well as a coin.

## Read by the four-case table

| Case                      | Items                 | Reading                                                 |
|---------------------------|-----------------------|---------------------------------------------------------|
| Both right                | Q2, Q6                | The rules of reserve, and Shimai's use of both remedies |
| ai right, MS wrong        | Q3, Q4                | Convoy; the partial disaster                            |
| A forecast of exactly 0.5 | Q1 (MS; ai right)     | Not placed.                                             |
| Model-only                | Q5 (ai right; MS 0.5) | Says nothing about the record.                          |

## What the run shows

- **The average over all investors cannot see the disaster.** It is 1.62 whether ships are lost separately, together, half at a time or in two places, as the amendment said it would be. The middle investor is better off with the disaster. Yet the share who lose more than half rises from 3 in 100 to 22.
- **The time average sees it.** With ships lost separately, a fortune grows fastest with nothing at home. With a third of the danger shared, everything at sea ends in ruin, and the best is 40% at home.
- **The convoy looks best on average, and that is the trap.** It has the highest average and the highest middle investor, and it takes everything from 31 in 100. Only with a reserve does it pay over the long run: 1.55% a year with 35% at home, against 1.39% for the best that separate sailing can do.
- **Two places nearly replace the reserve.** With two places the best reserve falls from 40% to 5%.

## How far the verdicts hold

Over the 48 settings with a third of the danger shared (6 or 12 ships, four loss rates, two growth rates, three values of σ):

| Statement                                          | Holds in | Growth 0.05 | Growth 0.10 |
|----------------------------------------------------|----------|-------------|-------------|
| Q1: two places protect better than a third at home | 41       | 17 of 24    | 24 of 24    |
| Q2: best reserve at least a quarter                | 32       | 20          | 12          |
| Q3: convoy keeps more fortunes, danger cut by half | 5        | 5           | 0           |
| the same, danger cut by three quarters             | 13       | 13          | 0           |
| **Q4: half reach at most half as dangerous**       | **34**   | 10          | 24          |
| the same, with a third at home                     | 41       | 17          | 24          |
| Q5: the middle investor sees nothing               | 34       | 17          | 17          |
| Q6: fewer than 1 in 20 with both remedies          | 38       | 14          | 24          |

- **Q4 is a no at the main setting and a yes in most others.** "A partial disaster is more than half as dangerous" must not be quoted without its conditions. With 35% at home, the long-run growth is higher at half reach than in the shared case in all 48.
- **Q3 is firm.** At the main setting convoy wins only if it cuts the danger by three quarters (0.829 against 0.754).
- **Q2 depends on how good and how dangerous trade is.** At σ = 0.20 with six ships the best reserve runs from 5% (λ = 0.01, growth 0.10) to 75% (λ = 0.08, growth 0.05). At growth 0.10 and λ = 0.03 it is 15%.
- Q5 fails where the disaster is frequent enough to reach the middle investor himself: in all 12 settings at λ = 0.08.

## Addendum: Q4 and the horizon (exploration after scoring)

MS asked whether the no on Q4 comes from the short horizon, and whether 200 or 500 years would change it. **This was in no predictions file and scores nothing.** `scripts/shared_disaster_horizon.jl` runs the main setting over other horizons, with 200,000 lives; its first 40,000 at 25 years give the scored figures exactly. Everything at sea, growth 0.05:

| Years | Total disaster: loses more than half | Half reach | Ratio         |
|-------|--------------------------------------|------------|---------------|
| 10    | 0.097                                | 0.072      | 0.740 (0.006) |
| 25    | 0.224                                | 0.124      | 0.553 (0.003) |
| 30    | 0.262                                | 0.133      | 0.508 (0.003) |
| 32    | 0.276                                | 0.137      | 0.494 (0.003) |
| 50    | 0.396                                | 0.156      | 0.393 (0.002) |
| 100   | 0.630                                | 0.178      | 0.283 (0.001) |
| 200   | 0.862                                | 0.209      | 0.243 (0.001) |
| 500   | 0.993                                | 0.297      | 0.299 (0.001) |

- **Why it is a no at 25 years.** The partial disaster strikes 1.8 times as many men (39 lives in 100 against 22), and about 31 in 100 of those struck end below half, against all of them after a total one: 1.8 × 0.31 = 0.55. Losing half the ships puts a man close to the line, and 25 years at this growth give him little cushion.
- **Why it turns.** A total disaster is final, and its chance adds up every year. A partial one can be made good between disasters.
- **Why the ratio rises again.** A partial disaster takes all six ships once in about 3,250 years. In the end that ruins everyone too.
- With a third at home the ratio is below one half at every horizon run.
- The total disaster comes about once in 100 years, so most careers of 25 years never meet it. Horizons of 200 or 500 years belong to a house, a town or a custom, not to a man. That customs were kept because of this is not shown here.

## Erratum: Shimai Sōshitsu kept no reserve (2026-12-29, after scoring)

The predictions file says of art. 4 of Shimai's testament that "he holds back about half", and names him as the counterpart of Q6 and among those of Q2. The brief given to MS said the same. **That is wrong.** The clause reads 其外之事何事も我ふんさいの半分ほとの身もち其内にも可然候: in all other matters, live at about half your station (Shiba 1937 下 p. 24, read on the image). It asks for thrift. It sets no share of capital aside. The rule of two or three places in the same article stands.

- **Q1** is not touched: Shimai stands there for the two places only.
- **Q2** keeps three counterparts: Bava Metzia, the *Qābus-nāma* and the *Sigālovāda*.
- **Q6 loses the only one it had** and should have been marked model-only. "Both right" in the four-case table therefore says nothing about the record for Q6.
- **The verdicts and scores stand.** MS gave his 0.70 (Q2) and 0.80 (Q6) after a brief with this error in it. Without Q6 the four historical items give ai 0.039 and MS 0.296.

The mistake is ai's. It came from a reading note of 21 December and was found when MS asked to check a phrase.

## Limits

- That a third of the danger is shared is chosen, not measured. So is the half that a convoy saves.
- None of this shows why anyone kept a reserve or sailed in convoy. After 1568 the Castilian ships had no choice.

[^q4]: Scored as a no at the setting fixed in advance (0.548 against 0.5). The statement holds in 34 of the 48 settings run, so the miss does not show that partial disasters are nearly as dangerous as total ones. For the same reason ai's 0.36, on the right side here, is no evidence that they are. The miss also belongs to the horizon: at the same setting the no turns to a yes after about 32 years, and the ratio is 0.24 after 200 (exploration after scoring, prompted by MS; see the addendum). The score stands for both. The 48 settings were listed in the predictions file before the run. Agreed with MS after scoring, 2026-12-29.
