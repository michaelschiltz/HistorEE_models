# Comparing stated accounts on the same deeds. The method is fixed in
# predictions/METHOD-comparing-accounts.md; this file is its arithmetic.
# Standard library only.
#
# An account says how likely a clause is in each kind of deed (each cell: sea or
# land, a form, a notary). It does so by sorting the cells into groups that share one
# rate, and by giving each rate either a value (`Rate`) or a range of belief (`Belief`,
# a beta distribution). The account's score on the coded deeds is the probability it
# gave them before they were read. The ratio of two accounts' scores is K (Jeffreys 1961,
# ch. V and App. B): how many times better one account foretold the deeds than the other.

using Random

"A rate stated as a single value, strictly between 0 and 1."
struct Rate
    p::Float64
    Rate(p) = 0 < p < 1 ? new(p) :
        throw(ArgumentError("a rate must lie strictly between 0 and 1: 0 or 1 lets one deed refute the account"))
end

"A rate believed to lie around a/(a+b), as firmly as if a+b deeds had been seen: beta(a, b)."
struct Belief
    a::Float64
    b::Float64
    Belief(a, b) = a > 0 && b > 0 ? new(a, b) : throw(ArgumentError("a and b must be positive"))
end

"Belief with a stated mean and the number of deeds it is worth."
belief(mean, worth) = Belief(mean * worth, (1 - mean) * worth)

"""
    Account(name, groups)

`groups` pairs a list of cells with the rate they share, for example
`[[:sea] => belief(0.02, 20), [:land] => belief(0.25, 20)]`, or, for an account in
which terrain makes no difference, `[[:sea, :land] => belief(0.05, 20)]`.
"""
struct Account
    name::String
    groups::Vector{Pair{Vector{Symbol}, Union{Rate, Belief}}}
    function Account(name, groups)
        cells = reduce(vcat, first.(groups))
        allunique(cells) || throw(ArgumentError("$name: a cell appears in two groups"))
        new(name, groups)
    end
end

cells(a::Account) = sort(reduce(vcat, first.(a.groups)))

"Counts: for each cell, the deeds with the clause (k) out of the deeds read (n)."
const Counts = Dict{Symbol, @NamedTuple{k::Int, n::Int}}

# log-probability of one particular sequence with k successes in n. The number of orders
# is the same under every account, so it cancels in K and is left out. For a belief the
# beta integral is written as a product, which needs no gamma function.
logprob(r::Rate, k, n) = k * log(r.p) + (n - k) * log1p(-r.p)
logprob(r::Belief, k, n) = sum(log(r.a + i) for i in 0:k-1; init = 0.0) +
                           sum(log(r.b + j) for j in 0:n-k-1; init = 0.0) -
                           sum(log(r.a + r.b + m) for m in 0:n-1; init = 0.0)

"Log-probability the account gave to the counts."
function logscore(acc::Account, d::Counts)
    Set(cells(acc)) == Set(keys(d)) ||
        throw(ArgumentError("$(acc.name) speaks of $(cells(acc)), the counts of $(sort(collect(keys(d))))"))
    all(0 ≤ c.k ≤ c.n for c in values(d)) || throw(ArgumentError("a count exceeds its total"))
    return sum(logprob(r, sum(d[c].k for c in cs), sum(d[c].n for c in cs)) for (cs, r) in acc.groups)
end

"How many times more probable account a made the counts than account b did."
K(a::Account, b::Account, d::Counts) = exp(logscore(a, d) - logscore(b, d))

"Odds after the deeds, given the odds before: Bayes' theorem in its odds form."
update(odds, k) = odds * k

"Jeffreys's grades (1961, 432) for K or its inverse, whichever is above 1."
function grade(k)
    x = max(k, 1 / k)
    return x < sqrt(10) ? "bare mention" : x < 10 ? "substantial" :
           x < 10^1.5 ? "strong" : x < 100 ? "very strong" : "decisive"
end

draw(rng, r::Rate) = r.p
"Beta variate, from two gamma variates (Marsaglia and Tsang 2000)."
function draw(rng, r::Belief)
    x, y = gammavariate(rng, r.a), gammavariate(rng, r.b)
    return x / (x + y)
end
function gammavariate(rng, a)
    a < 1 && return gammavariate(rng, a + 1) * rand(rng)^(1 / a)
    d = a - 1 / 3; c = 1 / sqrt(9d)
    while true
        z = randn(rng); v = (1 + c * z)^3
        v > 0 && log(rand(rng)) < z^2 / 2 + d - d * v + d * log(v) && return d * v
    end
end

"Counts that an account would lead us to expect, for n deeds per cell."
function simulate(rng, acc::Account, n::Dict{Symbol, Int})
    d = Counts()
    for (cs, r) in acc.groups
        p = draw(rng, r)
        for c in cs
            d[c] = (k = count(_ -> rand(rng) < p, 1:n[c]), n = n[c])
        end
    end
    return d
end

"The open account: every rate equally likely in every cell. A yardstick, not a claim."
open_account(cs) = Account("open", [[c] => Belief(1, 1) for c in cs])

"The same account with every belief held f times as firmly. Stated rates do not change."
firmer(r::Rate, f) = r
firmer(r::Belief, f) = Belief(f * r.a, f * r.b)
firmer(a::Account, f) = Account(a.name, [cs => firmer(r, f) for (cs, r) in a.groups])

"How firmly the beliefs are held in the three versions of a test, relative to the stated one."
const FIRMNESS = (1 / 4, 1, 4)

"""
    verdict(a, b, d; threshold = 10)

What the counts `d` decide between a and b under the rules of the method:

1. K must favour the same account by the threshold in all three versions of `FIRMNESS`.
2. That account must also beat the open account (K above 1) with its beliefs as stated.

Returns `favours` (`:a`, `:b` or `:none`), `K` in the three versions, `K_open` for each
account as stated, and `backed`: whether the favoured account beats the open account by
the threshold as well. If it does not, it is only the better of the two.
"""
function verdict(a::Account, b::Account, d::Counts; threshold = 10)
    ks   = Tuple(K(firmer(a, f), firmer(b, f), d) for f in FIRMNESS)
    o    = open_account(cells(a))
    K_open = (a = K(a, o, d), b = K(b, o, d))
    favours = all(≥(threshold), ks) && K_open.a > 1 ? :a :
              all(≤(1 / threshold), ks) && K_open.b > 1 ? :b : :none
    backed  = favours !== :none && K_open[favours] ≥ threshold
    return (; favours, K = ks, K_open, backed)
end

"""
    voyages(deeds)

Count the contracts of one traveller on one voyage as one choice. Each deed is a named
tuple `(; traveller, voyage, cell, clause)`, where `clause` says whether the deed has the
clause under test. Deeds that agree in the first three count once.

Returns `counts`, the voyages whose deeds all answer alike, and `mixed`, the number in
each cell whose deeds differ, such as a voyage with a loan and a share on the same ship.
"""
function voyages(deeds)
    answers = Dict{Tuple{Any, Any, Symbol}, Set{Bool}}()
    for d in deeds
        push!(get!(Set{Bool}, answers, (d.traveller, d.voyage, d.cell)), d.clause)
    end
    of(c) = [a for (key, a) in answers if key[3] == c]
    cs = unique(d.cell for d in deeds)
    counts = Counts(c => (k = count(==(Set(true)), of(c)), n = count(a -> length(a) == 1, of(c))) for c in cs)
    mixed = Dict(c => count(a -> length(a) == 2, of(c)) for c in cs)
    return (; counts, mixed)
end

"The counts with every mixed voyage read as having the clause, or as not having it."
read_mixed(d::Counts, mixed, has::Bool) =
    Counts(c => (k = x.k + has * get(mixed, c, 0), n = x.n + get(mixed, c, 0)) for (c, x) in d)

"""
    verdict(a, b, d, mixed; threshold = 10)

The verdict when some voyages are mixed. It stands only if it is the same whether all of
them are read as having the clause or as not having it. Both readings are returned.
"""
function verdict(a::Account, b::Account, d::Counts, mixed::AbstractDict; threshold = 10)
    having  = verdict(a, b, read_mixed(d, mixed, true); threshold)
    lacking = verdict(a, b, read_mixed(d, mixed, false); threshold)
    same = having.favours == lacking.favours
    return (; favours = same ? having.favours : :none,
              backed = same && having.backed && lacking.backed, having, lacking)
end

"""
    design(a, b, n; threshold = 10, M = 10_000, seed = 1)

Before any deed is read: how often a corpus of `n` deeds per cell would settle the matter
under every rule of `verdict`. At sea, `n` counts voyages, not contracts (see `voyages`).
Returns, for deeds drawn as a says and then as b says, the share of corpora decided for
the true account (`right`), for the other (`wrong`), or not at all (`undecided`).
"""
function design(a::Account, b::Account, n; threshold = 10, M = 10_000, seed = 1)
    rng = Xoshiro(seed)
    function shares(truth, rival)
        vs = [verdict(truth, rival, simulate(rng, truth, n); threshold).favours for _ in 1:M]
        right, wrong = count(==(:a), vs) / M, count(==(:b), vs) / M
        return (; right, wrong, undecided = 1 - right - wrong)
    end
    return (; if_a = shares(a, b), if_b = shares(b, a))
end
