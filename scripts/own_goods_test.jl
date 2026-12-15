# Where the working partner's own capital sits, tested against the record.
#
# The analysis specified in predictions/2026-12-14-own-goods-record-test.md, committed
# and pushed with both forecast rows before this script was written, and before the
# blind coding chat opened a source. It runs what that file specifies and nothing it
# does not, under the rulings of HistorEE_codebooks/records/
# RULINGS-own-goods-adjudication-2026-12-14.md (fixed before the key was joined).
#
# Inputs (HistorEE_codebooks/records/, read only; the script refuses other bytes):
#   INSTANCES-own-goods-2026-12-14.csv  the coder's OG1/OG2 for OG-01..OG-91
#   KEY-own-goods-2026-12-14.csv        og_id -> group (L: agent bears loss; N: investor)
# Set HISTOREE_CODEBOOKS to the codebooks clone if it is not a sibling of this repo.
#
# Fixed by the pre-registration:
#   sample    OG2 = sea; acts flagged not-a-partnership excluded; OG1 = .IL excluded
#   exposure  OG1 in {alongside, both}
#   aL, aN    share exposed among sample acts in L and in N
#   p         one-sided Fisher exact test of aL < aN
#   power     if aN < 0.15, or no L act is in the sample, Q2-Q4 are not scored
# Fixed by the rulings: the coding is scored as given; variants V1 (the trader's own
# societas not counted: OG-04, OG-14, OG-90 -> not-stated), V2 (pro-rata clauses
# counted: OG-54, OG-55, OG-75 -> alongside) and V1+V2 are reported, not scored; the
# duplicate OG-69 = OG-77 counts once, under OG-69, unless its copies lie in
# different groups, when both are excluded.
# Fixed here, before any count was seen: Q5 counts the L acts in the analysis sample
# (after the exclusions above); the raw count of L acts coded sea is reported too.
#
# Standard library only. Writes reference/own_goods_test.csv (one row per variant)
# and reference/own_goods_test_acts.csv (one row per item, with the reason it is in or
# out of the scored sample).

using SHA

const CB = get(ENV, "HISTOREE_CODEBOOKS", joinpath(@__DIR__, "..", "..", "HistorEE_codebooks"))
const INST = joinpath(CB, "records", "INSTANCES-own-goods-2026-12-14.csv")
const KEY  = joinpath(CB, "records", "KEY-own-goods-2026-12-14.csv")
const SHA_INST = "dae57c9484fa06d627fbbf9ae1c35fff9733a2494d7b6f6fed7752930c552054"
const SHA_KEY  = "9a3dc0fa0f6e576ddd58c6fdd8174526ec6492bd2b083c51c735c318625cfa82"
const OUT  = joinpath(@__DIR__, "..", "reference", "own_goods_test.csv")
const OUTA = joinpath(@__DIR__, "..", "reference", "own_goods_test_acts.csv")

const V1_ACTS = ("OG-04", "OG-14", "OG-90")
const V2_ACTS = ("OG-54", "OG-55", "OG-75")
const DUP = ("OG-69", "OG-77")
const EXPOSED = ("alongside", "both")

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

# The coder and the operator wrote CRLF (Python's csv default); HistorEE_codebooks stores
# text as LF (.gitattributes), so a fresh checkout, as in CI, holds the LF form. The
# hashes above are of the files as written; the LF bytes are accepted when their CRLF form
# has that hash, a round trip that is exact for these files (no lone CR or LF). Added
# 2026-12-15: CI had failed here since the run that added this script (HistorEE_codebooks
# records/CORRECTIONS-lanfranco-census-line-endings-2026-12-15.md). No count changes.
function checkhash(path, want)
    data = read(path)
    got = bytes2hex(sha256(data))
    got == want && return
    lf = replace(String(copy(data)), "\r\n" => "\n")
    crlf = occursin('\r', lf) ? "" : bytes2hex(sha256(replace(lf, "\n" => "\r\n")))
    crlf == want || error("$path has sha256 $got (CRLF form $crlf), not the $want this analysis was written for")
end

"P(X <= x) for X hypergeometric: x exposed among nL drawn, K exposed in N total."
function fisher_lower(xL, nL, xN, nN)
    N = nL + nN; K = xL + xN
    den = binomial(big(N), big(nL))
    lo = max(0, nL - (N - K))
    num = sum(binomial(big(K), big(k)) * binomial(big(N - K), big(nL - k)) for k in lo:xL; init = big(0))
    Float64(num // den)
end

flags(r) = Set(strip.(split(r["flags"], ';')))

function main()
    checkhash(INST, SHA_INST); checkhash(KEY, SHA_KEY)
    inst = readcsv(INST); key = readcsv(KEY)
    length(inst) == 91 && length(key) == 91 || error("expected 91 items in each input")
    grp = Dict(r["og_id"] => r["group"] for r in key)
    keys_i = Set(r["og_id"] for r in inst)
    keys_i == Set(keys(grp)) || error("instance and key ids differ")

    # Ruling 3: the duplicate.
    dup_drop = grp[DUP[1]] == grp[DUP[2]] ? Set([DUP[2]]) : Set(DUP)

    variants = (("as-coded", true, false, false), ("V1", false, true, false),
                ("V2", false, false, true), ("V1+V2", false, true, true))
    acts_out = NamedTuple[]
    res = NamedTuple[]
    raw_L_sea = 0
    for (vname, scored, v1, v2) in variants
        nL = xL = nN = xN = 0
        for r in sort(inst; by = r -> r["og_id"])
            id = r["og_id"]; g = grp[id]
            og1 = r["own_capital_state"]; og2 = r["terrain_state"]
            v1 && id in V1_ACTS && (og1 = "not-stated")
            v2 && id in V2_ACTS && (og1 = "alongside")
            reason = id in dup_drop ? "duplicate (ruling 3)" :
                     "not-a-partnership" in flags(r) ? "not-a-partnership" :
                     og1 == ".IL" ? "OG1 .IL" :
                     og2 != "sea" ? "terrain $(og2)" : ""
            if scored
                g == "L" && og2 == "sea" && !(id in dup_drop) && (raw_L_sea += 1)
                push!(acts_out, (og_id = id, group = g, own_capital_state = og1, terrain_state = og2,
                                 exposed = og1 in EXPOSED, in_sample = isempty(reason), reason = reason))
            end
            isempty(reason) || continue
            e = og1 in EXPOSED
            if g == "L"; nL += 1; xL += e
            else nN += 1; xN += e end
        end
        aL = nL > 0 ? xL / nL : NaN; aN = nN > 0 ? xN / nN : NaN
        p = nL > 0 && nN > 0 ? fisher_lower(xL, nL, xN, nN) : NaN
        push!(res, (variant = vname, scored = scored, nL = nL, xL = xL, aL = aL,
                    nN = nN, xN = xN, aN = aN, p = p))
    end

    mkpath(dirname(OUT))
    open(OUT, "w") do io
        println(io, "variant,scored,nL_sea,xL_exposed,aL,nN_sea,xN_exposed,aN,p_fisher_one_sided")
        for r in res
            println(io, join((r.variant, r.scored, r.nL, r.xL, round(r.aL; digits = 4), r.nN, r.xN,
                              round(r.aN; digits = 4), round(r.p; digits = 4)), ","))
        end
    end
    open(OUTA, "w") do io
        println(io, "og_id,group,own_capital_state,terrain_state,exposed,in_sample,reason")
        for a in acts_out
            println(io, join((a.og_id, a.group, a.own_capital_state, a.terrain_state,
                              a.exposed, a.in_sample, a.reason), ","))
        end
    end

    s = res[1]
    q1 = s.aN >= 0.15
    scorable = q1 && s.nL > 0
    q2 = scorable ? s.aL < s.aN : missing
    q3 = scorable ? (s.aL < s.aN && s.p < 0.10) : missing
    q4 = scorable ? s.xL == 0 : missing
    q5 = s.nL >= 8
    println("as coded: L $(s.xL)/$(s.nL) exposed (aL = $(round(s.aL; digits = 3))), ",
            "N $(s.xN)/$(s.nN) (aN = $(round(s.aN; digits = 3))), p = $(round(s.p; digits = 4))")
    println("L acts coded sea before exclusions (duplicate counted once): $raw_L_sea")
    println("Q1 $q1  Q2 $q2  Q3 $q3  Q4 $q4  Q5 $q5", q5 ? "" : "  (fewer than 8: exploratory)")
    for r in res[2:end]
        println("$(r.variant): L $(r.xL)/$(r.nL), N $(r.xN)/$(r.nN), p = $(round(r.p; digits = 4))")
    end
end

main()
