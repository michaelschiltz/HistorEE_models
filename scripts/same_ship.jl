# The working partner's own goods: at home, on the comanda's ship, or under a sea loan.
#
# The analysis specified in predictions/2026-12-13-same-ship.md, committed and
# pushed in e88bb9b (ai's probabilities) and df618c5 (MS's), before this script was
# written. It runs what that file specifies and nothing it does not.
#
# Five settings of src/sharing_core.jl for B's wealth outside the partnership:
#   H0   b_outside = :idle (at home; the fourth round's S1, a reproduction check);
#   H1a  :same_ship, b_ride = 0.5 (half rides as goods on the comanda's first ship);
#   H1b  :same_ship, b_ride = 1.0 (all of it rides);
#   H2a  :sea_loan,  b_ride = 0.5, sea_loan_load = 1 (fair premium);
#   H2b  :sea_loan,  b_ride = 0.5, sea_loan_load = 3.
# Everything else is scripts/savings_settings.jl. The H0 cells must reproduce the S1
# rows of reference/savings_settings.csv exactly; the script writes nothing if any
# differs. All blocks run over threads (julia -t N).
#
# Writes reference/same_ship.csv: one row per setting, contract and grid point.

include(joinpath(@__DIR__, "sharing_rules.jl"))

const M        = 10_000
const SEED     = 20261213
const SETTINGS = ("H0", "H1a", "H1b", "H2a", "H2b")
const SIGMAS   = (0.10, 0.15, 0.20, 0.30)
const LAMBDAS  = (0.0, 0.01, 0.03, 0.05)
const RECS     = (0.0, 0.5)
const NVS      = (1, 2, 4)
const PHIS     = round.(0:0.01:1; digits = 2)
const PHIBS_G  = round.(0.10:0.01:0.50; digits = 2)

mean_preserving_μ(λ, r) = 0.05 - log1p(-(1 - exp(-λ)) * (1 - r))

savings(setting) = setting == "H0"  ? (b_outside = :idle,) :
                   setting == "H1a" ? (b_outside = :same_ship, b_ride = 0.5) :
                   setting == "H1b" ? (b_outside = :same_ship, b_ride = 1.0) :
                   setting == "H2a" ? (b_outside = :sea_loan, b_ride = 0.5, sea_loan_load = 1.0) :
                                      (b_outside = :sea_loan, b_ride = 0.5, sea_loan_load = 3.0)

calib_params(setting, σ, λ, r, nv) = Params(mean_preserving_μ(λ, r), σ, 1.0, 100.0, 0.1;
    xB0 = 0.2, kmin = 0.5, a_trades = false, r0 = 0.0, nv = nv,
    jump_rate = λ, recovery = r, savings(setting)...)

function individual(c::SharingRule, p::Params)
    rng = Xoshiro(SEED)
    h = [history(c, rng, p; replaceA = false, replaceB = false) for _ in 1:M]
    survB = mean(x.aliveB for x in h)
    return (survB = survB, se_survB = sqrt(survB * (1 - survB) / M),
            survA = mean(x.aliveA for x in h),
            med_gA = median([growth(x.xA, p.xA0, p) for x in h]))
end

Z(φA)           = Contract(b_commits = 0.0, gain_rule = :fixed, φB = round(1 - φA; digits = 2),
                           loss_rule = :fixed, sL = 0.0, liability = :stake)
G(φB; term = 1) = Contract(b_commits = 0.0, gain_rule = :fixed, φB = φB,
                           loss_rule = :as_gain, liability = :estate, term = term)
const MT = Contract(b_commits = 0.0, gain_rule = :fixed, φB = 2 / 3,
                    loss_rule = :fixed, sL = 1 / 3, liability = :estate)
const R  = Contract(b_commits = 0.0, gain_rule = :fixed, φB = 0.5,
                    loss_rule = :fixed, sL = 0.5, liability = :estate)

breakeven(scan) = (k = findfirst(s -> s.med_gA ≥ 0, scan); k === nothing ? nothing : scan[k].c_phiA)
compatible(s) = s.survB ≥ 0.9 && s.med_gA ≥ 0
fmt(x) = x === nothing ? "none" : x == 0 ? "0.00 (degenerate)" : @sprintf("%.2f", x)

"Grid cells: λ = 0 is run once (recovery is then irrelevant)."
cells() = [(σ, λ, r, nv) for σ in SIGMAS, λ in LAMBDAS, r in RECS, nv in NVS if !(λ == 0 && r > 0)]

"One job per (setting, block, cell): a list of (contract, label, phiA) to run on one Params."
function jobs()
    J = Tuple{String,String,Float64,Float64,Float64,Int,Vector{Tuple{Contract,Float64}}}[]
    for st in SETTINGS
        for (σ, λ, r, nv) in cells()
            push!(J, (st, "Z", σ, λ, r, nv, [(Z(φA), φA) for φA in PHIS]))
        end
        for σ in SIGMAS, λ in LAMBDAS, r in RECS
            λ == 0 && r > 0 && continue
            push!(J, (st, "G", σ, λ, r, 2, [(G(φB), NaN) for φB in PHIBS_G]))
        end
        for (σ, λ, r, nv) in cells()
            push!(J, (st, "MT", σ, λ, r, nv, [(MT, NaN)]))
            push!(J, (st, "R",  σ, λ, r, nv, [(R, NaN)]))
        end
        for σ in SIGMAS, λ in LAMBDAS
            push!(J, (st, "G_term1", σ, λ, 0.0, 2, [(G(0.25), NaN)]))
            push!(J, (st, "G_term4", σ, λ, 0.0, 2, [(G(0.25; term = 4), NaN)]))
        end
    end
    return J
end

const KEY = ("block", "sigma", "lambda", "recovery", "nv", "term", "phiA", "phiB")
const VAL = ("survB", "se_survB", "survA", "med_gA")

"Compare every H0 row with the S1 rows of reference/savings_settings.csv, field by printed field."
function reproduction_check(header, lines)
    old = readlines(normpath(joinpath(@__DIR__, "..", "reference", "savings_settings.csv")))
    oh = split(old[1], ",")
    ik, iv = [findfirst(==(k), oh) for k in KEY], [findfirst(==(v), oh) for v in VAL]
    ios = findfirst(==("setting"), oh)
    ref = Dict{Vector{String},Vector{String}}()
    for l in old[2:end]
        f = split(l, ",")
        f[ios] == "\"S1\"" || continue
        ref[String.(f[ik])] = String.(f[iv])
    end
    nk, nvv = [findfirst(==(k), header) for k in KEY], [findfirst(==(v), header) for v in VAL]
    ist = findfirst(==("setting"), header)
    checked, missing_, differ = 0, 0, String[]
    for l in lines
        f = split(l, ",")
        f[ist] == "\"H0\"" || continue
        k = String.(f[nk]); v = String.(f[nvv])
        if !haskey(ref, k)
            missing_ += 1
        else
            checked += 1
            ref[k] == v || push!(differ, join(k, ",") * "  new " * join(v, ",") * "  old " * join(ref[k], ","))
        end
    end
    return (checked = checked, missing = missing_, differ = differ)
end

function main()
    J = jobs()
    out = Vector{Vector{Any}}(undef, length(J))
    Threads.@threads :dynamic for i in eachindex(J)
        st, b, σ, λ, r, nv, cs = J[i]
        p = calib_params(st, σ, λ, r, nv)
        out[i] = [(c = c, c_phiA = φA, individual(c, p)...) for (c, φA) in cs]
    end

    # --- rows, in job order ---------------------------------------------------------------
    rows = NamedTuple[]
    res = Dict{Tuple{String,String,Float64,Float64,Float64,Int},Vector{Any}}()
    for (i, (st, b, σ, λ, r, nv, _)) in enumerate(J)
        res[(st, b, σ, λ, r, nv)] = out[i]
        for s in out[i]
            c = s.c
            push!(rows, (setting = st, block = b, sigma = σ, lambda = λ, recovery = r, nv = nv,
                         mu = mean_preserving_μ(λ, r), term = c.term, phiA = s.c_phiA, phiB = c.φB,
                         loss_rule = String(c.loss_rule), sL = c.sL, liability = String(c.liability),
                         survB = s.survB, se_survB = s.se_survB, survA = s.survA, med_gA = s.med_gA))
        end
    end
    rl(λ, r) = λ == 0 ? 0.0 : r
    cellres(st, b, σ, λ, r, nv) = res[(st, b, σ, λ, rl(λ, r), nv)]
    zsurv(st, σ, λ, r, nv, φA) = (s = only(filter(x -> x.c_phiA == φA, cellres(st, "Z", σ, λ, r, nv))); s)
    single(st, b, σ, λ, r, nv) = only(cellres(st, b, σ, λ, r, nv))

    # --- reports --------------------------------------------------------------------------
    for st in SETTINGS
        println("\n=========== ", st, " ", savings(st))
        println("Z, zero agent loss: break-even investor share φA*")
        for r in RECS, nv in NVS
            @printf("  r %.1f nv %d:", r, nv)
            for σ in SIGMAS
                @printf("   σ %.2f [", σ)
                for λ in LAMBDAS; @printf(" %s", fmt(breakeven(cellres(st, "Z", σ, λ, r, nv)))); end
                print(" ]")
            end
            println()
        end
        println("G, agent loss as profit share (estate), nv = 2: survival-compatible φB in [0.10, 0.50]")
        for σ in SIGMAS, λ in LAMBDAS, r in RECS
            λ == 0 && r > 0 && continue
            g = cellres(st, "G", σ, λ, r, 2)
            ok = [s.c.φB for s in g if compatible(s)]
            best = g[argmax([s.survB for s in g])]
            @printf("  σ %.2f λ %.2f r %.1f   compatible %-11s (highest B survival %.4f at φB %.2f; A median growth there %.4f)\n",
                    σ, λ, r, isempty(ok) ? "none" : @sprintf("%.2f–%.2f", minimum(ok), maximum(ok)),
                    best.survB, best.c.φB, best.med_gA)
        end
        println("MT and R, nv = 2, r = 0: B's survival (s.e.)")
        for σ in SIGMAS, λ in LAMBDAS
            m = single(st, "MT", σ, λ, 0.0, 2); o = single(st, "R", σ, λ, 0.0, 2)
            @printf("  σ %.2f λ %.2f   MT %.4f (%.4f) gA %.4f   R %.4f (%.4f) gA %.4f\n",
                    σ, λ, m.survB, m.se_survB, m.med_gA, o.survB, o.se_survB, o.med_gA)
        end
        println("Netting: G, φB = 0.25, nv = 2, r = 0: term 1 and term 4")
        for σ in SIGMAS, λ in LAMBDAS
            a = single(st, "G_term1", σ, λ, 0.0, 2); b = single(st, "G_term4", σ, λ, 0.0, 2)
            @printf("  σ %.2f λ %.2f   term 1 %.4f (%.4f)   term 4 %.4f (%.4f)   difference %+.4f\n",
                    σ, λ, a.survB, a.se_survB, b.survB, b.se_survB, b.survB - a.survB)
        end
    end

    println("\nSide by side, σ 0.20, nv 2, r 0: B's survival in H0 / H1a / H1b / H2a / H2b")
    for λ in LAMBDAS
        @printf("  λ %.2f", λ)
        for (lab, f) in (("Z 0.75", st -> zsurv(st, 0.20, λ, 0.0, 2, 0.75)),
                         ("Z 0.90", st -> zsurv(st, 0.20, λ, 0.0, 2, 0.90)),
                         ("G 0.10", st -> only(filter(x -> x.c.φB == 0.10, cellres(st, "G", 0.20, λ, 0.0, 2)))),
                         ("G 0.25", st -> only(filter(x -> x.c.φB == 0.25, cellres(st, "G", 0.20, λ, 0.0, 2)))),
                         ("MT", st -> single(st, "MT", 0.20, λ, 0.0, 2)), ("R", st -> single(st, "R", 0.20, λ, 0.0, 2)))
            @printf("   %s %.3f/%.3f/%.3f/%.3f/%.3f", lab, (f(st).survB for st in SETTINGS)...)
        end
        println()
    end
    println("\nThe predicted cells (Z φA 0.75 and MT; σ 0.20, λ 0.03, nv 2, r 0): B's survival (s.e.)")
    for st in SETTINGS
        z = zsurv(st, 0.20, 0.03, 0.0, 2, 0.75); m = single(st, "MT", 0.20, 0.03, 0.0, 2)
        @printf("  %-4s  Z %.4f (%.4f)   MT %.4f (%.4f)\n", st, z.survB, z.se_survB, m.survB, m.se_survB)
    end

    # --- reproduction check, then output --------------------------------------------------
    cols = keys(first(rows))
    header = ["M", "seed", string.(cols)...]
    lines = [join((M, SEED, (v isa AbstractString ? "\"$v\"" : v for v in values(r))...), ",") for r in rows]
    chk = reproduction_check(header, lines)
    @printf("\nReproduction check of H0 against the S1 rows of reference/savings_settings.csv: %d rows compared, %d not found there, %d differ\n",
            chk.checked, chk.missing, length(chk.differ))
    foreach(println, first(chk.differ, 20))
    isempty(chk.differ) && chk.missing == 0 || error("H0 does not reproduce; nothing written")

    outf = normpath(joinpath(@__DIR__, "..", "reference", "same_ship.csv"))
    open(outf, "w") do io
        println(io, join(header, ","))
        foreach(l -> println(io, l), lines)
    end
    println("\nwrote ", outf, " (", length(rows), " rows)")
end

if abspath(PROGRAM_FILE) == @__FILE__
    @time main()
end
