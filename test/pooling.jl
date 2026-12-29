# The core's equal pool against Peters and Adamou, "The ergodicity solution of the
# cooperation puzzle" (Phil. Trans. R. Soc. A 380, 2022, 20200425), eq. 4.1: without ruin,
# a pool of N independent ventures, shared after every step, grows in the long run at
#     μ - σ²/(2N)
# Their result is for steps of vanishing length. Here `history` and `settle` themselves are
# run, with no ruin floor and a short step; `scripts/pooling_peters_adamou.jl` is a
# self-contained illustration and does not touch the core.
include(joinpath(@__DIR__, "..", "scripts", "sharing_rules.jl"))
using Test

"Growth rates of A along M histories, and their standard error. No ruin floor (ρ = 0)."
function rates(rule, seed; nv, Δt = 0.05, T = 100.0, M = 400, kw...)
    p = Params(0.05, 0.3, Δt, T, 0.0; nv = nv, kw...)
    rng = Xoshiro(seed)
    g = [log(history(rule, rng, p; replaceA = false, replaceB = false).xA) / T for _ in 1:M]
    return mean(g), std(g) / sqrt(M)
end
theory(N) = 0.05 - 0.3^2 / (2N)

@testset "one settlement of the pool" begin
    p = Params(0.05, 0.3, 1.0, 100.0, 0.0; nv = 3)
    r = Xoshiro(1); f = (ventureB(r, p) + ventureB(r, p) + ventureB(r, p)) / 3
    @test all(settle(Pool(), 1.0, 1.0, Xoshiro(1), p) .≈ (f, f))    # equal stakes stay equal
    @test all(settle(Pool(), 1.0, 0.2, Xoshiro(1), p) .≈ (f, 0.2f)) # unequal stakes keep their ratio
end

@testset "long-run growth of the pool: μ - σ²/2N" begin
    for (N, seed) in ((1, 31), (2, 32), (5, 33), (10, 34))
        g, se = rates(Pool(), seed; nv = N)
        @test abs(g - theory(N)) < 4se
        N > 1 && @test g - theory(1) > 4se                 # and it is not the lone trader's rate
    end
end

@testset "the gain comes from the number of ventures" begin
    g, se = rates(Solo(), 35; nv = 2)                      # alone, one venture
    @test abs(g - theory(1)) < 4se
    g, se = rates(Solo(), 36; nv = 2, solo_ventures = :by_capital)   # alone, two ventures
    @test abs(g - theory(2)) < 4se
end

@testset "annual settlement, two ventures" begin
    # E ln((e^a + e^b)/2) = E ln cosh(σz/√2) for independent a, b ~ N(0, σ²): slightly below
    # the rate for vanishing steps (0.0270 against 0.0275)
    h = 0.001
    c = sum(log(cosh(0.3z / sqrt(2))) * exp(-z^2 / 2) for z in -10:h:10) * h / sqrt(2π)
    exact = 0.05 - 0.3^2 / 2 + c
    @test 0.0269 < exact < 0.0271
    g, se = rates(Pool(), 37; nv = 2, Δt = 1.0, T = 1000.0, M = 1000)
    @test abs(g - exact) < 4se
end
