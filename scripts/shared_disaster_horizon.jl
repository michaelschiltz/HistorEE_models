# Question 4 of predictions/2026-12-29-shared-disaster.md at longer horizons.
#
# EXPLORATION AFTER SCORING. It was prompted by MS's question whether the no on Q4 comes from
# the horizon of 25 years. It was in no predictions file, it scores nothing, and the
# outcome of a first version in Python was known before this script was written.
#
# The rule, the seeds and the settings are those of scripts/shared_disaster.jl at the main
# setting, with more lives; the first 40,000 lives at 25 years must give the scored figures.
#
# Writes reference/shared_disaster_horizon.csv.

include(joinpath(@__DIR__, "..", "src", "sharing_core.jl"))
include(joinpath(@__DIR__, "..", "src", "shared_disaster.jl"))

const M        = 200_000
const SCORED_M = 40_000
const SEED     = 20261229
const HORIZONS = (1, 5, 10, 25, 28, 30, 32, 34, 36, 40, 50, 100, 200, 500)
const FLOOR    = 0.1
const LAMBDA   = 0.03
const SIGMA    = 0.20
const PART     = 1/3
const GROWTHS  = (0.05, 0.10)
const REACHES  = (1.0, 0.5)
const HOMES    = (0.0, 1/3)

"For each life, share kept at home and horizon: 0 fine, 1 less than half, 2 also out of business."
function outcomes(g, reach)
    e = exposure(-expm1(-LAMBDA), PART; reach)
    X = zeros(UInt8, length(HORIZONS), length(HOMES), M)
    Threads.@threads for m in 1:M
        rng = Xoshiro(SEED + m)
        w = ones(length(HOMES))
        h = 1
        for t in 1:HORIZONS[end]
            r = year_at_sea(rng, g + LAMBDA, SIGMA, e)
            for (k, home) in enumerate(HOMES)
                w[k] < FLOOR || (w[k] *= home + (1 - home) * r)
            end
            if t == HORIZONS[h]
                for k in eachindex(HOMES)
                    X[h, k, m] = w[k] < FLOOR ? 2 : w[k] < 0.5 ? 1 : 0
                end
                h += 1
            end
        end
    end
    return X
end

"The scored figure for losing more than half, from reference/shared_disaster.csv."
function scored(g, reach, home)
    for l in eachline(joinpath(@__DIR__, "..", "reference", "shared_disaster.csv"))
        f = split(l, ",")
        f[1:2] == ["life", "40000"] && f[5:9] == ["6", string(LAMBDA), string(g), string(SIGMA), "shared"] &&
            f[10] == string(PART) && f[12:13] == ["1", string(reach)] && f[16] == string(home) && return parse(Float64, f[18])
    end
    error("no scored row")
end

open(joinpath(@__DIR__, "..", "reference", "shared_disaster_horizon.csv"), "w") do io
    println(io, "M,seed,growth,home,years,total_loses_half,total_out,partial_loses_half,partial_out,ratio,se_ratio")
    for g in GROWTHS
        X = Dict(q => outcomes(g, q) for q in REACHES)
        i = findfirst(==(25), HORIZONS)
        for (k, home) in enumerate(HOMES)
            for q in REACHES
                count(>(0), view(X[q], i, k, 1:SCORED_M)) / SCORED_M == scored(g, q, home) || error("not the scored figure")
            end
            for (h, T) in enumerate(HORIZONS)
                a, b = view(X[1.0], h, k, :), view(X[0.5], h, k, :)
                pa, pb = count(>(0), a) / M, count(>(0), b) / M
                R = pb / pa
                both = count(m -> a[m] > 0 && b[m] > 0, 1:M) / M       # the two cases share their luck
                v = (pb * (1 - pb) - 2R * (both - pa * pb) + R^2 * pa * (1 - pa)) / M
                println(io, join((M, SEED, g, home, T, pa, count(==(2), a) / M, pb, count(==(2), b) / M, R, sqrt(v) / pa), ","))
            end
        end
    end
end
