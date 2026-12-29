# A rare disaster that strikes every ship in one place at once, and an investor who
# spreads his money over several ships. Included after sharing_core.jl; it changes nothing
# there. Standard library only.

"The most places an investor can divide his ships over."
const MAXPLACES = 3

"""
How an investor's money is exposed for one year.

- `n`: ships, an equal part of the money at sea on each.
- `places`: the ships are divided equally over so many places. Each place has disasters
  of its own.
- `own`: the chance in a year that a ship is lost by itself.
- `shared`: the chance in a year that a disaster strikes a place.
- `reach`: the chance that a ship in a stricken place is lost to it. At 1 it takes all.
- `home`: the part of his money that he keeps at home, set anew each year.

A lost ship brings nothing back.
"""
struct Exposure
    n::Int
    places::Int
    own::Float64
    shared::Float64
    reach::Float64
    home::Float64
    function Exposure(n, places, own, shared, reach, home)
        1 ≤ places ≤ MAXPLACES && n ≥ 1 && n % places == 0 ||
            throw(ArgumentError("the ships must divide equally over 1 to $MAXPLACES places"))
        all(q -> 0 ≤ q ≤ 1, (own, shared, reach, home)) || throw(ArgumentError("chances and shares must lie in [0, 1]"))
        new(n, places, own, shared, reach, home)
    end
end

"The chance in a year that a given ship is lost, by itself or in a disaster."
loss_chance(e::Exposure) = 1 - (1 - e.own) * (1 - e.shared * e.reach)

"""
    exposure(P, s; n = 6, places = 1, reach = 1.0, home = 0.0)

Every ship is lost with chance `P` a year, and the part `s` of that chance comes from the
shared disaster. Changing `s`, `reach` or `places` leaves a ship's own danger as it was,
so that only the way in which losses fall together differs.
"""
function exposure(P, s; n = 6, places = 1, reach = 1.0, home = 0.0)
    0 < reach || throw(ArgumentError("reach must be > 0"))
    c = s * P / reach
    return Exposure(n, places, 1 - (1 - P) / (1 - s * P), c, reach, home)
end

"""
The same ships in convoy: the chance `P` of losing a ship falls to `cut * P`, and whatever
is still lost is lost all together.
"""
convoy(P, cut; n = 6, home = 0.0) = Exposure(n, 1, 0.0, cut * P, 1.0, home)

"""
What the investor gets back for a pound at sea that has become `f`: three quarters of the
profit, and the whole of any loss. These are the terms of the commenda in Scriba and of
the three-to-one comanda of Barcelona. In a societas with twice the traveller's share and
profit halved, a pound of the investor's fares the same.
"""
investor_part(f) = f < 1 ? f : 1 + 0.75 * (f - 1)

"""
One year at sea: what a pound spread over the ships comes back as. `μ` and `σ` are those
of a ship that is not lost. The draws are the same in number and order for every exposure
with the same `n`, so that all cases meet the same luck as far as they can.
"""
function year_at_sea(rng::AbstractRNG, μ, σ, e::Exposure)
    struck = ntuple(_ -> rand(rng), MAXPLACES)
    per = e.n ÷ e.places
    s = 0.0
    for i in 1:e.n
        f = exp(μ - σ^2 / 2 + σ * randn(rng))
        u, v = rand(rng), rand(rng)
        lost = u < e.own || (struck[cld(i, per)] < e.shared && v < e.reach)
        lost || (s += investor_part(f))
    end
    return s / e.n
end

"What the investor's money is multiplied by in one year, the part at home standing still."
year_factor(rng, μ, σ, e) = e.home + (1 - e.home) * year_at_sea(rng, μ, σ, e)

"""
One life of `years` years from a fortune of 1. Below `ρ` he is out of business and keeps
what is left. Returns his final money and whether he is still in business.
"""
function investor_life(rng::AbstractRNG, μ, σ, e::Exposure; years::Int = 25, ρ = 0.1)
    W = 1.0
    for _ in 1:years
        W *= year_factor(rng, μ, σ, e)
        W < ρ && return (W = W, open = false)
    end
    return (W = W, open = true)
end

"""
The yearly rate at which a fortune grows over one very long life with no floor, for each
share kept at home in `homes`, all of them meeting the same luck. A share of 0 gives -Inf
once every ship is lost in one year.
"""
function long_run_growth(rng::AbstractRNG, μ, σ, e::Exposure, homes; years::Int)
    g = zeros(length(homes))
    for _ in 1:years
        r = year_at_sea(rng, μ, σ, e)
        for (i, h) in enumerate(homes)
            g[i] += log(h + (1 - h) * r)
        end
    end
    return g ./ years
end
