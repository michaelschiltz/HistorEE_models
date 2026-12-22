# The rule of src/second_start.jl against cases worked by hand. Money is accounted for in
# every voyage. No test reports how often anyone survives.
include(joinpath(@__DIR__, "..", "src", "sharing_core.jl"))
include(joinpath(@__DIR__, "..", "src", "second_start.jl"))
using Test

P(; μ = 0.08, σ = 0.2, λ = 0.03, r = 0.0, T = 25.0) =
    Params(μ, σ, 1.0, T, 0.1; a_trades = false, jump_rate = λ, recovery = r, nv = 1)

@testset "one voyage of the societas" begin
    @test all(societas(100.0, 50.0, 1.3) .≈ (122.5, 72.5))      # £45 of profit, halved
    @test all(societas(100.0, 50.0, 0.8) .≈ (80.0, 40.0))       # each loses on his own money
    @test all(societas(131.0, 30.0, 1.4) .≈ (131 + 0.75 * 28.4 + (36 + 7.1) / 2, 30 + (36 + 7.1) / 2))  # £60, £30 and £71 at a quarter
    @test all(societas(40.0, 50.0, 1.5) .≈ (55.0, 80.0))        # £40 and £20 halved, £30 on his own account
    @test all(societas(0.0, 50.0, 1.5) .≈ (0.0, 75.0))          # alone
    @test all(at_a_quarter(100.0, 5.0, 1.4) .≈ (130.0, 15.0))
    @test at_a_quarter(100.0, 5.0, 0.0) == (0.0, 5.0)           # his savings are at home
end

@testset "no money is made or lost" begin
    bad = 0
    for second in (:dropped, :loan, :quarter), n in (1, 2, 5, 10), k in (1, 2), size in (2.0, 7.0), s in 1:100
        h = House(; second, n, per_ship = k, size)
        p = P(λ = 0.3, r = 0.5)
        b, rng = Books(h), Xoshiro(s)
        for _ in 1:12
            o, r2 = deepcopy(b), copy(rng)
            m = voyage!(b, rng, p, h)
            B, due, f, at = o.open ? o.W / n : 0.0, o.open ? 0.0 : o.W, 1.0, 0
            for i in 1:n
                if cld(i, k) != at
                    at = cld(i, k); g, lost = ventureB_parts(r2, p); f = lost ? g * 0.5 : g
                end
                due += o.out[i] ? o.x[i] : o.serving[i] ? B * f + o.x[i] : (B + o.x[i]) * f
            end
            ok = isapprox(b.W + sum(b.x) + m.spent + m.taken - m.brought, due; rtol = 1e-10) &&
                 b.W ≥ 0 && all(b.x .≥ 0) && all(b.D .≥ 0) && rng == r2
            bad += !ok
        end
    end
    @test bad == 0
end

@testset "the second start" begin
    x0 = first_share(House()); @test x0 ≈ 0.1
    calm = P(μ = log(1.2), σ = 0.0, λ = 0.0)
    # a loan: his gain is halved by living, and the rest goes to the debt before his share
    h = House(second = :loan); b = Books(h); b.D[1] = 0.02
    voyage!(b, Xoshiro(1), calm, h)
    @test b.D[1] ≈ 0.02 - 0.015 && b.x[1] ≈ x0                  # gain 0.03, spent 0.015, paid 0.015
    @test b.x[2] ≈ x0 + 0.015
    voyage!(b, Xoshiro(1), calm, h)
    @test b.D[1] == 0 && b.x[1] > x0
    # wiped out while the investor still has money: lent his share, and he owes it
    b = Books(h); b.x[3] = 0.005
    m = voyage!(b, Xoshiro(1), P(μ = 0.0, σ = 0.0, λ = 0.0), h)
    @test m.wiped == [3] && b.x[3] ≈ x0 && b.D[3] ≈ x0 - 0.005 && b.W ≈ 1 - (x0 - 0.005)
    @test net(b, 3) ≈ 0.005                                     # a loan makes nobody richer
    # the loan is never more than half of what the investor now has for one man
    b = Books(h); b.x[3] = 0.0; b.W = 0.5
    voyage!(b, Xoshiro(1), P(μ = 0.0, σ = 0.0, λ = 0.0), h)
    @test b.D[3] ≈ 0.05
    # a quarter: he serves until his first share is his own again
    h = House(second = :quarter); b = Books(h); b.x[1] = 0.0
    voyage!(b, Xoshiro(1), P(μ = 0.0, σ = 0.0, λ = 0.0), h); @test b.serving[1]
    b.x[1] = 0.099; voyage!(b, Xoshiro(1), calm, h); @test !b.serving[1] && b.x[1] ≈ 0.104  # a quarter of 0.04, half of it spent
    # dropped: a new man with a share of his own, and no debt
    h = House(second = :dropped); b = Books(h); b.x[1] = 0.0
    m = voyage!(b, Xoshiro(1), P(μ = 0.0, σ = 0.0, λ = 0.0), h)
    @test b.x[1] ≈ x0 && !b.first[1] && m.brought ≈ x0
end

@testset "a whole life" begin
    # a certain wreck ruins everyone at once, and nobody is left to lend
    for second in (:dropped, :loan, :quarter)
        y = house_life(Xoshiro(1), P(λ = 1e9), House(; second))
        @test !y.open && y.W == 0 && y.owed == 0 && all(y.final .== 0) && all(y.wiped_at .== 0)
    end
    # no wreck and no swings: nobody is ever wiped out, and the second start changes nothing
    y = [house_life(Xoshiro(1), P(σ = 0.0, λ = 0.0), House(; second)) for second in (:dropped, :loan, :quarter)]
    @test y[1].W == y[2].W == y[3].W && y[1].final == y[2].final == y[3].final
    @test all(isnan, y[1].after)
    # two men to a ship fare alike
    y = house_life(Xoshiro(3), P(), House(second = :loan, n = 4, per_ship = 2))
    @test y.final[1] == y.final[2] && y.final[3] == y.final[4]
    # up to the first time anyone is wiped out, the three kinds of second start are one
    same = 0
    for s in 1:200
        z = [house_life(Xoshiro(s), P(), House(; second)) for second in (:dropped, :loan, :quarter)]
        t = [minimum(filter(>(0), q.wiped_at); init = 99) for q in z]
        same += t[1] == t[2] == t[3]
    end
    @test same == 200
    @test_throws ArgumentError House(second = :pardon)
    @test_throws ArgumentError House(living = 1.5)
end
