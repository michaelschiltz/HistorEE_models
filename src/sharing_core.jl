# Shared core of the HistorEE sharing-rule models: parameters, venture returns,
# and one `settle` method per sharing rule. Included by sharing_rules.jl and
# communities.jl. Standard library only.

using Random, Statistics, Printf

# --- sharing rules: one type each, one `settle` method each ---------------------

abstract type SharingRule end

"No cooperation: each partner runs a venture alone."
struct Solo <: SharingRule end

"Pool capital; the outcome is divided pro rata to capital (equal terms)."
struct Pool <: SharingRule end

"Pool capital; gains split φ : 1-φ in A's favour, losses borne pro rata to capital
(the rule permitted in Islamic partnership law: profit as agreed, loss by capital)."
struct ProfitShare <: SharingRule
    φ::Float64
end

"Pool capital; A takes every gain, B bears every loss as far as B's wealth reaches
(the societas leonina voided in Roman law, D. 17.2.29.2)."
struct Leonine <: SharingRule end

"A lends B up to λ times B's own wealth at a fixed rate r; B is residual claimant.
A's capital not lent runs in a venture of A's own. On default A takes what is left."
struct Debt <: SharingRule
    r::Float64
    λ::Float64
end

"Sea loan (bottomry), stylised: A lends B up to λ times B's wealth. If the venture
does not lose money (pool factor ≥ 1) B repays the loan with premium q; if it loses,
A recovers only the loan's share of what survives, with no premium. The lender bears
the downside on the capital lent; the borrower pays the premium out of the upside."
struct SeaLoan <: SharingRule
    q::Float64
    λ::Float64
end

label(::Solo)          = "solo"
label(::Pool)          = "pool, pro rata"
label(s::ProfitShare)  = @sprintf("profit %g:%g, losses pro rata", round(100 * s.φ), round(100 * (1 - s.φ)))
label(::Leonine)       = "leonine (A gains, B losses)"
label(d::Debt)         = @sprintf("fixed claim r=%g, loan<=%gx", d.r, d.λ)
label(s::SeaLoan)      = @sprintf("sea loan q=%g, loan<=%gx", s.q, s.λ)

"""
Model parameters. The first five are positional; the rest are keywords whose
defaults reproduce the symmetric model (equal endowments, everyone can trade):

- `xA0`, `xB0`: starting wealth of A and of B (and of any replacement in that role).
- `ρ`: ruin floor, as a fraction of the role's starting wealth.
- `kmin`: minimum capital needed to run a venture alone; below it, capital sits idle.
- `a_trades`: whether A can run a venture at all. If false (a capital-holder without
  the means to trade, as in a commenda), A's capital outside the partnership, and
  any capital A does not lend, sits idle.
- `r0`: per-period rate earned by idle capital (a safe store).
"""
Base.@kwdef struct Params
    μ::Float64
    σ::Float64
    Δt::Float64
    T::Float64
    ρ::Float64
    xA0::Float64 = 1.0
    xB0::Float64 = 1.0
    kmin::Float64 = 0.0
    a_trades::Bool = true
    r0::Float64 = 0.0
end

Params(μ, σ, Δt, T, ρ; kw...) = Params(; μ, σ, Δt, T, ρ, kw...)

"Growth factor of one venture over one period (exact GBM step)."
venture(rng::AbstractRNG, p::Params) =
    exp((p.μ - p.σ^2 / 2) * p.Δt + p.σ * sqrt(p.Δt) * randn(rng))

pooled(rng::AbstractRNG, p::Params) = (venture(rng, p) + venture(rng, p)) / 2

"Capital sitting idle for one period, in the safe store."
idle(x, p::Params) = x * exp(p.r0 * p.Δt)

"Wealth x run alone for one period: a venture if x ≥ kmin, otherwise idle."
alone(x, rng::AbstractRNG, p::Params) = x ≥ p.kmin ? x * venture(rng, p) : idle(x, p)

"A's capital outside the partnership: alone if A can trade, otherwise idle."
aloneA(x, rng::AbstractRNG, p::Params) = p.a_trades ? alone(x, rng, p) : idle(x, p)

"Ruin floors of the two roles."
floorA(p::Params) = p.ρ * p.xA0
floorB(p::Params) = p.ρ * p.xB0

settle(::Solo, xA, xB, rng, p) = (aloneA(xA, rng, p), alone(xB, rng, p))

function settle(::Pool, xA, xB, rng, p)
    R = pooled(rng, p)
    return (xA * R, xB * R)
end

function settle(s::ProfitShare, xA, xB, rng, p)
    P = xA + xB
    G = P * pooled(rng, p) - P
    return G ≥ 0 ? (xA + s.φ * G, xB + (1 - s.φ) * G) :
                   (xA + xA / P * G, xB + xB / P * G)
end

function settle(::Leonine, xA, xB, rng, p)
    P = xA + xB
    G = P * pooled(rng, p) - P
    G ≥ 0 && return (xA + G, xB)
    xB′ = xB + G
    return xB′ ≥ 0 ? (xA, xB′) : (xA + xB′, 0.0)   # loss beyond B's wealth falls on A
end

function settle(d::Debt, xA, xB, rng, p)
    loan  = min(xA, d.λ * xB)
    own′  = aloneA(xA - loan, rng, p)          # A's capital not lent
    pool′ = (xB + loan) * pooled(rng, p)       # B manages own capital plus the loan
    due   = loan * exp(d.r * p.Δt)
    return pool′ ≥ due ? (own′ + due, pool′ - due) : (own′ + pool′, 0.0)
end

function settle(s::SeaLoan, xA, xB, rng, p)
    loan = min(xA, s.λ * xB)
    own′ = aloneA(xA - loan, rng, p)
    R    = pooled(rng, p)
    paid = R ≥ 1 ? loan * exp(s.q * p.Δt) : loan * R
    xB′  = (xB + loan) * R - paid
    return xB′ ≥ 0 ? (own′ + paid, xB′) : (own′ + paid + xB′, 0.0)
end

"Time-average growth rate from x0 to x over T; ruined histories floored, so medians stay finite."
growth(x, x0, p) = log(max(x / x0, 1e-6)) / p.T
growth(x, p) = growth(x, 1.0, p)
