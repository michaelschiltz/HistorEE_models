# Who bears the loss in Lanfranco's partnerships: the blind census, scored.
#
# The analysis specified in predictions/2026-12-14-lanfranco-census.md, committed and
# pushed (69367fc) with both forecast rows before the operator brief, the bundle or the
# coding chat existed. Written on 2026-12-15, after the coding was frozen in three files.
# It runs what that file specifies and nothing it does not.
#
# Inputs (HistorEE_codebooks/records/, read only; the script refuses other bytes):
#   INSTANCES-lanfranco-census-T1-2026-12-14.csv   tomo I, acts 1-916 and their check items
#   INSTANCES-lanfranco-census-T2-2026-12-14.csv   tomo II, acts 917-1799 and their check items
#   INSTANCES-lanfranco-census-T2S-2026-12-15.csv  the 96 acts the first frame left out
#     (records/CORRECTIONS-lanfranco-census-frame-2026-12-15.md)
# The pre-registration says "the coder's instance file"; the frame correction makes it three.
# Set HISTOREE_CODEBOOKS to the codebooks clone if it is not a sibling of this repo.
#
# Fixed by the pre-registration:
#   sample        every coded act except those flagged not-a-partnership; duplicates once;
#                 an act coded .IL on a variable drops out of the tests using that variable
#   A             LN1 in {agent, shared}
#   contributes   OG1 in {joint-stock, both};  labour-only: OG1 not in {joint-stock, both}
#   alongside     OG1 in {alongside, both}
#   tests         one-sided Fisher exact
#   counts        below them a question is not scored and is reported as exploratory
# Fixed by records/CORRECTIONS-lanfranco-census-rulings-scoring-2026-12-15.md: OG1 is scored
# as coded; the readings R1 (etcetera expanded) and R2 (own capital named in the act) of
# records/RULINGS-lanfranco-census-2026-12-15.md and -figures-2026-12-15.md are reported
# beside Q5 and Q7, not scored.
# Fixed here, before any count was seen by this script: OG2 blank (1772, 1773, both LN1 .IL)
# is neither sea nor land; no row is flagged duplicate, and the script stops if one is.
#
# Standard library only. Writes reference/lanfranco_census.csv (one row per question and
# reading) and reference/lanfranco_census_acts.csv (one row per item).

using SHA

const CB = get(ENV, "HISTOREE_CODEBOOKS", joinpath(@__DIR__, "..", "..", "HistorEE_codebooks"))
const FILES = [
    ("T1",  "INSTANCES-lanfranco-census-T1-2026-12-14.csv",  "04680d213af2f121cb8ab1b9ecd40d2d91fc72bebd1a75629af944ffb0990b77"),
    ("T2",  "INSTANCES-lanfranco-census-T2-2026-12-14.csv",  "21c4af0386158133a2c7f07c58a0c53a8f038bf988b434149f4c03cad6a9f32d"),
    ("T2S", "INSTANCES-lanfranco-census-T2S-2026-12-15.csv", "0bec770322548b95ca587d385f803ae326ecc4130cb3dbe9633989a08177d71b"),
]
const OUT  = joinpath(@__DIR__, "..", "reference", "lanfranco_census.csv")
const OUTA = joinpath(@__DIR__, "..", "reference", "lanfranco_census_acts.csv")

# R1: rows coded OG1 not-stated on the abbreviated pro libra clause (ruling 1).
const R1_ACTS = Set(split("""
927 1255 1336 1342 1343 1345 1346 1354 1355 1357 1358 1359 1360 1361 1363 1366 1367 1368 1370 1372
1374 1375 1377 1381 1382 1383 1390 1456 1485 1520 1526 1527 1530 1531 1536 1542 1543 1544 1547 1548
1552 1555 1556 1557 1558 1559 1561 1562 1563 1565 1567 1569 1573 1574 1576 1577 1579 1581 1583 1584
1585 1586 1587 1601 1604 1605 1606 1607 1609 1610 1612 1613 1616 1617 1618 1623 1624 1625 1632 1636
1637 1638 1639 1641 1643 1645 1647 1648 1649 1650 1651 1652 1656 1663 1664 1665 1715 1722 1745 1751
1760 1762 1763
1105 1106 1107 1114 1118 1127 1131 1134 1138 1139 1141 1142 1153 1154 1155 1156 1160 1162 1176 1184
1193 1194 1198 1200 1204 1207 1209 1210 1213 1216 1217 1242 1249 1259 1265 1267 1271 1291"""))
# R2: rows kept alongside (own capital named in the act), and the two `both` rows (ruling 2).
const R2_OWN = Set(split("138 266 327 557 558 666 863 878 885 1016 1553 1634 1187 1192 1202"))
const R2_BOTH = Dict("407" => "both", "815" => "joint-stock")

"RFC 4180 reader: quoted fields may hold commas, quotes and newlines."
function readcsv(path)
    s = read(path, String)
    rows = Vector{Vector{String}}(); row = String[]; buf = IOBuffer(); inq = false
    cs = collect(s); i = 1
    while i <= length(cs)
        c = cs[i]
        if inq
            if c == '"'
                if i < length(cs) && cs[i+1] == '"'; write(buf, '"'); i += 1
                else inq = false end
            else
                write(buf, c)
            end
        elseif c == '"'; inq = true
        elseif c == ','; push!(row, String(take!(buf)))
        elseif c == '\n'; push!(row, String(take!(buf))); push!(rows, row); row = String[]
        elseif c == '\r'
        else write(buf, c)
        end
        i += 1
    end
    (position(buf) > 0 || !isempty(row)) && (push!(row, String(take!(buf))); push!(rows, row))
    hdr = rows[1]
    for r in rows[2:end]
        length(r) == length(hdr) || error("$path: a row has $(length(r)) fields, header $(length(hdr))")
    end
    [Dict(zip(hdr, r)) for r in rows[2:end]]
end

# The coders wrote CRLF (Python's csv default); HistorEE_codebooks stores text as LF
# (.gitattributes), so a fresh checkout, as in CI, holds the LF form. The hashes above are
# of the files as the coders wrote them; the LF bytes are accepted when their CRLF form
# has that hash, a round trip that is exact for these files (no lone CR or LF).
# Added 2026-12-15, after the first CI run on a fresh checkout; no count changes.
function checkhash(path, want)
    data = read(path)
    got = bytes2hex(sha256(data))
    got == want && return
    lf = replace(String(copy(data)), "\r\n" => "\n")
    crlf = occursin('\r', lf) ? "" : bytes2hex(sha256(replace(lf, "\n" => "\r\n")))
    crlf == want || error("$path has sha256 $got (CRLF form $crlf), not the $want this analysis was written for")
end

"P(X <= x1) for X hypergeometric: x1 successes among n1 drawn, x1 + x2 in n1 + n2."
function fisher_lower(x1, n1, x2, n2)
    N = n1 + n2; K = x1 + x2
    lo = max(0, n1 - (N - K))
    num = sum(binomial(big(K), big(k)) * binomial(big(N - K), big(n1 - k)) for k in lo:x1; init = big(0))
    Float64(num // binomial(big(N), big(n1)))
end
"P(X >= x1), the same hypergeometric."
function fisher_upper(x1, n1, x2, n2)
    N = n1 + n2; K = x1 + x2
    hi = min(K, n1)
    num = sum(binomial(big(K), big(k)) * binomial(big(N - K), big(n1 - k)) for k in x1:hi; init = big(0))
    Float64(num // binomial(big(N), big(n1)))
end

flags(r) = Set(filter(!isempty, strip.(split(r["flags"], ';'))))

function og1(r, reading)
    s = r["OG1_state"]; a = r["act_no"]
    reading == "as-coded" && return s
    reading == "R1" && return a in R1_ACTS ? "alongside" : s
    haskey(R2_BOTH, a) && return R2_BOTH[a]
    s == "alongside" && return a in R2_OWN ? "alongside" : "not-stated"
    s
end

share(x, n) = n > 0 ? x / n : NaN
fmt(x) = isnan(x) ? "NA" : string(round(x; digits = 4))

function main()
    rows = Dict{String,String}[]
    for (t, f, h) in FILES
        p = joinpath(CB, "records", f); checkhash(p, h)
        for r in readcsv(p); r["file"] = t; push!(rows, r) end
    end
    length(rows) == 196 + 193 + 96 || error("expected 485 items, found $(length(rows))")
    length(Set(r["act_no"] for r in rows)) == length(rows) || error("an act number occurs twice")
    any(r -> "duplicate" in flags(r), rows) && error("a row is flagged duplicate; the pairing is not handled here")

    sample = filter(r -> !("not-a-partnership" in flags(r)), rows)
    isA(r) = r["LN1_state"] in ("agent", "shared")
    withA = filter(r -> r["LN1_state"] != ".IL", sample)
    sea = filter(r -> r["OG2_state"] == "sea", withA)
    land = filter(r -> r["OG2_state"] == "land", withA)

    out = NamedTuple[]
    rec(q, reading, scored, a, b, c, d, p, outcome) =
        push!(out, (q = q, reading = reading, scored = scored, x1 = a, n1 = b, x2 = c, n2 = d, p = p, outcome = outcome))

    # Q1
    nA = count(isA, withA)
    rec("Q1", "as-coded", true, nA, length(withA), 0, 0, NaN, nA >= 15)
    # Q2, Q3
    xs, ns, xl, nl = count(isA, sea), length(sea), count(isA, land), length(land)
    p23 = fisher_lower(xs, ns, xl, nl)
    s23 = ns >= 20 && nl >= 20
    rec("Q2", "as-coded", s23, xs, ns, xl, nl, p23, share(xs, ns) < share(xl, nl))
    rec("Q3", "as-coded", s23, xs, ns, xl, nl, p23, share(xs, ns) < share(xl, nl) && p23 < 0.05)
    # Q4, Q5, Q7 under each reading (only as-coded is scored)
    for reading in ("as-coded", "R1", "R2")
        sc = reading == "as-coded"
        seaO = filter(r -> og1(r, reading) != ".IL", sea)
        contrib(r) = og1(r, reading) in ("joint-stock", "both")
        along(r) = og1(r, reading) in ("alongside", "both")
        lab = filter(!contrib, seaO); con = filter(contrib, seaO)
        x4, n4 = count(isA, lab), length(lab)
        sc && rec("Q4", reading, n4 >= 20, x4, n4, 0, 0, NaN, share(x4, n4) < 1 / 20)
        x5c, n5c = count(isA, con), length(con)
        p5 = fisher_upper(x5c, n5c, x4, n4)
        rec("Q5", reading, sc && n5c >= 5, x5c, n5c, x4, n4, p5, share(x5c, n5c) > share(x4, n4))
        sA = filter(isA, seaO); sN = filter(!isA, seaO)
        x7a, n7a, x7n, n7n = count(along, sA), length(sA), count(along, sN), length(sN)
        p7 = fisher_lower(x7a, n7a, x7n, n7n)
        rec("Q7", reading, sc && n7a >= 8, x7a, n7a, x7n, n7n, p7, share(x7a, n7a) < share(x7n, n7n))
    end
    # Q6, Q8
    pcy = filter(r -> r["PC_state"] == "yes", sample)
    rec("Q6", "as-coded", true, length(pcy), length(sample), 0, 0, NaN, !isempty(pcy))
    rec("Q8", "as-coded", !isempty(pcy), count(r -> r["PCT_state"] == "investor", pcy), length(pcy), 0, 0, NaN,
        !isempty(pcy) && all(r -> r["PCT_state"] == "investor", pcy))

    mkpath(dirname(OUT))
    open(OUT, "w") do io
        println(io, "question,reading,scored,x1,n1,x2,n2,p_fisher_one_sided,outcome")
        for o in out
            println(io, join((o.q, o.reading, o.scored, o.x1, o.n1, o.x2, o.n2, fmt(o.p), o.outcome), ","))
        end
    end
    open(OUTA, "w") do io
        println(io, "file,act_no,in_sample,reason,LN1_state,A,OG2_state,OG1_as_coded,OG1_R1,OG1_R2,PC_state")
        for r in sort(rows; by = r -> parse(Int, r["act_no"]))
            reason = "not-a-partnership" in flags(r) ? "not-a-partnership" :
                     r["LN1_state"] == ".IL" ? "LN1 .IL" : ""
            println(io, join((r["file"], r["act_no"], isempty(reason), reason, r["LN1_state"], isA(r),
                              isempty(r["OG2_state"]) ? "blank" : r["OG2_state"],
                              og1(r, "as-coded"), og1(r, "R1"), og1(r, "R2"), r["PC_state"]), ","))
        end
    end

    println("items $(length(rows)); sample (not not-a-partnership) $(length(sample)); LN1 not .IL $(length(withA))")
    println("A acts: ", join(sort([r["act_no"] for r in withA if isA(r)]; by = x -> parse(Int, x)), " "))
    for o in out
        println(rpad("$(o.q) $(o.reading)", 14), " scored=", rpad(string(o.scored), 6),
                " $(o.x1)/$(o.n1)", o.n2 > 0 ? " vs $(o.x2)/$(o.n2)" : "", isnan(o.p) ? "" : "  p=$(fmt(o.p))",
                "  outcome=$(o.outcome)")
    end
end

main()
