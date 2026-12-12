# The general Contract must reproduce the special rules it generalises.
# Each pair is run on the same random stream, history by history, and the final
# wealths compared. The two code paths do the arithmetic in different orders, so
# wealths agree to rounding (1e-9 on the scale of starting wealth), and every
# survival outcome must agree exactly.
include(joinpath(@__DIR__, "..", "scripts", "sharing_rules.jl"))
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
