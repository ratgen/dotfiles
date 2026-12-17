-- Offer refactoring.nvim's refactors as code actions (gra / <leader>ca) through
-- a small in-process language server. With a visual selection it offers the
-- extract refactors, otherwise the inline ones for the symbol under the cursor.

local actions = {
  extract = {
    { title = "Extract function", kind = "refactor.extract", fn = "extract_func" },
    { title = "Extract function to file", kind = "refactor.extract", fn = "extract_func_to_file" },
    { title = "Extract variable", kind = "refactor.extract", fn = "extract_var" },
  },
  inline = {
    { title = "Inline variable", kind = "refactor.inline", fn = "inline_var" },
    { title = "Inline function", kind = "refactor.inline", fn = "inline_func" },
  },
}

-- LSP position (0-based line, UTF-16 character) to a 0-based byte column
local function byte_col(bufnr, pos)
  local line = vim.api.nvim_buf_get_lines(bufnr, pos.line, pos.line + 1, false)[1] or ""
  return vim.str_byteindex(line, "utf-16", pos.character, false)
end

-- Runs client-side when an action is chosen. refactoring.nvim returns an
-- operator ("g@" / "g@l"); for extracts, the requested range is re-selected
-- through the '< '> marks so "gv" applies it to exactly that text.
vim.lsp.commands["refactoring.run"] = function(command, ctx)
  local fn, range = unpack(command.arguments)
  local keys = require("refactoring")[fn]()
  if range then
    local bufnr = ctx.bufnr
    local s, e = range.start, range["end"]
    -- The LSP end is exclusive; the '> mark is inclusive
    local end_line, end_col = e.line, byte_col(bufnr, e) - 1
    if end_col < 0 then
      end_line = end_line - 1
      end_col = math.max(#vim.api.nvim_buf_get_lines(bufnr, end_line, end_line + 1, false)[1] - 1, 0)
    end
    vim.api.nvim_buf_set_mark(bufnr, "<", s.line + 1, byte_col(bufnr, s), {})
    vim.api.nvim_buf_set_mark(bufnr, ">", end_line + 1, end_col, {})
    keys = "gv" .. keys
  end
  vim.api.nvim_feedkeys(keys, "n", false)
end

local function wants_refactor(only)
  if not only then return true end
  for _, kind in ipairs(only) do
    if kind == "refactor" or vim.startswith(kind, "refactor.") then return true end
  end
  return false
end

local function code_actions(params)
  if not wants_refactor(params.context and params.context.only) then return {} end
  local r = params.range
  local has_selection = r.start.line ~= r["end"].line or r.start.character ~= r["end"].character
  return vim.tbl_map(function(a)
    return {
      title = a.title,
      kind = a.kind,
      command = { title = a.title, command = "refactoring.run", arguments = { a.fn, has_selection and r or nil } },
    }
  end, has_selection and actions.extract or actions.inline)
end

local function server(dispatchers)
  local closing = false
  local request_id = 0
  return {
    request = function(method, params, callback)
      request_id = request_id + 1
      local result
      if method == "initialize" then
        result = { capabilities = { codeActionProvider = true } }
      elseif method == "textDocument/codeAction" then
        result = code_actions(params)
      end
      vim.schedule(function() callback(nil, result) end)
      return true, request_id
    end,
    notify = function(method)
      if method == "exit" then dispatchers.on_exit(0, 15) end
      return true
    end,
    is_closing = function() return closing end,
    terminate = function() closing = true end,
  }
end

vim.lsp.config("refactoring", {
  cmd = server,
  -- Languages refactoring.nvim supports
  filetypes = {
    "c", "cpp", "cs", "go", "java", "javascript", "javascriptreact", "typescript",
    "typescriptreact", "lua", "php", "ps1", "python", "ruby", "vim",
  },
})
vim.lsp.enable("refactoring")
