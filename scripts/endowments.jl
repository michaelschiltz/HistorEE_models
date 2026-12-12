# The commenda situation: unequal endowments and a minimum capital for trading.
# B starts with little capital and cannot trade alone; A either can trade alone
# or cannot (capital without the means to trade, idle at r0). Loans may reach
# λ = 5 times B's wealth, i.e. all of A's capital at the start.
include(joinpath(@__DIR__, "sharing_rules.jl"))

function endowments_main()
    M = 10_000
    rules = (Solo(), Pool(), ProfitShare(0.75), ProfitShare(0.9), Leonine(),
             Debt(0.04, 5.0), SeaLoan(0.20, 5.0))
    scenarios = (("A can trade alone", Params(0.05, 0.3, 1.0, 100.0, 0.1; xB0 = 0.2, kmin = 0.5)),
                 ("A cannot trade, idle capital earns 0", Params(0.05, 0.3, 1.0, 100.0, 0.1; xB0 = 0.2, kmin = 0.5, a_trades = false)))
    rows = []
    for (name, p) in scenarios
        rng = Xoshiro(20261212)
        println("\n", name, ": xA0 = ", p.xA0, ", xB0 = ", p.xB0, ", kmin = ", p.kmin, ", ruin below ρ = ", p.ρ, " of own start")
        @printf("%-30s %7s %7s %8s %8s | %8s %8s\n", "rule", "surv A", "surv B", "med gA", "med gB", "B ruins", "inst gA")
        for rule in rules
            s = summarise(rule, rng, p, M)
            push!(rows, (scenario = name, s...))
            @printf("%-30s %7.3f %7.3f %8.4f %8.4f | %8.2f %8.4f\n", s.rule, s.survA, s.survB,
                    s.med_gA, s.med_gB, s.ruinsB_per_century, s.med_gA_institution)
        end
    end
    println("\n(growth rates are relative to each partner's own starting wealth;",
            " B ruins = per century with replacement; inst gA = A's growth with replacement)")
    out = normpath(joinpath(@__DIR__, "..", "reference", "endowments.csv"))
    open(out, "w") do io
        cols = keys(first(rows))
        println(io, join(("mu", "sigma", "dt", "T", "rho", "xA0", "xB0", "kmin", "a_trades", "r0", "M", string.(cols)...), ","))
        for (s, p) in zip(rows, repeat([last(sc) for sc in scenarios], inner = length(rules)))
            vals = (v isa AbstractString ? "\"$v\"" : v for v in values(s))
            println(io, join((p.μ, p.σ, p.Δt, p.T, p.ρ, p.xA0, p.xB0, p.kmin, p.a_trades, p.r0, M, vals...), ","))
        end
    end
    println("wrote ", out)
    return rows
end

if abspath(PROGRAM_FILE) == @__FILE__
    @time endowments_main()
end
