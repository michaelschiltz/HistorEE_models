# Trial: can the yearly statements of the Dutch East India Company be read? 2026-12-30

Drafted by ai (claude-opus-5-6). It takes effect when MS commits and pushes it. **No page of the statements has been opened.** This is a trial of reading, not a test of any account. The questions and the probabilities follow in a file of their own, and only if the trial passes.

## What it is for

The next round asks whether the Company set money apart against loss after a great disaster at sea, and whether the money was still there a generation later. MS ruled on 30 December 2026:

- test years **1662** and **1737**, both in peace, each with its losses around one storm (`calibration/voc/`);
- **1722** held back as a repeat; **1760–1762**, without a counted loss, as the quiet comparison;
- the scanned statements decide. Printed studies are at most a guide, and stay closed until the predictions are sealed.

The statements (Nationaal Archief, The Hague, 1.04.02, inv. 4583–4597) are online as images only. The archive's viewer offers no transcription.

## The trial

| Volume | Years | Stands for |
|---|---|---|
| 4583, statements up to 1650 only | 1642–1678 | the state of things before 1662 |
| 4585 | 1677–1683 | the years after 1662 |
| 4590 | 1713–1720 | 1737 and 1760–1762 |

- **Only lists of goods are read,** sold or unsold. They show the hand and the way of writing sums without showing how the Company held its money. A page that turns out to concern cash, bonds, debts, dividends or a balance is closed at once and declared.
- **Which lists.** In 4585 and 4590 ai starts at the middle scan, in 4583 at the scan one tenth of the way in, and goes forward. The first three lists with at least ten sums and a written total are taken. If 60 scans do not yield three, the volume fails.
- **A list passes** if, on the first reading and before any correction, the sums read come to within 0.5% of the written total. Sums that ai cannot read count as nothing.
- **Words.** From each volume ai transcribes ten headings or names of goods, chosen before it knows which are hard: the first ten in the first list. MS checks them against the image. Nine of ten must be right. The test will turn on words more than on figures.
- **A volume passes** if two of its three lists pass and its words pass.

## What follows

- 4583 or 4585 fails: 1662 is not tested. 4590 fails: 1737 and the quiet years are not tested. All fail: the round ends before it begins.
- The marks (0.5%, two of three, nine of ten) are ai's choice, without a basis in earlier work.
- There is no second trial on other volumes. The first Company round had one, and it was a second chance.
- What the trial pages say is not evidence for any question.

## Weak points

- The hand of 1761–1770 is not tried. 4590 stands for it.
- The same reader reads and adds up. The written total is the only check on figures that does not depend on ai.
- 4584 (1662–1676), which the test itself will need, lacks two of its parts according to the finding aid: the statements of *anticipatiepenningen* and the inventories of the warehouses.

## Seen before this file

- The ship data in `calibration/voc/`, read for choosing the years.
- Titles and notes in the finding aid. Among them an insurance of 32 tons of gold on the Company, 1612–1614 (13860–13861).
- Our coded rows on the Company's capital (HistorEE_codebooks, `voc_1602`, `voc_1612`, `voc_1623`) and the literature behind them.
- From search results: a table of yearly sums for 1770–1795 taken from de Korte, and some headings of a working paper on the Company's finances, without figures.
- ai's general impressions of the Company's finances, unchecked. They are written down in the project note on the design of 30 December 2026, which MS has been asked not to read before he gives his probabilities.
