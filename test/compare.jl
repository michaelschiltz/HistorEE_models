# The comparison of accounts (src/compare.jl) against results known independently.
include(joinpath(@__DIR__, "..", "src", "compare.jl"))
using Test, Statistics

single(k, n) = Counts(:all => (k = k, n = n))
sealand(ks, ns, kl, nl) = Counts(:sea => (k = ks, n = ns), :land => (k = kl, n = nl))

@testset "Jeffreys's table of K for an even chance (1961, 433)" begin
    even    = Account("even chance", [[:all] => Rate(0.5)])
    unknown = Account("any chance",  [[:all] => Belief(1, 1)])
    for (x, y, k) in ((5, 0, 3//16), (4, 1, 15//16), (3, 2, 15//8),
                      (6, 0, 7//64), (5, 1, 21//32), (4, 2, 105//64), (3, 3, 35//16))
        @test K(even, unknown, single(x, x + y)) ≈ k
    end
end

@testset "Scores are probabilities" begin
    # over every sequence of n deeds, the probabilities an account gives add up to one
    for r in (Rate(0.3), Belief(0.4, 7.6), Belief(1, 1)), n in (1, 5, 12)
        @test sum(binomial(n, k) * exp(logprob(r, k, n)) for k in 0:n) ≈ 1
    end
    # a belief worth very many deeds behaves as a stated rate
    @test logprob(belief(0.2, 1e9), 3, 20) ≈ logprob(Rate(0.2), 3, 20) atol = 1e-6
    # reading deeds in two instalments, updating in between, equals reading them at once
    r = Belief(2, 5)
    @test logprob(r, 4, 10) + logprob(Belief(2 + 4, 5 + 6), 3, 9) ≈ logprob(r, 7, 19)
end

@testset "K behaves as a comparison" begin
    a = Account("terrain matters", [[:sea] => belief(0.02, 20), [:land] => belief(0.30, 20)])
    b = Account("one rate",        [[:sea, :land] => belief(0.10, 20)])
    d = sealand(1, 60, 9, 30)
    @test K(a, b, d) * K(b, a, d) ≈ 1
    @test K(a, a, d) ≈ 1
    @test K(a, b, d) > 1 > K(a, b, sealand(9, 60, 1, 30))
    @test K(a, b, sealand(0, 0, 0, 0)) ≈ 1          # no deeds, no evidence
    @test update(1.0, K(a, b, d)) ≈ K(a, b, d)
end

@testset "Grades (Jeffreys 1961, 432)" begin
    @test grade.((1, 3, 5, 20, 50, 200)) ==
        ("bare mention", "bare mention", "substantial", "strong", "very strong", "decisive")
    @test grade(1 / 20) == grade(20)
end

@testset "Verdict" begin
    a = Account("terrain matters", [[:sea] => belief(0.02, 20), [:land] => belief(0.30, 20)])
    b = Account("one rate",        [[:sea, :land] => belief(0.10, 20)])
    v = verdict(a, b, sealand(1, 60, 9, 30))
    @test v.favours == :a && v.backed
    @test v.K[2] ≈ K(a, b, sealand(1, 60, 9, 30))       # the middle version is the stated one
    @test verdict(b, a, sealand(1, 60, 9, 30)).favours == :b                 # order is immaterial
    @test verdict(a, b, sealand(0, 0, 0, 0)).favours == :none
    # K of 10 in the stated version is not enough if it fails in another
    c = sealand(1, 20, 5, 20)
    @test minimum(verdict(a, b, c).K) < 10 && verdict(a, b, c).favours == :none
    # an account that beats its rival but not the open account explains nothing
    lo, hi = Account("low", [[:x] => belief(0.02, 80)]), Account("middling", [[:x] => belief(0.30, 80)])
    w = verdict(lo, hi, Counts(:x => (k = 60, n = 60)))
    @test maximum(w.K) < 1 / 10 && w.K_open.b < 1 && w.favours == :none
    # a rate stated as a value does not move with firmness
    @test firmer(Rate(0.2), 4) == Rate(0.2) && firmer(belief(0.2, 10), 4) == belief(0.2, 40)
end

@testset "One voyage, one choice" begin
    deed(t, v, c, x) = (; traveller = t, voyage = v, cell = c, clause = x)
    # invented: a man with three shares on one ship, a loan and a share on the next, and a
    # loan on a third; another man with one share on the first ship
    ds = [deed("T", 1, :sea, false), deed("T", 1, :sea, false), deed("T", 1, :sea, false),
          deed("T", 2, :sea, true), deed("T", 2, :sea, false), deed("T", 3, :sea, true),
          deed("U", 1, :sea, false), deed("U", 2, :land, true), deed("U", 2, :land, false)]
    c = voyages(ds)
    @test c.counts == Counts(:sea => (k = 1, n = 3), :land => (k = 0, n = 0))
    @test c.mixed == Dict(:sea => 1, :land => 1)
    @test voyages(vcat(ds, ds)) == c                    # a second copy of a deed adds nothing
    @test voyages(reverse(ds)) == c
    @test read_mixed(c.counts, c.mixed, true)[:sea] == (k = 2, n = 4)
    @test read_mixed(c.counts, c.mixed, false)[:sea] == (k = 1, n = 4)

    a = Account("terrain matters", [[:sea] => belief(0.02, 20), [:land] => belief(0.30, 20)])
    b = Account("one rate",        [[:sea, :land] => belief(0.10, 20)])
    d = sealand(1, 60, 9, 30)
    none, few, many = Dict(:sea => 0, :land => 0), Dict(:land => 1), Dict(:sea => 10)
    @test verdict(a, b, d, none).favours == :a && verdict(a, b, d, none).backed
    @test verdict(a, b, d, few).favours == :a
    # enough mixed voyages leave the matter open, although one reading alone would decide it
    @test verdict(a, b, d, many).lacking.favours == :a && verdict(a, b, d, many).favours == :none

    # three like contracts on every voyage, counted singly, use the same evidence three times:
    # wrong verdicts become several times as frequent
    rng = Xoshiro(1); M = 20_000; n = Dict(:sea => 50, :land => 20)
    thrice(d) = Counts(c => (k = 3x.k, n = 3x.n) for (c, x) in d)
    wrong_once = wrong_thrice = 0
    for _ in 1:M
        d = simulate(rng, b, n)
        wrong_once   += verdict(a, b, d).favours == :a
        wrong_thrice += verdict(a, b, thrice(d)).favours == :a
    end
    @test wrong_once / M ≈ 0.004 atol = 0.002
    @test wrong_thrice / M ≈ 0.034 atol = 0.004
end

@testset "What an account may not say" begin
    @test_throws ArgumentError Rate(0.0)
    @test_throws ArgumentError Belief(0, 1)
    @test_throws ArgumentError Account("twice", [[:sea] => Rate(0.1), [:sea] => Rate(0.2)])
    @test_throws ArgumentError logscore(Account("sea only", [[:sea] => Rate(0.1)]), sealand(1, 2, 1, 2))
end

@testset "Design" begin
    a = Account("terrain matters", [[:sea] => belief(0.02, 20), [:land] => belief(0.30, 20)])
    b = Account("one rate",        [[:sea, :land] => belief(0.10, 20)])
    # beta variates have the right mean and variance
    rng = Xoshiro(3); x = [draw(rng, Belief(0.4, 7.6)) for _ in 1:200_000]
    @test mean(x) ≈ 0.05 atol = 0.001
    @test var(x) ≈ 0.05 * 0.95 / 9 atol = 0.0003
    small, large = design(a, b, Dict(:sea => 10, :land => 10)), design(a, b, Dict(:sea => 200, :land => 200))
    @test large.if_a.right > small.if_a.right
    # an account cannot be misled by a factor of ten more than one time in ten
    for s in (small.if_a, small.if_b, large.if_a, large.if_b)
        @test s.wrong ≤ 0.1
    end
end
