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
the downside on the capital lent; the borrower pays the premium out of the upside.
This is not the contract of the medieval deeds, in which the lender bears shipwreck and
seizure but not poor sales: for that, see `MaritimeLoan`."
struct SeaLoan <: SharingRule
    q::Float64
    λ::Float64
end

"""
    MaritimeLoan(π, λ)

The sea loan of the Venetian deeds (González de Lara 2000, 242–243; 2011, 119 n. 2).
A lends B up to λ times B's own goods, in equal parts on each of the `nv` ships.

- A ship that is lost discharges its part of the debt. What is saved goes to A.
- A ship that arrives makes its part due in full, with the premium π per voyage,
  however the goods sell. B keeps the surplus or makes up the shortfall from his own
  goods, which stay at home (idle). If they do not suffice, A takes what there is and
  bears the rest.

One period is one voyage. A's capital not lent stays with A.
"""
struct MaritimeLoan <: SharingRule
    π::Float64
    λ::Float64
    function MaritimeLoan(π, λ)
        π ≥ 0 && λ ≥ 0 || throw(ArgumentError("the premium and the loan ratio must be ≥ 0"))
        new(π, λ)
    end
end

label(::Solo)          = "solo"
label(::Pool)          = "pool, pro rata"
label(s::ProfitShare)  = @sprintf("profit %g:%g, losses pro rata", round(100 * s.φ), round(100 * (1 - s.φ)))
label(::Leonine)       = "leonine (A gains, B losses)"
label(d::Debt)         = @sprintf("fixed claim r=%g, loan<=%gx", d.r, d.λ)
label(s::SeaLoan)      = @sprintf("sea loan q=%g, loan<=%gx", s.q, s.λ)
label(s::MaritimeLoan) = @sprintf("maritime loan premium=%g, loan<=%gx", s.π, s.λ)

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
- `nv`: the number of independent ventures a partnership's capital is spread over.
- `δ`: the working partner's skill premium: extra drift on every venture B manages
  (the partnership's pool and B's own ventures), not on A's. It prices B's labour:
  a pool B runs earns more than A's capital could alone.
- `w_out`: B's outside wage per period, earned (additively) while his capital sits
  idle outside a partnership. It is what B gives up by bringing his labour in.
- `jump_rate`: hazard rate of the total loss of a venture (shipwreck, capture): each
  venture, every period, is lost with probability 1 - exp(-jump_rate Δt), on top of
  its diffusion. This is the risk insurance premiums priced. The jump is not
  compensated in the drift: it lowers the venture's expected return.
- `recovery`: the fraction of a lost venture's value that is recovered (salvage,
  jettisoned goods paid for, part of a cargo saved).
- `b_outside`: what B does with his wealth outside a partnership while it lasts.
  After the partnership has dissolved he trades alone in every case.
  - `:trades`: it runs alone, as any trader's capital does.
  - `:idle`: it sits in the safe store.
  - `:same_ship`: a fraction `b_ride` of it rides as goods of his own on the
    partnership's first venture (the comanda's ship), whatever its size. It takes that
    venture's diffusion step and its total loss; the rest sits idle.
  - `:sea_loan`: he borrows `b_ride` times his outside wealth on a sea loan and
    ships goods bought with it on the comanda's ship; his own wealth sits idle. If
    the ship arrives, he gains the goods' growth and repays the loan with a premium.
    If it is lost, the debt is discharged: the lender bears the loss and takes the
    salvage, and B owes nothing. The premium is `sea_loan_load` times the fair
    premium jump_prob·(1 − recovery)/(1 − jump_prob), at which the lender breaks even
    on the peril at no interest.
- `b_ride`: the fraction of B's outside wealth in `:same_ship` and `:sea_loan`.
- `sea_loan_load`: the premium of `:sea_loan` as a multiple of the fair premium.
- `solo_ventures`: how a trader running alone spreads his capital: `:one` (a single
  venture, whatever his wealth) or `:by_capital` (one venture for each `kmin` he owns,
  up to `nv`; with `kmin = 0`, `nv` ventures). It applies to A and to B alike.

With `jump_rate = 0` no jump is drawn at all, so the random-number stream, and with
it every reference result, is exactly that of the model without jumps.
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
    nv::Int = 2
    δ::Float64 = 0.0
    w_out::Float64 = 0.0
    jump_rate::Float64 = 0.0
    recovery::Float64 = 0.0
    b_outside::Symbol = :trades
    solo_ventures::Symbol = :one
    b_ride::Float64 = 1.0
    sea_loan_load::Float64 = 1.0
    function Params(μ, σ, Δt, T, ρ, xA0, xB0, kmin, a_trades, r0, nv, δ, w_out, jump_rate, recovery,
                    b_outside, solo_ventures, b_ride, sea_loan_load)
        jump_rate ≥ 0 || throw(ArgumentError("jump_rate must be ≥ 0"))
        0 ≤ recovery ≤ 1 || throw(ArgumentError("recovery must lie in [0, 1]"))
        b_outside in (:trades, :idle, :same_ship, :sea_loan) ||
            throw(ArgumentError("b_outside: :trades, :idle, :same_ship or :sea_loan"))
        solo_ventures in (:one, :by_capital) || throw(ArgumentError("solo_ventures: :one or :by_capital"))
        0 ≤ b_ride ≤ 1 || throw(ArgumentError("b_ride must lie in [0, 1]"))
        sea_loan_load ≥ 0 || throw(ArgumentError("sea_loan_load must be ≥ 0"))
        new(μ, σ, Δt, T, ρ, xA0, xB0, kmin, a_trades, r0, nv, δ, w_out, jump_rate, recovery,
            b_outside, solo_ventures, b_ride, sea_loan_load)
    end
end

Params(μ, σ, Δt, T, ρ; kw...) = Params(; μ, σ, Δt, T, ρ, kw...)

"Probability that a venture is lost in one period."
jump_prob(p::Params) = -expm1(-p.jump_rate * p.Δt)

"""
Factor applied to a venture for a possible total loss in one period: `recovery` if
it is lost, 1 otherwise. Draws from the generator only if `jump_rate > 0`.
"""
jump(rng::AbstractRNG, p::Params) =
    p.jump_rate > 0 && rand(rng) < jump_prob(p) ? p.recovery : 1.0

"Growth factor of one venture over one period (exact GBM step, then a possible total loss)."
function venture(rng::AbstractRNG, p::Params)
    g = exp((p.μ - p.σ^2 / 2) * p.Δt + p.σ * sqrt(p.Δt) * randn(rng))
    return g * jump(rng, p)
end

"Growth factor of one venture managed by B, with his skill premium δ."
function ventureB(rng::AbstractRNG, p::Params)
    g = exp((p.μ + p.δ - p.σ^2 / 2) * p.Δt + p.σ * sqrt(p.Δt) * randn(rng))
    return g * jump(rng, p)
end

"""
One venture managed by B, as its diffusion step and whether it was lost. The draws
are those of `ventureB`, in the same order.
"""
function ventureB_parts(rng::AbstractRNG, p::Params)
    g = exp((p.μ + p.δ - p.σ^2 / 2) * p.Δt + p.σ * sqrt(p.Δt) * randn(rng))
    lost = p.jump_rate > 0 && rand(rng) < jump_prob(p)
    return g, lost
end

"""
`pooled`, also returning the first venture's diffusion step and whether it was lost
(the ship B's own goods ride on under `:same_ship` and `:sea_loan`). The draws are
those of `pooled`, in the same order.
"""
function pooled_parts(rng::AbstractRNG, p::Params)
    g1, lost1 = ventureB_parts(rng, p)
    s = g1 * (lost1 ? p.recovery : 1.0)
    for _ in 2:p.nv
        s += ventureB(rng, p)
    end
    return s / p.nv, g1, lost1
end

"Premium of the sea loan per unit borrowed: `sea_loan_load` times the fair premium."
sea_premium(p::Params) = (q = jump_prob(p); p.sea_loan_load * q * (1 - p.recovery) / (1 - q))

"Growth factor of a partnership's capital, managed by B, spread equally over nv ventures."
function pooled(rng::AbstractRNG, p::Params)
    s = 0.0
    for _ in 1:p.nv
        s += ventureB(rng, p)
    end
    return s / p.nv
end

"Capital sitting idle for one period, in the safe store."
idle(x, p::Params) = x * exp(p.r0 * p.Δt)

"Number of ventures a trader with wealth x ≥ kmin runs alone (see `solo_ventures`)."
solo_n(x, p::Params) = p.solo_ventures === :one ? 1 :
                       p.kmin > 0 ? min(floor(Int, x / p.kmin), p.nv) : p.nv

"""
Wealth x run alone for one period over `solo_n` ventures drawn with `draw`. With one
venture this is `x * draw(rng, p)`, the same draws as before `solo_ventures` existed.
"""
function solo(x, rng::AbstractRNG, p::Params, draw)
    n = solo_n(x, p)
    n == 1 && return x * draw(rng, p)
    s = 0.0
    for _ in 1:n
        s += draw(rng, p)
    end
    return x * s / n
end

"Wealth x run alone for one period: ventures if x ≥ kmin, otherwise idle."
alone(x, rng::AbstractRNG, p::Params) = x ≥ p.kmin ? solo(x, rng, p, venture) : idle(x, p)

"A's capital outside the partnership: alone if A can trade, otherwise idle."
aloneA(x, rng::AbstractRNG, p::Params) = p.a_trades ? alone(x, rng, p) : idle(x, p)

"""
B outside a partnership for one period: a venture of his own, with his skill premium,
if his capital reaches kmin; otherwise his capital sits idle and he earns the wage.
"""
aloneB(x, rng::AbstractRNG, p::Params) =
    x ≥ p.kmin ? solo(x, rng, p, ventureB) : idle(x, p) + p.w_out * p.Δt

"Ruin floors of the two roles."
floorA(p::Params) = p.ρ * p.xA0
floorB(p::Params) = p.ρ * p.xB0

settle(::Solo, xA, xB, rng, p) = (aloneA(xA, rng, p), aloneB(xB, rng, p))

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

function settle(s::MaritimeLoan, xA, xB, rng, p)
    loan = min(xA, s.λ * xB)
    ℓ    = loan / p.nv                       # the sum sent on each ship
    got, net = 0.0, 0.0                      # what A is due; B's surplus or shortfall
    for _ in 1:p.nv
        g, lost = ventureB_parts(rng, p)
        if lost
            got += ℓ * g * p.recovery
        else
            got += ℓ * (1 + s.π)
            net += ℓ * (g - (1 + s.π))
        end
    end
    own′ = aloneA(xA - loan, rng, p)
    xB′  = idle(xB, p) + net
    return xB′ ≥ 0 ? (own′ + got, xB′) : (own′ + got + xB′, 0.0)
end

# --- the general contract ---------------------------------------------------------

"""
    Contract(; b_commits, gain_rule, φB, loss_rule, sL, liability, wage, term)

One contract between a capital-holder A and a working partner B, described by the
terms the doctrines regulate. A commits all his wealth; B commits a fraction
`b_commits` of his (0: labour only) and keeps the rest outside, running alone.
B's capital share is cB = B's committed capital / the partnership's capital.

- `gain_rule`: `:prorata` (B takes cB of a net gain) or `:fixed` (B takes φB).
- `loss_rule`: B's share of a net loss: `:prorata` (cB, loss follows capital),
  `:fixed` (sL), or `:as_gain` (the same share as of a gain).
- `liability`: what B's share of a loss can reach: `:stake` (his committed capital;
  any excess falls on A) or `:estate` (his whole wealth, outside capital included).
- `wage`: paid by A to B at settlement, per period, as a fraction of A's capital.
- `term`: periods per contract. The capital stays invested for the whole term and
  is divided only at its end, on the net result: losses within a term are made
  good out of later gains before anything counts as profit.

Pool, ProfitShare and Leonine are special cases (tested in test/equivalences.jl).
"""
struct Contract <: SharingRule
    b_commits::Float64
    gain_rule::Symbol
    φB::Float64
    loss_rule::Symbol
    sL::Float64
    liability::Symbol
    wage::Float64
    term::Int
    function Contract(b_commits, gain_rule, φB, loss_rule, sL, liability, wage, term)
        0 ≤ b_commits ≤ 1 || throw(ArgumentError("b_commits must lie in [0, 1]"))
        gain_rule in (:prorata, :fixed) || throw(ArgumentError("gain_rule: :prorata or :fixed"))
        loss_rule in (:prorata, :fixed, :as_gain) || throw(ArgumentError("loss_rule: :prorata, :fixed or :as_gain"))
        liability in (:stake, :estate) || throw(ArgumentError("liability: :stake or :estate"))
        0 ≤ φB ≤ 1 && 0 ≤ sL ≤ 1 || throw(ArgumentError("φB and sL must lie in [0, 1]"))
        wage ≥ 0 && term ≥ 1 || throw(ArgumentError("wage ≥ 0 and term ≥ 1 required"))
        new(b_commits, gain_rule, φB, loss_rule, sL, liability, wage, term)
    end
end

Contract(; b_commits = 1.0, gain_rule = :prorata, φB = 0.0, loss_rule = :prorata, sL = 0.0,
           liability = :stake, wage = 0.0, term = 1) =
    Contract(b_commits, gain_rule, φB, loss_rule, sL, liability, wage, term)

label(c::Contract) = @sprintf("contract cB*=%g gain=%s%s loss=%s%s %s w=%g t=%d",
    c.b_commits, c.gain_rule, c.gain_rule === :fixed ? @sprintf("(%g)", c.φB) : "",
    c.loss_rule, c.loss_rule === :fixed ? @sprintf("(%g)", c.sL) : "", c.liability, c.wage, c.term)

"Periods one settlement covers: one for every rule except a Contract with a longer term."
periods(::SharingRule) = 1
periods(c::Contract) = c.term

"B's share of a net gain and of a net loss, given his capital share cB."
gain_share(c::Contract, cB) = c.gain_rule === :prorata ? cB : c.φB
loss_share(c::Contract, cB) = c.loss_rule === :prorata ? cB :
                              c.loss_rule === :as_gain ? gain_share(c, cB) : c.sL

function settle(c::Contract, xA, xB, rng, p)
    KA, KB = xA, c.b_commits * xB
    out    = xB - KB                       # B's wealth outside the partnership
    K      = KA + KB
    P      = K
    for _ in 1:c.term
        if p.b_outside === :same_ship || p.b_outside === :sea_loan
            f, g1, lost1 = pooled_parts(rng, p)
            P *= f
            if out > 0
                ride = p.b_ride * out
                if p.b_outside === :same_ship
                    out = idle(out - ride, p) + ride * g1 * (lost1 ? p.recovery : 1.0)
                else                        # sea loan: his own wealth stays at home
                    out = idle(out, p) + (lost1 ? 0.0 : ride * (g1 - 1 - sea_premium(p)))
                end
            end
        else
            P *= pooled(rng, p)
            out > 0 && (out = p.b_outside === :trades ? alone(out, rng, p) : idle(out, p))
        end
    end
    cB = KB / K
    G  = P - K
    if G ≥ 0
        b = KB + gain_share(c, cB) * G
        a = P - b
    else
        L     = -G
        cap   = c.liability === :stake ? KB : KB + out
        lossB = min(loss_share(c, cB) * L, cap)
        if lossB ≤ KB
            b = KB - lossB                  # computed directly, not as P - a, so that
            a = KA - (L - lossB)            # a B who loses his whole stake holds exactly 0
            if a < 0                        # A cannot lose more than he put in: the
                b += a                      # excess comes out of B's stake
                a = 0.0
            end
        else                                # B's share reaches beyond his stake:
            a, b = P, 0.0                   # the pool goes to A, and B pays the
            t = lossB - KB                  # rest out of his outside wealth
            out -= t
            a += t
        end
    end
    w = min(c.wage * KA * c.term, a)
    return (a - w, b + w + out)
end

"Time-average growth rate from x0 to x over T; ruined histories floored, so medians stay finite."
growth(x, x0, p) = log(max(x / x0, 1e-6)) / p.T
growth(x, p) = growth(x, 1.0, p)
