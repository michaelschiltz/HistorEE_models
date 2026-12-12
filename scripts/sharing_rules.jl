# Survival of two-partner cooperation under different sharing rules,
# for individuals, for institutions, and for communities.
# Reference model for the HistorEE widgets: a browser version must reproduce
# the summary statistics this script writes to reference/sharing_rules_reference.csv.
#
# Two partners, A (capital-rich / creditor) and B (managing / borrower), each
# starting with wealth 1. Every venture's growth factor over one accounting
# period Δt is an exact geometric-Brownian-motion step with drift μ and
# volatility σ; ventures are independent. A cooperative pool invests half in each
# of two ventures. A partner whose wealth falls below ρ is ruined. Without
# replacement, ruin is absorbing and dissolves the partnership (the survivor
# trades alone); with replacement, a fresh partner of wealth 1 takes the role.
# Standard library only.

include(joinpath(@__DIR__, "..", "src", "sharing_core.jl"))

# --- one history ----------------------------------------------------------------

"""
Simulate one history of length T. `replaceA` / `replaceB` say whether a ruined
partner in that role is replaced by a fresh one of wealth 1 (the arrangement
continues) or ruin is absorbing (the partnership dissolves and the survivor
trades alone). Returns final wealths, survival and ruin counts.
"""
function history(rule::SharingRule, rng::AbstractRNG, p::Params;
                 replaceA::Bool, replaceB::Bool)
    nsteps = round(Int, p.T / p.Δt)
    xA, xB = p.xA0, p.xB0
    aliveA, aliveB, intact = true, true, true
    ruinsA, ruinsB = 0, 0
    nsteps % periods(rule) == 0 ||
        throw(ArgumentError("T/Δt must be a whole number of contract terms"))
    t = 0
    while t < nsteps
        if intact
            xA, xB = settle(rule, xA, xB, rng, p)
            t += periods(rule)
        else
            aliveA && (xA = aloneA(xA, rng, p))
            aliveB && (xB = aloneB(xB, rng, p))
            t += 1
        end
        if aliveA && xA < floorA(p)
            ruinsA += 1
            replaceA ? (xA = p.xA0) : (aliveA = false; intact = false)
        end
        if aliveB && xB < floorB(p)
            ruinsB += 1
            replaceB ? (xB = p.xB0) : (aliveB = false; intact = false)
        end
    end
    return (xA = xA, xB = xB, aliveA = aliveA, aliveB = aliveB,
            ruinsA = ruinsA, ruinsB = ruinsB)
end


# --- individuals and institutions -----------------------------------------------

function summarise(rule::SharingRule, rng::AbstractRNG, p::Params, M::Int)
    h = [history(rule, rng, p; replaceA = false, replaceB = false) for _ in 1:M]
    r = [history(rule, rng, p; replaceA = true,  replaceB = true)  for _ in 1:M]
    per_century = 100 / p.T
    return (rule = label(rule),
            survA  = mean(x.aliveA for x in h),
            survB  = mean(x.aliveB for x in h),
            both   = mean(x.aliveA && x.aliveB for x in h),
            med_gA = median([growth(x.xA, p.xA0, p) for x in h]),
            med_gB = median([growth(x.xB, p.xB0, p) for x in h]),
            ruinsA_per_century = per_century * mean(x.ruinsA for x in r),
            ruinsB_per_century = per_century * mean(x.ruinsB for x in r),
            med_gA_institution = median([growth(x.xA, p.xA0, p) for x in r]))
end

# --- communities ----------------------------------------------------------------

"""
A community of K partnerships, scored by what happens to its members.

`strangers = false` ("brother"): both partners are members. Nobody is replaced, so
every ruin is a member lost; survivors whose partner is ruined trade alone.

`strangers = true` ("stranger"): only the A side are members. B partners come from
outside and are replaced when ruined; their ruin costs the community nothing.

Three scores per community: the share of members alive at T, the median member's
growth rate, and the growth rate of the community's total wealth. The last is an
average over members, and so behaves like an ensemble average: it is carried by
the luckiest members and can rise while most members are ruined.
"""
function community(rule::SharingRule, rng::AbstractRNG, p::Params, K::Int; strangers::Bool)
    g = Float64[]
    wealth, alive, outsiders = 0.0, 0, 0
    for _ in 1:K
        h = history(rule, rng, p; replaceA = false, replaceB = strangers)
        push!(g, growth(h.xA, p.xA0, p)); wealth += h.xA; alive += h.aliveA
        if strangers
            outsiders += h.ruinsB
        else
            push!(g, growth(h.xB, p.xB0, p)); wealth += h.xB; alive += h.aliveB
        end
    end
    n = length(g)
    return (alive = alive / n, med_g = median(g), g_total = growth(wealth / n, strangers ? p.xA0 : (p.xA0 + p.xB0) / 2, p),
            outsiders = outsiders / K)
end

function summarise_communities(rule::SharingRule, rng::AbstractRNG, p::Params, K::Int, C::Int)
    per_century = 100 / p.T
    b = [community(rule, rng, p, K; strangers = false) for _ in 1:C]
    s = [community(rule, rng, p, K; strangers = true)  for _ in 1:C]
    return (rule = label(rule),
            brother_alive   = mean(x.alive for x in b),
            brother_med_g   = median([x.med_g for x in b]),
            brother_g_total = median([x.g_total for x in b]),
            stranger_alive   = mean(x.alive for x in s),
            stranger_med_g   = median([x.med_g for x in s]),
            stranger_g_total = median([x.g_total for x in s]),
            outsiders_ruined_per_member_century = per_century * mean(x.outsiders for x in s))
end

# --- output ---------------------------------------------------------------------

function write_csv(path, rows, p, extra)
    open(path, "w") do io
        cols = keys(first(rows))
        println(io, join(("mu", "sigma", "dt", "T", "rho", keys(extra)..., cols...), ","))
        for s in rows
            vals = (p.μ, p.σ, p.Δt, p.T, p.ρ, values(extra)...,
                    (v isa AbstractString ? "\"$v\"" : v for v in values(s))...)
            println(io, join(vals, ","))
        end
    end
end

function main()
    p     = Params(0.05, 0.3, 1.0, 100.0, 0.1)   # μ, σ, Δt (annual accounts), T, ruin floor ρ
    M     = 10_000                               # histories per rule
    K, C  = 20, 1_000                            # partnerships per community, communities per rule
    rules = (Solo(), Pool(), ProfitShare(0.75), ProfitShare(0.9), Leonine(),
             Debt(0.02, 1.0), Debt(0.04, 1.0), Debt(0.02, 3.0),
             SeaLoan(0.10, 1.0), SeaLoan(0.20, 1.0))
    rng   = Xoshiro(20261212)

    @printf("μ = %g, σ = %g, Δt = %g, T = %g, ruin below ρ = %g, M = %d, K = %d, C = %d\n",
            p.μ, p.σ, p.Δt, p.T, p.ρ, M, K, C)
    @printf("analytic time-average growth: solo %.4f, two-venture pool ≈ %.4f; ensemble rate μ = %g\n\n",
            p.μ - p.σ^2 / 2, p.μ - p.σ^2 / 4, p.μ)

    rows = [summarise(rule, rng, p, M) for rule in rules]
    comm = [summarise_communities(rule, rng, p, K, C) for rule in rules]

    println("Individuals (ruin absorbing, partnership dissolves at first ruin)")
    @printf("%-30s %7s %7s %7s %8s %8s\n", "rule", "surv A", "surv B", "both", "med gA", "med gB")
    for s in rows
        @printf("%-30s %7.3f %7.3f %7.3f %8.4f %8.4f\n",
                s.rule, s.survA, s.survB, s.both, s.med_gA, s.med_gB)
    end

    println("\nInstitution (ruined partners replaced; ruins per century)")
    @printf("%-30s %9s %9s %10s\n", "rule", "A ruins", "B ruins", "med gA")
    for s in rows
        @printf("%-30s %9.2f %9.2f %10.4f\n",
                s.rule, s.ruinsA_per_century, s.ruinsB_per_century, s.med_gA_institution)
    end

    println("\nCommunities of $K partnerships: 'brother' = both partners members, nobody replaced;")
    println("'stranger' = only A members, outside B partners replaced when ruined")
    @printf("%-30s | %7s %8s %8s | %7s %8s %8s %9s\n", "rule",
            "alive", "med g", "total g", "alive", "med g", "total g", "outsiders")
    @printf("%-30s | %-25s | %-35s\n", "", "brother", "stranger")
    for s in comm
        @printf("%-30s | %7.3f %8.4f %8.4f | %7.3f %8.4f %8.4f %9.2f\n", s.rule,
                s.brother_alive, s.brother_med_g, s.brother_g_total,
                s.stranger_alive, s.stranger_med_g, s.stranger_g_total,
                s.outsiders_ruined_per_member_century)
    end

    dir = normpath(joinpath(@__DIR__, "..", "reference"))
    write_csv(joinpath(dir, "sharing_rules_reference.csv"), rows, p, (M = M,))
    write_csv(joinpath(dir, "sharing_rules_communities.csv"), comm, p, (K = K, C = C))
    println("\nwrote sharing_rules_reference.csv and sharing_rules_communities.csv in ", dir)
end

if abspath(PROGRAM_FILE) == @__FILE__
    @time main()
end
