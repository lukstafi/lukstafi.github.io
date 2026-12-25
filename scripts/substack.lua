--[[
Pandoc custom writer: Substack draft JSON.

Emits the JSON expected by Substack's (unofficial) draft API: a ProseMirror
document plus the post metadata the `python-substack` library needs. The shape
is:

    {
      "title":    "...",
      "subtitle": "...",
      "body":     { "type": "doc", "content": [ ...ProseMirror nodes... ] }
    }

`body` is the value that becomes the draft body; `title`/`subtitle` are pulled
from the document metadata (YAML frontmatter). Math is emitted as sentinel nodes
-- `{type="inline_math", latex=...}` for `$...$` and `{type="display_math",
latex=...}` for `$$...$$` -- which `publish_to_substack.py` rewrites into
Substack's real encoding (display math becomes a `latex_block`; inline math
uses the selected Unicode/native/raw/block mode).

Usage:

    pandoc --from=markdown+tex_math_dollars+tex_math_single_backslash \
           --to=scripts/substack.lua article.md

Pandoc >= 3.0 (uses the `Writer(doc, opts)` custom-writer API).
]]

local stringify = pandoc.utils.stringify

-- Map a Pandoc inline mark onto a ProseMirror mark, or nil if unsupported.
local function clone_marks(marks)
  local out = {}
  for i, m in ipairs(marks) do
    if m.type == "link" then
      out[i] = { type = "link", attrs = { href = m.attrs.href } }
    else
      out[i] = { type = m.type }
    end
  end
  return out
end

-- Append a ProseMirror text node carrying the current mark stack.
local function push_text(nodes, text, marks)
  if text == "" then return end
  local node = { type = "text", text = text }
  if marks and #marks > 0 then
    node.marks = clone_marks(marks)
  end
  nodes[#nodes + 1] = node
end

-- Emit math as sentinel nodes; the Python side turns these into Substack's
-- actual encoding selected by Python (display blocks and inline modes).
local function math_node(el)
  local kind = el.mathtype == "DisplayMath" and "display_math" or "inline_math"
  -- Pandoc's texmath parser understands grouping, fonts, accents, and command
  -- boundaries; do not approximate TeX with string replacements in Python.
  local unicode = pandoc.write(pandoc.Pandoc({pandoc.Plain({el})}), "plain",
                              {wrap_text = "none"}):gsub("%s+$", "")
  return { type = kind, latex = el.text, unicode = unicode }
end

-- Deep-equality of two ProseMirror mark lists (order-sensitive; links compared
-- by href). Treats nil and {} alike.
local function marks_equal(a, b)
  a = a or {}
  b = b or {}
  if #a ~= #b then return false end
  for i = 1, #a do
    if a[i].type ~= b[i].type then return false end
    if a[i].type == "link" then
      local ha = a[i].attrs and a[i].attrs.href
      local hb = b[i].attrs and b[i].attrs.href
      if ha ~= hb then return false end
    end
  end
  return true
end

-- Substack's `code` mark is exclusive: a text node cannot carry `code`
-- alongside any other mark (e.g. a code span inside a link, `[`x`](url)`).
-- Such a node throws on load in Substack's editor. Resolve the conflict by
-- keeping the link when present (the functional part), otherwise keeping only
-- code.
local function normalize_marks(marks)
  if not marks or #marks < 2 then return marks end
  local has_code, has_link = false, false
  for _, m in ipairs(marks) do
    if m.type == "code" then has_code = true end
    if m.type == "link" then has_link = true end
  end
  if not has_code then return marks end
  local out = {}
  if has_link then
    for _, m in ipairs(marks) do
      if m.type ~= "code" then out[#out + 1] = m end
    end
  else
    out = { { type = "code" } }
  end
  return out
end

-- Coalesce adjacent text nodes carrying identical marks. Pandoc emits a separate
-- Str/Space for every word and space; ProseMirror expects runs of same-styled
-- text in a single node.
local function merge_text(nodes)
  local out = {}
  for _, n in ipairs(nodes) do
    if n.type == "text" then n.marks = normalize_marks(n.marks) end
    local prev = out[#out]
    if prev and prev.type == "text" and n.type == "text"
        and marks_equal(prev.marks, n.marks) then
      prev.text = prev.text .. n.text
    else
      out[#out + 1] = n
    end
  end
  return out
end

-- Substack's editor has no superscript or subscript mark, so <sup>…</sup>,
-- <sub>…</sub> and pandoc's own Superscript/Subscript are written with Unicode
-- characters: 10<sup>44</sup> becomes 10⁴⁴. Text with a character that has no
-- such form falls back to ^text or _text, so that an exponent is never read
-- as part of the number before it.
local SUP = {
  ["0"]="⁰", ["1"]="¹", ["2"]="²", ["3"]="³", ["4"]="⁴", ["5"]="⁵", ["6"]="⁶",
  ["7"]="⁷", ["8"]="⁸", ["9"]="⁹", ["+"]="⁺", ["-"]="⁻", ["−"]="⁻", ["="]="⁼",
  ["("]="⁽", [")"]="⁾",
  a="ᵃ", b="ᵇ", c="ᶜ", d="ᵈ", e="ᵉ", f="ᶠ", g="ᵍ", h="ʰ", i="ⁱ", j="ʲ", k="ᵏ",
  l="ˡ", m="ᵐ", n="ⁿ", o="ᵒ", p="ᵖ", r="ʳ", s="ˢ", t="ᵗ", u="ᵘ", v="ᵛ", w="ʷ",
  x="ˣ", y="ʸ", z="ᶻ",
  A="ᴬ", B="ᴮ", D="ᴰ", E="ᴱ", G="ᴳ", H="ᴴ", I="ᴵ", J="ᴶ", K="ᴷ", L="ᴸ", M="ᴹ",
  N="ᴺ", O="ᴼ", P="ᴾ", R="ᴿ", T="ᵀ", U="ᵁ", V="ⱽ", W="ᵂ",
}
local SUB = {
  ["0"]="₀", ["1"]="₁", ["2"]="₂", ["3"]="₃", ["4"]="₄", ["5"]="₅", ["6"]="₆",
  ["7"]="₇", ["8"]="₈", ["9"]="₉", ["+"]="₊", ["-"]="₋", ["−"]="₋", ["="]="₌",
  ["("]="₍", [")"]="₎",
  a="ₐ", e="ₑ", h="ₕ", i="ᵢ", j="ⱼ", k="ₖ", l="ₗ", m="ₘ", n="ₙ", o="ₒ", p="ₚ",
  r="ᵣ", s="ₛ", t="ₜ", u="ᵤ", v="ᵥ", x="ₓ",
}
local function script_text(text, map, prefix)
  local out = {}
  for _, cp in utf8.codes(text) do
    local m = map[utf8.char(cp)]
    if not m then return prefix .. text end
    out[#out + 1] = m
  end
  return table.concat(out)
end

-- Pandoc passes raw HTML inline tags (<code>, </code>, etc.) as RawInline
-- elements when they appear inside raw-HTML blocks. Convert <code>...</code>
-- sequences into proper Code inlines so the rest of the pipeline handles them.
local function preprocess_inlines(inlines)
  local out = {}
  local i = 1
  while i <= #inlines do
    local el = inlines[i]
    if el.tag == "RawInline" and el.format == "html" then
      local tag = el.text:match("^%s*(.-)%s*$"):lower()
      if tag == "<code>" then
        i = i + 1
        local buf = {}
        while i <= #inlines do
          local inner = inlines[i]
          if inner.tag == "RawInline" and inner.format == "html"
              and inner.text:match("^%s*(.-)%s*$"):lower() == "</code>" then
            i = i + 1; break
          end
          if inner.tag == "Str" then buf[#buf + 1] = inner.text
          elseif inner.tag == "Space" then buf[#buf + 1] = " "
          else buf[#buf + 1] = stringify(inner)
          end
          i = i + 1
        end
        out[#out + 1] = pandoc.Code(table.concat(buf))
      elseif tag == "<sup>" or tag == "<sub>" then
        local close = tag == "<sup>" and "</sup>" or "</sub>"
        i = i + 1
        local buf = {}
        while i <= #inlines do
          local inner = inlines[i]
          if inner.tag == "RawInline" and inner.format == "html"
              and inner.text:match("^%s*(.-)%s*$"):lower() == close then
            i = i + 1; break
          end
          buf[#buf + 1] = inner.tag == "Space" and " " or stringify(inner)
          i = i + 1
        end
        if tag == "<sup>" then
          out[#out + 1] = pandoc.Str(script_text(table.concat(buf), SUP, "^"))
        else
          out[#out + 1] = pandoc.Str(script_text(table.concat(buf), SUB, "_"))
        end
      else
        -- other raw HTML inlines (e.g. <br />) — skip the tag itself
        i = i + 1
      end
    else
      out[#out + 1] = el
      i = i + 1
    end
  end
  return out
end

-- Convert a list of Pandoc inlines into ProseMirror inline nodes. `marks` is the
-- stack of active marks (each a table like {type="strong"} or a link).
local inlines_to_nodes

-- A caption's inline nodes, kept beside its plain string when it has math, so
-- that Python writes the math as it does in running text. The plain string
-- alone would carry the raw TeX.
local function caption_nodes(inlines)
  local has_math = false
  inlines:walk({ Math = function() has_math = true end })
  if not has_math then return nil end
  return inlines_to_nodes(inlines, {})
end

inlines_to_nodes = function(inlines, marks)
  inlines = preprocess_inlines(inlines)
  marks = marks or {}
  local nodes = {}
  for _, el in ipairs(inlines) do
    local t = el.tag
    if t == "Str" then
      push_text(nodes, el.text, marks)
    elseif t == "Space" or t == "SoftBreak" then
      push_text(nodes, " ", marks)
    elseif t == "LineBreak" then
      nodes[#nodes + 1] = { type = "hard_break" }
    elseif t == "Emph" or t == "Underline" then
      local sub = inlines_to_nodes(el.content, marks)
      for _, n in ipairs(sub) do
        n.marks = n.marks or {}
        n.marks[#n.marks + 1] = { type = "em" }
        nodes[#nodes + 1] = n
      end
    elseif t == "Strong" then
      local sub = inlines_to_nodes(el.content, marks)
      for _, n in ipairs(sub) do
        n.marks = n.marks or {}
        n.marks[#n.marks + 1] = { type = "strong" }
        nodes[#nodes + 1] = n
      end
    elseif t == "Strikeout" then
      local sub = inlines_to_nodes(el.content, marks)
      for _, n in ipairs(sub) do
        n.marks = n.marks or {}
        n.marks[#n.marks + 1] = { type = "strikethrough" }
        nodes[#nodes + 1] = n
      end
    elseif t == "Code" then
      local with = {}
      for i, m in ipairs(marks) do with[i] = m end
      with[#with + 1] = { type = "code" }
      push_text(nodes, el.text, with)
    elseif t == "Link" then
      local with = {}
      for i, m in ipairs(marks) do with[i] = m end
      with[#with + 1] = { type = "link", attrs = { href = el.target } }
      for _, n in ipairs(inlines_to_nodes(el.content, with)) do
        nodes[#nodes + 1] = n
      end
    elseif t == "Math" then
      local node = math_node(el)
      if #marks > 0 then node.marks = clone_marks(marks) end
      nodes[#nodes + 1] = node
    elseif t == "Image" then
      nodes[#nodes + 1] = { type = "export_image", src = el.src,
                           alt = stringify(el.caption), title = el.title,
                           alt_nodes = caption_nodes(el.caption) }
    elseif t == "Quoted" then
      local q = el.quotetype == "SingleQuote" and "'" or '"'
      push_text(nodes, q, marks)
      for _, n in ipairs(inlines_to_nodes(el.content, marks)) do
        nodes[#nodes + 1] = n
      end
      push_text(nodes, q, marks)
    elseif t == "Span" then
      for _, n in ipairs(inlines_to_nodes(el.content, marks)) do
        nodes[#nodes + 1] = n
      end
    elseif t == "Superscript" then
      push_text(nodes, script_text(stringify(el), SUP, "^"), marks)
    elseif t == "Subscript" then
      push_text(nodes, script_text(stringify(el), SUB, "_"), marks)
    elseif t == "Note" then
      -- No footnote node in this pipeline: inline the content parenthetically.
      push_text(nodes, " (", marks)
      for _, blk in ipairs(el.content) do
        if blk.content then
          for _, n in ipairs(inlines_to_nodes(blk.content, marks)) do
            nodes[#nodes + 1] = n
          end
        end
      end
      push_text(nodes, ")", marks)
    else
      -- RawInline, Cite, etc.: fall back to plain text.
      push_text(nodes, stringify(el), marks)
    end
  end
  return merge_text(nodes)
end

local blocks_to_nodes

-- Drop leading/trailing whitespace-only text nodes (left over after lifting a
-- display-math block out of the middle of a paragraph).
local function trim_ws(nodes)
  while #nodes > 0 and nodes[1].type == "text" and nodes[1].text:match("^%s*$") do
    table.remove(nodes, 1)
  end
  while #nodes > 0 and nodes[#nodes].type == "text" and nodes[#nodes].text:match("^%s*$") do
    table.remove(nodes, #nodes)
  end
  return nodes
end

-- Turn a Para/Plain's inlines into one or more ProseMirror block nodes. A
-- display-math (`$$...$$`) is a block node in Substack, so any that appear
-- inside the paragraph are lifted out, splitting the surrounding text into
-- separate paragraphs around each display-math block.
local function para_blocks(inlines)
  local blocks = {}
  local current = {}

  -- Images and forced display math are block nodes, including when embedded
  -- in prose. Split the paragraph without discarding either side.
  for _, node in ipairs(inlines_to_nodes(inlines, {})) do
    if node.type == "display_math" or node.type == "export_image" then
      if #current > 0 then
        blocks[#blocks + 1] = {type = "paragraph", content = trim_ws(current)}
      end
      current = {}
      blocks[#blocks + 1] = node
    else
      current[#current + 1] = node
    end
  end
  if #current > 0 then
    blocks[#blocks + 1] = {type = "paragraph", content = trim_ws(current)}
  end

  if #blocks == 0 then blocks[1] = { type = "paragraph" } end
  return blocks
end

-- Check if a block is a specific raw HTML tag (opening or closing).
local function raw_html_tag(blk, name, closing)
  if blk.tag ~= "RawBlock" or blk.format ~= "html" then return false end
  local txt = blk.text:match("^%s*(.-)%s*$"):lower()
  if closing then
    return txt == "</" .. name .. ">"
  else
    return txt == "<" .. name .. ">" or txt:match("^<" .. name .. "[%s/>]") ~= nil
  end
end

-- Pandoc emits each HTML tag as its own RawBlock, with cell content as normal
-- Para/Plain blocks in between. Group the flat sequence into synthetic HtmlTable
-- blocks so blocks_to_nodes can convert them to ProseMirror table nodes.
local function preprocess_blocks(blocks)
  local out = {}
  local i = 1
  while i <= #blocks do
    local blk = blocks[i]
    if raw_html_tag(blk, "table", false) then
      local rows, cur_row, cell_is_header, cell_blocks = {}, nil, false, {}
      i = i + 1
      while i <= #blocks do
        local b = blocks[i]
        if raw_html_tag(b, "table", true) then
          i = i + 1; break
        elseif raw_html_tag(b, "tr", false) then
          cur_row = {}
        elseif raw_html_tag(b, "tr", true) then
          if cur_row then rows[#rows + 1] = cur_row end; cur_row = nil
        elseif raw_html_tag(b, "th", false) then
          cell_is_header = true; cell_blocks = {}
        elseif raw_html_tag(b, "td", false) then
          cell_is_header = false; cell_blocks = {}
        elseif raw_html_tag(b, "th", true) or raw_html_tag(b, "td", true) then
          if cur_row then
            cur_row[#cur_row + 1] = {
              tag = cell_is_header and "HtmlTh" or "HtmlTd",
              content = cell_blocks,
            }
          end
          cell_blocks = {}
        elseif b.tag == "RawBlock" and b.format == "html" then
          -- skip other structural tags: thead, tbody, etc.
        else
          cell_blocks[#cell_blocks + 1] = b
        end
        i = i + 1
      end
      out[#out + 1] = { tag = "HtmlTable", rows = rows }
    else
      out[#out + 1] = blk
      i = i + 1
    end
  end
  return out
end

local function list_items(items)
  local out = {}
  for i, item in ipairs(items) do
    out[i] = { type = "list_item", content = blocks_to_nodes(item) }
  end
  return out
end

blocks_to_nodes = function(blocks)
  blocks = preprocess_blocks(blocks)
  local nodes = {}
  for _, blk in ipairs(blocks) do
    local t = blk.tag
    if t == "Para" or t == "Plain" then
      for _, n in ipairs(para_blocks(blk.content)) do
        nodes[#nodes + 1] = n
      end
    elseif t == "Header" then
      nodes[#nodes + 1] = {
        type = "heading",
        attrs = { level = blk.level },
        content = inlines_to_nodes(blk.content, {}),
      }
    elseif t == "CodeBlock" then
      local node = {
        type = "codeBlock",
        content = { { type = "text", text = blk.text } },
      }
      local lang = blk.classes and blk.classes[1]
      if lang and lang ~= "" then node.attrs = { language = lang } end
      nodes[#nodes + 1] = node
    elseif t == "BlockQuote" then
      nodes[#nodes + 1] = { type = "blockquote", content = blocks_to_nodes(blk.content) }
    elseif t == "BulletList" then
      nodes[#nodes + 1] = { type = "bullet_list", content = list_items(blk.content) }
    elseif t == "OrderedList" then
      local node = { type = "ordered_list", content = list_items(blk.content) }
      local start = blk.start or (blk.listAttributes and blk.listAttributes.start)
      if start and start ~= 1 then node.attrs = { order = start } end
      nodes[#nodes + 1] = node
    elseif t == "HorizontalRule" then
      nodes[#nodes + 1] = { type = "horizontal_rule" }
    elseif t == "Div" and blk.classes:includes("substack-image") then
      -- A web-native block (say, a wide table) that Substack shows as an image.
      -- The image takes the caption of the first captioned table or figure inside.
      local caption = ""
      for _, inner in ipairs(blk.content) do
        if (inner.t == "Table" or inner.t == "Figure") and caption == "" then
          caption = stringify(inner.caption)
        end
      end
      -- Without a caption, the div's own alt attribute describes the image.
      local alt = caption ~= "" and caption or (blk.attributes.alt or "")
      nodes[#nodes + 1] = { type = "export_image", src = blk.attributes.src,
                           alt = alt, caption = caption }
    elseif t == "Div" then
      for _, n in ipairs(blocks_to_nodes(blk.content)) do
        nodes[#nodes + 1] = n
      end
    elseif t == "Figure" then
      local figures = blocks_to_nodes(blk.content)
      for _, n in ipairs(figures) do
        if n.type == "export_image" then
          n.caption = stringify(blk.caption)
          n.caption_nodes = caption_nodes(
            pandoc.utils.blocks_to_inlines(blk.caption.long))
        end
        nodes[#nodes + 1] = n
      end
    elseif t == "HtmlTable" or t == "Table" then
      -- Keep cell boundaries and math until Python chooses the presentation.
      local rows = {}
      local function add_row(cells, header, html)
        local row = {header = header, cells = {}}
        for _, cell in ipairs(cells) do
          row.cells[#row.cells + 1] = blocks_to_nodes(html and cell.content or cell.contents)
        end
        rows[#rows + 1] = row
      end
      if t == "HtmlTable" then
        for _, row in ipairs(blk.rows) do
          add_row(row, row[1] and row[1].tag == "HtmlTh", true)
        end
      else
        for _, row in ipairs(blk.head.rows) do add_row(row.cells, true) end
        for _, body in ipairs(blk.bodies) do
          for _, row in ipairs(body.head) do add_row(row.cells, true) end
          for _, row in ipairs(body.body) do add_row(row.cells, false) end
        end
        for _, row in ipairs(blk.foot.rows) do add_row(row.cells, false) end
      end
      nodes[#nodes + 1] = {type = "export_table", rows = rows,
                          caption = t == "Table" and stringify(blk.caption) or ""}
    elseif t == "RawBlock" then
      -- skip remaining raw HTML/TeX blocks (not part of a table)
    else
      -- Tables and anything else: best-effort plain-text paragraph.
      local txt = stringify(blk)
      if txt ~= "" then
        nodes[#nodes + 1] = { type = "paragraph", content = { { type = "text", text = txt } } }
      end
    end
  end
  return nodes
end

function Writer(doc, opts)
  local meta = doc.meta
  local blocks = doc.blocks

  -- Drop a leading level-1 heading: the title lives in metadata, and Substack
  -- shows it separately, so keeping the H1 would duplicate it in the body.
  if #blocks > 0 and blocks[1].tag == "Header" and blocks[1].level == 1 then
    table.remove(blocks, 1)
  end

  local title = meta.title and stringify(meta.title) or ""
  local subtitle = meta.subtitle and stringify(meta.subtitle) or ""

  local out = {
    title = title,
    subtitle = subtitle,
    body = { type = "doc", content = blocks_to_nodes(blocks) },
  }

  return pandoc.json.encode(out)
end
