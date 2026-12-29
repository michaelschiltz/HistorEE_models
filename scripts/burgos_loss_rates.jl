# How much of the sums insured at Burgos the consulate ordered to be paid, 1566-77, and
# how far the yearly rates vary beyond chance.
#
# A description of the record for calibration, not a test: no prediction is scored here,
# and no ship is coded or counted. It replaces a calculation made by hand on 2026-12-29,
# which was never committed. That one gave 8.1 % and 0.02. It took the printed totals as
# they stand, and it set the payments of October to September against the policies of the
# calendar year in which that period ends, most of which were taken out after the payments.
#
# Input: calibration/burgos_yearly.csv. A row is a year y:
#   insured       sums insured in calendar year y (Casado Alonso 2021, 143, cuadro 17)
#   paid_printed  payments of the consular year y/y+1 (ibid. 348-349, cuadro 50)
#   paid_entries  the same, added up again from the entries of the book itself
#                 (ADPB, Consulado del Mar, CM 35), without the clerk's adding errors
#
# Three choices are open, and each is varied:
#   payments  printed or entries
#   partials  Until 1570 the book leaves partial awards out of the margin. `none` adds
#             nothing; `known` adds the awards that could be reckoned for 1565-67, and
#             the same proportion for the other years that lack them; `high` adds the
#             proportion partial awards have to full ones in 1571-73.
#   lag       which year's policies the payments of y/y+1 fall on. `0`: those of y;
#             `half`: half on y, half on y-1; `1`: those of y-1.
#
# rho is the variance of the yearly rate over p(1-p), weighted by sums insured. If every
# insured ducat stood or fell alone it would be 0. It is also the correlation between two
# insured ducats of the same year. Ships of unequal size make it positive without any
# shared cause: with n equal and independent risks a year it would be 1/n. `shared_n`
# takes that off. n is not known; about 900 policies were taken out a year (ibid. 144),
# with several on one ship, so 900 is too high and 100 is a guess at a low value.
#
# Standard library only. Writes reference/burgos_loss_rates.csv.

const IN = joinpath(@__DIR__, "..", "calibration", "burgos_yearly.csv")
const OUT = joinpath(@__DIR__, "..", "reference", "burgos_loss_rates.csv")

# Partial and full awards of 1571-73, from the transcription in HistorEE_codebooks
# (records/TRANSCRIPTION-burgos-cm35-1571-73-2026-12-29.csv, columns kind and
# ducats_in_margin).
const PARTIAL_7173 = 23040.0 + 37387.5
const FULL_7173 = 135900.0 + 214974.5
# One event that can be named: two judgments of January 1570 on zabras held in England.
const ENGLAND = 27200.0 + 23000.0

total(v) = foldl(+, v; init = 0.0)

"The first seven fields of each row; the note is not read."
function readyears(path)
    rows = [split(l, ',') for l in Iterators.drop(eachline(path), 1)]
    num(s) = isempty(s) ? nothing : parse(Float64, s)
    return Dict(parse(Int, r[1]) => (insured = num(r[2]), printed = num(r[3]),
                                     entries = num(r[4]), in_margin = r[5], known = num(r[6])) for r in rows)
end

"What to add to a year's payments for the partial awards the margin leaves out."
function partials(Y, y, how)
    r = Y[y]
    (how == "none" || r.in_margin == "yes") && return 0.0
    how == "high" && return r.entries * PARTIAL_7173 / FULL_7173
    r.known === nothing || return r.known
    k = [Y[1565], Y[1566]]
    return r.entries * total([q.known for q in k]) / total([q.entries for q in k])
end

function exposure(Y, y, lag)
    lag == "0" && return Y[y].insured
    lag == "1" && return Y[y-1].insured
    return (Y[y].insured + Y[y-1].insured) / 2
end

"The years that can be used: 1565 is a part-year on the insured side."
years(lag) = lag == "0" ? (1566:1576) : (1567:1576)

function measure(paid, insured)
    P, N = total(paid), total(insured)
    p = P / N
    rho = total(insured .* (paid ./ insured .- p) .^ 2) / N / (p * (1 - p))
    return p, rho
end

function main()
    Y = readyears(IN)
    open(OUT, "w") do io
        println(io, "payments,partials,lag,england,first_year,last_year,rate,lowest_year,highest_year,rho,rho_without_one_year_min,rho_without_one_year_max,shared_900,shared_300,shared_100")
        for pay in ("printed", "entries"), part in ("none", "known", "high"), lag in ("0", "half", "1"), england in ("in", "out")
            ys = years(lag)
            paid = [getfield(Y[y], Symbol(pay)) + partials(Y, y, part) - (england == "out" && y == 1569 ? ENGLAND : 0.0) for y in ys]
            ins = [exposure(Y, y, lag) for y in ys]
            p, rho = measure(paid, ins)
            r = paid ./ ins
            loo = [measure(paid[setdiff(1:end, i)], ins[setdiff(1:end, i)])[2] for i in eachindex(ins)]
            f(x) = round(x; digits = 4)
            shared(n) = f(max(0.0, (rho - 1 / n) / (1 - 1 / n)))
            println(io, join((pay, part, lag, england, first(ys), last(ys), f(p), f(minimum(r)), f(maximum(r)), f(rho),
                              f(minimum(loo)), f(maximum(loo)), shared(900), shared(300), shared(100)), ","))
            if pay == "entries" && part == "known" && england == "in"
                println("lag $lag: rate $(f(p)), rho $(f(rho)) ($(f(minimum(loo)))-$(f(maximum(loo))) without one year)")
                println("  ", join(("$y $(round(100q; digits = 1))" for (y, q) in zip(ys, r)), "  "))
            end
        end
    end
end

main()
