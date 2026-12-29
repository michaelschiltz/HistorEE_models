# A rare disaster that strikes every ship in one place at once, and an investor who
# spreads his money.
#
# The analysis specified in predictions/2026-12-29-shared-disaster.md (177db84, 6b80127) and
# its amendment, all committed and pushed before this script was written. It runs what those
# files specify and nothing they do not.
#
# Each life has a generator of its own, seeded by its number, so that all cases with the
# same number of ships meet the same luck. All jobs run over threads (julia -t N).
#
# Writes reference/shared_disaster.csv. Rows of kind `life` give what became of M investors
# after 25 years; rows of kind `long` give the yearly growth of one fortune over one very
# long life. `-Inf` there means that every ship was lost in one year with nothing at home.

include(joinpath(@__DIR__, "..", "src", "sharing_core.jl"))
include(joinpath(@__DIR__, "..", "src", "shared_disaster.jl"))

const M       = 40_000
const SEED    = 20261229
const YEARS   = 25
const LONG    = 1_000_000
const FLOOR   = 0.1
const SHIPS   = (6, 12)
const HAZARDS = (0.01, 0.03, 0.05, 0.08)
const GROWTHS = (0.05, 0.10)
const SIGMAS  = (0.15, 0.20, 0.30)
const PARTS   = (1/30, 1/10, 1/3, 1.0)
const CUTS    = (0.25, 0.5, 0.75)
const HOMES   = (0.0, 0.25, 1/3, 0.5)
const STEPS   = collect(0:19) ./ 20             # shares kept at home over the long life

"Drift of a ship that arrives, so that a venture lost separately grows by `g` after losses."
drift(g, λ) = g + λ
chance(λ) = -expm1(-λ)

# `sum` and `mean` add decimals in an order that depends on the processor. Here they are
# added one after another, so that the file is the same on every machine.
total(v) = foldl(+, v; init = 0.0)

"A case: its name, the part of the danger that is shared, what convoy leaves, and the exposure."
function cases(P, n)
    c = NamedTuple[]
    push!(c, (name = "separate", s = 0.0, cut = 1.0, e = exposure(P, 0.0; n)))
    for s in PARTS, places in (1, 2, 3), reach in (1.0, 0.5)
        push!(c, (name = "shared", s = s, cut = 1.0, e = exposure(P, s; n, places, reach)))
    end
    for cut in CUTS
        push!(c, (name = "convoy", s = 1.0, cut = cut, e = convoy(P, cut; n)))
    end
    return c
end

"The cases of the main table, for the very long life."
long_cases(P, n) = filter(c -> c.name == "separate" || (c.name == "convoy" && c.cut == 0.5) ||
                               (c.name == "shared" && c.s == 1/3), cases(P, n))

"""
Final money of `M` investors for each share kept at home. The years are drawn once and
used for every share; the result is that of `investor_life` (checked in `main`).
"""
function lives(μ, σ, e)
    W = ones(M, length(HOMES))
    r = zeros(YEARS)
    for m in 1:M
        rng = Xoshiro(SEED + m)
        for t in 1:YEARS
            r[t] = year_at_sea(rng, μ, σ, e)
        end
        for (k, h) in enumerate(HOMES)
            w = 1.0
            for t in 1:YEARS
                w *= h + (1 - h) * r[t]
                w < FLOOR && break
            end
            W[m, k] = w
        end
    end
    return W
end

se(p) = sqrt(p * (1 - p) / M)

function life_rows(j)
    W = lives(drift(j.growth, j.lambda), j.sigma, j.c.e)
    map(enumerate(HOMES)) do (k, h)
        w = W[:, k]
        ruin, half, keep = count(<(FLOOR), w) / M, count(<(0.5), w) / M, count(≥(1.0), w) / M
        avg = total(w) / M
        sd = sqrt(total((w .- avg) .^ 2) / (M - 1))
        (; kind = "life", j, home = h, ruin, half, se_half = se(half), keep, se_keep = se(keep),
           med = median(w), avg, se_avg = sd / sqrt(M), long = NaN)
    end
end

function long_rows(j)
    g = long_run_growth(Xoshiro(SEED), drift(j.growth, j.lambda), j.sigma, j.c.e, STEPS; years = LONG)
    [(; kind = "long", j, home = h, ruin = NaN, half = NaN, se_half = NaN, keep = NaN, se_keep = NaN,
        med = NaN, avg = NaN, se_avg = NaN, long = g[i]) for (i, h) in enumerate(STEPS)]
end

show_(x) = x isa AbstractFloat && isnan(x) ? "" : string(x)

function main()
    grid(f) = [(; n, lambda, growth, sigma, c) for n in SHIPS for lambda in HAZARDS
               for growth in GROWTHS for sigma in SIGMAS for c in f(chance(lambda), n)]
    a, b = grid(cases), grid(long_cases)
    # the shortcut in `lives` against the rule itself
    for j in a[1:7:end], (k, h) in enumerate(HOMES), m in 1:2
        e = j.c.e; μ = drift(j.growth, j.lambda)
        w = investor_life(Xoshiro(SEED + m), μ, j.sigma, Exposure(e.n, e.places, e.own, e.shared, e.reach, h); years = YEARS, ρ = FLOOR).W
        rng = Xoshiro(SEED + m); v = 1.0
        for _ in 1:YEARS
            v *= h + (1 - h) * year_at_sea(rng, μ, j.sigma, e); v < FLOOR && break
        end
        w == v || error("lives and investor_life disagree")
    end
    A, B = Vector{Any}(undef, length(a)), Vector{Any}(undef, length(b))
    Threads.@threads :dynamic for i in eachindex(a); A[i] = life_rows(a[i]); end
    Threads.@threads :dynamic for i in eachindex(b); B[i] = long_rows(b[i]); end
    open(joinpath(@__DIR__, "..", "reference", "shared_disaster.csv"), "w") do io
        println(io, "kind,M,seed,years,ships,lambda,growth,sigma,case,shared_part,convoy_leaves,places,reach,own,shared,home,",
                    "ruin,loses_half,se_loses_half,keeps,se_keeps,median,mean,se_mean,long_run_growth")
        for rows in Iterators.flatten((A, B)), r in rows
            j, c, e = r.j, r.j.c, r.j.c.e
            println(io, join(show_.((r.kind, r.kind == "life" ? M : 1, SEED, r.kind == "life" ? YEARS : LONG,
                e.n, j.lambda, j.growth, j.sigma, c.name, c.s, c.cut, e.places, e.reach, e.own, e.shared, r.home,
                r.ruin, r.half, r.se_half, r.keep, r.se_keep, r.med, r.avg, r.se_avg, r.long)), ","))
        end
    end
end

main()
