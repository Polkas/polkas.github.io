-- Add an audio player for posts/<slug>/tldr.mp3 just before the post's TL;DR.
-- Works for a "## TL;DR" heading (player goes under the heading) and for an
-- inline "TL;DR ..." paragraph (player goes above the paragraph).

local function exists(path)
  local f = io.open(path, "r")
  if f then f:close() return true end
  return false
end

local function player()
  return pandoc.RawBlock("html",
    '<div class="tldr-audio"><span class="tldr-audio-label">'
    .. '<i class="bi bi-headphones" aria-hidden="true"></i> Listen to the summary</span>'
    .. '<audio controls preload="none" src="tldr.mp3">'
    .. '<a href="tldr.mp3">Download the audio summary</a></audio></div>')
end

local function is_tldr_heading(b)
  return b.t == "Header" and pandoc.utils.stringify(b):upper():match("^%s*TL;DR%s*$")
end

local function starts_with_tldr(b)
  local blk = b
  if b.t == "BlockQuote" and #b.content > 0 then blk = b.content[1] end
  return (blk.t == "Para" or blk.t == "Plain")
    and pandoc.utils.stringify(blk):match("^%s*TL;DR")
end

function Pandoc(doc)
  local input = quarto.doc.input_file
  local dir = pandoc.path.directory(input)
  if not input:match("/posts/[^/]+/index%.qmd$") or not exists(pandoc.path.join({dir, "tldr.mp3"})) then
    return doc
  end
  for i, b in ipairs(doc.blocks) do
    if is_tldr_heading(b) then
      doc.blocks:insert(i + 1, player())
      return doc
    elseif starts_with_tldr(b) then
      doc.blocks:insert(i, player())
      return doc
    end
  end
  return doc
end
