# Survival inside and outside the doctrinal regions.
#
# The analysis specified in predictions/2026-12-12-doctrinal-regions.md, committed
# in 6a5e24f with MS's predictions in 9f88bf8, both pushed before this script was
# written. It runs what that file specifies and nothing it does not, except the
# context sweep at the end of P7, which is marked as such and is not scored.
#
# Writes reference/doctrinal_regions.csv: one row per contract and grid point.

include(joinpath(@__DIR__, "sharing_rules.jl"))
include(joinpath(@__DIR__, "..", "src", "doctrine.jl"))

const M      = 10_000
const SEED   = 20261212
const SIGMAS = (0.1, 0.2, 0.3, 0.4, 0.5)
const NVS    = (1, 2, 4)
const PHIS   = round.(0:0.01:1; digits = 2)     # φA grid for the break-even search

"The commenda situation of the specification."
commenda_params(σ, nv) = Params(0.05, σ, 1.0, 100.0, 0.1;
                                xB0 = 0.2, kmin = 0.5, a_trades = false, r0 = 0.0, nv = nv)

"""
B's survival and A's median growth over M histories, ruin absorbing and no
replacement: the first half of `summarise`, on the same seed for every contract
(common random numbers), so that contracts differ only by their terms.
"""
function individual(c::SharingRule, p::Params)
    rng = Xoshiro(SEED)
    h = [history(c, rng, p; replaceA = false, replaceB = false) for _ in 1:M]
    survB = mean(x.aliveB for x in h)
    return (survB = survB, se_survB = sqrt(survB * (1 - survB) / M),
            survA = mean(x.aliveA for x in h),
            med_gA = median([growth(x.xA, p.xA0, p) for x in h]))
end

zero_loss(φA)    = Contract(b_commits = 0.0, gain_rule = :fixed, φB = round(1 - φA; digits = 2),
                            loss_rule = :fixed, sL = 0.0, liability = :stake)
loss_as_gain(φA) = Contract(b_commits = 0.0, gain_rule = :fixed, φB = round(1 - φA; digits = 2),
                            loss_rule = :as_gain, liability = :estate)
leonine_side(φB) = Contract(b_commits = 1.0, gain_rule = :fixed, φB = φB,
                            loss_rule = :fixed, sL = 1.0, liability = :stake)

"Smallest φA on the grid at which A's median growth is at least 0, from a scan; nothing if none."
breakeven(scan) = (k = findfirst(r -> r.med_gA ≥ 0, scan); k === nothing ? nothing : scan[k].phiA)

function main()
    rows = NamedTuple[]
    record!(block, σ, nv, c, r; phiA = NaN) = push!(rows, (block = block, sigma = σ, nv = nv,
        phiA = phiA, phiB = c.φB, loss_rule = String(c.loss_rule), sL = c.sL,
        liability = String(c.liability), b_commits = c.b_commits, r...))

    # --- P1, P3, P6: break-even scans in the two regions, over the whole grid -----
    phistar = Dict{Tuple{String,Float64,Int},Union{Nothing,Float64}}()
    scans   = Dict{Tuple{String,Float64,Int},Vector}()
    for (block, make) in (("zero_loss", zero_loss), ("loss_as_gain", loss_as_gain)), σ in SIGMAS, nv in NVS
        p = commenda_params(σ, nv)
        scan = [(phiA = φA, individual(make(φA), p)...) for φA in PHIS]
        for s in scan
            record!(block, σ, nv, make(s.phiA), Base.structdiff(s, (phiA = 0,)); phiA = s.phiA)
        end
        scans[(block, σ, nv)] = scan
        phistar[(block, σ, nv)] = breakeven(scan)
    end

    println("Break-even investor share φA* (smallest φA on a 0.01 grid with A's median growth ≥ 0)")
    for block in ("zero_loss", "loss_as_gain")
        println("\n  ", block == "zero_loss" ? "zero agent loss (s = 0)" : "agent loss as profit share (s = φB, estate)")
        @printf("  %6s %8s %8s %8s\n", "σ", "nv=1", "nv=2", "nv=4")
        for σ in SIGMAS
            v = [phistar[(block, σ, nv)] for nv in NVS]
            @printf("  %6.1f %8s %8s %8s\n", σ, (x === nothing ? "none" : @sprintf("%.2f", x) for x in v)...)
        end
    end

    # --- P2: B's survival at φB = 0.25, s = φB, nv = 2 ----------------------------
    println("\nP2: B's survival, φB = 0.25, s = φB, liability estate, nv = 2")
    for σ in SIGMAS
        r = scans[("loss_as_gain", σ, 2)][findfirst(s -> s.phiA == 0.75, scans[("loss_as_gain", σ, 2)])]
        @printf("  σ = %.1f   survival %.4f (s.e. %.4f)   A's median growth %.4f\n", σ, r.survB, r.se_survB, r.med_gA)
    end

    # --- P6: survival-compatible contracts -----------------------------------------
    compatible(s) = s.survB ≥ 0.9 && s.med_gA ≥ 0
    println("\nP6: survival-compatible (B survival ≥ 0.9 and A's median growth ≥ 0), nv = 2")
    for σ in SIGMAS
        z = [s.phiA for s in scans[("zero_loss", σ, 2)] if compatible(s)]
        g = [round(1 - s.phiA; digits = 2) for s in scans[("loss_as_gain", σ, 2)]
             if 0.1 ≤ round(1 - s.phiA; digits = 2) ≤ 0.5 && compatible(s)]
        @printf("  σ = %.1f   zero agent loss: compatible φA %s   |   s = φB: compatible φB in [0.1, 0.5] %s\n", σ,
                isempty(z) ? "none" : @sprintf("%.2f–%.2f", minimum(z), maximum(z)),
                isempty(g) ? "none" : @sprintf("%.2f–%.2f", minimum(g), maximum(g)))
    end

    # --- P4, P5: the ʿisqa defaults ------------------------------------------------
    regions = Dict(r["id"] => r for r in load_regions())
    println("\nP4, P5: ʿisqa defaults as encoded (secondary rows, inactive), liability estate")
    for σ in SIGMAS, nv in NVS
        p = commenda_params(σ, nv)
        for id in ("isqa-default-maimonides", "isqa-default-hg-saadya", "isqa-default-rashi")
            c = preset(regions[id])
            r = individual(c, p)
            record!(id, σ, nv, c, r)
            σ == 0.3 && nv == 1 && @printf("  σ = 0.3, nv = 1  %-26s φB %.3f s %.3f   B survival %.4f (s.e. %.4f)   A's median growth %.4f\n",
                                          id, c.φB, c.sL, r.survB, r.se_survB, r.med_gA)
        end
    end

    # --- P7: either side of the leonine line ---------------------------------------
    println("\nP7: B commits all, bears all loss (s = 1, stake), nv = 2, σ = 0.3")
    p = commenda_params(0.3, 2)
    for φB in (0.0, 0.1)
        c = leonine_side(φB); r = individual(c, p); record!("leonine_line", 0.3, 2, c, r)
        @printf("  φB = %.2f   B survival %.4f (s.e. %.4f)\n", φB, r.survB, r.se_survB)
    end
    println("  context, not scored:")
    for φB in (0.2, 0.3, 0.5, 0.8, 1.0)
        c = leonine_side(φB); r = individual(c, p); record!("leonine_line_context", 0.3, 2, c, r)
        @printf("  φB = %.2f   B survival %.4f\n", φB, r.survB)
    end

    # --- output -----------------------------------------------------------------------
    out = normpath(joinpath(@__DIR__, "..", "reference", "doctrinal_regions.csv"))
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
