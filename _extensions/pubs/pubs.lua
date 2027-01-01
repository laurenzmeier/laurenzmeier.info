-- Publications from publications.bib, formatted like the site prototype:
--   Title
--   with A. B. Coauthor and C. Other · Journal (link to DOI)
-- Shortcodes:
--   {{< publications >}}              full list grouped by year, with search and filter
--   {{< publications latest=true >}}  only the most recent year
--   {{< pubcount >}}                  number of entries
--   {{< selected key1 key2 ... >}}    "Selected publications" with the given entries
--   {{< selected key1 title="..." >}} same, with another heading
--   {{< pub key >}}                   one entry

local stringify = pandoc.utils.stringify
local SELF = "L. L. Meier"
local cache = nil

local function esc(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function bibpath()
  local dir = quarto.project.directory or "."
  return pandoc.path.join({ dir, "publications.bib" })
end

local function load()
  if cache then return cache end
  local f = io.open(bibpath(), "r")
  if not f then error("publications.bib not found at " .. bibpath()) end
  local txt = f:read("a"); f:close()
  -- keep titles exactly as written (pandoc would otherwise change English titles to sentence case)
  for _, fld in ipairs({ "[Tt][Ii][Tt][Ll][Ee]", "[Bb][Oo][Oo][Kk][Tt][Ii][Tt][Ll][Ee]", "[Jj][Oo][Uu][Rr][Nn][Aa][Ll]" }) do
    txt = txt:gsub("(\n%s*" .. fld .. "%s*=%s*)(%b{})", "%1{%2}")
  end
  local doc = pandoc.read(txt, "bibtex")
  local list, byid = {}, {}
  for i, r in ipairs(doc.meta.references or {}) do
    local e = { id = stringify(r.id), n = i }
    e.type = stringify(r.type or "")
    e.title = stringify(r.title or ""):gsub("%.$", "")
    e.source = stringify(r["container-title"] or "")
    e.doi = r.DOI and stringify(r.DOI) or (r.doi and stringify(r.doi)) or nil
    e.year = tonumber((stringify(r.issued or ""):match("%d%d%d%d")) or "0") or 0
    e.authors, e.all = {}, {}
    for _, a in ipairs(r.author or {}) do
      local fam = stringify(a.family or a.literal or "")
      local part = stringify(a["non-dropping-particle"] or a["dropping-particle"] or "")
      if part ~= "" then fam = part .. " " .. fam end
      local giv = stringify(a.given or "")
      local nm = (giv ~= "" and (giv .. " ") or "") .. fam
      table.insert(e.all, fam .. ", " .. giv)
      if nm ~= SELF then table.insert(e.authors, nm) end
    end
    e.chapter = (e.type == "chapter" or e.type == "paper-conference" or e.type == "entry-encyclopedia")
    table.insert(list, e); byid[e.id] = e
  end
  -- newest first, keep file order within a year
  table.sort(list, function(a, b) if a.year ~= b.year then return a.year > b.year end return a.n < b.n end)
  cache = { list = list, byid = byid }
  return cache
end

local function withline(xs)
  local n = #xs
  if n == 0 then return "" end
  if n > 4 then return "with " .. table.concat({ xs[1], xs[2], xs[3] }, ", ") .. " and " .. (n - 3) .. " others" end
  if n == 1 then return "with " .. xs[1] end
  local head = {}
  for i = 1, n - 1 do head[i] = xs[i] end
  return "with " .. table.concat(head, ", ") .. " and " .. xs[n]
end

local function cite(e)
  local w = withline(e.authors)
  local src = esc(e.source)
  if not e.chapter and e.doi and e.doi ~= "" then
    src = '<a class="jl" href="https://doi.org/' .. esc(e.doi) .. '">' .. src .. '</a>'
  end
  local search = esc((table.concat(e.all, " ") .. " " .. e.title .. " " .. e.source .. " " .. e.year):lower())
  return '<div class="pub" data-kind="' .. (e.chapter and "C" or "A") .. '" data-search="' .. search .. '">'
    .. '<span>' .. esc(e.title) .. '</span>'
    .. '<span class="k">' .. (w ~= "" and (esc(w) .. " · ") or "") .. src .. '</span></div>'
end

local function raw(s) return pandoc.RawBlock("html", s) end

local function get(id)
  local e = load().byid[id]
  if not e then
    quarto.log.warning("Unknown publication key: " .. id)
    return '<div class="pub"><span>[missing: ' .. esc(id) .. ']</span></div>'
  end
  return cite(e)
end

return {
  ["publications"] = function(args, kwargs)
    local L = load().list
    if stringify(kwargs["latest"] or "") == "true" then
      local y = L[1] and L[1].year
      local out = {}
      for _, e in ipairs(L) do if e.year == y then table.insert(out, cite(e)) end end
      return raw('<div class="pubs">' .. table.concat(out) .. '</div>')
    end
    local out = { '<div class="tools"><input id="q" type="search" placeholder="Search" aria-label="Search publications">'
      .. '<div class="seg" id="kind"><button type="button" data-v="all" aria-pressed="true">All</button>'
      .. '<button type="button" data-v="A" aria-pressed="false">Articles</button>'
      .. '<button type="button" data-v="C" aria-pressed="false">Chapters</button></div></div><div id="pl">' }
    local cur = nil
    for _, e in ipairs(L) do
      if e.year ~= cur then
        if cur then table.insert(out, '</div></div>') end
        cur = e.year
        table.insert(out, '<div class="yr"><span class="k">' .. cur .. '</span><div>')
      end
      table.insert(out, cite(e))
    end
    if cur then table.insert(out, '</div></div>') end
    table.insert(out, '<p id="none" hidden>No publications match.</p></div>')
    return raw(table.concat(out))
  end,
  ["pubcount"] = function() return pandoc.Str(tostring(#load().list)) end,
  ["pub"] = function(args) return raw(get(stringify(args[1]))) end,
  ["selected"] = function(args, kwargs)
    local title = stringify(kwargs["title"] or "")
    if title == "" then title = "Selected publications" end
    local out = { '<p class="k sel">' .. esc(title) .. '</p>' }
    for _, a in ipairs(args) do table.insert(out, get(stringify(a))) end
    return raw(table.concat(out))
  end,
}
