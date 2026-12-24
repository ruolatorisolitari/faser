-- filter.lua del tema faser.
-- 1. ::: {.libro id=... titolo=... motto="..."} testo ::: apre un libro.
-- 2. Titolo + descrizione + tabella d100 da 100 voci: una #tavola intera.
-- 3. Tabella delle probabilità dell'Oracolo: #oracolo.
-- 4. Le altre tabelle: #tabella; intere fino a 16 righe.
-- 5. Paragrafi che cominciano con "Esempio." (e i paragrafi che li seguono
--    fino al prossimo titolo, se in un blocco ::: {.esempio}): #vignetta.
local S = pandoc.utils.stringify

local function typ(blocks)
  return (pandoc.write(pandoc.Pandoc(blocks), 'typst'):gsub('%s+$', ''))
end
local function cella(cell) return '[' .. typ(cell.contents) .. ']' end
local function righe(t)
  local r = {}
  for _, b in ipairs(t.bodies) do for _, x in ipairs(b.body) do r[#r + 1] = x.cells end end
  return r
end
local function raw(s) return pandoc.RawBlock('typst', s) end
local function lun(cell) local ok, n = pcall(utf8.len, S(cell.contents)); return n or 0 end

local function tab(t)
  local h, r = t.head.rows[1].cells, righe(t)
  local testa, corpo = {}, {}
  for _, x in ipairs(h) do testa[#testa + 1] = cella(x) end
  for _, x in ipairs(r) do for _, y in ipairs(x) do corpo[#corpo + 1] = cella(y) end end
  if S(h[1].contents) == 'Probabilità' and #h == 7 then
    return raw('#oracolo((' .. table.concat(testa, ', ') .. ',), (' .. table.concat(corpo, ', ') .. ',))')
  end
  -- larghezze: strette le colonne corte, in proporzione le altre
  local cols, lunga = {}, false
  for i = 1, #h do
    local m = 0
    for _, x in ipairs(r) do m = math.max(m, lun(x[i])) end
    cols[i] = m
    if m > 26 then lunga = true end
  end
  for i = 1, #h do
    if lunga then cols[i] = cols[i] <= 26 and 'auto' or string.format('%.1ffr', math.min(cols[i], 70) / 10) else cols[i] = 'auto' end
  end
  if not lunga then cols[#cols] = '1fr' end
  return raw('#tabella((' .. table.concat(cols, ', ') .. ',), (' .. table.concat(testa, ', ') .. ',), (' .. table.concat(corpo, ', ') .. ',), intera: ' .. tostring(#r <= 16) .. ')')
end

local function d100(t)
  if t.t ~= 'Table' then return nil end
  local h, r = t.head.rows[1].cells, righe(t)
  if #h == 4 and S(h[1].contents) == 'd100' and #r == 50 then return r end
end

local function esempio(b)
  return b.t == 'Para' and S(b):match('^Esempio%.')
end

function Pandoc(doc)
  local out, B, i = {}, doc.blocks, 1
  while i <= #B do
    local b = B[i]
    local r = b.t == 'Header' and B[i + 2] and B[i + 1].t == 'Para' and d100(B[i + 2])
    if r then
      local max, sx, dx = 0, {}, {}
      for _, x in ipairs(r) do
        max = math.max(max, lun(x[2]), lun(x[4]))
        sx[#sx + 1] = '("' .. S(x[1].contents) .. '", ' .. cella(x[2]) .. ')'
        dx[#dx + 1] = '("' .. S(x[3].contents) .. '", ' .. cella(x[4]) .. ')'
      end
      for _, y in ipairs(dx) do sx[#sx + 1] = y end
      out[#out + 1] = raw('#tavola([' .. typ({ b }) .. '\n], [' .. typ({ B[i + 1] }) .. '], (' .. table.concat(sx, ', ') .. '), lunga: ' .. tostring(max > 38) .. ', segue: [' .. typ({ pandoc.Plain(b.content) }) .. '])')
      i = i + 3
    elseif b.t == 'Table' then out[#out + 1] = tab(b); i = i + 1
    elseif b.t == 'Div' and b.classes:includes('libro') then
      local a = b.attributes
      out[#out + 1] = raw('#libro("' .. a.id_libro .. '", "' .. a.titolo .. '", [' .. a.motto .. '], [' .. typ(b.content) .. '])')
      i = i + 1
    elseif esempio(b) then
      local ils = b.content
      -- toglie "Esempio." in testa: lo dice la linguetta
      if ils[1].t == 'Strong' or ils[1].t == 'Emph' then table.remove(ils, 1) elseif S(ils[1]) == 'Esempio.' then table.remove(ils, 1) end
      if ils[1] and ils[1].t == 'Space' then table.remove(ils, 1) end
      out[#out + 1] = raw('#vignetta[' .. typ({ pandoc.Para(ils) }) .. ']')
      i = i + 1
    else out[#out + 1] = b; i = i + 1 end
  end
  return pandoc.Pandoc(out, doc.meta)
end
