# Scoring: the working partner's savings, held idle or spread by capital, 2026-12-13

This file scores the predictions in `2026-12-13-savings-settings.md`, committed in `56813d9` and pushed before `scripts/savings_settings.jl` was written. The predictions are Q1–Q7, with probabilities by ai (from the code) and MS (from the record).

The figures come from that script's first full run, written to `reference/savings_settings.csv` (29,496 rows). The run used M = 10,000 histories per contract, seed 20261213, Julia 1.13.5, on MS's Mac with `-t auto`, and took 390 s. Standard errors are binomial. Scored by ai (claude-opus-5-5).

A smoke test with M = 100 ran before the full run, after the commit. Its figures were noise and were not used.

## Reproduction check

All 9,832 S0 rows were compared, field by printed field, with `reference/recalibrated_hazard.csv` (run on Linux in the cloud workspace). None was missing and none differed.

The whole script was also run independently on Linux in the cloud workspace, with two threads, in 1,022 s. Its `reference/savings_settings.csv` is byte-identical to the Mac run's (sha256 `55dcf9aa01aef890…`). The results depend neither on the machine nor on the number of threads.

## Results

All at λ = 0.03, r = 0, nv = 2, term 1, unless stated.

### Q1 — hit

> With his savings idle, sharing loss no longer sinks him (S1, G, φB ∈ [0.10, 0.50]). At σ = 0.10, 0.15 and 0.20 alike, some contract in the region is survival-compatible.

Compatible φB: 0.10–0.25 (σ = 0.10), 0.10–0.22 (σ = 0.15), 0.10–0.19 (σ = 0.20). B's survival is 1.000 at φB = 0.10 in all three cells.

### Q2 — miss

> With his savings idle and no share of loss, he survives (S1, Z, φA = 0.75, σ = 0.20). B's survival is at least 0.95.

B's survival is 0.909 (s.e. 0.003).

What produced the miss: the investor's ruin. Under Z the investor bears every loss, and he is ruined in 22 % of histories (A's survival 0.778). His ruin dissolves the partnership, and the partner then trades alone on one ship (`aloneB`, `solo_ventures = :one`). With φA = 0.90, A survives more often (0.839) and B's survival is 0.956. The partner's fate is tied to the investor's: a loss-free contract shields him only while the investor lasts.

### Q3 — miss

> The Maimonidean default with his savings idle (S1, MT, σ = 0.20). B's survival is at least 0.9.

B's survival is 0.892 (s.e. 0.003), 3 standard errors below the line. At σ = 0.10 and 0.15 it is 0.963 and 0.940. The miss is narrow and confined to the largest swing in the prediction.

### Q4 — hit

> The Roman equal default with his savings idle (S1, R, σ = 0.20). B's survival is at least 0.5.

B's survival is 0.632 (s.e. 0.005); it is 0.742 at σ = 0.10 and 0.690 at σ = 0.15.

### Q5 — hit

> Netting with his savings idle (S1, G with φB = 0.25, σ = 0.20). B's survival with a contract term of 4 years exceeds his survival with a term of 1 year by less than 0.05.

Term 1: 0.806 (s.e. 0.004). Term 4: 0.827 (s.e. 0.004). The difference is +0.021, and across S1 it is +0.00 to +0.04 (+0.04 only at σ = 0.30). Under S0 the difference was +0.13 at this cell. Most of the protection netting gave in the third round therefore came through the partner's savings venture.

### Q6 — hit

> Spreading by capital does not save him (S2, Z, φA = 0.75, σ = 0.20). B's survival is below 0.9.

B's survival is 0.840 (s.e. 0.004).

### Q7 — miss

> Most of his ruin is the want of capital to diversify (Z, φA = 0.75, σ = 0.20). S2 recovers less than half of the survival that S1 recovers over S0: (S2 − S0) < ½ (S1 − S0).

The survivals are 0.382 (S0), 0.909 (S1) and 0.840 (S2). (S2 − S0) / (S1 − S0) = 0.87.

What produced the miss: spreading by capital wins back 87 % of what keeping his savings safe wins back. His ruin under the old construction came mostly from the rule that put all his savings on one ship, whatever their size. Too little capital to spread accounts for the rest. That rest is the years in which his savings lie between `kmin` and twice `kmin`, enough for one ship and not for two.

## Tally

|             | Q1   | Q2   | Q3   | Q4   | Q5   | Q6   | Q7   |
|-------------|------|------|------|------|------|------|------|
| Outcome     | 1    | 0    | 0    | 1    | 1    | 1    | 0    |
| ai (code)   | 0.75 | 0.85 | 0.40 | 0.60 | 0.55 | 0.80 | 0.55 |
| MS (record) | 0.80 | 0.80 | 0.65 | 0.80 | 0.45 | 0.80 | 0.65 |

Four of seven hit. Brier scores over Q1–Q7 (lower is better; 0.25 for answering 0.5 throughout):

- **ai (from the code): 0.236.** The largest costs are Q2 (0.72) and Q7 (0.30).
- **MS (from the record): 0.273.** The largest costs are Q2 (0.64), and Q3 and Q7 (0.42 each).

## Read by the four-case table

The table is in the vault note "A forecast from the record pitted against a forecast from the code locates where model and history part". The forecasts are probabilities, so the reading is by direction.

| Case                     | Items             | Reading                                                                                                                                                                                                                                                                                                                                                                                                                                                         |
|--------------------------|-------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Both right               | Q1, Q4, Q6        | Q1: with his savings safe, a share of loss is survivable at sea, as the record of loss-sharing comandas by sea implies. Q4: the record forecast was the more confident.                                                                                                                                                                                                                                                                                         |
| Record wrong, code right | Q3, and weakly Q5 | Q3: the model puts Maimonides' default just under the line at the largest swing. The departure is narrow (0.89 against 0.90) and vanishes at σ ≤ 0.15. Q5: netting rules are widespread in the record, but the model gives them little survival value once the partner's savings are safe. This is the one place where model and record part in substance. Either the model lacks what netting protects against, or netting answered something other than ruin. |
| Record right, code wrong | none              |                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| Both wrong               | Q2, Q7            | Neither forecast anticipated that the investor's ruin would pass to the partner (Q2). Neither anticipated how much of his ruin the one-ship rule explains (Q7).                                                                                                                                                                                                                                                                                                 |

## What the run shows

- **Outright loss narrows the share of loss a working partner can survive; it does not close it.** This replaces the withdrawn finding of the second round. With his savings safe and nothing salvaged, the survivable share (loss in proportion to profit) is:

  |              | σ = 0.10   | σ = 0.15   | σ = 0.20   |
  |--------------|------------|------------|------------|
  | Land (λ = 0) | up to 0.50 | up to 0.50 | up to 0.45 |
  | λ = 0.01     | up to 0.50 | up to 0.39 | up to 0.29 |
  | λ = 0.03     | up to 0.25 | up to 0.22 | up to 0.19 |
  | λ = 0.05     | up to 0.18 | up to 0.17 | up to 0.16 |

  With half salvaged, the upper end at λ = 0.03 is 0.50, 0.50 and 0.35.
- **The Roman equal default stays far below Maimonides' default at sea.** At λ = 0.03, σ = 0.20, the partner's survival is 0.63 under the Roman default against 0.89 under Maimonides'. Servius' displacement of the equal default fits that ordering. That is a reading of the record beside the model, not a test of it.
- **His fate is tied to the investor's.** Even a loss-free contract leaves him exposed through the investor's ruin and the dissolution that follows.
- **Netting matters little once his savings are safe** (+0.00 to +0.04).
- **The one-ship rule, not too little capital, did most of the damage in the old construction** (87 %).
- **The investor's break-even shares barely move across the three settings.** At nv = 2, σ = 0.20, φA\* is 0.68, 0.69 and 0.69 at λ = 0.03, and 0.80, 0.84 and 0.83 at λ = 0.05. At nv = 4 they agree to within 0.01. The withdrawal of the break-even tables in the errata of 2026-12-13 was a precaution. On this evidence they are reinstated for the cells run here. The bracketing of the three-to-one division remains post hoc, and open item 3 must declare that the Madurell census also set MS's probabilities in this round.
- **A reading to avoid.** The Barcelona quarter (φB = 0.25, with the agent bearing none of the loss) is a zero-agent-loss contract and lies outside the G region. That the G region's upper end at sea falls near 0.19–0.25 says nothing about it.

## What the run does not show

This is the model behaving as specified, not a test of history. The hazard transfers the Antwerp frequency; recovery and land σ are assumed; losses are independent, including those of the partner's own goods, which the record often puts on the same ship as the comanda (docs. 203, 222). After the partnership dissolves, a solo trader still runs one venture under S1, and his outside venture carries no skill premium (handoff item 6).

## Addendum, 2026-12-13 (after `0d19047`): Q7 had no historical counterpart

The score of Q7 stands: it was a forecast of the model's output, and the output is as reported. The reading given under Q7 and in "What the run shows" is withdrawn as a statement about history: "the one-ship rule, not too little capital, did most of the damage".

**What Q7 measured.** In the model, letting the working partner spread his savings over ships as his capital allows (S2) wins back 87 % of the survival that keeping them at home (S1) wins back. That is a property of the model's counterfactual. It does not show that the option was open to him.

**What the record shows of a working partner's own goods**, from the record brief of 2026-12-13:
- **They travelled with the comanda** (practice). Madurell doc. 222 requires the agent's own goods to travel with the investor's. In doc. 203 the investor's share is invested in the same goods as the agent's own. That is one ship shared with the investor, not one ship of his own and not several.
- **Spreading over ships appears for men with capital** (practice): Cisa, docs. 132, 133 and 139; doc. 187; doc. 204. In doc. 204 the agent holds 17.4 % of a pool spread over five ships. He shares in its spread by committing capital to the joint venture, which is the bilateral form, not by trading on his own. No case of a working partner spreading his own goods over ships of his own has been found in the project's material.
- **He could carry nothing** (doctrine): *Consolat* cap. 211, where the commendataries carry nothing of their own. That is S1.
- **He could shift the peril** (practice): by sea loan or exchange (Madurell docs. 93 and 191), and from the fifteenth century by insurance (docs. 224, 245, 255).

**The defect was in the design, not the forecasts.** Q7 asked about a setting without a historical counterpart. The guardrail "cells without counterparts" in the vault method note applied and was not flagged when the question was set. A forecast from the record had nothing to stand on. MS's 0.65 is recorded as scored, and this note records why its miss carries no information about the record.

**The historical question** compares three cases: his goods on the comanda's ship (correlated loss, open item 5), his savings at home, and the peril shifted by a sea loan. It is a later pre-registered round.

**The asymmetry the counterfactual exposes.** Access to diversification is set by capital. In S2 a trader can spread only once he holds twice `kmin`, and the record puts the spreading with the men who had capital. A working partner who cannot spread is ruined sooner, and the investor who can spread is not. Read this way, the partnership's pool is the one diversified position open to a man without capital. This is a reading for the next round to test, not a result of this one.
