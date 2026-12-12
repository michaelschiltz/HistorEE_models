# Doctrinal regions under total-loss jumps.
#
# The analysis specified in predictions/2026-12-13-calibrated-jumps.md, committed
# and pushed in 0a7142e with MS's probabilities, before this script was written.
# It runs what that file specifies and nothing it does not.
#
# Jumps are mean-preserving: for each hazard λ and recovery r, the drift is raised
# so that a venture's expected one-year factor equals that of the jump-free model,
# and jumps change the shape of the risk, not its ensemble mean.
#
# Writes reference/calibrated_regions.csv: one row per contract and grid point.

include(joinpath(@__DIR__, "sharing_rules.jl"))

const M       = 10_000
const SEED    = 20261213
const SIGMAS  = (0.10, 0.15, 0.20, 0.30)
const LAMBDAS = (0.0, 0.05, 0.10, 0.20)
const RECS    = (0.0, 0.5)
const NVS     = (1, 2, 4)
const PHIS    = round.(0:0.01:1; digits = 2)        # φA grid for the break-even search
const PHIBS_G = round.(0.10:0.01:0.50; digits = 2)  # φB range of the agent-loss region (Q3)

"Drift that keeps a venture's expected one-year factor at exp(0.05) under jumps (λ, r)."
mean_preserving_μ(λ, r) = 0.05 - log1p(-(1 - exp(-λ)) * (1 - r))

"The commenda situation of the specification, with mean-preserving jumps."
calib_params(σ, λ, r, nv) = Params(mean_preserving_μ(λ, r), σ, 1.0, 100.0, 0.1;
                                   xB0 = 0.2, kmin = 0.5, a_trades = false, r0 = 0.0, nv = nv,
                                   jump_rate = λ, recovery = r)

"B's survival and A's median growth over M histories, ruin absorbing, no replacement,
common random numbers across contracts."
function individual(c::SharingRule, p::Params)
    rng = Xoshiro(SEED)
    h = [history(c, rng, p; replaceA = false, replaceB = false) for _ in 1:M]
    survB = mean(x.aliveB for x in h)
    return (survB = survB, se_survB = sqrt(survB * (1 - survB) / M),
            survA = mean(x.aliveA for x in h),
            med_gA = median([growth(x.xA, p.xA0, p) for x in h]))
end

Z(φA)              = Contract(b_commits = 0.0, gain_rule = :fixed, φB = round(1 - φA; digits = 2),
                              loss_rule = :fixed, sL = 0.0, liability = :stake)
G(φB; term = 1)    = Contract(b_commits = 0.0, gain_rule = :fixed, φB = φB,
                              loss_rule = :as_gain, liability = :estate, term = term)
const MT = Contract(b_commits = 0.0, gain_rule = :fixed, φB = 2 / 3,
                    loss_rule = :fixed, sL = 1 / 3, liability = :estate)
const R  = Contract(b_commits = 0.0, gain_rule = :fixed, φB = 0.5,
                    loss_rule = :fixed, sL = 0.5, liability = :estate)

"Smallest φA on the grid with A's median growth ≥ 0; nothing if none."
breakeven(scan) = (k = findfirst(s -> s.med_gA ≥ 0, scan); k === nothing ? nothing : scan[k].phiA)
compatible(s) = s.survB ≥ 0.9 && s.med_gA ≥ 0
fmt(x) = x === nothing ? "none" : x == 0 ? "0.00 (degenerate)" : @sprintf("%.2f", x)

"Grid cells: λ = 0 is run once (recovery is then irrelevant)."
cells() = [(σ, λ, r, nv) for σ in SIGMAS, λ in LAMBDAS, r in RECS, nv in NVS if !(λ == 0 && r > 0)]

function main()
    rows = NamedTuple[]
    rec!(block, σ, λ, r, nv, c, res; phiA = NaN) = push!(rows, (block = block, sigma = σ, lambda = λ,
        recovery = r, nv = nv, mu = mean_preserving_μ(λ, r), term = c.term, phiA = phiA, phiB = c.φB,
        loss_rule = String(c.loss_rule), sL = c.sL, liability = String(c.liability), res...))
    rl(λ, r) = λ == 0 ? 0.0 : r                                   # λ = 0 cells stand for both r

    # --- Z: zero agent loss, break-even scan over the whole grid (Q1, Q2, Q7) ---------
    phistar = Dict{NTuple{4,Float64},Union{Nothing,Float64}}()
    for (σ, λ, r, nv) in cells()
        p = calib_params(σ, λ, r, nv)
        scan = [(phiA = φA, individual(Z(φA), p)...) for φA in PHIS]
        for s in scan
            rec!("Z", σ, λ, r, nv, Z(s.phiA), Base.structdiff(s, (phiA = 0,)); phiA = s.phiA)
        end
        phistar[(σ, λ, r, nv)] = breakeven(scan)
    end
    ps(σ, λ, r, nv) = phistar[(σ, λ, rl(λ, r), nv)]

    println("Z, zero agent loss: break-even investor share φA*")
    for r in RECS, nv in NVS
        @printf("\n  recovery %.1f, nv = %d\n  %6s", r, nv, "σ")
        for λ in LAMBDAS; @printf(" %18s", @sprintf("λ = %.2f", λ)); end
        for σ in SIGMAS
            @printf("\n  %6.2f", σ)
            for λ in LAMBDAS; @printf(" %18s", fmt(ps(σ, λ, r, nv))); end
        end
        println()
    end

    # --- G: agent loss as profit share, φB ∈ [0.1, 0.5], nv = 2 (Q3) ----------------
    println("\nG, agent loss as profit share (estate), nv = 2: survival-compatible φB in [0.10, 0.50]")
    for σ in SIGMAS, λ in LAMBDAS, r in RECS
        λ == 0 && r > 0 && continue
        p = calib_params(σ, λ, r, 2)
        res = [(phiB = φB, individual(G(φB), p)...) for φB in PHIBS_G]
        for s in res
            rec!("G", σ, λ, r, 2, G(s.phiB), Base.structdiff(s, (phiB = 0,)))
        end
        ok = [s.phiB for s in res if compatible(s)]
        best = res[argmax([s.survB for s in res])]
        @printf("  σ %.2f  λ %.2f  r %.1f   compatible %-12s  (highest B survival %.4f at φB %.2f; A median growth there %.4f)\n",
                σ, λ, r, isempty(ok) ? "none" : @sprintf("%.2f–%.2f", minimum(ok), maximum(ok)),
                best.survB, best.phiB, best.med_gA)
    end

    # --- MT and R: the Maimonidean and Roman defaults, whole grid (Q4, Q5) -----------
    println("\nMT (φB 2/3, s 1/3) and R (φB 1/2, s 1/2), estate: B's survival (s.e.) and A's median growth")
    for (σ, λ, r, nv) in cells()
        p = calib_params(σ, λ, r, nv)
        m = individual(MT, p); rec!("MT", σ, λ, r, nv, MT, m)
        o = individual(R, p);  rec!("R",  σ, λ, r, nv, R, o)
        nv == 2 && r == 0 && @printf("  σ %.2f  λ %.2f  nv 2  r 0.0   MT %.4f (%.4f) gA %.4f   R %.4f (%.4f) gA %.4f\n",
                                     σ, λ, m.survB, m.se_survB, m.med_gA, o.survB, o.se_survB, o.med_gA)
    end

    # --- netting: G with φB = 0.25, term 4 against term 1 (Q6) -------------------------
    println("\nNetting: G, φB = 0.25, nv = 2, r = 0: B's survival with term 1 and term 4")
    for σ in SIGMAS, λ in LAMBDAS
        p = calib_params(σ, λ, 0.0, 2)
        a = individual(G(0.25), p);           rec!("G_term1", σ, λ, 0.0, 2, G(0.25), a)
        b = individual(G(0.25; term = 4), p); rec!("G_term4", σ, λ, 0.0, 2, G(0.25; term = 4), b)
        @printf("  σ %.2f  λ %.2f   term 1 %.4f (%.4f)   term 4 %.4f (%.4f)   difference %+.4f\n",
                σ, λ, a.survB, a.se_survB, b.survB, b.se_survB, b.survB - a.survB)
    end

    # --- output -----------------------------------------------------------------------
    out = normpath(joinpath(@__DIR__, "..", "reference", "calibrated_regions.csv"))
    cols = keys(first(rows))
    open(out, "w") do io
        println(io, join(("M", "seed", string.(cols)...), ","))
        for r in rows
            println(io, join((M, SEED, (v isa AbstractString ? "\"$v\"" : v for v in values(r))...), ","))
        end
    end
    println("\nwrote ", out, " (", length(rows), " rows)")
end

if abspath(PROGRAM_FILE) == @__FILE__
    @time main()
end
