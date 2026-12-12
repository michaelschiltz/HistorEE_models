# Communities of N members who form partnerships among themselves and, where
# outsiders are available, with strangers. Two experiments on the shared core:
#
#  1. Finite outside pool. Every member prefers a stranger as partner and deals
#     with strangers on an asymmetric rule, the member taking the advantaged role.
#     The community has Q strangers available over the whole run. A ruined
#     stranger is replaced from the pool while it lasts; once it is empty, members
#     pair with each other on equal terms (pool, pro rata). Q = 0 is a pure
#     "brother" community; Q = ∞ is the "stranger" regime of sharing_rules.jl.
#
#  2. Ostracism (Geiger's floor rules). A closed community (Q = 0) in which some
#     members are defectors: paired with a fair member, a defector imposes an
#     asymmetric rule, taking the advantaged role; two defectors, or two fair
#     members, pool on equal terms. Each period a defecting partnership is detected
#     with probability d, and the defector is expelled: out of the market for good,
#     trading alone thereafter. The question is the detection rate above which
#     defecting no longer pays.
#
# All members are simulated period by period together. Partnerships persist until
# a partner is ruined (wealth below ρ) or expelled; freed members are re-matched
# at random with other free members at the start of the next period, and an odd
# member left over trades alone for that period.

include(joinpath(@__DIR__, "..", "src", "sharing_core.jl"))

const UNLIMITED = typemax(Int) ÷ 2

"""
    simulate_community(stranger_rule, insider_rule, rng, p, N; outsiders, defectors, detect)

One history of a community of N members. `stranger_rule` governs dealings with
strangers (member in the A role); `insider_rule` is what a defector imposes on a
fair member (defector in the A role). Returns final wealths and statuses.
"""
function simulate_community(stranger_rule::SharingRule, insider_rule::SharingRule,
                            rng::AbstractRNG, p::Params, N::Int;
                            outsiders::Int = 0, defectors::Int = 0, detect::Float64 = 0.0)
    p.δ == 0 && p.w_out == 0 ||
        throw(ArgumentError("communities are made of equal members: a skill premium or outside wage for one role is not supported yet"))
    periods(stranger_rule) == 1 && periods(insider_rule) == 1 ||
        throw(ArgumentError("communities settle every period: contract terms longer than one period are not supported yet"))
    nsteps   = round(Int, p.T / p.Δt)
    x        = ones(N)
    alive    = trues(N)
    inmarket = trues(N)
    partner  = zeros(Int, N)          # 0: none; j > 0: member j; -1: a stranger
    sx       = zeros(N)               # wealth of member i's stranger partner
    defector = [i ≤ defectors for i in 1:N]
    pool     = outsiders
    strangers_ruined = 0
    free     = Int[]
    for _ in 1:nsteps
        # 1. matching: strangers first while the pool lasts, then members pairwise
        empty!(free)
        for i in 1:N
            alive[i] && inmarket[i] && partner[i] == 0 && push!(free, i)
        end
        shuffle!(rng, free)
        m = 0
        for i in free
            if pool > 0
                partner[i] = -1; sx[i] = p.xB0; pool -= 1
            else
                free[m += 1] = i      # compact the members still unmatched
            end
        end
        for k in 1:2:(m - 1)
            i, j = free[k], free[k + 1]
            partner[i] = j; partner[j] = i
        end

        # 2. settle the period's accounts
        for i in 1:N
            alive[i] || continue
            j = partner[i]
            if !inmarket[i] || j == 0
                x[i] = alone(x[i], rng, p)
            elseif j == -1
                x[i], sx[i] = settle(stranger_rule, x[i], sx[i], rng, p)
            elseif j > i
                if defector[i] && !defector[j]
                    x[i], x[j] = settle(insider_rule, x[i], x[j], rng, p)
                elseif defector[j] && !defector[i]
                    x[j], x[i] = settle(insider_rule, x[j], x[i], rng, p)
                else
                    x[i], x[j] = settle(Pool(), x[i], x[j], rng, p)
                end
            end
        end

        # 3. detection and expulsion of defectors dealing unfairly with members
        if detect > 0
            for i in 1:N
                j = partner[i]
                if j > 0 && defector[i] && !defector[j] && rand(rng) < detect
                    inmarket[i] = false
                    partner[i] = 0; partner[j] = 0
                end
            end
        end

        # 4. ruin
        for i in 1:N
            alive[i] || continue
            if partner[i] == -1 && sx[i] < floorB(p)
                strangers_ruined += 1
                partner[i] = 0
            end
            if x[i] < p.ρ
                alive[i] = false
                j = partner[i]
                j > 0 && (partner[j] = 0)
                partner[i] = 0
            end
        end
    end
    return (x = x, alive = alive, inmarket = inmarket, defector = defector,
            strangers_ruined = strangers_ruined)
end

"Aggregate C community histories: pooled member statistics."
function score(stranger_rule, insider_rule, rng, p, N, C; kw...)
    gfair, gdef = Float64[], Float64[]
    standing = fair_alive = nfair = expelled = ndef = 0
    sruined = 0
    for _ in 1:C
        h = simulate_community(stranger_rule, insider_rule, rng, p, N; kw...)
        for i in 1:N
            standing += h.alive[i] && h.inmarket[i]
            if h.defector[i]
                push!(gdef, growth(h.x[i], p)); ndef += 1; expelled += !h.inmarket[i]
            else
                push!(gfair, growth(h.x[i], p)); nfair += 1; fair_alive += h.alive[i]
            end
        end
        sruined += h.strangers_ruined
    end
    return (standing   = standing / (N * C),
            fair_alive = fair_alive / nfair,
            med_g_fair = median(gfair),
            med_g_def  = ndef == 0 ? NaN : median(gdef),
            expelled   = ndef == 0 ? NaN : expelled / ndef,
            strangers_ruined_per_member_century = 100 / p.T * sruined / (N * C))
end

qlabel(q) = q == UNLIMITED ? "∞" : string(q)

function main()
    p = Params(0.05, 0.3, 1.0, 100.0, 0.1)
    N, C = 40, 500
    rng = Xoshiro(20261212)
    @printf("μ = %g, σ = %g, Δt = %g, T = %g, ρ = %g; communities of N = %d members, C = %d histories each\n\n",
            p.μ, p.σ, p.Δt, p.T, p.ρ, N, C)

    # --- experiment 1: finite outside pool --------------------------------------
    srules = (ProfitShare(0.9), Debt(0.04, 1.0), Leonine())
    Qs     = (0, 10, 40, 160, 640, UNLIMITED)
    println("1. Finite outside pool: members deal with strangers on the rule shown while")
    println("   strangers last (Q in total over T), then pool with each other on equal terms")
    @printf("%-30s %6s %8s %9s %9s %10s\n", "stranger rule", "Q", "Q/member",
            "standing", "med g", "strangers")
    rows1 = []
    for r in srules, Q in Qs
        s = score(r, Pool(), rng, p, N, C; outsiders = Q)
        push!(rows1, (rule = label(r), Q = qlabel(Q), s...))
        @printf("%-30s %6s %8s %9.3f %9.4f %10.2f\n", label(r), qlabel(Q),
                Q == UNLIMITED ? "∞" : @sprintf("%.2f", Q / N),
                s.standing, s.med_g_fair, s.strangers_ruined_per_member_century)
    end
    println("   (strangers = strangers ruined per member per century)\n")

    # --- experiment 2: ostracism --------------------------------------------------
    D  = 10                                   # defectors among the N members
    ds = (0.0, 0.01, 0.02, 0.05, 0.1, 0.2, 0.5)
    base = score(Pool(), Pool(), rng, p, N, C)
    @printf("2. Ostracism: %d of %d members defect, imposing the rule shown on fair partners;\n", D, N)
    println("   a defecting partnership is detected with probability d per period and the")
    @printf("   defector expelled. Baseline, nobody defects: fair alive %.3f, med g %.4f\n",
            base.fair_alive, base.med_g_fair)
    @printf("%-30s %5s %11s %11s %11s %9s\n", "defector's rule", "d",
            "fair alive", "med g fair", "med g def", "expelled")
    rows2 = []
    for r in srules, d in ds
        s = score(Pool(), r, rng, p, N, C; defectors = D, detect = d)
        push!(rows2, (rule = label(r), d = d, s...))
        @printf("%-30s %5.2f %11.3f %11.4f %11.4f %9.3f\n", label(r), d,
                s.fair_alive, s.med_g_fair, s.med_g_def, s.expelled)
    end

    dir = normpath(joinpath(@__DIR__, "..", "reference"))
    for (name, rows) in (("communities_outside_pool.csv", rows1), ("communities_ostracism.csv", rows2))
        open(joinpath(dir, name), "w") do io
            println(io, join(("mu", "sigma", "dt", "T", "rho", "N", "C", string.(keys(first(rows)))...), ","))
            for s in rows
                vals = (v isa AbstractString ? "\"$v\"" : v for v in values(s))
                println(io, join((p.μ, p.σ, p.Δt, p.T, p.ρ, N, C, vals...), ","))
            end
        end
    end
    println("\nwrote communities_outside_pool.csv and communities_ostracism.csv in ", dir)
end

if abspath(PROGRAM_FILE) == @__FILE__
    @time main()
end
