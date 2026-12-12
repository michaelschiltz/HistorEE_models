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
    @test length(regions) == 16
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
    @test enforce(byid["hanafi-inan"], leonine, psym) === nothing
    # muḍāraba: a loss share for the agent is struck, the contract stands
    e = enforce(byid["hanafi-mudaraba"], adsoc, pcom)
    @test e isa Contract && loss_share(e, 0.0) == 0.0 && e.φB == 0.25
    # ʿisqa: a loss exemption is excluded; the Maimonidean default is inside it
    @test !permitted(byid["isqa-no-exemption"], commenda, pcom)
    @test permitted(byid["isqa-no-exemption"], preset(byid["isqa-default-maimonides"]), pcom)
    # Castile: a loss share no larger than the profit share may be agreed
    @test permitted(byid["castile-pact"], adsoc, pcom)
    # Roman law: the leonine partnership is void, the others stand
    @test !permitted(byid["roman-leonina"], leonine, psym)
    @test permitted(byid["roman-leonina"], profit75, psym)
    @test permitted(byid["roman-leonina"], commenda, pcom)
end

@testset "active rows" begin
    @test [r["id"] for r in active_regions()] == ["consolat-comanda"]
end
