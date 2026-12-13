-- Responsive, static-text Snacks dashboard. No jobs, timers or extra plugins.
local M = {}
local bit = require("bit")

-- Smooth 64-step Catppuccin Macchiato warm twilight gradient:
-- rosewater (#f4dbd6) -> pink (#f5bde6) -> mauve (#c6a0f6) -> lavender (#b7bdf8)
local GRADIENT_STEPS = 64
local stops = {
  { 0xf4, 0xdb, 0xd6 }, -- rosewater
  { 0xf5, 0xbd, 0xe6 }, -- pink
  { 0xc6, 0xa0, 0xf6 }, -- mauve
  { 0xb7, 0xbd, 0xf8 }, -- lavender
}

local function sample_gradient(t)
  t = math.max(0, math.min(1, t))
  local scaled_t = t * (#stops - 1)
  local i = math.min(#stops - 1, math.floor(scaled_t) + 1)
  local f = scaled_t - (i - 1)
  local a, b = stops[i], stops[i + 1]
  local r = math.floor(a[1] + (b[1] - a[1]) * f + 0.5)
  local g = math.floor(a[2] + (b[2] - a[2]) * f + 0.5)
  local bl = math.floor(a[3] + (b[3] - a[3]) * f + 0.5)
  return string.format("#%02x%02x%02x", r, g, bl)
end

local function row_color_index(y, height)
  if height <= 1 then
    return 1
  end
  return math.floor((y - 1) / (height - 1) * (GRADIENT_STEPS - 1) + 0.5) + 1
end

local cache, scaled, scale_order = nil, {}, {}
local dots = { { 0, 0 }, { 0, 1 }, { 0, 2 }, { 1, 0 }, { 1, 1 }, { 1, 2 }, { 0, 3 }, { 1, 3 } }

local quotes = {
  "Simplicity is the soul of efficiency.",
  "Make it work, make it right, make it fast.",
  "Less, but better.",
  "First, solve the problem. Then, write code.",
  "Code is read far more often than written.",
  "Clarity over cleverness.",
  "Slow is smooth, smooth is fast.",
  "Good taste is knowing what to leave out.",
  "Small sharp tools, composed well.",
  "Focus is saying no to a hundred good ideas.",
  "A calm mind writes clean code.",
  "Measure twice, refactor once.",
  "Stay hungry, stay foolish.",
  "Done is better than perfect.",
  "Keep it simple, make it obvious.",
  "Boring technology ships on time.",
  "Think deeply, build lightly.",
  "Every bug is a missing invariant.",
  "Craft is care made visible.",
  "Read the source, trust the data.",
  "Delete code whenever you can.",
  "Optimize for understanding first.",
  "Discipline equals freedom.",
  "Quiet progress beats noisy motion.",
  "Design is how it works.",
  "Build tools that sharpen your mind.",
}

local session_quote
local function pick_quote()
  if not session_quote then
    local seed = tonumber(tostring(vim.uv.hrtime()):sub(-9)) or os.time()
    math.randomseed(seed)
    session_quote = quotes[math.random(#quotes)]
  end
  return session_quote
end

local function colors()
  for i = 1, GRADIENT_STEPS do
    local t = (i - 1) / (GRADIENT_STEPS - 1)
    vim.api.nvim_set_hl(0, "DashboardAscii" .. i, { fg = sample_gradient(t), bg = "NONE" })
  end
end
colors()
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("AsciiDashboardColors", { clear = true }),
  callback = colors,
})

local function source(self)
  local primary = self.opts.ascii_source or vim.fn.expand("~/.config/fastfetch/njz.txt")
  local path = vim.fn.filereadable(primary) == 1 and primary or vim.fn.stdpath("config") .. "/assets/njz.txt"
  local stat = vim.uv.fs_stat(path)
  if not stat then
    return nil
  end
  local signature = path .. ":" .. stat.size .. ":" .. stat.mtime.sec .. ":" .. stat.mtime.nsec
  if cache and cache.signature == signature then
    return cache
  end
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok or #lines == 0 then
    return nil
  end
  local parsed, width = {}, 0
  local total = #lines
  for y, line in ipairs(lines) do
    line = line:gsub("%$%d", "")
    local chars = vim.fn.str2list(line, true)
    parsed[#parsed + 1] = { text = line, chars = chars, color = row_color_index(y, total) }
    width = math.max(width, vim.fn.strdisplaywidth(line))
  end
  cache = { signature = signature, path = path, rows = parsed, width = width, height = #parsed }
  scaled, scale_order = {}, {}
  return cache
end

-- Resample Unicode Braille's defined 2x4 dot grid, retaining the original aspect.
-- Cache at most twelve sizes, so resizing never grows memory without a bound.
local function artwork(src, max_width, max_height)
  local scale = math.min(1, max_width / src.width, max_height / src.height)
  local width, height = math.max(1, math.floor(src.width * scale)), math.max(1, math.floor(src.height * scale))
  if width == src.width and height == src.height then
    return src.rows, width, height
  end
  local key = width .. "x" .. height
  if scaled[key] then
    return scaled[key], width, height
  end
  local pixels = src.pixels
  if not pixels then
    pixels = {}
    for y = 1, src.height * 4 do
      pixels[y] = {}
    end
    for y, row in ipairs(src.rows) do
      for x, char in ipairs(row.chars) do
        local mask = char >= 0x2800 and char <= 0x28ff and char - 0x2800 or 0
        for b, pos in ipairs(dots) do
          if bit.band(mask, bit.lshift(1, b - 1)) ~= 0 then
            pixels[(y - 1) * 4 + pos[2] + 1][(x - 1) * 2 + pos[1] + 1] = true
          end
        end
      end
    end
    src.pixels = pixels
  end
  local result = {}
  for y = 1, height do
    local chars = {}
    for x = 1, width do
      local mask = 0
      for b, pos in ipairs(dots) do
        local px, py = (x - 1) * 2 + pos[1], (y - 1) * 4 + pos[2]
        local x0 = math.floor(px * src.width / width) + 1
        local x1 = math.min(src.width * 2, math.ceil((px + 1) * src.width / width))
        local y0 = math.floor(py * src.height / height) + 1
        local y1 = math.min(src.height * 4, math.ceil((py + 1) * src.height / height))
        local on, total = 0, 0
        for sy = y0, y1 do
          for sx = x0, x1 do
            total = total + 1
            if pixels[sy][sx] then
              on = on + 1
            end
          end
        end
        if total > 0 and on / total >= 0.35 then
          mask = bit.bor(mask, bit.lshift(1, b - 1))
        end
      end
      chars[#chars + 1] = vim.fn.nr2char(0x2800 + mask)
    end
    result[y] = { text = table.concat(chars), color = row_color_index(y, height) }
  end
  if #scale_order >= 12 then
    scaled[table.remove(scale_order, 1)] = nil
  end
  scale_order[#scale_order + 1], scaled[key] = key, result
  return result, width, height
end

local function clip(text, width)
  if width <= 0 then
    return ""
  end
  if vim.fn.strdisplaywidth(text) <= width then
    return text
  end
  local out, used = {}, 0
  for _, c in ipairs(vim.fn.str2list(text, true)) do
    local char = vim.fn.nr2char(c)
    local n = vim.fn.strdisplaywidth(char)
    if used + n > width then
      break
    end
    out[#out + 1], used = char, used + n
  end
  return table.concat(out)
end

local function label(text, hl, width)
  text = clip(text, width)
  return { text = { { text, hl = hl } } }
end

local function wrap(text, width, max_lines)
  if width <= 0 then
    return {}
  end
  local lines, current = {}, ""
  for word in text:gmatch("%S+") do
    local candidate = current == "" and word or (current .. " " .. word)
    if vim.fn.strdisplaywidth(candidate) <= width then
      current = candidate
    else
      if current ~= "" then
        lines[#lines + 1] = current
        if max_lines and #lines >= max_lines then
          return lines
        end
      end
      current = clip(word, width)
    end
  end
  if current ~= "" and (not max_lines or #lines < max_lines) then
    lines[#lines + 1] = current
  end
  return lines
end

local function keyrow(item, width)
  local out = vim.tbl_extend("force", {}, item)
  -- Generated sections such as Restore Session inherit these via __index.
  for _, name in ipairs({ "key", "action", "desc", "icon", "autokey", "hidden" }) do
    out[name] = item[name]
  end
  out.section, out.padding, out.indent, out.pane, out.align = nil, nil, nil, nil, nil
  local key = item.key or ""
  local prefix = width >= 24 and ((item.icon or "") .. " ") or ""
  local room = math.max(0, width - vim.fn.strdisplaywidth(key) - 2)
  local description = clip(prefix .. (item.desc or item.file or ""), room)
  local prefix_clipped = clip(prefix, room)
  out.text = {
    { prefix_clipped, hl = "icon" },
    { description:sub(#prefix_clipped + 1), hl = "desc" },
    { string.rep(" ", math.max(1, width - vim.fn.strdisplaywidth(description) - vim.fn.strdisplaywidth(key))) },
    { clip(key, width), hl = "key" },
  }
  return out
end

local function menu(keys, width, height, rich)
  local rows = {}
  local stats = require("lazy.stats").stats()
  if rich then
    rows = { label("✦  N E O V I M", "header", width) }
    for _, qline in ipairs(wrap(pick_quote(), width, 2)) do
      rows[#rows + 1] = label(qline, "special", width)
    end
    rows[#rows + 1] = label(string.rep("─", width), "dir", width)
    rows[#rows + 1] = label("", "dir", width)
  elseif height >= #keys + 3 then
    rows = {
      label("✦  N E O V I M", "header", width),
      label(string.rep("─", width), "dir", width),
    }
  end
  for _, item in ipairs(keys) do
    rows[#rows + 1] = keyrow(item, width)
  end
  if height >= #rows + 2 then
    rows[#rows + 1] = label("", "dir", width)
    rows[#rows + 1] = label(("⚡ %d/%d plugins loaded"):format(stats.loaded, stats.count), "footer", width)
  end
  return rows
end

function M.sections(self)
  local width, height = self._size.width, vim.api.nvim_win_get_height(self.win)
  local original = self:resolve({ section = "keys" })
  local keys, hidden = {}, {}
  for _, item in ipairs(original) do
    if item.hidden then
      hidden[#hidden + 1] = item
    else
      keys[#keys + 1] = item
    end
  end
  local src, rows, mode, art_width, art_height = source(self), {}, "menu", 0, 0
  local margin = width >= 40 and 4 or 0
  local usable = math.max(1, width - margin * 2)
  if src and width >= 76 and height >= #keys + 6 then
    local menu_width, gap = 28, 5
    local max_art_w = math.min(50, usable - menu_width - gap)
    local max_art_h = math.min(22, math.max(15, math.floor(height * 0.58)))
    local art
    art, art_width, art_height = artwork(src, max_art_w, max_art_h)
    local right = menu(keys, menu_width, height - 4, height >= #keys + 10)
    local size = math.max(art_height, #right)
    local left_offset, right_offset = math.floor((size - art_height) / 2), math.floor((size - #right) / 2)
    self.opts.width = art_width + gap + menu_width
    for y = 1, size do
      local left, item = art[y - left_offset], right[y - right_offset]
      local row = item and vim.tbl_extend("force", {}, item) or {}
      row.text = {
        { left and left.text or string.rep(" ", art_width), hl = left and ("DashboardAscii" .. left.color) or "dir" },
        { string.rep(" ", gap) },
      }
      if item then
        vim.list_extend(row.text, item.text)
      end
      rows[#rows + 1] = row
    end
    mode = "side-by-side"
  else
    self.opts.width = math.min(42, usable)
    local right = menu(keys, self.opts.width, height, false)
    local available = math.min(16, height - #right - 4)
    if src and available >= 6 and usable >= 16 then
      local art
      art, art_width, art_height = artwork(src, math.min(44, usable), available)
      for _, line in ipairs(art) do
        rows[#rows + 1] = { text = { { line.text, hl = "DashboardAscii" .. line.color } }, align = "center" }
      end
      rows[#rows + 1] = label("", "dir", self.opts.width)
      mode = "stacked"
    end
    vim.list_extend(rows, right)
  end
  vim.list_extend(rows, hidden)
  self.opts.col, self.opts.row = nil, nil
  vim.b[self.buf].ascii_dashboard_layout = {
    mode = mode,
    art_width = art_width,
    art_height = art_height,
    width = self.opts.width,
    rows = #rows,
    window_width = width,
    window_height = height,
    source = src and src.path or "",
    source_signature = src and src.signature or "",
    key_count = #keys,
  }
  return rows
end

return M
