-- Adatta i testi del volume al sito.
-- 1. Tabella d100 da 100 voci (4 colonne): due elenchi affiancati, uno sotto
--    l'altro sul telefono.
-- 2. Tabella delle probabilità: classe .oracolo, sei colonne dalla notte alla luce.
-- 3. "Esempio." e ::: {.esempio}: riquadro come nel volume.
local S = pandoc.utils.stringify

local function mezza(t, da)
  local righe = {}
  for _, r in ipairs(t.bodies[1].body) do
    righe[#righe + 1] = pandoc.Row({ r.cells[da], r.cells[da + 1] })
  end
  local testa = t.head.rows[1].cells
  local s = pandoc.SimpleTable({}, { pandoc.AlignLeft, pandoc.AlignLeft }, { 0, 0 }, {}, {})
  local n = pandoc.utils.from_simple_table(s)
  n.head = pandoc.TableHead({ pandoc.Row({ testa[da], testa[da + 1] }) })
  n.bodies = { { attr = pandoc.Attr(), body = righe, head = {}, row_head_columns = 0 } }
  return pandoc.Div({ n })
end

function Table(t)
  if not t.head.rows[1] then return nil end
  local h, n = t.head.rows[1].cells, #t.bodies[1].body
  local primo = S(h[1].contents)
  if #h == 4 and primo == 'd100' and n == 50 then
    return pandoc.Div({ mezza(t, 1), mezza(t, 3) }, pandoc.Attr('', { 'd100' })), false
  end
  -- larghezze automatiche, e scorrimento sul telefono
  for i = 1, #t.colspecs do t.colspecs[i] = { t.colspecs[i][1], nil } end
  local c = { 'tab' }
  if primo == 'Probabilità' and #h == 7 then c[2] = 'oracolo' end
  if primo == 'N.' then c[2] = 'liste' end
  return pandoc.Div({ t }, pandoc.Attr('', c)), false
end

function Para(p)
  if not S(p):match('^Esempio%.') then return nil end
  local x = p.content
  table.remove(x, 1)
  if x[1] and x[1].t == 'Space' then table.remove(x, 1) end
  return pandoc.Div({ pandoc.Para(x) }, pandoc.Attr('', { 'esempio' }))
end

return { { traverse = 'topdown', Table = Table }, { Para = Para } }
