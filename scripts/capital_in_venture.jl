# The working partner's capital in the joint venture, over a century and over a
# working life.
#
# The analysis specified in predictions/2026-12-13-capital-in-venture.md, committed
# and pushed in dc16a9f with all three forecast rows, before this script was written.
# It runs what that file specifies and nothing it does not.
#
# Settings for B's own capital (src/sharing_core.jl, no change to the core):
#   C0   at home: b_commits = 0, b_outside = :idle; contract G (the fourth round's S1)
#   H1a  half aboard separately: b_commits = 0, :same_ship, b_ride = 0.5; contract G
#   C1   half committed to the pool (b_commits = 0.5), the rest at home (:idle)
#   C2   all committed (b_commits = 1.0)
# with two loss rules for C1 and C2:
#   P    loss follows contribution: loss_rule = :prorata, liability = :stake
#   K    loss follows the profit share, out of his estate: :as_gain, :estate
# and a fixed profit share φB scanned over 0.10–0.50. Horizons T = 25 and T = 100.
# At T = 100 the C0 and H1a cells must reproduce reference/savings_settings.csv (S1, G)
# and reference/same_ship.csv (H1a, G) in every field those files carry; the script
# writes nothing if any differs. All jobs run over threads (julia -t N).
#
# Writes reference/capital_in_venture.csv.

include(joinpath(@__DIR__, "sharing_rules.jl"))

const M       = 10_000
const SEED    = 20261213
const SIGMAS  = (0.10, 0.15, 0.20, 0.30)
const LAMBDAS = (0.0, 0.01, 0.03, 0.05)
const RECS    = (0.0, 0.5)
const NVS     = (1, 2, 4)
const TS      = (25.0, 100.0)
const PHIBS   = round.(0.10:0.01:0.50; digits = 2)
"(setting, rule): b_commits, loss_rule, liability, outside kw."
const ARMS = (("C0", "G", 0.0, :as_gain, :estate, (b_outside = :idle,)),
              ("H1a", "G", 0.0, :as_gain, :estate, (b_outside = :same_ship, b_ride = 0.5)),
              ("C1", "P", 0.5, :prorata, :stake,  (b_outside = :idle,)),
              ("C1", "K", 0.5, :as_gain, :estate, (b_outside = :idle,)),
              ("C2", "P", 1.0, :prorata, :stake,  (b_outside = :idle,)),
              ("C2", "K", 1.0, :as_gain, :estate, (b_outside = :idle,)))

mean_preserving_μ(λ, r) = 0.05 - log1p(-(1 - exp(-λ)) * (1 - r))

calib_params(σ, λ, r, nv, T, kw) = Params(mean_preserving_μ(λ, r), σ, 1.0, T, 0.1;
    xB0 = 0.2, kmin = 0.5, a_trades = false, r0 = 0.0, nv = nv, jump_rate = λ, recovery = r, kw...)

contract(bc, lr, li, φB) = Contract(b_commits = bc, gain_rule = :fixed, φB = φB, loss_rule = lr, liability = li)

"B's survival and median growth, A's survival and median growth, and B's survival
with the investor replaced on ruin; common random numbers across contracts."
function individual(c::SharingRule, p::Params)
    rng = Xoshiro(SEED)
    h = [history(c, rng, p; replaceA = false, replaceB = false) for _ in 1:M]
    rngk = Xoshiro(SEED)
    hk = [history(c, rngk, p; replaceA = true, replaceB = false) for _ in 1:M]
    survB = mean(x.aliveB for x in h)
    return (survB = survB, se_survB = sqrt(survB * (1 - survB) / M),
            survA = mean(x.aliveA for x in h),
            med_gA = median([growth(x.xA, p.xA0, p) for x in h]),
            med_gB = median([growth(x.xB, p.xB0, p) for x in h]),
            survB_keep = mean(x.aliveB for x in hk))
end

compatible(s) = s.survB ≥ 0.9 && s.med_gA ≥ 0
region(scan) = (ok = [s.phiB for s in scan if compatible(s)]; isempty(ok) ? "none" : @sprintf("%.2f–%.2f", minimum(ok), maximum(ok)))

function jobs()
    J = []
    for (st, rule, bc, lr, li, kw) in ARMS, T in TS, σ in SIGMAS, λ in LAMBDAS, r in RECS, nv in NVS
        λ == 0 && r > 0 && continue
        push!(J, (st, rule, bc, lr, li, kw, T, σ, λ, r, nv))
    end
    return J
end

"Compare C0 and H1a at T = 100 with the earlier reference files, field by printed field."
function reproduction_check(rows)
    K = ("sigma", "lambda", "recovery", "nv", "phiB")
    V = ("survB", "se_survB", "survA", "med_gA")
    function load(file, setting)
        L = readlines(normpath(joinpath(@__DIR__, "..", "reference", file)))
        h = split(L[1], ",")
        ik = [findfirst(==(k), h) for k in K]; iv = [findfirst(==(v), h) for v in V]
        ib = findfirst(==("block"), h); is = findfirst(==("setting"), h)
        d = Dict{Vector{String},Vector{String}}()
        for l in L[2:end]
            f = split(l, ",")
            f[is] == "\"$setting\"" && f[ib] == "\"G\"" || continue
            d[String.(f[ik])] = String.(f[iv])
        end
        return d
    end
    refs = Dict("C0" => load("savings_settings.csv", "S1"), "H1a" => load("same_ship.csv", "H1a"))
    found = Dict("C0" => 0, "H1a" => 0); differ = String[]
    for r in rows
        r.setting in ("C0", "H1a") && r.T == 100.0 || continue
        k = collect(string.((r.sigma, r.lambda, r.recovery, r.nv, r.phiB)))
        haskey(refs[r.setting], k) || continue
        found[r.setting] += 1
        v = collect(string.((r.survB, r.se_survB, r.survA, r.med_gA)))
        v == refs[r.setting][k] || push!(differ, r.setting * " " * join(k, ",") * " new " * join(v, ",") * " old " * join(refs[r.setting][k], ","))
    end
    return (expected = Dict(s => length(d) for (s, d) in refs), found = found, differ = differ)
end

function main()
    J = jobs()
    out = Vector{Any}(undef, length(J))
    Threads.@threads :dynamic for i in eachindex(J)
        st, rule, bc, lr, li, kw, T, σ, λ, r, nv = J[i]
        p = calib_params(σ, λ, r, nv, T, kw)
        out[i] = [(phiB = φB, individual(contract(bc, lr, li, φB), p)...) for φB in PHIBS]
    end
    rows = NamedTuple[]
    res = Dict{Any,Any}()
    for (i, (st, rule, bc, lr, li, kw, T, σ, λ, r, nv)) in enumerate(J)
        res[(st, rule, T, σ, λ, r, nv)] = out[i]
        for s in out[i]
            push!(rows, (setting = st, rule = rule, T = T, sigma = σ, lambda = λ, recovery = r, nv = nv,
                         mu = mean_preserving_μ(λ, r), b_commits = bc, phiB = s.phiB,
                         loss_rule = String(lr), liability = String(li),
                         survB = s.survB, se_survB = s.se_survB, survA = s.survA, med_gA = s.med_gA,
                         med_gB = s.med_gB, survB_keep = s.survB_keep))
        end
    end
    rl(λ, r) = λ == 0 ? 0.0 : r
    scan(st, rule, T, σ, λ, r, nv) = res[(st, rule, T, σ, λ, rl(λ, r), nv)]
    at(st, rule, T, σ, λ, r, nv, φB) = only(filter(s -> s.phiB == φB, scan(st, rule, T, σ, λ, r, nv)))

    for (st, rule, _...) in ARMS, T in TS
        @printf("\n=========== %s %s, T = %g: survival-compatible φB in [0.10, 0.50]; B's survival at φB 0.10 / 0.25 (with investor kept); B's median growth at 0.10\n", st, rule, T)
        for nv in NVS, r in RECS, λ in LAMBDAS, σ in SIGMAS
            λ == 0 && r > 0 && continue
            sc = scan(st, rule, T, σ, λ, r, nv)
            a, b = at(st, rule, T, σ, λ, r, nv, 0.10), at(st, rule, T, σ, λ, r, nv, 0.25)
            @printf("  nv %d r %.1f λ %.2f σ %.2f   compatible %-11s  0.10: %.4f (%.4f)  0.25: %.4f (%.4f)  gB %.4f\n",
                    nv, r, λ, σ, region(sc), a.survB, a.survB_keep, b.survB, b.survB_keep, a.med_gB)
        end
    end

    println("\nThe predicted cells (λ 0.03, r 0, nv 2):")
    for σ in (0.10, 0.15, 0.20)
        @printf("  Q1  C1 P, T 100, σ %.2f: compatible %s\n", σ, region(scan("C1", "P", 100.0, σ, 0.03, 0.0, 2)))
    end
    for σ in (0.10, 0.15, 0.20)
        @printf("  Q2  C1 K, T 100, σ %.2f: compatible %s\n", σ, region(scan("C1", "K", 100.0, σ, 0.03, 0.0, 2)))
    end
    c1k = at("C1", "K", 100.0, 0.20, 0.03, 0.0, 2, 0.10); h1 = at("H1a", "G", 100.0, 0.20, 0.03, 0.0, 2, 0.10)
    @printf("  Q3  φB 0.10, σ 0.20, T 100: C1 K %.4f (%.4f)  H1a %.4f   difference %+.4f\n", c1k.survB, c1k.se_survB, h1.survB, c1k.survB - h1.survB)
    h25 = at("H1a", "G", 25.0, 0.20, 0.03, 0.0, 2, 0.10); c25 = at("C0", "G", 25.0, 0.20, 0.03, 0.0, 2, 0.10)
    @printf("  Q4  H1a G φB 0.10, σ 0.20, T 25: B's survival %.4f (%.4f)\n", h25.survB, h25.se_survB)
    @printf("  Q5  φB 0.10, σ 0.20, T 25: B's median growth H1a %.5f  C0 %.5f\n", h25.med_gB, c25.med_gB)
    c2p = at("C2", "P", 100.0, 0.20, 0.03, 0.0, 2, 0.25)
    @printf("  Q6  C2 P φB 0.25, σ 0.20, T 100: B's survival %.4f (%.4f)\n", c2p.survB, c2p.se_survB)

    chk = reproduction_check(rows)
    @printf("\nReproduction check at T = 100: C0 %d of %d found, H1a %d of %d found, %d differ\n",
            chk.found["C0"], chk.expected["C0"], chk.found["H1a"], chk.expected["H1a"], length(chk.differ))
    foreach(println, first(chk.differ, 20))
    ok = isempty(chk.differ) && chk.found["C0"] == chk.expected["C0"] && chk.found["H1a"] == chk.expected["H1a"]
    ok || error("C0 or H1a does not reproduce; nothing written")

    cols = keys(first(rows))
    outf = normpath(joinpath(@__DIR__, "..", "reference", "capital_in_venture.csv"))
    open(outf, "w") do io
        println(io, join(("M", "seed", string.(cols)...), ","))
        for r in rows
            println(io, join((M, SEED, (v isa AbstractString ? "\"$v\"" : v for v in values(r))...), ","))
        end
    end
    println("\nwrote ", outf, " (", length(rows), " rows)")
end

if abspath(PROGRAM_FILE) == @__FILE__
    @time main()
end
