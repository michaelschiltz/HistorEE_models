# One investor with several travellers, and a second start for a traveller who has lost
# his goods. Included after sharing_core.jl, whose `Params` and draws it uses; it changes
# nothing there. Standard library only.
#
# The terms are those of the societas in Il cartolare di Giovanni Scriba (Genoa, 1155-64),
# ed. Chiaudano and Moresco 1935, cited by deed number.

"""
The house of one investor and the men who travel for him.

- `second`: what happens to a man who is wiped out (his own money below `ρ` times his
  first share) while the investor is in business.
  - `:dropped`: he is out for good; a new man with a first share of his own takes his place.
  - `:loan`: the investor lends him his share again, at no interest. The debt survives a
    wreck and is paid out of his gains, for as long as it takes (Guglielmo Vento, 1160:
    DCCXIX-DCCXXI. That the money borrowed was the share put in is an inference).
  - `:quarter`: he carries the investor's money for a quarter of the profit, his savings
    staying at home, until he owns his first share again (Ansaldo Baialardo began so in 1156).
- `n`: travellers at a time. The investor's money is divided equally among them before
  each voyage.
- `per_ship`: travellers to a ship. Men on one ship share its wreck and its market.
- `size`: the investor's money for one man over that man's first share, at the start.
- `living`: the share of his gain that a traveller spends. Fitted, not recorded: at 0.5
  the growth of a stake agrees with that of 21 travellers followed in Scriba.

The investor starts with 1; a man's first share is 1 / (size · n).
"""
struct House
    second::Symbol
    n::Int
    per_ship::Int
    size::Float64
    living::Float64
    function House(second, n, per_ship, size, living)
        second in (:dropped, :loan, :quarter) || throw(ArgumentError("second: :dropped, :loan or :quarter"))
        n ≥ 1 && per_ship ≥ 1 || throw(ArgumentError("n and per_ship must be ≥ 1"))
        size > 0 || throw(ArgumentError("size must be > 0"))
        0 ≤ living ≤ 1 || throw(ArgumentError("living must lie in [0, 1]"))
        new(second, n, per_ship, size, living)
    end
end
House(; second = :dropped, n = 5, per_ship = 1, size = 2.0, living = 0.5) = House(second, n, per_ship, size, living)

first_share(h::House) = 1 / (h.size * h.n)

"""
    societas(B, x, f)

One voyage of the societas. `B`: the investor's money for this man; `x`: the man's own;
`f`: what a pound at sea has become. The investor puts in twice the man's share and
profit is halved. What the investor sends beyond that goes at a quarter, and the quarter
is profit of the partnership (CLXXXI, DCCXXI). What the man has beyond his third travels
on his own account. Each bears the loss on his own money. Returns both men's money.
"""
function societas(B, x, f)
    f < 1 && return (B * f, x * f)
    I = min(B, 2x)
    E, e = B - I, x - I / 2
    G = 1.5I * (f - 1) + E * (f - 1) / 4
    return (B + 0.75E * (f - 1) + G / 2, x + e * (f - 1) + G / 2)
end

"One voyage for a quarter of the profit: the investor bears every loss, the man's savings stay at home."
at_a_quarter(B, x, f) = f < 1 ? (B * f, x) : (B + 0.75B * (f - 1), x + 0.25B * (f - 1))

"The state of a house between two voyages."
mutable struct Books
    W::Float64                 # the investor's money
    open::Bool                 # false once he is ruined; his men then trade alone
    x::Vector{Float64}         # each man's own money
    D::Vector{Float64}         # what each man owes the investor
    serving::BitVector         # carrying for a quarter
    out::BitVector             # out of trade
    first::BitVector           # still the man who held this place at the start
end
Books(h::House) = Books(1.0, true, fill(first_share(h), h.n), zeros(h.n), falses(h.n), falses(h.n), trues(h.n))

"""
One voyage for the whole house. The draws are one venture per ship, whatever has become
of the men, so that every kind of second start meets the same luck. Returns what was
spent and what new men brought and dropped men took away, so that the money can be
accounted for, and the list of the men wiped out.
"""
function voyage!(b::Books, rng::AbstractRNG, p::Params, h::House)
    B  = b.open ? b.W / h.n : 0.0
    W′ = b.open ? 0.0 : b.W
    spent = brought = taken = 0.0
    wiped = Int[]
    f, ship = 1.0, 0
    for i in 1:h.n
        s = cld(i, h.per_ship)
        if s != ship
            g, lost = ventureB_parts(rng, p)
            f, ship = lost ? g * p.recovery : g, s
        end
        b.out[i] && continue
        a, y = b.serving[i] ? at_a_quarter(B, b.x[i], f) : societas(B, b.x[i], f)
        gain = max(y - b.x[i], 0.0)
        c    = h.living * gain                  # he lives on part of his gain,
        pay  = min(b.D[i], gain - c)            # and the rest pays his debt first
        b.x[i] = y - c - pay; b.D[i] -= pay
        W′ += a + pay; spent += c
    end
    b.W = W′
    x0  = first_share(h)
    b.open && b.W < p.ρ * p.xA0 && (b.open = false; b.serving .= false)
    for i in 1:h.n
        b.out[i] && continue
        if b.serving[i]
            b.x[i] ≥ x0 && (b.serving[i] = false)
        elseif b.x[i] < p.ρ * x0
            push!(wiped, i)
            if !b.open
                b.out[i] = true
            elseif h.second === :dropped
                taken += b.x[i]; brought += x0
                b.x[i] = x0; b.first[i] = false
            elseif h.second === :loan           # his first share, or half the money the
                ℓ = max(min(x0, W′ / 2h.n) - b.x[i], 0.0)   # investor now has for one man
                b.W -= ℓ; b.x[i] += ℓ; b.D[i] += ℓ
            else
                b.serving[i] = true
            end
        end
    end
    return (spent = spent, brought = brought, taken = taken, wiped = wiped)
end

"What a man owns less what he owes."
net(b::Books, i) = b.x[i] - b.D[i]

"""
One life of a house: `p.T / p.Δt` voyages. Returns the investor's final money, whether he
is still in business, what is still owed to him, and for each of the first men:

- `wiped_at`: the voyage at which he was first wiped out while the investor was in
  business (0 if never);
- `after`: what he owned less what he owed `later` voyages after that, or NaN if he was
  never wiped out or the life ends sooner;
- `final`: the same at the end. A dropped man counts as owning nothing.
"""
function house_life(rng::AbstractRNG, p::Params, h::House; later::Int = 10)
    b = Books(h)
    N = round(Int, p.T / p.Δt)
    wiped_at = zeros(Int, h.n)
    after    = fill(NaN, h.n)
    for t in 1:N
        inbusiness = b.open
        m = voyage!(b, rng, p, h)
        for i in m.wiped                       # wiped out by this voyage, the investor surviving it
            wiped_at[i] == 0 && inbusiness && b.open && (wiped_at[i] = t)
        end
        for i in 1:h.n
            wiped_at[i] > 0 && t == wiped_at[i] + later && (after[i] = b.first[i] ? net(b, i) : 0.0)
        end
    end
    return (W = b.W, open = b.open, owed = sum(b.D), wiped_at = wiped_at, after = after,
            final = [b.first[i] ? net(b, i) : 0.0 for i in 1:h.n])
end
