# The general Contract must reproduce the special rules it generalises.
# Each pair is run on the same random stream, history by history, and the final
# wealths compared. The two code paths do the arithmetic in different orders, so
# wealths agree to rounding (1e-9 on the scale of starting wealth), and every
# survival outcome must agree exactly.
include(joinpath(@__DIR__, "..", "scripts", "sharing_rules.jl"))
include(joinpath(@__DIR__, "..", "scripts", "communities.jl"))
using Test

const P0 = Params(0.05, 0.3, 1.0, 100.0, 0.1)

function same_histories(r1, r2, p; n = 2_000, seed = 7)
    rng1, rng2 = Xoshiro(seed), Xoshiro(seed)
    worst = 0.0
    for _ in 1:n
        h1 = history(r1, rng1, p; replaceA = false, replaceB = false)
        h2 = history(r2, rng2, p; replaceA = false, replaceB = false)
        h1.aliveA == h2.aliveA && h1.aliveB == h2.aliveB || return Inf
        for (u, v) in ((h1.xA, h2.xA), (h1.xB, h2.xB))
            worst = max(worst, abs(u - v) / max(abs(u), abs(v), 1.0))
        end
    end
    return worst
end

@testset "Contract reproduces the special rules" begin
    pairs = [
        ("pool", Pool(), Contract()),
        ("profit 75:25", ProfitShare(0.75), Contract(gain_rule = :fixed, φB = 0.25)),
        ("profit 90:10", ProfitShare(0.9),  Contract(gain_rule = :fixed, φB = 0.1)),
        ("leonine", Leonine(), Contract(gain_rule = :fixed, φB = 0.0, loss_rule = :fixed, sL = 1.0)),
    ]
    for p in (P0, Params(0.05, 0.3, 1.0, 100.0, 0.1; xB0 = 0.2, kmin = 0.5, a_trades = false))
        for (name, r1, r2) in pairs
            @test same_histories(r1, r2, p) < 1e-9
        end
    end
end

@testset "Contract terms behave as documented" begin
    # B's 0.2 outside the partnership is below kmin and sits idle at r0 = 0, so any
    # change in his wealth comes from the contract alone
    rng = Xoshiro(1); p = Params(0.05, 0.3, 1.0, 100.0, 0.1; xB0 = 0.2, kmin = 0.5)
    # labour-only B under a muḍāraba-type contract never loses wealth to the venture
    c = Contract(b_commits = 0.0, gain_rule = :fixed, φB = 0.25, loss_rule = :fixed, sL = 0.0)
    for _ in 1:10_000
        a, b = settle(c, 1.0, 0.2, rng, p)
        @test b ≥ 0.2 - 1e-12
        @test a + b > 0
    end
    # with stake liability a labour-only B cannot be made to pay, whatever his loss share
    c = Contract(b_commits = 0.0, gain_rule = :fixed, φB = 0.5, loss_rule = :fixed, sL = 0.5, liability = :stake)
    @test all(settle(c, 1.0, 0.2, rng, p)[2] ≥ 0.2 - 1e-12 for _ in 1:10_000)
    # with estate liability he can
    c = Contract(b_commits = 0.0, gain_rule = :fixed, φB = 0.5, loss_rule = :fixed, sL = 0.5, liability = :estate)
    @test any(settle(c, 1.0, 0.2, rng, p)[2] < 0.2 for _ in 1:10_000)
    # a long term and a wage are accepted
    c = Contract(b_commits = 1.0, gain_rule = :fixed, φB = 0.3, loss_rule = :as_gain, wage = 0.01, term = 4)
    @test periods(c) == 4
    @test all(minimum(settle(c, 1.0, 1.0, rng, p)) ≥ 0 for _ in 1:10_000)
    @test_throws ArgumentError Contract(loss_rule = :whatever)
    @test_throws ArgumentError history(Contract(term = 3), rng, p; replaceA = false, replaceB = false)
end

@testset "labour: skill premium and outside wage" begin
    p0 = Params(0.05, 0.3, 1.0, 100.0, 0.1)
    pδ = Params(0.05, 0.3, 1.0, 100.0, 0.1; δ = 0.02)
    # the premium multiplies every B-managed venture by exp(δΔt) on the same draws
    for rule in (Pool(), ProfitShare(0.75), Contract(gain_rule = :fixed, φB = 0.25))
        a0, b0 = settle(rule, 1.0, 1.0, Xoshiro(3), p0)
        aδ, bδ = settle(rule, 1.0, 1.0, Xoshiro(3), pδ)
        @test (aδ + bδ) / (a0 + b0) ≈ exp(0.02) rtol = 1e-12
    end
    # A trading alone does not get it; B trading alone does
    a0, b0 = settle(Solo(), 1.0, 1.0, Xoshiro(4), p0)
    aδ, bδ = settle(Solo(), 1.0, 1.0, Xoshiro(4), pδ)
    @test aδ == a0
    @test bδ / b0 ≈ exp(0.02) rtol = 1e-12
    # an idle B (below kmin) earns the wage; a trading B does not
    pw = Params(0.05, 0.3, 1.0, 100.0, 0.1; xB0 = 0.2, kmin = 0.5, w_out = 0.01)
    @test aloneB(0.2, Xoshiro(5), pw) ≈ 0.21
    @test aloneB(0.6, Xoshiro(5), pw) == 0.6 * ventureB(Xoshiro(5), pw)
    # communities refuse the new terms rather than mis-assign them
    @test_throws ArgumentError simulate_community(Pool(), Pool(), Xoshiro(1), pδ, 4)
end

@testset "total-loss jumps" begin
    p0 = Params(0.05, 0.3, 1.0, 100.0, 0.1)
    # jump_rate = 0 draws nothing: the stream is that of the model without jumps
    pz = Params(0.05, 0.3, 1.0, 100.0, 0.1; jump_rate = 0.0, recovery = 0.5)
    r1, r2 = Xoshiro(7), Xoshiro(7)
    @test [venture(r1, p0) for _ in 1:1000] == [venture(r2, pz) for _ in 1:1000]
    @test rand(r1) == rand(r2)
    # a certain loss multiplies the diffusion step by the recovery, nothing else
    pc = Params(0.05, 0.3, 1.0, 100.0, 0.1; jump_rate = 1e9, recovery = 0.17)
    @test venture(Xoshiro(8), pc) ≈ 0.17 * venture(Xoshiro(8), p0) rtol = 1e-12
    @test ventureB(Xoshiro(8), pc) ≈ 0.17 * ventureB(Xoshiro(8), p0) rtol = 1e-12
    # losses occur at the stated rate
    pj = Params(0.0, 0.0, 1.0, 100.0, 0.1; jump_rate = 0.05, recovery = 0.0)
    q  = jump_prob(pj)
    n  = 200_000
    rj = Xoshiro(9)
    f  = count(_ -> iszero(venture(rj, pj)), 1:n) / n
    @test abs(f - q) < 4 * sqrt(q * (1 - q) / n)
    @test q ≈ 1 - exp(-0.05)
    # bad parameters are refused
    @test_throws ArgumentError Params(0.05, 0.3, 1.0, 100.0, 0.1; jump_rate = -0.1)
    @test_throws ArgumentError Params(0.05, 0.3, 1.0, 100.0, 0.1; recovery = 1.5)
end
