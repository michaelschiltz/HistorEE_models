# Predictions: did the East India Company keep money back against loss, 2026-12-30

Written before the minutes are read. **This file is committed and pushed, so that the research-ledger anchors it, before any page of the two windows is read.** It is not edited after that. The scoring goes in `2026-12-30-company-reserves-SCORED.md`.

*ai* (claude-opus-5-6) and MS both forecast from the published record. ai's probabilities were written in before MS gave his, and MS was asked not to read them first.

## Why this round

A shared disaster that comes about once in a hundred years is one that most careers never meet (`2026-12-29-shared-disaster-SCORED.md`, addendum). Something that lives longer could remember it and keep money back. This is the first look at whether a lasting body did.

It is one company, so `METHOD-comparing-accounts.md` cannot govern it: there is no K, only yes/no answers scored by Brier's rule. The five rulings of MS of 30 December are in the project document `reserves-source-list-and-design-2026-12-30.md`.

## What the Company can and cannot separate

The Company became a body corporate "for ever" in 1609 (Harris 2019, 295). Its money did not: single voyages from 1601, a stock of £418,000 for eight years in 1613, a second for fifteen years in 1617, a third for ten in 1632, and a general permanent stock of £370,000 in 1657 (Harris 2019, 302–303; he also has the pending stocks joined into one permanent stock in 1651). **So the body that remembers and the money that lasts came apart for almost fifty years.** That splits the horizon account in two:

| Account | What it says | Under a stock for a term | Under the permanent stock |
|---|---|---|---|
| Memory | A body that has met a great loss keeps money back | Yes | Yes |
| Length of the money | Money is kept back only where it need not be handed back | No | Yes |
| Size | The larger stock can afford it | Depends on the second stock, see below | Depends |
| Several owners | Money is held until debts are in, so that all share fairly | Yes, for debts | Yes, for debts |

The Company had met a total loss by then: the whole capital of the fourth voyage of 1607, £33,000 (Harris 2019, 297, from Chaudhuri 1965, 209).

**Size.** Harris gives no figure for the second stock. ai recalls about £1.6 million, unchecked. It is to be looked up in Chaudhuri before scoring. If the second stock was much larger than the permanent one, size expects money kept back in the earlier window at least as readily as in the later.

## The source

Printed calendars of the minutes of the Company's courts. The minutes record what the directors and the shareholders decided, often with reasons, which is what the questions need. **A calendar shortens.** What it does not mention may have stood in the manuscript, so a "no" means "none recorded in the calendar".

| Window | Stock | Volume |
|---|---|---|
| T, 1617–1621 | Second, for a term | W. N. Sainsbury, *Calendar of State Papers, Colonial: East Indies, 1617–1621* (British History Online) |
| P, 1664–1667 | Permanent | E. B. Sainsbury, *Calendar of the Court Minutes, 1664–1667* (1925). Zotero `WJSRUABP`, where it is filed under the record of the 1907 volume |

Both windows have fighting with the Dutch at sea, so the danger is roughly alike. They were chosen for that and because the volumes can be had, without knowledge of what the minutes say on reserves.

**Pilot, not scored.** Twenty entries on a division or on the loss of a ship, from 1614–1616 (W. N. Sainsbury's first volume, Zotero `G98X7I4D`), the first twenty found from January 1614. The round goes ahead if at least 10 state a reason. If not, it stops, since the calendar would not be able to answer.

## The coding

- **Unit:** one dated decision of a court. The same decision repeated at later meetings counts once.
- **Kept back:** the court decides that a stated sum, or a stated part, of money or goods stays out of the next voyages and out of the division to shareholders. All three must hold: it is kept apart; the words of the entry say that it is against loss, danger or a bad turn; and it may be spent when that comes. Money kept for debts, wages, ships to be built or goods to be bought is not kept back in this sense.
- **Held over:** a division to shareholders is put off, cut or refused, and the entry gives loss or danger as a reason. It is not a reserve, because nothing is set apart, and it is counted by itself.
- **Proposed only:** the same, asked for in court and not decided. Listed, and scored as no.
- **Other remedies:** a decision to insure ships or goods, to spread goods over more ships, to arm ships, or to have them sail in company or under convoy, with danger as the reason.
- **Doubtful** entries are listed. Each question is answered with and without them, and the answer without them is scored.
- Each window is read whole. Every entry that is counted is checked on the page image, or on the keyed page where there is no image.
- A second coder, in a chat that has not seen this file, codes the listed entries from the definitions above. Differences go to MS.

## What has already been seen

- Harris 2019, 295–308. He says that sometimes "profits were reinvested for future use" and the first capital divided, and sometimes the reverse (303). He says nothing of a reserve against loss.
- The voyages' results, 1601–1612: eleven paid 95 to 234%, one lost everything (Harris 2019, 297; the project note `sea-loan-rule-draft-2026-12-22.md` has them from Hunter after Bruce).
- **Two pages of window P by mistake:** pages v and vi of Foster's introduction, opened on 30 December in looking for the title page. They name ships that left and came home in early 1664, the Commons' complaint of the Dutch in April 1664, a sum to the retiring Governor and a sale of saltpetre to the King. Nothing on money kept back or on a division.
- No minute has been read. Bruce's *Annals* (Zotero `VXZUX3WW`), built from the same records, stays closed until the scoring.
- **ai's general reading, unchecked:** the size of the second stock; fighting with the Dutch in Asia in 1618–19 and a treaty in 1619; that the Company borrowed heavily; that some minutes of the 1610s are lost.

## Predictions

All seven are historical.

**Q1. The permanent stock kept money back.** In window P at least one decision keeps money back.

**Q2. The stock for a term kept money back.** In window T at least one decision keeps money back.

**Q3. In the Dutch war shareholders had to wait.** In window P at least one division is held over.

**Q4. Shareholders of the stock for a term had to wait too.** In window T at least one division is held over.

**Q5. A loss already suffered was the reason.** At least one decision counted under Q1 to Q4 names a loss that had already happened. If none is counted, the answer is no.

**Q6. The Company reached for other remedies first.** Over both windows, decisions for other remedies outnumber those that keep back and hold over together.

**Q7. Money was held for debts not yet in.** In either window, at least one decision keeps a sum apart, or holds a division over, because money owed to the Company is not yet paid or may not be.

## Probabilities

| | Q1 | Q2 | Q3 | Q4 | Q5 | Q6 | Q7 |
|---|---|---|---|---|---|---|---|
| ai | 0.25 | 0.20 | 0.72 | 0.50 | 0.55 | 0.87 | 0.35 |
| MS | 0.75 | 0.60 | 0.70 | 0.70 | 0.75 | 0.50 | 0.50 |

MS gave his figures on 30 December from ai's brief, before seeing ai's row. On Q1 he added that he expects it in the form of a reserve. On Q2 he expects yes because of the experience of 1607. On Q7 he is unsure. Nothing was revised.

The brief gave him the facts from Harris listed above, the war of 1665–67 and the fighting in Asia around 1618–19 (the latter marked as recalled), and two cases from elsewhere: a family with goods on 13 of 14 ships of the fleet of 1757 (Baskes 2013, page to be checked) and the wool convoy lost whole in 1574 (Casado Alonso 2021, 338). It said that nothing was found on insurance or on money held for unpaid debts.

If a question cannot be scored under the rules above, it is reported as such and left out of both forecasters' scores.

## How the answers will be read

| Q1 permanent | Q2 for a term | Reading |
|---|---|---|
| yes | yes | Fits memory; the length of the money was not needed |
| yes | no | Fits the length of the money; against memory |
| no | yes | Against both; size, if the second stock was the larger |
| no | no | Neither. If Q6 is yes, the Company met danger by other means |

**These are readings of one company and settle nothing by themselves.** The minutes of 1617–1621 come only some ten years after the total loss of 1607, so a yes there may be the memory of living men as well as of a body.

## Declarations

- **The questions hang together.** Q1, Q3 and Q5 may all turn on one war. Seven answers are not seven independent pieces of evidence.
- **"At least one" favours the longer text.** The number of dated entries in each window is reported beside the answers.
- **Peril changed too.** Fighting with the Dutch in 1617–1621 was in Asia, in 1664–1667 also in home waters.
- **The permanent stock is not proof of a longer view.** It may have been adopted for forts, warehouses or the convenience of the directors.
- **A reserve can make a body last.** Here that is no trouble for the comparison, since the same Company stands in both windows.
- Whatever the brief to MS used cannot later test the account.

## Not tested here

- Whether single merchants kept money back, and whether a man who had met a great loss did so more often.
- Compulsory pools, which have a round of their own to come.
- The size of any sum against the capital at risk, which is reported if found but not predicted.
