# Predictions: did the Dutch East India Company set money apart after a great loss at sea, 2026-12-30

Drafted by ai (claude-opus-5-6). **Sealed when MS commits and pushes it, before any balance or page on cash is read.** It is not edited after that. The scoring goes in `2026-12-30-voc-reserves-SCORED.md`.

*ai* and MS both forecast. ai's probabilities were written in before MS was asked, and MS was asked not to read them first.

## Why this round

A shared disaster that comes about once in a hundred years is one that most careers never meet (`2026-12-29-shared-disaster-SCORED.md`, addendum). A body that outlasts its members could remember it and keep money back. The first look, at the English company, ended unscored because the printed calendars leave the reasons out (`2026-12-30-company-reserves-TRIAL-2.md`). Accounts can show whether money was set apart, whatever anyone said about it.

It is one company, so `METHOD-comparing-accounts.md` cannot govern it: there are only yes/no answers, scored by Brier's rule.

## The two disasters

From `calibration/voc/` (Petram 2026; coded by ai). Both fell in peace, each with its losses in or about one storm.

| | 1662 | 1737 |
|---|---|---|
| Ships lost | 6, of which 5 homeward | 8, all homeward |
| When | four of them 10–12 February | 21 May, at the Cape |
| Homeward goods lost, at cost | 1.93 million guilders | 1.92 million guilders |
| Share of a usual year's homeward goods | 57% | 25% |
| First ship home that could bring the news | 28 July 1662 | 23 August 1737 |

**The accounts closed at the end of May** (heading seen in the trial: "onder ult. Maij 1681"). So the closings of May 1662 and May 1737 were made in the Netherlands before the news. The dates of the first ship are the earliest in the table among ships that left the Cape after the loss; news by a foreign ship is possible.

## The windows

By closing, each at the end of May.

| Window | 1662 | 1737 |
|---|---|---|
| Before | 1660, 1661, 1662 | 1735, 1736, 1737 |
| After | 1663, 1664 | 1738, 1739 |
| A generation later | 1686, 1687, 1688 | 1761, 1762, 1763 |

- **After** has two closings, because war with England comes in 1665 and further heavy losses come in 1740.
- **A generation later** is 24 to 26 years. For 1737 it is also the quiet comparison ruled by MS (1760–1762, without a counted loss).
- 1722 stays held back and unread.

## The source

Nationaal Archief, The Hague, 1.04.02: yearly statements, inv. 4583 and 4584 (1660–1664), 4586 (1686–1688), 4592 (1735–1739), 4595 (1761–1763); minutes of the commissions that audited the books, inv. 4601–4606, for the same closings where they survive.

- **Q1, Q2, Q3 and Q5 are answered from the statements.** The general balance and the balance of each chamber are read whole, with the lists of cash that belong to them.
- **Q4 is answered from both.** The minutes are read for these closings only.
- Printed studies (de Korte, Klerk de Reus, the Zenodo paper) stay closed until the scoring is written. They may then be used to check it, and any difference is reported.

## The coding

**Set apart** (Q1, Q2, Q3). A sum of money, silver, or claims that can be called in, of which the statement says that it is kept, reserved or laid aside. All of these must hold:

1. It stands on a line of its own, away from the cash in daily use, and **the words say that it is held back.** A line that only names a kind of property (cash, bank money, silver, bonds) is not set apart.
2. It has no purpose other than loss or danger. Money for a payment to shareholders, interest, debts coming due, wages, ships to be built, silver to be sent out, pensions, the poor or the charter is not counted. **A sum held back without any purpose given is counted.**
3. It could be spent. If the entry stands only among the debts or as a deduction, it counts only if the other side shows where the money lay.

One chamber is enough. Money in Asia is not counted.

**Against loss, in the source's own words** (Q4). For a sum counted under set apart, the statement or the minutes name loss, storm, sea risk, enemy, accident, or a bad turn that cannot be foreseen. **A reserve in the full sense ruled by MS on 30 December needs a yes here too.**

**Cash** (Q5). Coin, bank money and uncoined silver or gold in the Netherlands, all chambers together. The mean of the closings after the loss is at least a tenth higher than the mean of those before. If some chamber's cash is missing in one of these years, it is left out of all of them. This is not a reserve. It is a weaker sign: a body that keeps more by it without saying why.

**Doubtful** entries are listed. Each question is answered with and without them, and the answer without them is scored.

**Checks.** Every page that is used has its sums added up. A page more than 0.5% away from its written total is read again; if it still does not agree, it is reported, and it is not used for Q5. MS checks the words of every entry that is counted or doubtful against the image. A second coder, in a chat that has not seen this file, codes those entries from the definitions above. Differences go to MS.

## Missing pages

- A yes stands wherever it is found.
- A no needs the general balance, or the balances of all the chambers that appear in the neighbouring years, for both closings in *after* and for at least two of three in the other windows. Otherwise the question is not scored. **Silence is not taken for a no.**
- Q4 is no if nothing is counted in the three windows and each of them could be answered. If something is counted without words and the minutes for that closing do not survive, Q4 is not scored.
- Volume 4584 lacks its statements of short loans and its inventories of the warehouses (finding aid). Neither is needed.
- The hands of 4584, 4586, 4592 and 4595 were not in the trial, and neither were the minutes. If ai cannot read a page, the page counts as missing.

## Predictions

The same five for each disaster. All are historical.

**Q1. Before.** In at least one closing before the news, money is set apart.

**Q2. After.** In at least one closing after the news, money is set apart that was not in the closings before, or the sum set apart is larger than in any of them.

**Q3. A generation later.** In at least one closing 24 to 26 years later, money is set apart.

**Q4. Against loss.** At least one sum counted in the three windows is said to be against loss or danger.

**Q5. More cash.** Cash after the loss is at least a tenth higher than before it.

## Probabilities

| 1662 | Q1 before | Q2 after | Q3 later | Q4 against loss | Q5 more cash |
|---|---|---|---|---|---|
| ai | 0.07 | 0.07 | 0.09 | 0.05 | 0.38 |
| MS | 0.40 | 0.75 | 0.75 | 0.75 | 0.60 |

| 1737 | Q1 before | Q2 after | Q3 later | Q4 against loss | Q5 more cash |
|---|---|---|---|---|---|
| ai | 0.12 | 0.10 | 0.14 | 0.07 | 0.36 |
| MS | 0.75 | 0.50 | 0.75 | 0.75 | 0.60 |

MS gave his figures on 30 December from ai's brief, before seeing ai's rows. He first gave one set of five for both disasters. Asked whether it held for both, and still before seeing ai's rows, he raised Q1 for 1737 from 0.40 to 0.75, because he thinks that the practice of holding cash separate was kept after 1662. ai then pointed out that, if the practice was already there before 1737, keeping it up is a no on Q2, which asks for money newly set apart or for more of it. He lowered Q2 for 1737 from 0.75 to 0.50. The revised figures are scored.

The brief gave him the two disasters and the later losses as listed in this file, that no ship was lost in the five years before 1662 or in 1760–1762, that the capital was permanent from 1612 and that shareholders were paid largely in spices in 1610–1612 for want of cash (Gelderblom, de Jong and Jonker 2013, 1051, 1061), and the title of an insurance of 32 tons of gold, 1612–1614 (inv. 13860–13861). It said that our notes are silent on whether ships were insured in 1662 or 1737 and on any money set apart.

If a question cannot be scored under the rules above, it is reported as such and left out of both forecasters' scores.

## How the answers will be read

| Before | After | Later | Reading |
|---|---|---|---|
| no | yes | yes | Fits memory: the loss taught it, and the lesson outlived those who saw it |
| no | yes | no | Those who saw it learned, and the body forgot |
| yes | no | any | A standing habit, which this loss did not start |
| yes | yes | yes | A habit made stronger by the loss; fits memory, but weakly |
| no | no | yes | Something else began it. Not memory of this loss |
| no | no | no | Against memory in this body |

A pattern not in the table is reported without a reading. If Q4 is no where money was set apart, the reading holds only for money held back, not for a reserve against loss.

**These are readings of one company.** They do not say whether bodies that last keep reserves more often than single merchants. That needs the merchants.

## Declarations

- **Other losses come between.** 1665–1667 and 1672–1674 (wars), three ships in 1683, before the closings of 1686–1688; eight ships in 1740 and seven in 1742, before those of 1761–1763. Money found a generation later may be the memory of these.
- **A generation is not a clean break.** A few directors may have served through all of it. If money is found later, their names and years are looked up.
- **The two disasters are not equal.** The goods lost were worth the same, but in 1662 they were more than half of a usual year's, in 1737 a quarter.
- **The questions hang together.** Without money set apart, Q4 is no. Ten answers are not ten independent pieces of evidence, and the second disaster struck the same Company.
- **The loss itself lowers cash,** since goods that are lost cannot be sold. A no on Q5 is therefore weak evidence against caution. A yes is the stronger answer.
- **Losses inside Asia are undercounted** in the ship data and are not used here.
- **The Company could meet danger in other ways:** by spreading goods over ships, by borrowing after the loss, by insuring. None of these is tested.
- **One reader.** ai reads, codes and adds up. The written totals check the figures; the words are checked by MS and a second coder.

## What has already been seen

- Everything listed in `2026-12-30-voc-reserves-TRIAL.md`, `-TRIAL-RESULT.md` and `-TRIAL-2-RESULT.md`: lists of goods and stores, headings of three summary statements, balances in small view where no sum can be made out, one heading of a list of short loans of 1681. Nothing on money kept apart.
- Ship data for both disasters and all windows.
- **ai's general reading, unchecked:** a small share capital, trade carried on with short loans, high payments to shareholders, ships as a rule not insured, and dimly the rates of some yearly payments to shareholders. **For that last reason there is no question on them,** though a cut after the loss would be a sign of holding back.
- Whatever the brief to MS used cannot later test the account.

## Not tested here

- Whether money that need not be handed back matters: the capital was permanent throughout.
- Whether a loss in war works in the same way.
- The size of any sum set apart against the capital at risk, which is reported if found but not predicted.
