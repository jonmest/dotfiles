-- =====================================================================
-- Minimal Neovim IDE (Rust‑first). Clean and tight; batteries-included.
-- - Plugin manager: lazy.nvim
-- - LSP: rust-analyzer via rustaceanvim + mason for tooling
-- - Completion: nvim-cmp (no snippets needed)
-- - Treesitter: fast syntax highlight/indent
-- - Quality-of-life: telescope, lualine, nvim-tree, toggleterm, autopairs
-- =====================================================================

-- ---------------- Core ----------------
vim.g.mapleader = " "
-- Disable rust.vim's built-in format-on-save; we drive rustfmt via conform
-- after our own import cleanup, and rust.vim's BufWritePre hook otherwise
-- fights that pipeline. Must be set before the rust ftplugin loads.
vim.g.rustfmt_autosave = 0
vim.g.loaded_rust_vim_plugin_autosave = 1
vim.opt.termguicolors = true
-- Terminal nvim inherits the terminal's font (WezTerm: Iosevka Term), so
-- this only matters for GUI frontends like Neovide.
if vim.g.neovide then
  vim.opt.guifont = "Iosevka Term:h13"
end
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.mouse = "a"
vim.opt.updatetime = 250
vim.opt.clipboard = "unnamedplus"
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.opt.ignorecase = true
vim.opt.smartcase  = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.scrolloff  = 6
vim.opt.undofile   = true
-- Persistent undo replaces swap's safety net; disable swap so killing nvim
-- uncleanly (closing a terminal/multiplexer pane, dropped SSH, reboot) no
-- longer leaves orphaned .swp files that nag on the next open.
vim.opt.swapfile   = false
vim.opt.cursorline = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4

-- ---------------- Auto-reload files changed on disk ----------------
-- `autoread` lets Neovim pick up external edits (e.g. `pnpm install`
-- rewriting package.json / pnpm-lock.yaml) — but only re-checks the file on
-- certain triggers. The autocmd below forces a check whenever we re-focus the
-- terminal, switch buffers, or simply idle (CursorHold fires after
-- `updatetime` = 250ms). FileChangedShellPost then notifies on reload.
vim.opt.autoread = true
local reload_grp = vim.api.nvim_create_augroup("AutoReadOnDiskChange", { clear = true })
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI", "TermClose", "TermLeave" }, {
  group = reload_grp,
  callback = function()
    -- Don't clobber the command line / a buffer you're actively editing in a
    -- modal prompt; checktime is a no-op for unmodified buffers anyway.
    if vim.fn.mode() ~= "c" then
      vim.cmd("checktime")
    end
  end,
})
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = reload_grp,
  callback = function()
    vim.notify("File changed on disk — buffer reloaded", vim.log.levels.INFO)
  end,
})

-- ---------------- Bootstrap lazy.nvim ----------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

-- ---------------- Plugins ----------------
require("lazy").setup({
  -- vague kept as fallback if needed
  { "vague-theme/vague.nvim", lazy = true },

  {
    "projekt0n/github-nvim-theme",
    name = "github-theme",
    priority = 1000,
    config = function()
      require("github-theme").setup({})
    end,
  },


{
  "numToStr/Comment.nvim",
  config = function()
    -- Default mappings: gcc / gc{motion} / visual gc for line comments,
    -- gbc / gb{motion} / visual gb for block comments. These used to be
    -- <leader>c / <leader>b, which clashed with the <leader>c… code group.
    require("Comment").setup()
  end
},

  -- Lightbulb in the sign column when the cursor line has code actions
  {
    "kosayoda/nvim-lightbulb",
    event = "LspAttach",
    opts = {
      autocmd = { enabled = true },
      -- Above diagnostic signs (10–13 with severity_sort), so the bulb wins
      -- on error lines, which are where quick fixes usually are. The error
      -- itself is still shown inline by tiny-inline-diagnostic.
      sign = { enabled = true, text = "💡", priority = 20 },
    },
  },



  -- File explorer & terminal
  {     
        "nvim-tree/nvim-tree.lua", 
        dependencies = { "nvim-tree/nvim-web-devicons" }, 
        
    },
  "akinsho/toggleterm.nvim",

  -- Fuzzy find & statusline
  { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" } },
  "nvim-lualine/lualine.nvim",

  -- Completion
  "hrsh7th/nvim-cmp",
  "hrsh7th/cmp-nvim-lsp",
  "hrsh7th/cmp-buffer",
  "hrsh7th/cmp-path",
  {
      "rachartier/tiny-inline-diagnostic.nvim",
      event = "VeryLazy",
      priority = 1000,
  }, 
  "windwp/nvim-spectre",
  {
    "mg979/vim-visual-multi",
    init = function()
      vim.g.VM_default_mappings = 0
      vim.g.VM_maps = {
        ["Find Under"]         = "<C-n>",
        ["Find Subword Under"] = "<C-n>",
        ["Add Cursor Up"]      = "<M-k>",
        ["Add Cursor Down"]    = "<M-j>",
        ["Select All"]         = "<leader>m",
        ["Visual All"]         = "<leader>m",
        ["Skip Region"]        = "<C-x>",
        ["Remove Region"]      = "<C-p>",
      }
    end,
  },

  -- Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    -- textobjects must track the same branch as the core (master); its `main`
    -- branch is a rewrite incompatible with the nvim-treesitter.configs API.
    dependencies = {
      { "nvim-treesitter/nvim-treesitter-textobjects", branch = "master" },
    },
    opts = {
      ensure_installed = { "lua", "vim", "bash", "json", "toml", "rust", "ocaml", "ocaml_interface", "go", "gomod", "gosum", "gowork", "roc", "java", "kotlin", "gleam", "scala" },
      highlight = { enable = true, additional_vim_regex_highlighting = false },
      indent = { enable = true, disable = { "ocaml" } },
      -- Function/impl-aware motions and text objects (great for Rust impl blocks)
      textobjects = {
        select = {
          enable = true,
          lookahead = true,
          keymaps = {
            ["af"] = "@function.outer",
            ["if"] = "@function.inner",
            ["ac"] = "@class.outer",   -- impl / struct / enum block
            ["ic"] = "@class.inner",
            ["aa"] = "@parameter.outer",
            ["ia"] = "@parameter.inner",
          },
        },
        move = {
          enable = true,
          set_jumps = true,
          goto_next_start     = { ["]m"] = "@function.outer", ["]]"] = "@class.outer" },
          goto_previous_start = { ["[m"] = "@function.outer", ["[["] = "@class.outer" },
        },
      },
    },
    config = function(_, opts) require("nvim-treesitter.configs").setup(opts) end,
  },

  -- Format on save
  "stevearc/conform.nvim",

  -- Autopairs
  "windwp/nvim-autopairs",

  -- LSP tooling (install servers/debuggers/formatters via :Mason)
  { "williamboman/mason.nvim", opts = {} },
  { "williamboman/mason-lspconfig.nvim" },
    { "neovim/nvim-lspconfig" },
  -- Auto-install the servers/formatters below on startup (run_on_start) so
  -- there's no per-language :MasonInstall ritual — the Zed/VSCode experience.
  -- New language? Add its Mason package name here and restart.
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = {
        -- LSP servers
        "lua-language-server",
        "typescript-language-server",
        "gopls",
        "jdtls",
        "pyright",
        -- Formatters/linters. conform resolves these from PATH, and Mason's
        -- bin dir is on PATH, so no wiring needed on the conform side.
        "stylua",
        "jq",
        "goimports",
        "gofumpt",
        "google-java-format",
        "ktlint",
        "biome",
        "ruff",
      },
      run_on_start = true,
      auto_update = true,
      -- Raw Mason package names are listed above, so don't let the
      -- integrations re-interpret them as lspconfig/null-ls/dap names.
      -- Servers are enabled manually via vim.lsp.enable() further below.
      integrations = {
        ["mason-lspconfig"] = false,
        ["mason-null-ls"] = false,
        ["mason-nvim-dap"] = false,
      },
    },
  },
  -- Deliberately NOT Mason-managed: rust-analyzer/rustfmt (rustaceanvim +
  -- rustup), ocamllsp/ocamlformat (opam project-local switch), kotlin-lsp
  -- (install.sh; Mason's build expires), roc (CLI on PATH), gleam (no Mason
  -- package; compiler from the system package manager), metals (coursier:
  -- `cs install metals`). Syntax highlighting is treesitter's job, not
  -- Mason's — see ensure_installed in the nvim-treesitter block above.

  -- Rust first-class experience (successor to rust-tools)
  -- Exposes :RustLsp commands and config via vim.g.rustaceanvim
  -- No version pin: track the latest release, which targets Neovim 0.11's
  -- LSP API (the old ^4 line used a deprecated make_position_params call).
  { "mrcjkb/rustaceanvim", version = false },

  -- Cargo.toml dependency management: inline version hints + upgrade actions
  {
    "saecki/crates.nvim",
    tag = "stable",
    event = { "BufRead Cargo.toml" },
    config = function()
      require("crates").setup({
        completion = { cmp = { enabled = true } },
      })
    end,
  },

  -- Diagnostics / quickfix / references panel
  {
    "folke/trouble.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {},
  },

  -- Leader-key discoverability popup
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = { spec = { { "<leader>c", group = "code" } } },
  },

  -- Debugging (nvim-dap). codelldb installed via :Mason; rustaceanvim's
  -- :RustLsp debuggables drives this for Rust.
  { "mfussenegger/nvim-dap" },
  {
    "rcarriga/nvim-dap-ui",
    dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
    config = function()
      local dap, dapui = require("dap"), require("dapui")
      dapui.setup()
      dap.listeners.before.attach.dapui_config = function() dapui.open() end
      dap.listeners.before.launch.dapui_config = function() dapui.open() end
      dap.listeners.before.event_terminated.dapui_config = function() dapui.close() end
      dap.listeners.before.event_exited.dapui_config = function() dapui.close() end
    end,
  },
}, { ui = { border = "rounded" } })

-- ---------------- UI: tree + term + theme ----------------
require("nvim-tree").setup({ view = { width = 30, side = "left" }, renderer = { group_empty = true }, hijack_cursor = true, filters = {
    dotfiles = false,
    custom = { "node_modules", ".git", ".cargo" },
  }, })
vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { silent = true, desc = "Toggle file explorer" })

require("toggleterm").setup({
  direction = "horizontal",
  open_mapping = [[<C-\>]],
  size = function() return math.floor(vim.o.lines * 0.33) end,
})
vim.keymap.set("n", "<leader>tt", ":ToggleTerm<CR>", { silent = true, desc = "Toggle terminal" })

-- bacon: background `cargo clippy` watcher in a dedicated float. Recompiles on
-- save and shows errors instantly without blocking the editor. Requires the
-- `bacon` binary (cargo install bacon).
local bacon_term
vim.keymap.set("n", "<leader>tb", function()
  if not bacon_term then
    bacon_term = require("toggleterm.terminal").Terminal:new({
      cmd = "bacon clippy",
      direction = "float",
      float_opts = { border = "rounded" },
      hidden = true,
    })
  end
  bacon_term:toggle()
end, { silent = true, desc = "Toggle bacon (cargo clippy watcher)" })

require("lualine").setup({ options = { theme = "warm_onedark", section_separators = "", component_separators = "" } })

vim.o.background = "dark"
vim.cmd.colorscheme("warm_onedark")

-- Transparent background (relies on terminal opacity, e.g. wezterm window_background_opacity)
local function make_transparent()
  for _, group in ipairs({
    "Normal", "NormalNC", "NormalFloat", "FloatBorder", "FloatTitle",
    "SignColumn", "LineNr", "EndOfBuffer", "VertSplit", "WinSeparator",
    "StatusLine", "StatusLineNC", "TabLine", "TabLineFill",
    "NeoTreeNormal", "NeoTreeNormalNC", "NeoTreeEndOfBuffer",
    "TelescopeNormal", "TelescopeBorder",
  }) do
    vim.api.nvim_set_hl(0, group, { bg = "none", ctermbg = "none" })
  end
end
make_transparent()
vim.api.nvim_create_autocmd("ColorScheme", { callback = make_transparent })

-- ---------------- Diagnostics UX ----------------
vim.diagnostic.config({
  --virtual_text = { prefix = "●", spacing = 2 },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = { border = "rounded" },
})
vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Prev diagnostic" })
vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Next diagnostic" })
vim.keymap.set("n", "<leader>dd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
vim.keymap.set("n", "<leader>dq", vim.diagnostic.setqflist, { desc = "Diagnostics → quickfix" })

-- Trouble: diagnostics / references panels
vim.keymap.set("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", { desc = "Trouble: workspace diagnostics" })
vim.keymap.set("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", { desc = "Trouble: buffer diagnostics" })
vim.keymap.set("n", "<leader>xr", "<cmd>Trouble lsp_references toggle<CR>", { desc = "Trouble: references" })
vim.keymap.set("n", "<leader>xs", "<cmd>Trouble symbols toggle<CR>", { desc = "Trouble: symbols" })
vim.keymap.set("n", "<leader>xq", "<cmd>Trouble qflist toggle<CR>", { desc = "Trouble: quickfix" })
local spectre = require("spectre")
vim.keymap.set("n", "<leader>sr", spectre.toggle, { desc = "Spectre: search & replace" })
vim.keymap.set("n", "<leader>sw", function() spectre.open_visual({ select_word = true }) end,
  { desc = "Spectre: current word" })
-- ---------------- OCaml LSP ----------------
-- Launch ocamllsp through `opam exec` so it resolves to the *project-local*
-- switch (the one with a matching `_opam/`), not whatever ocamllsp happens to
-- be first on PATH. This avoids "Compiler version mismatch" errors when the
-- project switch's compiler is newer than the global/default switch's.
vim.lsp.config("ocamllsp", {
  cmd = { "opam", "exec", "--", "ocamllsp" },
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
})
-- ocaml-lsp is intentionally NOT installed via Mason: a Mason-built server is
-- compiled against one fixed compiler and breaks on projects using a different
-- switch. opam installs a switch-matched server, and `opam exec` above picks
-- the right one per project. Enable it explicitly since mason-lspconfig only
-- auto-enables Mason-managed servers.
vim.lsp.enable("ocamllsp")

-- ---------------- Completion (no snippets) ----------------
local cmp = require("cmp")
cmp.setup({
  mapping = cmp.mapping.preset.insert({
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<Tab>"]     = cmp.mapping(function(fallback)
      if cmp.visible() then cmp.confirm({ select = true }) else fallback() end
    end, { "i", "s" }),
    ["<S-Tab>"]   = cmp.mapping(function(fallback)
      if cmp.visible() then cmp.select_prev_item() else fallback() end
    end, { "i", "s" }),
  }),
  sources = cmp.config.sources({ { name = "nvim_lsp" } }, { { name = "buffer" }, { name = "path" } }),
  window = {
    completion = cmp.config.window.bordered(),
    documentation = false --cmp.config.window.bordered(),
  },
})

-- Cargo.toml: add the crates source for dependency-version completion.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "toml",
  callback = function()
    cmp.setup.buffer({
      sources = cmp.config.sources(
        { { name = "crates" }, { name = "nvim_lsp" } },
        { { name = "buffer" }, { name = "path" } }
      ),
    })
  end,
})

-- ---------------- Formatting ----------------
-- Use Biome for JS/TS, but only in projects that actually have a Biome config.
-- Returning {} elsewhere lets conform fall back to the LSP formatter, so other
-- TypeScript projects keep their current behaviour. Biome runs the
-- project-local binary (node_modules) and reads the project's biome.json (e.g.
-- 2-space), which the ts_ls LSP fallback ignored while reindenting to 4 spaces.
local function biome_if_configured(bufnr)
  local found = vim.fs.find(
    { "biome.json", "biome.jsonc" },
    { upward = true, path = vim.api.nvim_buf_get_name(bufnr) }
  )
  if #found > 0 then
    return { "biome-check" }
  end
  return {}
end

require("conform").setup({
  formatters_by_ft = {
    rust = { "rustfmt" },
    lua  = { "stylua" },
    json = { "jq" },
    ocaml = { "ocamlformat" },
    -- goimports runs first (adds/removes & groups imports), then gofumpt
    -- applies the stricter-than-gofmt formatting pass.
    go = { "goimports", "gofumpt" },
    -- conform's built-in `roc` formatter calls `roc format`, which the new
    -- compiler renamed to `roc fmt`; override the args (see formatters below).
    roc = { "roc" },
    java = { "google-java-format" },
    kotlin = { "ktlint" },
    gleam = { "gleam" },
    javascript = biome_if_configured,
    javascriptreact = biome_if_configured,
    typescript = biome_if_configured,
    typescriptreact = biome_if_configured,
  },
  formatters = {
    roc = { args = { "fmt", "--stdin" } },
    gleam = { command = "gleam", args = { "format", "--stdin" } },
  },
})

-- Web filetypes use 2-space indentation. The global default is 4 (for Rust and
-- Go), so override it per buffer to match Biome and Prettier conventions.
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "javascript", "javascriptreact", "typescript", "typescriptreact", "json", "jsonc", "css", "html", "gleam", "scala" },
  callback = function(args)
    vim.bo[args.buf].shiftwidth = 2
    vim.bo[args.buf].tabstop = 2
    vim.bo[args.buf].softtabstop = 2
  end,
})
-- Format-on-save for non-Rust filetypes. Rust is handled by its own hook
-- below (clean imports first, then format), so exclude it here to avoid a
-- redundant pre-cleanup rustfmt pass. Cleared group prevents stacking.
local fmt_grp = vim.api.nvim_create_augroup("FormatOnSave", { clear = true })
vim.api.nvim_create_autocmd("BufWritePre", {
  group = fmt_grp,
  callback = function(args)
    if vim.bo[args.buf].filetype == "rust" then return end
    require("conform").format({ bufnr = args.buf, async = false, lsp_fallback = true })
  end,
})

-- ---------------- Rust: organize/clean imports ----------------
-- Synchronously apply rust-analyzer's "Remove all unused imports" action (and
-- any other matching assists), then let rustfmt sort/format. rust-analyzer
-- serves these as `quickfix`/`source.*` kinds over the whole-buffer range, so
-- we request across the entire document rather than at the cursor.
local function rust_clean_imports(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local client = vim.lsp.get_clients({ bufnr = bufnr, name = "rust-analyzer" })[1]
  if not client then return end
  local enc = client.offset_encoding or "utf-8"

  local params = {
    textDocument = vim.lsp.util.make_text_document_params(bufnr),
    range = {
      start = { line = 0, character = 0 },
      ["end"] = { line = vim.api.nvim_buf_line_count(bufnr), character = 0 },
    },
    -- NOTE: do NOT pass vim.diagnostic.get() here. That returns Neovim's
    -- internal diagnostic shape (lnum/col/...), not the LSP wire format with
    -- a `range` field; rust-analyzer fails to deserialize it and rejects the
    -- whole request (-32602 missing field `range`). rust-analyzer computes its
    -- own diagnostics for the quickfix, so an empty list is correct.
    context = {
      diagnostics = {},
      only = { "quickfix", "source" },
    },
  }
  local results = vim.lsp.buf_request_sync(bufnr, "textDocument/codeAction", params, 1500)

  -- Titles we apply automatically. Anchored so we don't fire on unrelated
  -- single-import quickfixes that happen to share the "unused import" wording.
  local function should_apply(title)
    title = (title or ""):lower()
    return title:find("remove all unused imports", 1, true)
      or title:find("organize imports", 1, true)
  end

  for _, res in pairs(results or {}) do
    for _, action in ipairs(res.result or {}) do
      if should_apply(action.title) then
        if not action.edit and action.data then
          -- Action needs resolving before it carries an edit.
          local ok, resolved = pcall(function()
            return client:request_sync("codeAction/resolve", action, 1500, bufnr)
          end)
          if ok and resolved and resolved.result then action = resolved.result end
        end
        if action.edit then
          vim.lsp.util.apply_workspace_edit(action.edit, enc)
        elseif type(action.command) == "table" then
          client:exec_cmd(action.command, { bufnr = bufnr })
        end
      end
    end
  end
end

-- Live diagnostic: run :RustImportsDebug in a buffer where the cleanup isn't
-- working. It reports each step so we can see exactly where it fails.
vim.api.nvim_create_user_command("RustImportsDebug", function()
  local bufnr = vim.api.nvim_get_current_buf()
  local msgs = {}
  local function p(s) msgs[#msgs + 1] = s end
  local client = vim.lsp.get_clients({ bufnr = bufnr, name = "rust-analyzer" })[1]
  p("rust-analyzer attached: " .. tostring(client ~= nil))
  if not client then
    vim.notify(table.concat(msgs, "\n"), vim.log.levels.WARN)
    return
  end
  local enc = client.offset_encoding or "utf-8"
  local params = {
    textDocument = vim.lsp.util.make_text_document_params(bufnr),
    range = { start = { line = 0, character = 0 }, ["end"] = { line = vim.api.nvim_buf_line_count(bufnr), character = 0 } },
    context = { diagnostics = {}, only = { "quickfix", "source" } },
  }
  local results = vim.lsp.buf_request_sync(bufnr, "textDocument/codeAction", params, 2000)
  local matched = false
  for cid, res in pairs(results or {}) do
    if res.error then p("client " .. cid .. " ERROR: " .. vim.inspect(res.error)) end
    for _, a in ipairs(res.result or {}) do
      local t = (a.title or ""):lower()
      if t:find("remove all unused imports", 1, true) or t:find("organize imports", 1, true) then
        matched = true
        p("MATCH: '" .. a.title .. "' (edit=" .. tostring(a.edit ~= nil) .. ", data=" .. tostring(a.data ~= nil) .. ")")
      end
    end
  end
  if not matched then p("No 'Remove all unused imports' action offered. Run :RustAnalyzer status / check :LspInfo.") end
  vim.notify(table.concat(msgs, "\n"), vim.log.levels.INFO)
end, { desc = "Diagnose Rust import cleanup" })

-- Cleared augroup so re-sourcing the config never stacks duplicate hooks
-- (duplicates race each other and can leave imports half-cleaned).
local rust_save_grp = vim.api.nvim_create_augroup("RustCleanImportsOnSave", { clear = true })
vim.api.nvim_create_autocmd("BufWritePre", {
  group = rust_save_grp,
  pattern = "*.rs",
  callback = function(args)
    -- Clean imports first, THEN format, so rustfmt sorts the final set.
    rust_clean_imports(args.buf)
    require("conform").format({ bufnr = args.buf, async = false, lsp_fallback = true })
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "rust",
  callback = function(args)
    vim.keymap.set("n", "<leader>oi", function()
      rust_clean_imports(args.buf)
      require("conform").format({ async = false, lsp_fallback = true })
    end, { buffer = args.buf, silent = true, desc = "Rust: organize & clean imports" })
  end,
})

-- ---------------- LSP: Common on_attach & capabilities ----------------
local capabilities = require("cmp_nvim_lsp").default_capabilities()

local function on_attach(client, bufnr)
  local map = function(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
  end
  -- Essentials
  map("n", "gd", vim.lsp.buf.definition, "Go to definition")
  map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
  map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
  map("n", "gr", vim.lsp.buf.references, "List references")
  map("n", "E",  vim.lsp.buf.hover, "Hover docs")
  map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
  -- <leader>c… is the code group (which-key shows it as "code")
  map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
  map({ "n", "v" }, "<leader>a", vim.lsp.buf.code_action, "Code action")
  map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
  map("n", "<leader>f", function() vim.lsp.buf.format({ async = false }) end, "Format buffer")
  -- Inlay hints toggle
  map("n", "<leader>ih", function()
    local b = vim.api.nvim_get_current_buf()
    local enabled = vim.lsp.inlay_hint.is_enabled and vim.lsp.inlay_hint.is_enabled(b)
    vim.lsp.inlay_hint.enable(not enabled, { bufnr = b })
  end, "Toggle inlay hints")
end

-- Apply the LSP keymaps to every server, however it was started. Passing
-- on_attach per server silently misses any server configured without it
-- (that's how OCaml ended up with no <leader>a / E / gd).
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    on_attach(vim.lsp.get_client_by_id(args.data.client_id), args.buf)
  end,
})

-- Docs pop up when the mouse or cursor rests on a symbol (lua/auto_hover.lua)
local auto_hover = require("auto_hover")
auto_hover.setup()
vim.keymap.set("n", "<leader>ch", function() auto_hover.toggle("cursor") end, { desc = "Toggle cursor auto-hover" })
vim.keymap.set("n", "<leader>cH", function() auto_hover.toggle("mouse") end, { desc = "Toggle mouse auto-hover" })

-- ---------------- TypeScript / JavaScript ----------------
vim.lsp.config("ts_ls", {
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
  root_markers = { "tsconfig.json", "package.json", ".git" },
  capabilities = capabilities,
})
vim.lsp.enable("ts_ls")

-- ---------------- Go (first class) ----------------
-- Install gopls via :Mason (or `go install golang.org/x/tools/gopls@latest`).
-- Formatting is handled by conform (goimports + gofumpt), so gopls formatting
-- is left off to avoid a duplicate/competing pass on save.
vim.lsp.config("gopls", {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  root_markers = { "go.work", "go.mod", ".git" },
  capabilities = capabilities,
  settings = {
    gopls = {
      gofumpt = true,
      staticcheck = true,
      usePlaceholders = true,
      analyses = {
        unusedparams = true,
        unusedwrite = true,
        nilness = true,
        shadow = true,
      },
      hints = {
        assignVariableTypes = true,
        compositeLiteralFields = true,
        constantValues = true,
        functionTypeParameters = true,
        parameterNames = true,
        rangeVariableTypes = true,
      },
    },
  },
})
vim.lsp.enable("gopls")

-- ---------------- Roc ----------------
-- Use the language server built into the `roc` CLI on PATH (`roc
-- experimental-lsp`), NOT Mason's roc_language_server: Mason's package is
-- pinned to a 2025 nightly of the old compiler, which rejects headerless
-- files and other newer syntax with "Failed to parse Roc source file".
-- Keeping the server and CLI the same binary keeps them in sync.
-- Neovim 0.11 detects the `roc` filetype natively and nvim-lspconfig ships a
-- roc_ls definition; enable it explicitly (mason-lspconfig's automatic_enable
-- isn't set up here, so nothing enables it for us).
vim.lsp.config("roc_ls", {
  cmd = { "roc", "experimental-lsp" },
  capabilities = capabilities,
})
vim.lsp.enable("roc_ls")

-- ---------------- Java (JDK 25 via SDKMAN) ----------------
-- Install with `:MasonInstall jdtls google-java-format`. jdtls itself runs on
-- whatever `java` is on PATH (SDKMAN's current = 25, which satisfies its
-- 21+ requirement). The lspconfig default cmd already gives each project its
-- own -data workspace under stdpath("cache"). We register the SDKMAN JDK as a
-- named runtime so projects that declare `--release 25` / toolchain 25 resolve
-- it without a per-project settings file.
-- Formatting is handled by conform (google-java-format), so jdtls' own
-- formatter is left alone to avoid a competing pass on save.
local sdkman_java = vim.fn.expand("$HOME/.sdkman/candidates/java/current")
vim.lsp.config("jdtls", {
  capabilities = capabilities,
  settings = {
    java = {
      configuration = {
        runtimes = {
          { name = "JavaSE-25", path = sdkman_java, default = true },
        },
      },
      -- Surface unused/nullness-style hints the same way we do for gopls.
      inlayHints = { parameterNames = { enabled = "all" } },
      signatureHelp = { enabled = true },
      completion = { favoriteStaticMembers = { "org.junit.jupiter.api.Assertions.*" } },
    },
  },
})
vim.lsp.enable("jdtls")

-- ---------------- Kotlin ----------------
-- Compiler: `sdk install kotlin`. Formatter: `:MasonInstall ktlint`.
-- Server: JetBrains' official kotlin-lsp (IntelliJ's Kotlin plugin, headless),
-- installed by install.sh (install_kotlin_lsp) to ~/.local/share/kotlin-lsp
-- and symlinked as `kotlin-lsp` on PATH. It is deliberately NOT the Mason
-- package: kotlin-lsp ships on IntelliJ EAP builds that expire after ~30
-- days ("This build of intellij-server has expired"), and Mason's registry
-- lags behind JetBrains' download server, so the Mason build is frequently
-- already dead. When it expires, re-run install_kotlin_lsp with a newer
-- version (see https://github.com/Kotlin/kotlin-lsp/blob/main/RELEASES.md).
-- It needs a Gradle/Maven project root, matching lspconfig's root_markers;
-- loose .kt files get treesitter highlighting + ktlint formatting but no LSP.
vim.lsp.config("kotlin_lsp", {
  cmd = { "kotlin-lsp", "--stdio" },
  capabilities = capabilities,
})
vim.lsp.enable("kotlin_lsp")

-- ---------------- Gleam ----------------
vim.lsp.config("gleam", {
  capabilities = capabilities,
})
vim.lsp.enable("gleam")

-- ---------------- Scala 3 (Metals) ----------------
-- Install Metals via coursier: `cs install metals` (or :MasonInstall metals).
-- Metals handles formatting via scalafmt internally, so no conform entry
-- needed — the format-on-save lsp_fallback picks it up.
vim.lsp.config("metals", {
  capabilities = capabilities,
})
vim.lsp.enable("metals")

-- Haskell LSP (haskell-language-server via vim.lsp.start)
vim.api.nvim_create_autocmd("FileType", {
  pattern = "haskell",
  callback = function(args)
    vim.lsp.start({
      name = "hls",
      cmd = { "haskell-language-server-wrapper", "--lsp" },
      root_dir = vim.fs.root(
        vim.api.nvim_buf_get_name(args.buf),
        { "hie.yaml", "stack.yaml", "cabal.project", "package.yaml", ".git" }
      ),
      capabilities = capabilities,
      settings = {
        haskell = {
          formattingProvider = "ormolu", -- or "fourmolu" if you install it
        },
      },
    })
  end,
})
-- ---------------- OCaml (first class) ----------------
-- Requires `ocaml-lsp-server` (via opam). Optional: `ocamlformat`, `dune`.
vim.filetype.add({
  extension = {
    ml = "ocaml",
    mli = "ocaml",
    mll = "ocaml",
    mly = "ocaml",
    mlt = "ocaml",
    eliom = "ocaml",
    eliomi = "ocaml",
  },
  filename = {
    ["dune"] = "dune",
    ["dune-project"] = "dune",
    ["dune-workspace"] = "dune",
  },
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "ocaml", "ocaml.interface", "ocaml.menhir", "ocaml.ocamllex", "dune" },
  callback = function(args)
    vim.bo[args.buf].shiftwidth = 2
    vim.bo[args.buf].tabstop = 2
    vim.bo[args.buf].softtabstop = 2
    -- The server itself is started by vim.lsp.enable("ocamllsp") above
    -- (through `opam exec`), so no vim.lsp.start here.
  end,
})

-- ---------------- Rust (first class) ----------------
-- Install rust-analyzer via :Mason if you don't have it on PATH.
-- rustaceanvim picks up this table automatically.
vim.g.rustaceanvim = {
  server = {
    capabilities = capabilities,
    default_settings = {
      ["rust-analyzer"] = {
        cargo = {
          allFeatures = true,
          buildScripts = { enable = true },
        },
        procMacro = { enable = true },
        -- Run clippy (not just `cargo check`) on save. Newer rust-analyzer
        -- schema: checkOnSave is a boolean, check.command selects the tool.
        checkOnSave = true,
        check = { command = "clippy" },
        completion = { autoself = { enable = true } },
        diagnostics = { experimental = { enable = true } },
        inlayHints = { lifetimeElisionHints = { enable = true } },
      },
    },
  },
  tools = {
    test_executor = "background",
  },
}

-- Rust-specific keymaps: override the generic LSP maps with rustaceanvim's
-- richer :RustLsp equivalents in Rust buffers only. Runs on LspAttach (after
-- the generic maps above), not FileType, which fires before attach and would
-- be overwritten by them.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client or client.name ~= "rust-analyzer" then return end
    local map = function(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = args.buf, silent = true, desc = desc })
    end
    -- Hover actions (docs + jump to docs.rs, etc.); press again to enter the popup
    -- (E, not K: colemak.lua moves K's role to E and uses K for insert-at-start)
    map("E", function() vim.cmd.RustLsp("hover", "actions") end, "Rust hover actions")
    -- Grouped Rust code actions
    map("<leader>ca", function() vim.cmd.RustLsp("codeAction") end, "Rust code action")
    map("<leader>a", function() vim.cmd.RustLsp("codeAction") end, "Rust code action")
    -- Run / debug the thing under the cursor (test, bin, example…)
    map("<leader>rr", function() vim.cmd.RustLsp("runnables") end, "Rust runnables")
    map("<leader>rd", function() vim.cmd.RustLsp("debuggables") end, "Rust debuggables")
    -- Macro expansion, parent module, Cargo.toml
    map("<leader>rm", function() vim.cmd.RustLsp("expandMacro") end, "Expand macro")
    map("<leader>rp", function() vim.cmd.RustLsp({ "parentModule" }) end, "Parent module")
    map("<leader>rc", function() vim.cmd.RustLsp("openCargo") end, "Open Cargo.toml")
    -- Render diagnostic explanation (rustc --explain style)
    map("<leader>re", function() vim.cmd.RustLsp("explainError") end, "Explain error")
  end,
})

-- ---------------- DAP: codelldb adapter + keymaps ----------------
-- Install the debugger with `:MasonInstall codelldb`. rustaceanvim auto-detects
-- a Mason-installed codelldb and uses it for :RustLsp debuggables; the explicit
-- adapter below also lets nvim-dap launch/attach directly.
local mason_pkg = vim.fn.stdpath("data") .. "/mason/packages/codelldb"
local codelldb_path = mason_pkg .. "/extension/adapter/codelldb"
if vim.fn.executable(codelldb_path) == 1 then
  local dap = require("dap")
  dap.adapters.codelldb = {
    type = "server",
    port = "${port}",
    executable = {
      command = codelldb_path,
      args = { "--port", "${port}" },
    },
  }
end

-- Go debugging via delve. Uses `dlv dap` (delve's native DAP server); the
-- adapter is spawned on demand. Install delve with `:MasonInstall delve` or
-- `go install github.com/go-delve/delve/cmd/dlv@latest` (must be on PATH).
do
  local dap = require("dap")
  dap.adapters.delve = function(callback, config)
    callback({
      type = "server",
      port = "${port}",
      executable = {
        command = "dlv",
        args = { "dap", "-l", "127.0.0.1:${port}" },
      },
    })
  end
  dap.configurations.go = {
    { type = "delve", name = "Debug",                 request = "launch", program = "${file}" },
    { type = "delve", name = "Debug package (cwd)",   request = "launch", program = "${workspaceFolder}" },
    { type = "delve", name = "Debug test (file)",     request = "launch", mode = "test", program = "${file}" },
    { type = "delve", name = "Debug test (package)",  request = "launch", mode = "test", program = "${workspaceFolder}" },
  }
end

local dap = require("dap")
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "DAP: toggle breakpoint" })
vim.keymap.set("n", "<leader>dc", dap.continue,          { desc = "DAP: continue/start" })
vim.keymap.set("n", "<leader>dn", dap.step_over,         { desc = "DAP: step over" })
vim.keymap.set("n", "<leader>di", dap.step_into,         { desc = "DAP: step into" })
vim.keymap.set("n", "<leader>do", dap.step_out,          { desc = "DAP: step out" })
vim.keymap.set("n", "<leader>dr", dap.repl.toggle,       { desc = "DAP: toggle REPL" })
vim.keymap.set("n", "<leader>dx", dap.terminate,         { desc = "DAP: terminate" })
vim.keymap.set("n", "<leader>du", function() require("dapui").toggle() end, { desc = "DAP: toggle UI" })

-- ---------------- Telescope keymaps ----------------
local tb = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", tb.find_files, { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", tb.live_grep,  { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", tb.buffers,    { desc = "Buffers" })
vim.keymap.set("n", "<leader>fh", tb.help_tags,  { desc = "Help tags" })
vim.keymap.set("n", "<leader>fw", tb.grep_string, { desc = "Word under cursor" })
vim.keymap.set("n", "<leader>fo", tb.oldfiles,    { desc = "Recent files" })

-- ---------------- Window helpers ----------------
vim.keymap.set("n", "<leader>sv", ":vsplit<CR>", { desc = "Vertical split" })
vim.keymap.set("n", "<leader>sh", ":split<CR>",  { desc = "Horizontal split" })
vim.keymap.set("n", "<leader>sx", ":close<CR>",  { desc = "Close split" })

-- Move line/block up/down (Alt+j / Alt+k)
vim.keymap.set("n", "<leader>j", ":m .+1<CR>==", { silent = true, desc = "Move line down" })
vim.keymap.set("n", "<leader>k", ":m .-2<CR>==", { silent = true, desc = "Move line up" })
vim.keymap.set("v", "<leader>j", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move block down" })
vim.keymap.set("v", "<leader>k", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move block up" })

-- Terminal navigation
-- <Esc> leaves terminal mode, unless the terminal's foreground program needs
-- Esc itself (e.g. a nested nvim opened by `git commit`); then it's passed through.
local esc_passthrough = {
  nvim = true, vim = true, vi = true, hx = true, helix = true,
  lazygit = true, fzf = true, less = true, man = true, htop = true, btop = true,
}
local function read_line(path)
  local f = io.open(path)
  if not f then return nil end
  local l = f:read("*l"); f:close()
  return l
end
-- True if the terminal's foreground job (or anything it spawned, e.g. the
-- editor launched by `git commit`) is a program that wants Esc.
local function term_wants_esc()
  local pid = vim.b.terminal_job_pid
  if not pid then return false end
  local stat = read_line("/proc/" .. pid .. "/stat")
  -- after "(comm) ": state ppid pgrp session tty_nr tpgid
  local tpgid = stat and stat:match("%) %S+ %S+ %S+ %S+ %S+ (%d+)")
  if not tpgid or tpgid == tostring(pid) then return false end
  local queue, seen = { tpgid }, 0
  while #queue > 0 and seen < 32 do
    local p = table.remove(queue, 1); seen = seen + 1
    if esc_passthrough[read_line("/proc/" .. p .. "/comm") or ""] then return true end
    for child in (read_line("/proc/" .. p .. "/task/" .. p .. "/children") or ""):gmatch("%d+") do
      table.insert(queue, child)
    end
  end
  return false
end
vim.keymap.set("t", "<Esc>", function()
  if term_wants_esc() then return "<Esc>" end
  return [[<C-\><C-n>]]
end, { expr = true, silent = true, desc = "Exit terminal mode (pass Esc to TUIs)" })

-- Window focus nav (layout-independent: physical arrow keys)
vim.keymap.set("n", "<C-Left>",  "<C-w>h", { silent = true, desc = "Focus left window" })
vim.keymap.set("n", "<C-Right>", "<C-w>l", { silent = true, desc = "Focus right window" })
vim.keymap.set("n", "<C-Up>",    "<C-w>k", { silent = true, desc = "Focus upper window" })
vim.keymap.set("n", "<C-Down>",  "<C-w>j", { silent = true, desc = "Focus lower window" })
vim.keymap.set("t", "<C-Left>",  [[<C-\><C-n><C-w>h]], { silent = true, desc = "Focus left window" })
vim.keymap.set("t", "<C-Right>", [[<C-\><C-n><C-w>l]], { silent = true, desc = "Focus right window" })
vim.keymap.set("t", "<C-Up>",    [[<C-\><C-n><C-w>k]], { silent = true, desc = "Focus upper window" })
vim.keymap.set("t", "<C-Down>",  [[<C-\><C-n><C-w>j]], { silent = true, desc = "Focus lower window" })

-- ---------------- Autopairs x cmp ----------------
require("nvim-autopairs").setup({
  disable_filetype = { "TelescopePrompt", "vim" },
  enable_check_bracket_line = true,
  ignored_next_char = "[%w%.]",
})
local cmp_autopairs = require("nvim-autopairs.completion.cmp")
cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())


require("tiny-inline-diagnostic").setup({
	preset = "powerline"
   })

vim.keymap.set("n", "<leader>qq", ":qa<CR>", { desc = "Quit all" })


-- ---------------- Finish: How to use ----------------
-- 1) :Lazy sync
-- 2) :Mason (install rust-analyzer if not on PATH)
-- 3) Open a Rust project (with Cargo.toml). rustaceanvim will auto-start.
--    - E → hover docs (K on QWERTY; see lua/colemak.lua)
--    - gd/gi/gr → defs/impls/refs
--    - <leader>rn / <leader>a → rename/code actions
--    - <leader>ih → toggle inlay hints
--    - <leader>f → format (rustfmt)
-- 4) <leader>e toggles file tree, <C-\> toggles terminal
