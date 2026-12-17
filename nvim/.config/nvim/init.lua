-- ~/.config/nvim/init.lua
-- Needs Neovim 0.12 or newer, plus git and clangd.

-- Set before any mappings so <leader> is the space bar
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- ---------- Options ----------
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"      -- keep text from shifting when errors appear
vim.o.cursorline = true
vim.o.scrolloff = 8
vim.o.wrap = false

vim.o.expandtab = true        -- spaces instead of tabs
vim.o.shiftwidth = 4
vim.o.tabstop = 4

vim.o.ignorecase = true       -- searches ignore case...
vim.o.smartcase = true        -- ...unless you type a capital
vim.o.undofile = true         -- undo still works after reopening a file
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.winborder = "rounded"   -- borders on hover and diagnostic popups

-- ---------- Plugins (built-in manager) ----------
-- Asks to install on first launch. Update later with :lua vim.pack.update()
vim.pack.add({ "https://github.com/gbprod/nord.nvim" })

-- ---------- Nord ----------
vim.o.termguicolors = true
local has_nord, nord = pcall(require, "nord")
if has_nord then
  nord.setup({
    transparent = false,      -- true = let kitty's background show through
    errors = { mode = "fg" },
  })
  vim.cmd.colorscheme("nord")
end

-- ---------- Word keys ----------
local map = vim.keymap.set

-- Ctrl+Left / Ctrl+Right already move by word in insert mode. In normal mode
-- they skip to the next space by default, so make them stop at punctuation too.
map({ "n", "x", "o" }, "<C-Left>", "b", { desc = "Previous word" })
map({ "n", "x", "o" }, "<C-Right>", "w", { desc = "Next word" })

-- Ctrl+Backspace. Some terminals send it as Ctrl+H, so map both.
-- <C-g>u makes each deletion its own undo step.
map("i", "<C-BS>", "<C-g>u<C-w>", { desc = "Delete previous word" })
map("i", "<C-h>", "<C-g>u<C-w>", { desc = "Delete previous word" })
map("c", "<C-BS>", "<C-w>", { desc = "Delete previous word" })
map("c", "<C-h>", "<C-w>", { desc = "Delete previous word" })
map("n", "<C-BS>", "db", { desc = "Delete previous word" })

-- Ctrl+Delete
map("i", "<C-Del>", "<C-g>u<C-\\><C-o>dw", { desc = "Delete next word" })
map("n", "<C-Del>", "dw", { desc = "Delete next word" })

map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- ---------- Errors and warnings ----------
vim.diagnostic.config({
  virtual_text = true,        -- show messages at the end of the line
  severity_sort = true,
})
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show full error" })

-- ---------- C++ (clangd) ----------
vim.lsp.config("clangd", {
  cmd = { "clangd", "--clang-tidy", "--completion-style=detailed" },
  filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
  root_markers = {
    ".clangd",
    "compile_commands.json",
    "compile_flags.txt",
    ".clang-tidy",
    ".clang-format",
    ".git",
  },
})
vim.lsp.enable("clangd")

-- ---------- Completion ----------
vim.o.completeopt = "menuone,noselect,popup,fuzzy"

-- Tab / Shift+Tab move through the menu, or act normally when it's closed.
-- Inside an inserted function call they jump between its arguments.
map({ "i", "s" }, "<Tab>", function()
  if vim.fn.pumvisible() == 1 then return "<C-n>" end
  if vim.snippet.active({ direction = 1 }) then
    return "<Cmd>lua vim.snippet.jump(1)<CR>"
  end
  return "<Tab>"
end, { expr = true, desc = "Next completion or argument" })

map({ "i", "s" }, "<S-Tab>", function()
  if vim.fn.pumvisible() == 1 then return "<C-p>" end
  if vim.snippet.active({ direction = -1 }) then
    return "<Cmd>lua vim.snippet.jump(-1)<CR>"
  end
  return "<S-Tab>"
end, { expr = true, desc = "Previous completion or argument" })

-- Enter accepts the selected entry; with nothing selected it's a new line
map("i", "<CR>", function()
  if vim.fn.pumvisible() == 1 then
    if vim.fn.complete_info({ "selected" }).selected ~= -1 then
      return "<C-y>"
    end
    return "<C-e><CR>"
  end
  return "<CR>"
end, { expr = true, desc = "Accept completion" })

-- ---------- Set up when a language server attaches ----------
-- Neovim already provides:
--   K hover   grn rename   grr references   gra code action
--   gri implementation   grt type definition   gO symbols   [d ]d errors
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("my.lsp", { clear = true }),
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    local function lmap(lhs, rhs, desc)
      map("n", lhs, rhs, { buffer = ev.buf, desc = desc })
    end

    lmap("gd", vim.lsp.buf.definition, "Go to definition")
    lmap("gD", vim.lsp.buf.declaration, "Go to declaration")
    lmap("<leader>f", function() vim.lsp.buf.format() end, "Format file")
    lmap("<leader>i", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
    end, "Toggle inline type hints")

    if client:supports_method("textDocument/completion") then
      -- Suggest on every letter, not only after . -> and ::
      local chars = {}
      for i = 32, 126 do chars[#chars + 1] = string.char(i) end
      client.server_capabilities.completionProvider.triggerCharacters = chars
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end

    if client.name == "clangd" then
      lmap("<leader>h", function()
        local params = vim.lsp.util.make_text_document_params(ev.buf)
        client:request("textDocument/switchSourceHeader", params, function(err, uri)
          if err then
            vim.notify(tostring(err), vim.log.levels.ERROR)
          elseif not uri or uri == "" then
            vim.notify("No matching source/header found")
          else
            vim.cmd.edit(vim.fn.fnameescape(vim.uri_to_fname(uri)))
          end
        end, ev.buf)
      end, "Switch between .cpp and .h")
    end
  end,
})
