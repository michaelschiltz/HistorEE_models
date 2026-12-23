# A second start for the ruined traveller, and an investor with several men.
#
# The analysis specified in predictions/2026-12-23-second-start.md, committed and pushed
# in 8a67af3 (ai's forecast row) and 1fa7a74 (MS's) before this script was written. It runs
# what that file specifies and nothing it does not.
#
# One investor and n men under the Genoese societas (src/second_start.jl). A man who is
# wiped out is dropped, lent his share again, or carries for a quarter of the profit.
#
# Each life has a generator of its own, seeded by its number, so that the three cases meet
# the same luck. All jobs run over threads (julia -t N).
#
# Writes reference/second_start.csv.

include(joinpath(@__DIR__, "..", "src", "sharing_core.jl"))
include(joinpath(@__DIR__, "..", "src", "second_start.jl"))

const M        = 10_000
const SEED     = 20261223
const CASES    = (:dropped, :loan, :quarter)
const MEN      = ((1, 1), (2, 1), (2, 2), (5, 1), (5, 2), (10, 1), (10, 2))    # men, men per ship
const SIZES    = (2.0, 3.0, 7.0)
const HAZARDS  = (0.01, 0.03, 0.05)
const SAVED    = (0.0, 0.5)
const GROWTHS  = (0.05, 0.10)
const SIGMAS   = (0.15, 0.20, 0.30)
const LIVINGS  = (0.5, 0.0)
const VOYAGES  = 25
const LATER    = 10                 # voyages after which a man's recovery is judged

"Drift at which expected yearly growth after wrecks is `g`."
drift(g, λ, r) = g - log1p(-(1 - exp(-λ)) * (1 - r))

params(j) = Params(drift(j.growth, j.lambda, j.saved), j.sigma, 1.0, float(VOYAGES), 0.1;
                   a_trades = false, jump_rate = j.lambda, recovery = j.saved, nv = 1)

# `sum` and `mean` add decimals in an order that depends on the processor, and the last
# digit with it. Here the numbers are added one after another, so that the file is the
# same on every machine.
total(v) = foldl(+, v; init = 0.0)

"A ratio of sums over lives, with the standard error that allows for men sharing a life."
function ratio(y, x)
    X = sum(x)
    X == 0 && return (NaN, NaN)
    r = sum(y) / X
    return (r, sqrt(total((y .- r .* x) .^ 2)) / X)
end
binomial_se(p) = sqrt(p * (1 - p) / M)

function measure(j)
    h, p = House(second = j.second, n = j.n, per_ship = j.per_ship, size = j.size, living = j.living), params(j)
    half = first_share(h) / 2
    judged, back, under, through, wiped = (zeros(M) for _ in 1:5)
    W, owed, open = zeros(M), zeros(M), falses(M)
    for m in 1:M
        y = house_life(Xoshiro(SEED + m), p, h; later = LATER)
        for i in 1:h.n
            wiped[m] += y.wiped_at[i] > 0
            if !isnan(y.after[i])
                judged[m] += 1
                back[m]   += y.after[i] ≥ half
                under[m]  += y.after[i] < 0
            end
            through[m] += y.final[i] ≥ half
        end
        W[m], owed[m], open[m] = y.W, y.owed, y.open
    end
    men = fill(float(h.n), M)
    (b, se_b), (u, se_u), (e, se_e) = ratio(back, judged), ratio(under, judged), ratio(through, men)
    d, se_d = ratio(under .- back, judged)
    keeps = mean(W .≥ 1)
    return (wiped = sum(wiped) / (h.n * M), judged = Int(sum(judged)), back = b, se_back = se_b, under = u, se_under = se_u,
            under_less_back = d, se_diff = se_d, through = e, se_through = se_e,
            investor_open = mean(open), investor_keeps = keeps, se_keeps = binomial_se(keeps),
            med_W = median(W), mean_owed = total(owed) / M)
end

jobs() = [(growth = g, sigma = σ, lambda = λ, saved = r, n = n, per_ship = k, size = z, living = c, second = s)
          for g in GROWTHS for σ in SIGMAS for λ in HAZARDS for r in SAVED for (n, k) in MEN
          for z in SIZES for c in LIVINGS for s in CASES]

function main()
    J = jobs()
    out = Vector{Any}(undef, length(J))
    Threads.@threads :dynamic for i in eachindex(J)
        out[i] = measure(J[i])
    end
    rows = [(; j..., o...) for (j, o) in zip(J, out)]
    cell(second; growth = 0.05, sigma = 0.20, lambda = 0.03, saved = 0.0, n = 5, per_ship = 1, size = 2.0, living = 0.5) =
        only(filter(x -> x.second == second && x.growth == growth && x.sigma == sigma && x.lambda == lambda && x.saved == saved &&
                         x.n == n && x.per_ship == per_ship && x.size == size && x.living == living, rows))

    println("The main case: five men, one to a ship, λ 0.03, nothing saved, growth 0.05, σ 0.20, half of gains spent")
    for s in CASES
        x = cell(s)
        @printf("  %-8s wiped %.3f  back %.3f (%.3f)  under %.3f (%.3f)  through %.3f (%.3f)  investor: open %.4f  keeps %.3f (%.3f)  median %.3f  owed %.3f\n",
                s, x.wiped, x.back, x.se_back, x.under, x.se_under, x.through, x.se_through, x.investor_open, x.investor_keeps, x.se_keeps, x.med_W, x.mean_owed)
    end
    println("\nThe predicted cells")
    l, d = cell(:loan), cell(:dropped)
    l3, q3 = cell(:loan; size = 3.0), cell(:quarter; size = 3.0)
    @printf("  Q1  back on his feet %.4f (%.4f) against 0.25\n", l.back, l.se_back)
    @printf("  Q2  under water %.4f, back %.4f; difference %.4f (%.4f)\n", l.under, l.back, l.under_less_back, l.se_diff)
    @printf("  Q3  size 3: a quarter %.4f (%.4f), loan %.4f (%.4f)\n", q3.back, q3.se_back, l3.back, l3.se_back)
    @printf("  Q4  the lending investor keeps his fortune %.4f (%.4f) against 0.5\n", l.investor_keeps, l.se_keeps)
    @printf("  Q5  median money: lending %.4f, new men %.4f; ratio %.4f against 0.8\n", l.med_W, d.med_W, l.med_W / d.med_W)
    @printf("  Q6  through %.4f (%.4f) against 0.5\n", l.through, l.se_through)

    outf = normpath(joinpath(@__DIR__, "..", "reference", "second_start.csv"))
    open(outf, "w") do io
        println(io, join(("M", "seed", "voyages", "later", string.(keys(first(rows)))...), ","))
        for r in rows
            println(io, join((M, SEED, VOYAGES, LATER, (v isa Float64 && isnan(v) ? "" : v for v in values(r))...), ","))
        end
    end
    println("\nwrote ", outf, " (", length(rows), " rows)")
end

if abspath(PROGRAM_FILE) == @__FILE__
    @time main()
end
