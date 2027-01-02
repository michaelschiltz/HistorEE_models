# Comparing accounts on the same deeds: the method, fixed 2026-12-22

This is the method for testing the survival account against its rivals on coded deeds. It is fixed before any such test is designed and applies from the ninth analysis on. The first eight analyses stand as they were scored. The arithmetic is in `src/compare.jl`, tested in `test/compare.jl`.

Drafted by ai (claude-opus-5-6) at MS's request. Amended four times since, on 22 and 23 December 2026, before any test was designed: see "Amendments" at the end.

## Why the method changes

The seventh and eighth analyses tested the record with one-sided Fisher exact tests. A small *p*-value says that the pattern would be rare if terrain made no difference. It does not say which account of the pattern is better. In Lanfranco the terrain difference is large, and both the survival account and the genre account expect it, so the test could not decide between them.

Jeffreys (1961, 385, 390–391) makes both points: a hypothesis can be rejected for failing to predict results that did not occur, and rejecting it is of little use without a stated alternative. The remedy is to compare how well stated accounts foretold the same deeds.

## The measure

Each account says, before the deeds are read, how likely the clause in question is in each kind of deed. Its score is the probability it gave to what the deeds then show. **K** is the ratio of two accounts' scores: how many times better one foretold the deeds than the other (Jeffreys 1961, ch. V and App. B).

K also updates belief. The odds between two accounts after the deeds are the odds before, multiplied by K. That is Bayes' theorem. K is what the project publishes; readers can supply their own odds.

## Two losses, two clauses

"Loss on the working partner" covers two things, and a deed can treat them differently. They are coded and tested separately, and their counts are never pooled.

- **Peril**: shipwreck, piracy, seizure, and on land robbery or fire. Who bears the investor's capital if it is lost this way?
- **Commercial loss**: the goods arrive and sell badly. Who bears the shortfall? Under a fixed repayment, such as a sea loan, the working partner does.

A sea loan puts peril on the investor and commercial loss on the working partner (Williamson 1999, 50). A deed that names only "loss" is coded as undivided and reported apart. Loss on capital the working partner put in himself, as in the bilateral *colleganza*, is also reported apart.

## The accounts

| Account     | Peril                                                                                                                                                                                                | Commercial loss                                                                                                                              | Sources                                                                                                             |
|-------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------|
| Survival    | He carries it where he can survive it, so less often where total loss is likely                                                                                                                      | No claim yet: it has to come from a model run                                                                                                | the models here, with the calibration sources                                                                       |
| Information | It lies with the investor wherever it can be proved, whatever the terrain. This is González de Lara's claim; Williamson assumes that the investor bears peril and does not explain it (1999, 10, 21) | It falls on the working partner, by a fixed repayment, where the investor cannot check his report; otherwise the investor bears or shares it | Williamson 1999, 50, 55; 2002, 4–6, 15; 2019, 176–178, 197, 200; González de Lara 2000, 101–108; 2011, 111–112, 117 |
| Genre       | The clause belongs to a drafting formula, and terrain matters only through the formula                                                                                                               | The same                                                                                                                                     | the formularies and the notary's own practice                                                                       |
| Open        | No claim: every rate is equally likely in every cell                                                                                                                                                 | The same                                                                                                                                     | none                                                                                                                |

An account enters the test of a clause only if it makes a claim about that clause. At sea, survival and information both expect peril to fall on the investor, so sea deeds alone cannot separate them on that clause.

The open account is a yardstick. If it foretells the deeds better than all the others, none of them explains the deeds.

An account enters a test only when its rates are derived from its own literature, with page references. None is given here. The information account's literature has been read in part, and the figures it offers await the check in step 2.

## The steps

1. **Fix the clause and the cells.** A cell is a kind of deed, such as sea or land, or a formula within one of these. It must be recognisable without reading the loss clause. Where cells turn on whether the investor could check the working partner's report, that is coded from evidence outside the contract, before its form is seen. Dangerous trade and unwatched trade are coded as separate properties, because a convoy both protected and allowed comparison.
2. **State the accounts.** For each cell or group of cells, give a rate and how firmly it is held, expressed as the number of deeds the belief is worth. No rate may be 0 or 1, since a single deed would then refute the account. The rival's rates are set to make its best case, and are checked by someone other than ai.
3. **Check that the test can decide.** `design()` simulates corpora of the planned size. It applies every rule below, not K alone. The test goes ahead only if each account, were it true, would be found right at least 80 times in 100. If not, more deeds are needed or another question.
4. **Seal.** Commit and push the clause, the cells, the accounts, the deeds to be read, the counting unit and the variants of step 6. MS and ai also forecast whether K will reach 10, and those forecasts are scored by Brier's rule as before.
5. **Code blind**, by the codebooks' batch procedure.
6. **Report** the counts, K for every pair of accounts, and K again with every belief held four times less firmly and four times more firmly. `verdict()` applies the rules.

## The rules

- **K of 10 or more decides; K of 1/10 or less decides the other way.** Between them the deeds have not decided, and the report says so. Jeffreys calls evidence beyond 10 strong (1961, 432). An account that is true is misled this far at most one time in ten.
- **The result must hold in all three versions of step 6.** If the firmness of the beliefs changes the verdict, the deeds have not decided.
- **The favoured account must also beat the open account:** K against it must be above 1 with beliefs as stated. If that K is below 10, the report says that the favoured account is only the better of the two and is not itself well supported.
- **Two accounts that coincide in the deeds cannot be separated.** If every land deed uses a guarantee formula and no sea deed does, terrain and genre make the same prediction. The number of deeds in each cell of formula by terrain is reported at step 3, from the parts of the deed that do not state the loss.
- **One notary is one notary.** Deeds from one cartulary share a hand. A result is stated for that cartulary, and each further cartulary is scored separately from the original sealed accounts. The values of K are not multiplied across cartularies.
- **The unit is the voyage.** All contracts of one traveller on one voyage, within one cell, count as one choice. In the counts above and in `src/compare.jl`, "deeds" then means voyages. On land, a journey counts as a voyage. Where no voyage is involved, as with a shop, the unit is the act, and acts between the same parties on the same day count once.
  - **How a voyage is recognised** is fixed at step 4, without reading the clause: by the ship or its master and the season of sailing and, where no ship is named, by destination and date. Doubtful cases are listed.
  - **A mixed voyage** has contracts that answer differently, such as a loan and a share on one ship. It is not dropped and not split. The verdict is computed twice, with every mixed voyage read as having the clause and as not having it, and holds only if both readings agree. Mixed voyages are listed in the report, because they compare contracts with the traveller and the voyage held constant.
- **What a deed leaves out is coded as not stated.** The traveller's own stake is coded as present, stated to be none, or not stated. "Not stated" is never read as "none", and even "stated to be none" speaks of that contract only. His means are coded from evidence outside the contract. Shares with and without a stated stake are reported apart.
- **A silent deed is not scored.** K is computed only on deeds that state who bears the loss in question. Silence does not show that the investor bore it: custom or statute may have settled the matter. Silent deeds are counted and reported for every cell, with the default rule that applied where it is known. The number planned in step 3 is the number of voyages, or acts where there is no voyage, expected to state the clause, not the size of the corpus.
- **Stated deeds may be the exceptions.** Parties have most reason to write a clause when they depart from custom. A result therefore holds for deeds that state the clause, and is not extended to the silent ones.
- **No evidence is used twice.** Deeds that helped to set an account's rates cannot test it. This excludes Lanfranco, Cassinese, Scriba, Amalric, the Madurell census, and the Venetian, Seville and Geniza deeds already coded. It also excludes the deeds behind the information account's figures: Venice 1021–1261 and Venetian Crete 1278–1400.
- **No *p*-value decides anything.** The counts are always printed, so anyone can compute one.
- **Any change after the seal is listed in the scoring file with its reason.**

## An example with invented numbers

Suppose that, among deeds that state who bears the loss, one account expects it to fall on the working partner in 2% of sea deeds and 30% of land deeds, and another expects 10% in both. Each belief is worth 20 deeds. The deeds then show 1 in 60 at sea and 9 in 30 on land.

| Beliefs worth | K, first against second | K, first against open |
|---------------|-------------------------|-----------------------|
| 5 deeds       | 1,078                   | 7.7                   |
| 20 deeds      | 2,190                   | 32                    |
| 80 deeds      | 2,936                   | 71                    |

The first account beats the second in every version. Against the open account it has K = 32 with its beliefs as stated, so under these rules **the deeds decide for the first account**, and it is well supported.

The same two accounts show what step 3 is for:

| Deeds planned     | Found right if the first is true | Found right if the second is true |
|-------------------|----------------------------------|-----------------------------------|
| 10 sea, 10 land   | 48%                              | 0%                                |
| 50 sea, 20 land   | 74%                              | 37%                               |
| 100 sea, 30 land  | 85%                              | 61%                               |
| 200 sea, 100 land | 93%                              | 81%                               |

Only the last corpus is large enough.

## What K does not show

- **That the favoured account is true.** It foretold these deeds better than the rivals that were stated. An account nobody stated may do better still.
- **Why the parties wrote the clause.** A rule that improves survival may have been adopted for another reason.
- **Anything beyond the kind of deed that was read.**

## To settle before the ninth analysis

1. Finish reading the information account: González de Lara's model chapters (2000) and 2008, 254–270, are still unread. Then set its rates. Williamson has been read; his model gives a direction, not rates.
2. Run the models for commercial loss under a fixed repayment, with peril on the investor, so that the survival account has a claim on that clause.
3. Choose a corpus not yet read by the project, with deeds in enough cells of formula by terrain.
4. Name the person who checks the rival's rates.

## Amendments

**2026-12-22, before any test was designed.** The clause "loss on the working partner" was split into peril and commercial loss. Reading Williamson and González de Lara showed that their account explains who bears commercial loss, while peril falls on the investor in loans and share contracts alike: of 760 Cretan contracts of 1303–1351, one puts it on the agent (Williamson 2002, 15). The first version said that "hazard moves them away from sharing risk", which holds only for commercial risk. The Venetian and Cretan deeds behind their figures were added to the excluded evidence, and "watched" trade must now be coded from outside the contract.

**2026-12-22, second amendment, before any test was designed.** Two rules on silent deeds were added. In Lanfranco, 361 of 363 sea acts and 27 of 34 land acts say nothing about who bears the loss, so the share of all acts that put loss on the agent mostly measures silence.

**2026-12-22, third amendment, before any test was designed.** The rule on the open account did not say by how much it must be beaten, and the example read it as 10 in all three versions. Beliefs held four times more loosely are close to the open account, so a true account could hardly ever pass. The rule is now K above 1 with beliefs as stated, with a warning below 10. `design()` checked K alone and now applies every rule; the example's figures were recomputed and the corpora needed are larger. The information account's claim about peril is credited to González de Lara, since Williamson assumes it.

**2026-12-23, fourth amendment, before any test was designed.** The unit was the act; it is now the voyage. A second rule says how the traveller's own stake is coded. Both come from deeds of Tommaso Viadro of Venice, 1197–1212, which are already excluded as evidence.

- *The voyage.* On each of his five voyages with several shareholders, all of them had the same form of share, while the same investors changed form from one voyage to the next. His contracts on one voyage look like one decision, not several, and counting them singly would use the same evidence more than once. This is one man's practice. A possible exception is known: in November 1190 Domenico Corner took a one-sided and a two-sided share for Apulia, perhaps on two ships (Morozzo della Rocca and Lombardo 1940, nos. 391, 397). In the example above with 50 sea and 20 land voyages, suppose the second account is true and every voyage has three like contracts. Counted singly, they raise wrong verdicts from 0.4% to 3.4% (`test/compare.jl`).
- *Mixed voyages.* On one ship in the winter of 1202–03 he took three shares and one fixed debt (Lombardo and Morozzo della Rocca 1953, nos. 56–59). `voyages()` counts such cases, and `verdict()` applies the double reading.
- *The stake.* In June 1207 he took 38 *lire* for Durazzo with no stake stated, while money of his own was out on loan for 100 *hyperpera* payable there (nos. 69, 71). A contract that states no stake does not show that the traveller had no means.

Corpora are now planned in voyages, so more deeds are needed than the earlier estimates suggest.

## References

- González de Lara, Y. 2000. "Enforceability and Risk-Sharing in Financial Contracts: From the Sea Loan to the Commenda in Late Medieval Venice." PhD thesis, European University Institute.
- González de Lara, Y. 2008. "The Secret of Venetian Success: A Public-Order, Reputation-Based Institution." *European Review of Economic History* 12: 247–285.
- González de Lara, Y. 2011. "Litigation Plus Regulation". Ch. 5 in J. G. S. Koppell (ed.), *Origins of Shareholder Advocacy*.
- Jeffreys, H. 1961. *Theory of Probability*. 3rd ed. Oxford: Clarendon Press.
- Lombardo, A., and R. Morozzo della Rocca. 1953. *Nuovi documenti del commercio veneto dei sec. XI–XIII*. Venice.
- Morozzo della Rocca, R., and A. Lombardo. 1940. *Documenti del commercio veneziano nei secoli XI–XIII*. 2 vols. Rome and Turin.
- Williamson, D. V. 1999. "The Design of Agency Relations: Four Essays on Contract Theory, Applications, and Experimentation." PhD thesis, California Institute of Technology.
- Williamson, D. V. 2002. "Transparency, Contract Selection and the Maritime Trade of Venetian Crete, 1303–1351." Working paper, version of July 2002.
- Williamson, D. V. 2019. "The Financial Structure of Commercial Revolution: Financing Long-Distance Trade in Venice 1190–1220 and Venetian Crete 1278–1400." In *The Economics of Adaptation and Long-Term Relationships*. Cheltenham: Edward Elgar.
