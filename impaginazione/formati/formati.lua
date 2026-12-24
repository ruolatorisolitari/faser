-- EPUB e ODT di FASER.
-- 1. EPUB: le tabelle d100 a quattro colonne diventano un elenco di 100 righe.
-- 2. Oracolo: classe propria. 3. "Esempio.": riquadro.
local S = pandoc.utils.stringify
local epub = FORMAT:match('epub') ~= nil

local function larghezze(t, ...)
  for i, w in ipairs({ ... }) do t.colspecs[i] = { t.colspecs[i][1], w } end
end

function Table(t)
  local h, corpo = t.head.rows[1].cells, t.bodies[1].body
  local primo, n = S(h[1].contents), #corpo
  if primo == 'd100' and #h == 4 and n == 50 then
    if not epub then larghezze(t, 0.08, 0.42, 0.08, 0.42); return t end
    local r = {}
    for k = 0, 2, 2 do for _, x in ipairs(corpo) do r[#r + 1] = pandoc.Row({ x.cells[k + 1], x.cells[k + 2] }) end end
    t.colspecs = { { pandoc.AlignLeft, nil }, { pandoc.AlignLeft, nil } }
    t.head.rows = { pandoc.Row({ h[1], h[2] }) }
    t.bodies[1].body = r
    t.classes = { 'd100' }
    return t
  end
  if epub then
    for i = 1, #h do t.colspecs[i] = { t.colspecs[i][1], nil } end
    if primo == 'Probabilità' and #h == 7 then t.classes = { 'oracolo' } end
    return t
  end
  -- ODT: larghezze in proporzione al testo più lungo di ogni colonna
  local m, tot = {}, 0
  for i = 1, #h do
    m[i] = utf8.len(S(h[i].contents)) or 1
    for _, x in ipairs(corpo) do m[i] = math.max(m[i], utf8.len(S(x.cells[i].contents)) or 0) end
    m[i] = math.min(math.max(m[i], 6) + 11, 64); tot = tot + m[i]
  end
  for i = 1, #h do t.colspecs[i] = { t.colspecs[i][1], m[i] / tot } end
  return t
end

function Para(p)
  if not S(p):match('^Esempio%.') then return nil end
  if epub then return pandoc.Div({ p }, pandoc.Attr('', { 'esempio' })) end
  return pandoc.Div({ p }, pandoc.Attr('', {}, { ['custom-style'] = 'Esempio' }))
end

function Div(d)
  if d.classes:includes('esempio') and not epub and not d.attributes['custom-style'] then
    d.attributes['custom-style'] = 'Esempio'; return d
  end
end
