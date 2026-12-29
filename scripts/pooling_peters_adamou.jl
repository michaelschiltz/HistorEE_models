# Peters & Adamou, "The ergodicity solution of the cooperation puzzle" (Phil. Trans. R.
# Soc. A 380, 2022, 20200425, doi:10.1098/rsta.2020.0425), eq. 4.1. A self-contained
# illustration: it does not load the core, which test/pooling.jl checks.
# N agents whose wealth follows geometric Brownian motion, dx = x(μ dt + σ dW).
# Non-cooperators keep their own wealth; cooperators pool and share equally after
# every step of length Δt. Analytic time-average growth rates:
#     non-cooperator          g₁ = μ - σ²/2
#     N pooling cooperators   g_N = μ - σ²/(2N)
# The ensemble-average growth rate is μ in both cases.
# Standard library only, so it runs on a bare Julia install.

using Random, Statistics, Printf

"""
    pooled_growth(rng, N, μ, σ, Δt, nsteps)

Time-average growth rate, (ln x(T) - ln x(0)) / T, of one cooperator in a pool
of N. With pooling every step all members hold the same wealth, so one scalar
log-wealth suffices; each step multiplies it by the mean of N lognormal factors,
taken by log-sum-exp for stability. N = 1 is the non-cooperator.
"""
function pooled_growth(rng::AbstractRNG, N::Int, μ::Float64, σ::Float64,
                       Δt::Float64, nsteps::Int)
    drift = (μ - σ^2 / 2) * Δt          # exact lognormal step for GBM
    vol   = σ * sqrt(Δt)
    ξ     = Vector{Float64}(undef, N)   # reused buffer: no allocation in the loop
    logx  = 0.0
    for _ in 1:nsteps
        randn!(rng, ξ)
        m = maximum(ξ)
        s = 0.0
        @inbounds for i in 1:N
            s += exp(vol * (ξ[i] - m))
        end
        logx += drift + vol * m + log(s / N)
    end
    return logx / (nsteps * Δt)
end

"""
    ensemble_growth(rng, N, μ, σ, Δt, nsteps)

Growth rate of the *sample mean* wealth of N independent non-cooperators,
ln(⟨x(T)⟩_N) / T. Tends to μ only when N is large relative to exp(σ²T/2);
for small N it behaves like the time average. Contrasts expectation and time.
"""
function ensemble_growth(rng::AbstractRNG, N::Int, μ::Float64, σ::Float64,
                         Δt::Float64, nsteps::Int)
    drift = (μ - σ^2 / 2) * Δt
    vol   = σ * sqrt(Δt)
    logx  = zeros(N)
    ξ     = Vector{Float64}(undef, N)
    for _ in 1:nsteps
        randn!(rng, ξ)
        @. logx += drift + vol * ξ
    end
    m = maximum(logx)
    return (m + log(mean(exp.(logx .- m)))) / (nsteps * Δt)
end

function main()
    μ, σ   = 0.05, 0.4        # σ²/2 = 0.08 > μ: a lone agent's wealth decays
    Δt, T  = 0.01, 100.0
    nsteps = round(Int, T / Δt)
    M      = 400              # independent replicates per N
    rng    = Xoshiro(20261212)

    println("Pooling and time-average growth (μ = $μ, σ = $σ, Δt = $Δt, T = $T, M = $M)\n")
    @printf("%6s  %10s  %10s  %8s  %8s\n", "N", "simulated", "analytic", "s.e.", "z")
    for N in (1, 2, 5, 10, 100)
        g  = [pooled_growth(rng, N, μ, σ, Δt, nsteps) for _ in 1:M]
        ga = μ - σ^2 / (2N)
        se = std(g) / sqrt(M)
        @printf("%6d  %10.5f  %10.5f  %8.5f  %8.2f\n", N, mean(g), ga, se, (mean(g) - ga) / se)
    end

    # Without pooling the lognormal step is exact for any length, so one step of
    # length T gives x(T) directly: no discretisation, and N = 10⁶ costs nothing.
    println("\nGrowth of the sample mean of N independent agents (expectation-value rate μ = $μ)")
    @printf("%8s  %10s  %10s\n", "N", "simulated", "s.e.")
    for N in (1, 10, 1_000, 100_000, 1_000_000)
        reps = N ≤ 1_000 ? M : 40
        g = [ensemble_growth(rng, N, μ, σ, T, 1) for _ in 1:reps]
        @printf("%8d  %10.5f  %10.5f\n", N, mean(g), std(g) / sqrt(reps))
    end
    @printf("\nexp(σ²T/2) = %.3g agents needed before the sample mean tracks μ over T = %g\n",
            exp(σ^2 * T / 2), T)
end

@time main()
