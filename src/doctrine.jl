# Doctrinal regions: what each legal tradition permits a contract between a
# capital-holder A and a working partner B, read from doctrine/regions.csv.
#
# A row's `applies_if` and `requires` are written in a small grammar over the
# contract's effective terms (computed at the starting endowments):
#
#   cB        B's share of the partnership's capital
#   phi       B's share of a net gain
#   s         B's share of a net loss
#   inv_loss  s - cB: B's share of the investor's capital loss beyond his own stake
#   wage      the wage A pays B, per period, as a fraction of A's capital
#   term      periods per contract
#   liability stake or estate
#
# Clauses separated by ";" must all hold; atoms separated by "|" are
# alternatives; an atom is `field op value`, with op one of = <= >= < > and value
# a number, a fraction such as 1/3, another field (s=cB), or (for liability) a
# word. Equality is to 1e-9.
#
# `kind` is constraint (the contract must satisfy `requires` whenever `applies_if`
# holds), default (the terms the doctrine supplies where the parties are silent;
# `requires` is then a list of assignments), permission, or unmodelled.
# `on_breach` says what replaces a contract outside a constraint: none-stated
# (it runs as drafted), void (no partnership: both trade alone), or
# `set field=value; ...` with Contract field names (the offending term struck).
#
# Only rows with active = yes count as doctrine. A row is active only if its
# source has been read on the page.

const REGIONS_FILE = normpath(joinpath(@__DIR__, "..", "doctrine", "regions.csv"))

"Parse RFC 4180 CSV text: quoted fields may contain commas, quotes and newlines."
function parse_csv(text::AbstractString)
    rows = Vector{Vector{String}}()
    row, field = String[], IOBuffer()
    inq, i, cs = false, 1, collect(text)
    while i ≤ length(cs)
        ch = cs[i]
        if inq
            if ch == '"'
                if i < length(cs) && cs[i + 1] == '"'
                    print(field, '"'); i += 1
                else
                    inq = false
                end
            else
                print(field, ch)
            end
        elseif ch == '"'
            inq = true
        elseif ch == ','
            push!(row, String(take!(field)))
        elseif ch == '\n' || ch == '\r'
            ch == '\r' && i < length(cs) && cs[i + 1] == '\n' && (i += 1)
            push!(row, String(take!(field))); push!(rows, row); row = String[]
        else
            print(field, ch)
        end
        i += 1
    end
    (position(field) > 0 || !isempty(row)) && (push!(row, String(take!(field))); push!(rows, row))
    return rows
end

"Load the regions file as a vector of Dict{String,String}, one per row."
function load_regions(path::AbstractString = REGIONS_FILE)
    rows = parse_csv(read(path, String))
    header = rows[1]
    out = Dict{String,String}[]
    for r in rows[2:end]
        (isempty(r) || all(isempty, r)) && continue
        length(r) == length(header) ||
            throw(ArgumentError("regions.csv: row $(r[1]) has $(length(r)) fields, expected $(length(header))"))
        push!(out, Dict(zip(header, r)))
    end
    return out
end

active_regions(path::AbstractString = REGIONS_FILE) = filter(r -> r["active"] == "yes", load_regions(path))

"The contract's effective terms at the starting endowments, as the grammar names them."
function effective(c::Contract, p::Params)
    KB = c.b_commits * p.xB0
    cB = KB / (p.xA0 + KB)
    phi, s = gain_share(c, cB), loss_share(c, cB)
    return Dict{String,Any}("cB" => cB, "phi" => phi, "s" => s, "inv_loss" => s - cB,
                            "wage" => c.wage, "term" => float(c.term),
                            "liability" => String(c.liability))
end

parse_value(v::AbstractString) =
    occursin('/', v) ? (parse(Float64, split(v, '/')[1]) / parse(Float64, split(v, '/')[2])) :
    something(tryparse(Float64, v), v)

const OPS = ("<=", ">=", "=", "<", ">")

function atom_holds(atom::AbstractString, terms)
    atom = strip(atom)
    for op in OPS
        k = findfirst(op, atom)
        k === nothing && continue
        field, value = strip(atom[1:prevind(atom, first(k))]), parse_value(strip(atom[nextind(atom, last(k)):end]))
        haskey(terms, field) || throw(ArgumentError("unknown field '$field' in '$atom'"))
        x = terms[field]
        value isa AbstractString && haskey(terms, value) && (value = terms[value])   # e.g. s=cB, phi>s
        if value isa AbstractString || x isa AbstractString
            op == "=" || throw(ArgumentError("only '=' compares words: '$atom'"))
            return string(x) == string(value)
        end
        tol = 1e-9
        return op == "="  ? abs(x - value) ≤ tol :
               op == "<=" ? x ≤ value + tol :
               op == ">=" ? x ≥ value - tol :
               op == "<"  ? x < value - tol : x > value + tol
    end
    throw(ArgumentError("no operator in '$atom'"))
end

"Does an expression (clauses ';', alternatives '|') hold for these terms? Empty holds."
function holds(expr::AbstractString, terms)
    isempty(strip(expr)) && return true
    all(any(atom_holds(a, terms) for a in split(clause, '|')) for clause in split(expr, ';'))
end

applies(row, c::Contract, p::Params) = holds(row["applies_if"], effective(c, p))

"Is the contract inside the row's region? Rows that are not constraints, or do not apply, permit it."
permitted(row, c::Contract, p::Params) =
    row["kind"] != "constraint" || !applies(row, c, p) || holds(row["requires"], effective(c, p))

"""
The contract as the row's doctrine would enforce it: the contract itself if it is
permitted or the doctrine states no consequence; `nothing` if the doctrine voids it
(no partnership); otherwise the contract with the offending terms set as `on_breach` says.
"""
function enforce(row, c::Contract, p::Params)
    permitted(row, c, p) && return c
    rule = strip(row["on_breach"])
    (rule == "none-stated" || isempty(rule)) && return c
    rule == "void" && return nothing
    startswith(rule, "set ") || throw(ArgumentError("on_breach '$rule' not understood"))
    kw = Dict{Symbol,Any}(f => getfield(c, f) for f in fieldnames(Contract))
    for a in split(rule[5:end], ';')
        k, v = strip.(split(a, '='))
        f = Symbol(k)
        f in fieldnames(Contract) || throw(ArgumentError("on_breach sets unknown field '$k'"))
        val = parse_value(v)
        kw[f] = val isa AbstractString ? Symbol(val) : (f === :term ? Int(val) : val)
    end
    return Contract(; kw...)
end

"""
The contract a `default` row supplies where the parties are silent: B commits
`b_commits` of his wealth, and the row's assignments set phi, s, liability and wage.
"""
function preset(row; b_commits = 0.0, term = 1)
    row["kind"] == "default" || throw(ArgumentError("$(row["id"]) is not a default row"))
    kw = Dict{Symbol,Any}(:b_commits => b_commits, :term => term,
                          :gain_rule => :prorata, :loss_rule => :prorata)
    for a in split(row["requires"], ';')
        isempty(strip(a)) && continue
        k, v = strip.(split(a, '='))
        val = parse_value(v)
        k == "phi"       ? (kw[:gain_rule] = :fixed; kw[:φB] = val) :
        k == "s"         ? (kw[:loss_rule] = :fixed; kw[:sL] = val) :
        k == "liability" ? (kw[:liability] = Symbol(val)) :
        k == "wage"      ? (kw[:wage] = val) :
        throw(ArgumentError("default row $(row["id"]) assigns '$k'"))
    end
    return Contract(; kw...)
end
