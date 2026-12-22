# The sea loan of the deeds beside the comanda: who bears commercial loss.
#
# The analysis specified in predictions/2026-12-22-sea-loan.md, committed and pushed
# in d7151a6 with both forecast rows, before this script was written. It runs what
# that file specifies and nothing it does not.
#
# Arms (src/sharing_core.jl, no change to the core):
#   K  comanda at a quarter: B takes 1/4 of a net gain, A bears every loss
#   L  sea loan: A bears wreck and seizure, B owes sum and premium on arrival; A lends
#      all he has, as he commits all he has under K
#   G  loss as gain: B takes 1/4 of a net gain and bears 1/4 of a net loss
# B's own goods stay at home in every arm. R is A's money over B's goods at the start.
#
# Run A, equal return: yearly growth after wrecks 0.05 and 0.10; the premium of L is
# the one at which A expects over one period what he expects under K (default ignored).
# Run B, historical voyage: one period is one voyage; the profit on arrival has the
# mean and spread of six Genoese results of 1156-64, the premium is 25% or 33%.
#
# Each history has a generator of its own, seeded by its number, so that every arm
# meets the same draws until a partner is ruined. All jobs run over threads (julia -t N).
#
# Writes reference/sea_loan.csv.

include(joinpath(@__DIR__, "sharing_rules.jl"))

const M       = 10_000
const SEED    = 20261222
const NPREM   = 1_000_000                       # draws for the premium with several ships
const RATIOS  = (0.5, 1.0, 2.0, 5.0, 7.0, 14.0, 15.0)
const LOSSES  = ((0.0, 0.0), (0.01, 0.0), (0.01, 0.5), (0.03, 0.0), (0.03, 0.5), (0.05, 0.0), (0.05, 0.5))
const NVS     = (1, 2, 4)
const GROWTHS = (0.05, 0.10)                    # run A
const SIGMAS  = (0.10, 0.15, 0.20, 0.30)
const YEARS   = (25.0, 100.0)
const PROFITS = ((0.46, 0.29), (0.46, 0.145), (0.46, 0.58), (0.30, 0.29))   # run B: mean, spread
const PREMIA  = (0.25, 0.33)
const VOYAGES = (10.0, 25.0)
const ALL     = 1e6                             # λ of MaritimeLoan: A lends all he has

comanda() = Contract(b_commits = 0, gain_rule = :fixed, φB = 0.25, loss_rule = :fixed, sL = 0)
as_gain() = Contract(b_commits = 0, gain_rule = :fixed, φB = 0.25, loss_rule = :as_gain, liability = :estate)

params(μ, σ, T, λ, r, nv, R) = Params(μ, σ, 1.0, T, 0.1; xB0 = 1 / R, kmin = 0.5, a_trades = false,
    r0 = 0.0, nv = nv, jump_rate = λ, recovery = r, b_outside = :idle)

"Drift of run A: expected growth `g` a year after wrecks."
drift_A(g, λ, r) = g - log1p(-(1 - exp(-λ)) * (1 - r))

"Drift and volatility of run B, from the mean m and spread s of the profit on arrival."
drift_B(m, s) = (log1p(m), sqrt(log1p((s / (1 + m))^2)))

"What A gains on one unit under K when the pool returns the factor x."
gain_K(x) = x ≥ 1 ? 0.75 * (x - 1) : x - 1

"A's expected gain under K over one period, by drawing."
expected_K_draws(p) = (rng = Xoshiro(SEED); mean(gain_K(pooled(rng, p)) for _ in 1:NPREM))

"Standard normal distribution function (complementary error function by its continued fraction and series)."
function Φ(z)
    x = abs(z) / sqrt(2)
    if x < 3
        t = x; s = x
        for n in 1:200
            t *= -x^2 / n
            s += t / (2n + 1)
        end
        e = 1 - 2 / sqrt(π) * s
    else
        f = 0.0
        for k in 60:-1:1
            f = (k / 2) / (x + f)
        end
        e = exp(-x^2) / sqrt(π) / (x + f)
    end
    return z ≥ 0 ? 1 - e / 2 : e / 2
end

"The same for one ship, in closed form."
function expected_K_exact(p)
    q, m, σ = jump_prob(p), exp(p.μ), p.σ
    function E(c)                               # E[gain_K(c·g)], g lognormal with mean m
        c == 0 && return -1.0
        d  = (log(c * m) + σ^2 / 2) / σ
        up = c * m * Φ(d) - Φ(d - σ)            # E[(c·g - 1)+]
        return 0.75 * up - (up - (c * m - 1))
    end
    return (1 - q) * E(1.0) + q * E(p.recovery)
end

"Premium at which A expects under L what he expects under K, B's default ignored."
function equal_return_premium(p)
    q  = jump_prob(p)
    eK = p.nv == 1 ? expected_K_exact(p) : expected_K_draws(p)
    return (1 + eK - q * p.recovery * exp(p.μ)) / (1 - q) - 1
end

"Survival, growth and final wealth of both partners, without and with the investor replaced."
function individual(c::SharingRule, p::Params)
    h  = [history(c, Xoshiro(SEED + i), p; replaceA = false, replaceB = false) for i in 1:M]
    hk = [history(c, Xoshiro(SEED + i), p; replaceA = true, replaceB = false) for i in 1:M]
    k  = mean(x.aliveB for x in hk)
    return (survB_keep = k, se_keep = sqrt(k * (1 - k) / M),
            survB = mean(x.aliveB for x in h), survA = mean(x.aliveA for x in h),
            med_gA = median([growth(x.xA, p.xA0, p) for x in h]),
            med_gB = median([growth(x.xB, p.xB0, p) for x in h]),
            med_xB = median([x.xB for x in h]), med_xB_keep = median([x.xB for x in hk]))
end

function jobs()
    J = NamedTuple[]
    for g in GROWTHS, σ in SIGMAS, (λ, r) in LOSSES, nv in NVS
        μ = drift_A(g, λ, r)
        π = equal_return_premium(params(μ, σ, 1.0, λ, r, nv, 1.0))
        for T in YEARS, R in RATIOS, arm in ("K", "L", "G")
            push!(J, (run = "A", level = g, spread = σ, mu = μ, sigma = σ, T = T, lambda = λ, recovery = r,
                      nv = nv, R = R, arm = arm, premium = arm == "L" ? π : NaN))
        end
    end
    for (m, s) in PROFITS, (λ, r) in LOSSES, nv in NVS, N in VOYAGES, R in RATIOS
        μ, σ = drift_B(m, s)
        for (arm, π) in (("K", NaN), ("L", PREMIA[1]), ("L", PREMIA[2]), ("G", NaN))
            push!(J, (run = "B", level = m, spread = s, mu = μ, sigma = σ, T = N, lambda = λ, recovery = r,
                      nv = nv, R = R, arm = arm, premium = π))
        end
    end
    return J
end

rule(j) = j.arm == "K" ? comanda() : j.arm == "G" ? as_gain() : MaritimeLoan(j.premium, ALL)

"The closed form of the premium against the draws, with one ship."
function premium_check()
    worst = 0.0
    for g in GROWTHS, σ in SIGMAS, (λ, r) in LOSSES
        p = params(drift_A(g, λ, r), σ, 1.0, λ, r, 1, 1.0)
        worst = max(worst, abs(expected_K_exact(p) - expected_K_draws(p)))
    end
    worst < 0.002 || error("the closed form of the premium differs from the draws by $worst")
    return worst
end

function main()
    @printf("Premium, one ship: closed form and draws differ by at most %.5f\n", premium_check())
    J = jobs()
    out = Vector{Any}(undef, length(J))
    Threads.@threads :dynamic for i in eachindex(J)
        j = J[i]
        out[i] = individual(rule(j), params(j.mu, j.sigma, j.T, j.lambda, j.recovery, j.nv, j.R))
    end
    rows = [(; j..., o...) for (j, o) in zip(J, out)]
    all(r.survB_keep == 1 for r in rows if r.arm == "K") || error("K: B lost goods of his own; nothing written")

    cell(run, level, spread, T, R, arm; π = nothing, λ = 0.03, r = 0.0, nv = 1) =
        only(filter(x -> x.run == run && x.level == level && x.spread == spread && x.T == T && x.R == R &&
                         x.arm == arm && x.lambda == λ && x.recovery == r && x.nv == nv &&
                         (π === nothing || x.premium == π), rows))

    println("\nB's survival under L, the investor replaced: one ship, λ 0.03, nothing recovered")
    @printf("%-34s", "R ="); foreach(R -> @printf("%8g", R), RATIOS); println()
    for g in GROWTHS, T in YEARS, σ in SIGMAS
        π = cell("A", g, σ, T, 2.0, "L").premium
        @printf("A g %.2f T %3g σ %.2f premium %.3f  ", g, T, σ, π)
        foreach(R -> @printf("%8.4f", cell("A", g, σ, T, R, "L").survB_keep), RATIOS); println()
    end
    for (m, s) in PROFITS, N in VOYAGES, π in PREMIA
        @printf("B m %.2f s %.3f N %2g premium %.2f    ", m, s, N, π)
        foreach(R -> @printf("%8.4f", cell("B", m, s, N, R, "L"; π).survB_keep), RATIOS); println()
    end

    println("\nThe predicted cells")
    for g in GROWTHS
        x = cell("A", g, 0.20, 25.0, 2.0, "L")
        @printf("  Q1  growth %.2f: %.4f (%.4f)\n", g, x.survB_keep, x.se_keep)
    end
    x = cell("A", 0.05, 0.20, 25.0, 0.5, "L"); @printf("  Q2  %.4f (%.4f)\n", x.survB_keep, x.se_keep)
    q3 = cell("B", 0.46, 0.29, 25.0, 2.0, "L"; π = 0.25); @printf("  Q3  %.4f (%.4f)\n", q3.survB_keep, q3.se_keep)
    x = cell("B", 0.46, 0.29, 25.0, 14.0, "L"; π = 0.25); @printf("  Q4  %.4f (%.4f)\n", x.survB_keep, x.se_keep)
    x = cell("B", 0.46, 0.58, 25.0, 2.0, "L"; π = 0.25); @printf("  Q5  %.4f (%.4f)\n", x.survB_keep, x.se_keep)
    l, k = cell("B", 0.46, 0.29, 10.0, 2.0, "L"; π = 0.25), cell("B", 0.46, 0.29, 10.0, 2.0, "K")
    @printf("  Q6  median final wealth, investor replaced: L %.4f  K %.4f; not replaced: L %.4f  K %.4f\n",
            l.med_xB_keep, k.med_xB_keep, l.med_xB, k.med_xB)
    x = cell("B", 0.46, 0.29, 25.0, 2.0, "G"); @printf("  Q7  L %.4f  G %.4f (%.4f)\n", q3.survB_keep, x.survB_keep, x.se_keep)

    cols = keys(first(rows))
    outf = normpath(joinpath(@__DIR__, "..", "reference", "sea_loan.csv"))
    open(outf, "w") do io
        println(io, join(("M", "seed", string.(cols)...), ","))
        for r in rows
            println(io, join((M, SEED, (v isa AbstractString ? "\"$v\"" : (v isa Float64 && isnan(v)) ? "" : v
                                        for v in values(r))...), ","))
        end
    end
    println("\nwrote ", outf, " (", length(rows), " rows)")
end

if abspath(PROGRAM_FILE) == @__FILE__
    @time main()
end
