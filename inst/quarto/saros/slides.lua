-- Slides from a chapter that is written as a page.
--
-- Each figure gets a slide of its own, with the headings above it as title.
-- Tabs become slides, and so do the figures that saros::girafe() divides a
-- tall chart into, numbered (1/2), (2/2). Text between the figures gets a
-- slide too. Tables with a `tbl-` label are left out, unless the YAML has
-- `saros-tables: true`.
--
-- This must run before Quarto makes figures and tables out of the divs with a
-- `fig-` or `tbl-` label: for PowerPoint it leaves out all of them but those
-- with one image.

if not quarto.doc.is_format("pptx") then
  return {}
end

local tables_wanted = false
local tables_left_out = 0

local slides = pandoc.List()   -- what the document becomes, in order
local titles = {}              -- the headings above, by level
local tab = nil                -- the heading of the tab
local heading_id = ""          -- of a heading that has no slide yet
local text = pandoc.List()     -- text that waits for its slide
local notes = pandoc.List()    -- speaker notes that wait for a slide
local float = nil              -- the figure or table that is read
local cell = {}                -- the output of one chunk
local in_tabset = false
local after_float = false      -- in a tab, below a figure or table

local walk

local function is_blank(block)
  return (block.t == "Para" or block.t == "Plain")
    and pandoc.utils.stringify(block):match("^%s*$") ~= nil
    and #block.content:filter(function(x) return x.t == "Image" end) == 0
end

-- The image of a paragraph with nothing else in it
local function only_image(block)
  if block.t == "Figure" then
    if #block.content ~= 1 then return nil end
    local image = only_image(block.content[1])
    if image and #image.caption == 0 and #block.caption.long > 0 then
      image.caption = pandoc.utils.blocks_to_inlines(block.caption.long)
    end
    return image
  end
  if block.t ~= "Para" and block.t ~= "Plain" then return nil end
  local found = nil
  for _, x in ipairs(block.content) do
    if x.t == "Image" and not found then
      found = x
    elseif x.t ~= "Space" and x.t ~= "SoftBreak" then
      return nil
    end
  end
  return found
end

-- The table in HTML, as gt writes it. Quarto reads it later than this.
local function html_table(block)
  if block.t ~= "RawBlock" or not block.format:match("^html")
      or not block.text:match("<table") then
    return nil
  end
  local found = nil
  pandoc.read(block.text, "html"):walk({
    Table = function(x) found = found or x end
  })
  return found
end

-- The caption of the figure or table that a default chunk template puts below
-- tabs with a caption of their own: _Question_. or _Question_ by _group_.
local function is_template_caption(block)
  if block.t ~= "Para" or #block.content < 2 then return false end
  if block.content[1].t ~= "Emph" then return false end
  local rest = pandoc.utils.stringify(pandoc.Inlines(
    block.content:filter(function(x) return x.t ~= "Emph" end)))
  return rest:match("^%s*%.$") ~= nil or rest:match("^%s*by%s*%.$") ~= nil
end

local function label_of(x)
  local id = x.identifier
  return id and id:match("^fig%-") and id or nil
end

local function add_slide(slide)
  slide.title = pandoc.List()
  local levels = pandoc.List()
  for level, _ in pairs(titles) do levels:insert(level) end
  levels:sort()
  for _, level in ipairs(levels) do
    -- The heading of the chapter has a slide of its own
    if level > 1 or #levels == 1 then
      if #slide.title > 0 then slide.title:insert(pandoc.Str(" – ")) end
      slide.title:extend(titles[level])
    end
  end
  if tab then
    if #slide.title > 0 then slide.title:insert(pandoc.Str(" – ")) end
    slide.title:extend(tab)
  end
  slide.id = heading_id
  heading_id = ""
  slide.notes = notes
  notes = pandoc.List()
  slides:insert(slide)
  return slide
end

local function flush_text()
  if #text > 0 then
    local blocks = text
    text = pandoc.List()
    add_slide({ blocks = blocks })
  end
end

local function add_item(item)
  flush_text()
  item.cell = cell
  add_slide(item)
  if float then
    item.tabbed = tab
    float.items:insert(item)
  end
end

-- Text in a figure is the caption of the images above it in the same tab. The
-- caption of the whole figure is the last text outside the output of a chunk.
local function add_text(block, direct)
  if is_blank(block) then return end
  if not float then
    if not (after_float and is_template_caption(block)) then text:insert(block) end
  elseif direct then
    float.text:insert(block)
  else
    local found = false
    for _, item in ipairs(float.items) do
      if item.tabbed == tab and not item.text then
        item.text = block
        found = true
      end
    end
    if not found then text:insert(block) end
  end
end

local function read_float(div)
  after_float = in_tabset
  if div.identifier:match("^tbl%-") and not tables_wanted then
    tables_left_out = tables_left_out + 1
    return
  end
  flush_text()
  local tab_outside = tab
  float = { items = pandoc.List(), text = pandoc.List() }
  walk(div.content, true)
  flush_text()
  tab = tab_outside
  local this = float
  float = nil

  local caption = this.text:remove()
  for _, item in ipairs(this.items) do
    item.text = item.text or caption
  end
  if #this.items > 0 and this.items[1].image then
    -- Quarto numbers a figure with one image, so references to it work and the
    -- numbers are those of the report
    this.items[1].float_id = div.identifier
  elseif #this.items == 0 and #this.text > 0 and caption then
    -- Nothing to show, and a note that says so
    this.text:insert(caption)
  end
  text:extend(this.text)
end

walk = function(blocks, direct)
  for _, block in ipairs(blocks) do
    local image = only_image(block)
    if image then
      add_item({
        image = image,
        -- From a chunk with a label and a caption
        float_id = label_of(image) or label_of(block)
      })
    elseif block.t == "Table" or html_table(block) then
      add_item({ table = html_table(block) or block })
    elseif block.t == "Header" and (float or in_tabset) then
      flush_text()
      tab = block.content
      after_float = false
    elseif block.t == "Header" then
      flush_text()
      for level, _ in pairs(titles) do
        if level >= block.level then titles[level] = nil end
      end
      titles[block.level] = block.content
      heading_id = block.identifier
      if block.level == 1 then
        slides:insert({ header = block })
        heading_id = ""
      end
    elseif block.t == "HorizontalRule" then
      flush_text()
    elseif block.t == "Div" and not float and block.identifier:match("^fig%-") then
      read_float(block)
    elseif block.t == "Div" and not float and block.identifier:match("^tbl%-") then
      read_float(block)
    elseif block.t == "Div" and block.classes:includes("notes") then
      if #text == 0 and #slides > 0 and not slides[#slides].header and heading_id == "" then
        slides[#slides].notes:insert(block)
      else
        notes:insert(block)
      end
    elseif block.t == "Div" and block.classes:includes("panel-tabset") then
      local tab_outside, in_tabset_outside = tab, in_tabset
      in_tabset = true
      walk(block.content, false)
      flush_text()
      tab, in_tabset, after_float = tab_outside, in_tabset_outside, false
    elseif block.t == "Div" and (#block.classes == 0 and not block.attributes["__quarto_custom"]
        or block.classes:find_if(function(x) return x:match("^cell") ~= nil end)) then
      if block.classes:includes("cell") then cell = {} end
      walk(block.content, false)
    elseif block.t == "RawBlock" and not block.format:match("openxml") then
      -- Page breaks and the like, which would only make an empty slide
    else
      add_text(block, direct)
    end
  end
end

-- Mark the slides of one divided figure (1/2), (2/2)
local function number_parts()
  local first = 1
  while first <= #slides do
    local last = first
    while slides[first].image and slides[last + 1] and slides[last + 1].image
        and slides[last + 1].cell == slides[first].cell
        and slides[last + 1].tabbed == slides[first].tabbed do
      last = last + 1
    end
    if last > first then
      for i = first, last do
        slides[i].title:insert(pandoc.Str(
          string.format(" (%d/%d)", i - first + 1, last - first + 1)))
      end
    end
    first = last + 1
  end
end

local function write_slide(out, slide)
  if slide.header then
    out:insert(slide.header)
    return
  end
  out:insert(pandoc.Header(2, slide.title, pandoc.Attr(slide.id)))
  local caption = slide.text and pandoc.utils.blocks_to_inlines({ slide.text }) or nil
  if slide.image then
    if slide.float_id then
      caption = caption or slide.image.caption
      slide.image.caption = {}
      slide.image.identifier = ""
      out:insert(pandoc.Div(
        { pandoc.Para({ slide.image }), pandoc.Para(caption or {}) },
        pandoc.Attr(slide.float_id)))
    else
      slide.image.caption = caption or slide.image.caption
      out:insert(pandoc.Figure({ pandoc.Plain({ slide.image }) },
        { long = { pandoc.Plain(slide.image.caption) } }))
    end
  elseif slide.table then
    if caption then slide.table.caption = { long = { pandoc.Plain(caption) } } end
    out:insert(slide.table)
  else
    out:extend(slide.blocks)
  end
  out:extend(slide.notes)
end

return { {
  Pandoc = function(doc)
    local wanted = doc.meta["saros-tables"]
    tables_wanted = wanted == true
      or (wanted ~= nil and pandoc.utils.stringify(wanted) == "true")
    walk(doc.blocks, true)
    flush_text()
    number_parts()
    local out = pandoc.List()
    for _, slide in ipairs(slides) do write_slide(out, slide) end
    if tables_left_out > 0 then
      quarto.log.output(string.format(
        "saros-pptx: left out %d table(s). Set `saros-tables: true` to include them.",
        tables_left_out))
    end
    doc.blocks = out
    return doc
  end
} }
