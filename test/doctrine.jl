# The doctrine loader parses every row of doctrine/regions.csv and evaluates the
# special rules as the encoded doctrines say it should. These are tests of the
# encoding, not findings: no survival is computed here.
include(joinpath(@__DIR__, "..", "scripts", "sharing_rules.jl"))
include(joinpath(@__DIR__, "..", "src", "doctrine.jl"))
using Test

regions = load_regions()
byid = Dict(r["id"] => r for r in regions)
psym = Params(0.05, 0.3, 1.0, 100.0, 0.1)
pcom = Params(0.05, 0.3, 1.0, 100.0, 0.1; xB0 = 0.2, kmin = 0.5, a_trades = false)

pool      = Contract()
profit75  = Contract(gain_rule = :fixed, φB = 0.25)
leonine   = Contract(gain_rule = :fixed, φB = 0.0, loss_rule = :fixed, sL = 1.0)
commenda  = Contract(b_commits = 0.0, gain_rule = :fixed, φB = 0.25, loss_rule = :fixed, sL = 0.0)
adsoc     = Contract(b_commits = 0.0, gain_rule = :fixed, φB = 0.25, loss_rule = :as_gain, liability = :estate)

@testset "regions.csv parses" begin
    @test length(regions) == 17
    @test all(r["kind"] in ("constraint", "default", "permission", "unmodelled") for r in regions)
    @test all(r["page_read"] in ("yes", "no", "unverified") for r in regions)
    @test all(r["active"] == "no" || r["page_read"] == "yes" for r in regions)   # active only if read on the page
    for r in regions, c in (pool, profit75, leonine, commenda, adsoc), p in (psym, pcom)
        r["kind"] in ("constraint", "permission") && (@test permitted(r, c, p) isa Bool)
    end
    for r in regions
        r["kind"] == "default" && (@test preset(r) isa Contract)
    end
end

@testset "the encoding says what the notes say" begin
    # Catalan comanda: labour-only B may not bear loss
    @test permitted(byid["consolat-comanda"], commenda, pcom)
    @test !permitted(byid["consolat-comanda"], adsoc, pcom)
    # Ḥanafī ʿinān: loss follows capital, profit free
    @test permitted(byid["hanafi-inan"], pool, psym)
    @test permitted(byid["hanafi-inan"], profit75, psym)
    @test !permitted(byid["hanafi-inan"], leonine, psym)
    e = enforce(byid["hanafi-inan"], leonine, psym)                     # the loss term is struck,
    @test e isa Contract && e.loss_rule === :prorata && e.φB == leonine.φB  # the contract stands
    # muḍāraba: a loss share for the agent is struck, the contract stands
    e = enforce(byid["hanafi-mudaraba"], adsoc, pcom)
    @test e isa Contract && loss_share(e, 0.0) == 0.0 && e.φB == 0.25
    # ʿisqa: a loss exemption is excluded; the Maimonidean default is inside it
    @test !permitted(byid["isqa-no-exemption"], commenda, pcom)
    @test permitted(byid["isqa-no-exemption"], preset(byid["isqa-default-maimonides"]), pcom)
    # Maimonides: a larger share of profit than of loss, or a wage
    @test permitted(byid["isqa-maimonides-labour"], preset(byid["isqa-default-maimonides"]), pcom)
    @test permitted(byid["isqa-maimonides-labour"], commenda, pcom)
    @test !permitted(byid["isqa-maimonides-labour"], Contract(b_commits = 0.0, gain_rule = :fixed, φB = 0.5,
                                                              loss_rule = :fixed, sL = 0.5), pcom)
    @test permitted(byid["isqa-maimonides-labour"], Contract(b_commits = 0.0, gain_rule = :fixed, φB = 0.5,
                                                             loss_rule = :fixed, sL = 0.5, wage = 0.01), pcom)
    # Castile: a loss share no larger than the profit share may be agreed
    @test permitted(byid["castile-pact"], adsoc, pcom)
    # Hevia: by default the industrial bears no loss of capital
    d = preset(byid["castile-hevia"])
    @test loss_share(d, 0.0) == 0.0
    # Roman law: the leonine partnership is void, the others stand
    @test !permitted(byid["roman-leonina"], leonine, psym)
    @test permitted(byid["roman-leonina"], profit75, psym)
    @test permitted(byid["roman-leonina"], commenda, pcom)
    # Roman law: equal shares where none were stated
    d = preset(byid["roman-equal-default"])
    @test gain_share(d, 0.0) == 0.5 && loss_share(d, 0.0) == 0.5
    # Servius: a permission prohibits nothing; its region is a smaller share of loss
    # than of gain, down to none
    inside(r, c, p) = holds(r["requires"], effective(c, p))
    @test permitted(byid["roman-servius"], leonine, psym)
    @test inside(byid["roman-servius"], commenda, pcom)
    @test inside(byid["roman-servius"], adsoc, pcom)
    @test !inside(byid["roman-servius"], Contract(b_commits = 0.0, gain_rule = :fixed, φB = 0.25,
                                                  loss_rule = :fixed, sL = 0.5), pcom)
    @test !inside(byid["roman-servius"], leonine, psym)
end

@testset "active rows" begin
    @test [r["id"] for r in active_regions()] ==
          ["consolat-comanda", "hanafi-inan", "hanafi-mudaraba",
           "isqa-maimonides-labour", "isqa-default-maimonides", "castile-hevia",
           "roman-equal-default", "roman-servius", "roman-leonina"]
end
