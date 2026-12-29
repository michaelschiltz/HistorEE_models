# The rule of src/shared_disaster.jl against cases worked by hand. No test reports what
# becomes of an investor over a life with chance in it.
include(joinpath(@__DIR__, "..", "src", "sharing_core.jl"))
include(joinpath(@__DIR__, "..", "src", "second_start.jl"))
include(joinpath(@__DIR__, "..", "src", "shared_disaster.jl"))
using Test

@testset "a ship's own danger does not depend on how losses are shared" begin
    for P in (0.01, 0.03, 0.08), s in (0.0, 0.1, 1/3, 1.0), r in (0.5, 1.0), k in (1, 2, 3)
        e = exposure(P, s; places = k, reach = r)
        @test loss_chance(e) ≈ P
        @test e.shared * e.reach ≈ s * P
    end
    @test exposure(0.03, 0.0).shared == 0 && isapprox(exposure(0.03, 1.0).own, 0; atol = 1e-15)
    @test loss_chance(convoy(0.03, 0.5)) ≈ 0.015
    @test_throws ArgumentError exposure(0.03, 0.5; n = 5, places = 2)
end

@testset "the investor's part" begin
    @test investor_part(1.4) ≈ 1.3 && investor_part(0.8) == 0.8 && investor_part(0.0) == 0
    for f in (0.0, 0.6, 1.0, 1.7)                               # the societas of Scriba gives the same
        @test societas(100.0, 50.0, f)[1] ≈ 100 * investor_part(f)
    end
end

@testset "one year" begin
    μ = log(1.2)                                                # a ship that arrives brings 1.15
    sea(e) = year_at_sea(Xoshiro(1), μ, 0.0, e)
    @test sea(Exposure(6, 1, 0.0, 0.0, 1.0, 0.0)) ≈ 1.15
    @test sea(Exposure(6, 1, 0.0, 1.0, 1.0, 0.0)) == 0          # the disaster takes every ship
    @test sea(Exposure(6, 1, 1.0, 0.0, 1.0, 0.0)) == 0
    @test sea(Exposure(6, 2, 0.0, 1.0, 0.0, 0.0)) ≈ 1.15        # a disaster that reaches no ship
    @test year_factor(Xoshiro(1), μ, 0.0, Exposure(6, 1, 0.0, 1.0, 1.0, 1/3)) ≈ 1/3
    @test year_factor(Xoshiro(1), μ, 0.0, Exposure(6, 1, 0.0, 0.0, 1.0, 1/3)) ≈ 1/3 + 2/3 * 1.15
end

@testset "a disaster stays in its place, and losses come at the stated rate" begin
    N = 200_000
    for (e, whole) in ((exposure(0.3, 1.0), true), (exposure(0.3, 1.0; places = 2), false), (exposure(0.3, 1.0; places = 3), false))
        lost, allor = 0, true
        rng = Xoshiro(7)
        for _ in 1:N
            k = round(Int, e.n * (1 - year_at_sea(rng, 0.0, 0.0, e)))    # ships lost
            lost += k
            allor &= k % (e.n ÷ e.places) == 0
        end
        @test allor
        @test isapprox(lost / (N * e.n), 0.3; atol = 0.005)
    end
    e = exposure(0.3, 1/3; reach = 0.5); rng = Xoshiro(8)
    @test isapprox(sum(1 - year_at_sea(rng, 0.0, 0.0, e) for _ in 1:N) / N, 0.3; atol = 0.005)
end

@testset "every case uses the same draws" begin
    after(e) = (r = Xoshiro(3); year_at_sea(r, 0.08, 0.2, e); r)
    @test after(exposure(0.03, 0.0)) == after(exposure(0.03, 1.0; places = 3, reach = 0.5, home = 0.4)) == after(convoy(0.03, 0.5))
end

@testset "a life" begin
    calm = Exposure(6, 1, 0.0, 0.0, 1.0, 0.0)
    y = investor_life(Xoshiro(1), log(1.2), 0.0, calm; years = 10)
    @test y.W ≈ 1.15^10 && y.open
    struck = Exposure(6, 1, 0.0, 1.0, 1.0, 1/3)                 # struck every year, a third kept
    y = investor_life(Xoshiro(1), 0.0, 0.0, struck; years = 25)
    @test y.W ≈ (1/3)^3 && !y.open                              # below a tenth after three
    g = long_run_growth(Xoshiro(1), log(1.2), 0.0, calm, [0.0, 0.5]; years = 4)
    @test g ≈ [log(1.15), log(1.075)]
    @test long_run_growth(Xoshiro(1), 0.0, 0.0, struck, [0.0, 0.5]; years = 3) == [-Inf, log(0.5)]
end
