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

@testset "the working partner's savings: b_outside and solo_ventures" begin
    kw = (xB0 = 0.2, kmin = 0.5, a_trades = false, jump_rate = 0.05)
    pd = Params(0.05, 0.3, 1.0, 100.0, 0.1; kw...)
    # the defaults are the model as it was: the same draws, history by history
    pe = Params(0.05, 0.3, 1.0, 100.0, 0.1; kw..., b_outside = :trades, solo_ventures = :one)
    z  = Contract(b_commits = 0.0, gain_rule = :fixed, φB = 0.25, loss_rule = :fixed, sL = 0.0)
    r1, r2 = Xoshiro(3), Xoshiro(3)
    @test all(settle(z, 1.0, 0.8, r1, pd) == settle(z, 1.0, 0.8, r2, pe) for _ in 1:1000)
    @test [alone(1.7, r1, pd) for _ in 1:1000] == [alone(1.7, r2, pe) for _ in 1:1000]
    # :idle: with no loss share and r0 = 0, savings above kmin never fall during the partnership
    pidle = Params(0.05, 0.3, 1.0, 100.0, 0.1; kw..., b_outside = :idle)
    rng = Xoshiro(4)
    @test all(settle(z, 1.0, 0.8, rng, pidle)[2] ≥ 0.8 - 1e-12 for _ in 1:10_000)
    # under :trades the same savings can fall, through B's own venture
    @test any(settle(z, 1.0, 0.8, rng, pd)[2] < 0.8 for _ in 1:10_000)
    # :by_capital: one venture for each kmin, up to nv; below kmin the capital is idle
    pc = Params(0.05, 0.3, 1.0, 100.0, 0.1; kw..., nv = 4, solo_ventures = :by_capital)
    @test solo_n(0.6, pc) == 1 && solo_n(1.2, pc) == 2 && solo_n(1.99, pc) == 3 && solo_n(50.0, pc) == 4
    @test solo_n(50.0, pd) == 1
    @test alone(0.4, Xoshiro(5), pc) == idle(0.4, pc)
    # one venture's draws are those of :one
    @test alone(0.6, Xoshiro(5), pc) == alone(0.6, Xoshiro(5), pd)
    # spreading lowers the variance of a solo trader's log return
    v(p, x) = (r = Xoshiro(6); var([log(alone(x, r, p) / x) for _ in 1:20_000]))
    pn = Params(0.05, 0.3, 1.0, 100.0, 0.1; kmin = 0.5, nv = 4)
    pn4 = Params(0.05, 0.3, 1.0, 100.0, 0.1; kmin = 0.5, nv = 4, solo_ventures = :by_capital)
    @test v(pn4, 2.0) < 0.5 * v(pn, 2.0)
    # bad values are refused
    @test_throws ArgumentError Params(0.05, 0.3, 1.0, 100.0, 0.1; b_outside = :hoards)
    @test_throws ArgumentError Params(0.05, 0.3, 1.0, 100.0, 0.1; solo_ventures = :two)
end

@testset "the working partner's goods on the comanda's ship: :same_ship and :sea_loan" begin
    base = (xB0 = 0.2, kmin = 0.5, a_trades = false)
    z = Contract(b_commits = 0.0, gain_rule = :fixed, φB = 0.25, loss_rule = :fixed, sL = 0.0)
    # pooled_parts takes pooled's draws, in the same order, and returns the same factor
    pj = Params(0.05, 0.3, 1.0, 100.0, 0.1; base..., jump_rate = 0.2, recovery = 0.3, nv = 3)
    r1, r2 = Xoshiro(11), Xoshiro(11)
    @test all(pooled(r1, pj) == pooled_parts(r2, pj)[1] for _ in 1:2000)
    @test rand(r1) == rand(r2)
    # a certain loss: goods on the ship are lost with it; under a sea loan the lender bears it
    kw = (base..., jump_rate = 1e9, recovery = 0.0)
    ps1 = Params(0.05, 0.3, 1.0, 100.0, 0.1; kw..., b_outside = :same_ship, b_ride = 1.0)
    psh = Params(0.05, 0.3, 1.0, 100.0, 0.1; kw..., b_outside = :same_ship, b_ride = 0.5)
    psl = Params(0.05, 0.3, 1.0, 100.0, 0.1; kw..., b_outside = :sea_loan, b_ride = 1.0)
    @test settle(z, 1.0, 0.8, Xoshiro(12), ps1)[2] == 0.0
    @test settle(z, 1.0, 0.8, Xoshiro(12), psh)[2] ≈ 0.4
    @test settle(z, 1.0, 0.8, Xoshiro(12), psl)[2] == 0.8
    # with no jumps the sea loan costs nothing and its goods grow as the ship's goods do
    k0 = (base..., jump_rate = 0.0)
    pa = Params(0.05, 0.3, 1.0, 100.0, 0.1; k0..., b_outside = :same_ship, b_ride = 0.6)
    pb = Params(0.05, 0.3, 1.0, 100.0, 0.1; k0..., b_outside = :sea_loan, b_ride = 0.6)
    @test sea_premium(pb) == 0.0
    ra, rb = Xoshiro(13), Xoshiro(13)
    @test all(isapprox(settle(z, 1.0, 0.8, ra, pa)[2], settle(z, 1.0, 0.8, rb, pb)[2]; rtol = 1e-12) for _ in 1:2000)
    # the fair premium lets the lender break even on the peril; the load multiplies it
    for r in (0.0, 0.5)
        pf = Params(0.05, 0.3, 1.0, 100.0, 0.1; jump_rate = 0.03, recovery = r, b_outside = :sea_loan)
        q = jump_prob(pf)
        @test (1 - q) * (1 + sea_premium(pf)) + q * r ≈ 1.0
        p3 = Params(0.05, 0.3, 1.0, 100.0, 0.1; jump_rate = 0.03, recovery = r, b_outside = :sea_loan,
                    sea_loan_load = 3.0)
        @test sea_premium(p3) ≈ 3 * sea_premium(pf)
    end
    # bad values are refused
    @test_throws ArgumentError Params(0.05, 0.3, 1.0, 100.0, 0.1; b_ride = 1.5)
    @test_throws ArgumentError Params(0.05, 0.3, 1.0, 100.0, 0.1; sea_loan_load = -1.0)
end

@testset "the sea loan of the deeds: MaritimeLoan" begin
    P(; μ = 0.05, σ = 0.3, kw...) = Params(μ, σ, 1.0, 100.0, 0.1; xB0 = 0.2, a_trades = false, kw...)
    # a certain wreck: the debt is discharged, B's goods at home are untouched
    @test settle(MaritimeLoan(0.25, 1.0), 1.0, 0.2, Xoshiro(21), P(jump_rate = 1e9, nv = 1)) == (0.8, 0.2)
    # no swings and no wreck: A gets loan and premium exactly, B the rest
    a, b = settle(MaritimeLoan(0.25, 1.0), 1.0, 0.2, Xoshiro(22), P(μ = 0.4, σ = 0.0, nv = 1))
    @test a ≈ 0.8 + 0.2 * 1.25 && b ≈ 0.2 + 0.2 * (exp(0.4) - 1.25)
    # goods arrive and sell badly: B makes up the shortfall, unlike under SeaLoan
    p = P(μ = log(0.9), σ = 0.0, nv = 1)
    a, b = settle(MaritimeLoan(0.25, 1.0), 1.0, 0.2, Xoshiro(23), p)
    @test a ≈ 0.8 + 0.25 && b ≈ 0.2 - 0.2 * (1.25 - 0.9)
    # a shortfall beyond his goods leaves him nothing, and A bears the remainder
    a, b = settle(MaritimeLoan(0.25, 5.0), 1.0, 0.2, Xoshiro(24), P(μ = log(0.5), σ = 0.0, nv = 1))
    @test b == 0.0 && a ≈ 0.5 + 0.2
    # nothing is created or destroyed: loan's proceeds, plus what stayed at home
    for nv in (1, 3), s in 1:500
        q = P(jump_rate = 0.3, recovery = 0.5, nv = nv)
        a, b = settle(MaritimeLoan(0.25, 3.0), 1.0, 0.2, Xoshiro(s), q)
        @test a ≥ 0 && b ≥ 0 && a + b ≈ 0.4 + 0.2 + 0.6 * pooled(Xoshiro(s), q)
    end
    @test_throws ArgumentError MaritimeLoan(-0.1, 1.0)
    @test_throws ArgumentError MaritimeLoan(0.1, -1.0)
end
