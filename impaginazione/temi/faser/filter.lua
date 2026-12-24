-- filter.lua del tema faser.
-- 1. ::: {.libro id=... titolo=... motto="..."} testo ::: apre un libro.
-- 2. Titolo + descrizione + tabella d100 da 100 voci: una #tavola intera.
-- 3. Tabella delle probabilità dell'Oracolo: #oracolo.
-- 4. Le altre tabelle: #tabella; intere fino a 16 righe.
-- 5. Paragrafi che cominciano con "Esempio." e blocchi ::: {.esempio}: #vignetta.
-- 6. Il paragrafo prima di una tabella resta con la tabella (#lega).
local S = pandoc.utils.stringify

local function typ(blocks)
  return (pandoc.write(pandoc.Pandoc(blocks), 'typst', { wrap_text = 'none' }):gsub('%s+$', ''))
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
  if S(h[1].contents) == 'N.' then return raw('#scheda-liste(' .. #r .. ')') end
  -- una riga sola e molte colonne (gli Attributi): due fasce
  if #r == 1 and #h >= 8 then
    local m, s = math.ceil(#h / 2), {}
    for k = 0, 1 do
      s[#s + 1] = '#tabella((' .. string.rep('1fr, ', m) .. '), (' .. table.concat(testa, ', ', k * m + 1, math.min((k + 1) * m, #h)) .. ',), (' .. table.concat(corpo, ', ', k * m + 1, math.min((k + 1) * m, #h)) .. ',))'
    end
    return raw(table.concat(s, '\n'))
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
  if not lunga then
    if #h >= 5 then for i = 1, #h do cols[i] = '1fr' end else cols[#cols] = '1fr' end
  end
  return raw('#tabella((' .. table.concat(cols, ', ') .. ',), (' .. table.concat(testa, ', ') .. ',), (' .. table.concat(corpo, ', ') .. ',), intera: ' .. tostring(#r <= 16) .. ')')
end

local function d100(t)
  if t.t ~= 'Table' then return nil end
  local h, r = t.head.rows[1].cells, righe(t)
  if #h == 4 and S(h[1].contents) == 'd100' and #r == 50 then return r end
end

-- Pandoc manda a capo il Typst e non protegge gli inizi di riga: un "40." o
-- un "-" a inizio riga diventano elenchi, un "=" un titolo. Lo spazio che li
-- precede passa come testo grezzo, dove pandoc non va a capo.
local function proteggi(ils)
  for i = 1, #ils - 1 do
    if (ils[i].t == 'Space' or ils[i].t == 'SoftBreak') and ils[i + 1].t == 'Str'
      and (ils[i + 1].text:match('^%d+%.$') or ils[i + 1].text:match('^[-+=/]+$')) then
      ils[i] = pandoc.RawInline('typst', ' ')
    end
  end
  return ils
end

local function esempio(b)
  return b.t == 'Para' and S(b):match('^Esempio%.')
end

function Pandoc(doc)
  doc = doc:walk({ Inlines = proteggi })
  local out, B, i, gruppo = {}, doc.blocks, 1, nil
  while i <= #B do
    local b = B[i]
    local r = b.t == 'Header' and B[i + 2] and B[i + 1].t == 'Para' and d100(B[i + 2])
    if b.t == 'Header' and b.level == 2 and B[i + 1] and B[i + 1].t == 'Header' and B[i + 2] and B[i + 2].t == 'Para' and d100(B[i + 3] or {}) then
      gruppo = typ({ b }); i = i + 1 -- va in testa alla tavola che segue
    elseif r then
      local max, sx, dx = 0, {}, {}
      for _, x in ipairs(r) do
        max = math.max(max, lun(x[2]), lun(x[4]))
        sx[#sx + 1] = '("' .. S(x[1].contents) .. '", ' .. cella(x[2]) .. ')'
        dx[#dx + 1] = '("' .. S(x[3].contents) .. '", ' .. cella(x[4]) .. ')'
      end
      for _, y in ipairs(dx) do sx[#sx + 1] = y end
      out[#out + 1] = raw('#tavola([' .. typ({ b }) .. '\n], [' .. typ({ B[i + 1] }) .. '], (' .. table.concat(sx, ', ') .. '), lunga: ' .. tostring(max > 38) .. ', segue: [' .. typ({ pandoc.Plain(b.content) }) .. '], gruppo: ' .. (gruppo and '[' .. gruppo .. '\n]' or 'none') .. ')')
      gruppo = nil
      i = i + 3
    elseif b.t == 'Div' and b.classes:includes('esempio') then
      out[#out + 1] = raw('#vignetta[' .. typ(b.content) .. ']'); i = i + 1
    elseif b.t == 'Para' and B[i + 1] and B[i + 1].t == 'Table' and not esempio(b) then
      out[#out + 1] = raw('#lega[' .. typ({ b }) .. ']'); i = i + 1
    elseif b.t == 'Table' then out[#out + 1] = tab(b); i = i + 1
    elseif b.t == 'Div' and b.classes:includes('appendici') then out[#out + 1] = raw('#appendici'); i = i + 1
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
