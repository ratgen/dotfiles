---@diagnostic disable: missing-fields
require('lazy').setup({
  -- LSP Configuration
  require("plugins.lsp-config"),

  -- snacks configuration
  require("plugins.snacks"),

  -- Import dap plugins from the dap.lua file
  require("plugins.dap"),

  -- Markdown rendering
  require("plugins.markdown"),

  -- Formatting (conform) and linting (nvim-lint)
  require("plugins.formatting"),

  {             -- Enhances the lua configuration of nvim, by adding types for plugins
    "folke/lazydev.nvim",
    ft = "lua", -- only load on lua files
    opts = {
      library = {
        -- See the configuration section for more details
        -- Load luvit types when the `vim.uv` word is found
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },

  {
    "harrisoncramer/gitlab.nvim",
    -- branch = "main", -- Uncomment to use a stable version. The default, possibly unstable, but more actively maintained branch is `develop`.
    dependencies = {
      "MunifTanjim/nui.nvim",
      "dlyongemallo/diffview-plus.nvim", -- Maintained fork of "sindrets/diffview.nvim".
      "stevearc/dressing.nvim",        -- Recommended but not required. Better UI for pickers.
      "nvim-tree/nvim-web-devicons",   -- Recommended but not required. Icons in discussion tree.
    },
    ---@type GitlabSettings
    opts = {
      reviewer_settings = {
          diffview = {
              imply_local = true,
          },
      },
    }, -- Your configuration
  },

  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({ flavour = "mocha" })
      vim.cmd.colorscheme("catppuccin")
    end,
  },
  "xiyaowong/transparent.nvim",

  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    opts = {
      install_dir = vim.fn.stdpath("data") .. "/site",
    },
    config = function(_, opts)
      local ts = require("nvim-treesitter")
      ts.setup(opts)
      ts.install({
        "lua", "vim", "vimdoc", "query", "bash", "json", "yaml", "toml",
        "c", "cpp", "python", "javascript", "typescript", "tsx", "dart", "php", "sql",
        "latex", "bibtex", "markdown", "markdown_inline", "gitcommit", "diff",
      })
      -- The main branch no longer enables highlighting on its own
      vim.api.nvim_create_autocmd("FileType", {
        callback = function() pcall(vim.treesitter.start) end,
      })
    end,
  },
  'lervag/vimtex',

  -- Surrounding ,fo quoting and parenthesizing, and additional objects for this
  'machakann/vim-sandwich',
  'wellle/targets.vim',
  'windwp/nvim-autopairs',

  -- Git commands inside vim
  'tpope/vim-fugitive',

  -- Cmdline UI improvement
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim", "rcarriga/nvim-notify" }
  },


  -- Buttom line pluging
  {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' }
  },

  {
    'ThePrimeagen/harpoon',
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" }
  },

  -- Plugin for refactoring, eg extract function, etc.
  -- The keymaps are operators: use a motion/textobject (e.g. <leader>reap),
  -- a visual selection, or the doubled key for the current line.
  {
    "ThePrimeagen/refactoring.nvim",
    dependencies = {
      "lewis6991/async.nvim",
    },
    keys = {
      { "<leader>re",  function() return require("refactoring").extract_func() end,                                         mode = { "n", "x" }, expr = true,                     desc = "Extract function" },
      { "<leader>ree", function() return require("refactoring").extract_func() .. "_" end,                                  expr = true,         desc = "Extract function (line)" },
      { "<leader>rf",  function() return require("refactoring").extract_func_to_file() end,                                 mode = { "n", "x" }, expr = true,                     desc = "Extract function to file" },
      { "<leader>rv",  function() return require("refactoring").extract_var() end,                                          mode = { "n", "x" }, expr = true,                     desc = "Extract variable" },
      { "<leader>rvv", function() return require("refactoring").extract_var() .. "_" end,                                   expr = true,         desc = "Extract variable (line)" },
      { "<leader>ri",  function() return require("refactoring").inline_var() end,                                           mode = { "n", "x" }, expr = true,                     desc = "Inline variable" },
      { "<leader>rI",  function() return require("refactoring").inline_func() end,                                          mode = { "n", "x" }, expr = true,                     desc = "Inline function" },
      { "<leader>rs",  function() require("refactoring").select_refactor() end,                                             mode = { "n", "x" }, desc = "Select refactor" },

      -- Debug prints
      { "<leader>pv",  function() return require("refactoring.debug").print_var({ output_location = "below" }) .. "iw" end, expr = true,         desc = "Debug print variable" },
      { "<leader>pv",  function() return require("refactoring.debug").print_var({ output_location = "below" }) end,         mode = "x",          expr = true,                     desc = "Debug print variable" },
      { "<leader>pe",  function() return require("refactoring.debug").print_exp({ output_location = "below" }) end,         mode = { "n", "x" }, expr = true,                     desc = "Debug print expression" },
      { "<leader>pp",  function() return require("refactoring.debug").print_loc({ output_location = "below" }) end,         expr = true,         desc = "Debug print location" },
      { "<leader>pc",  function() return require("refactoring.debug").cleanup({ restore_view = true }) end,                 mode = { "n", "x" }, expr = true,                     remap = true,                     desc = "Debug print cleanup" },
    },
  },

  -- Plugin for auto opening sessions
  {
    'rmagatti/auto-session',
    lazy = false,
    init = function()
      -- Must be set before auto-session loads; it checks for localoptions
      vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"
    end,

    ---enables autocomplete for opts
    ---@module "auto-session"
    ---@type AutoSession.Config
    opts = {
      suppressed_dirs = { '~/', '~/Projects', '~/Downloads', '/' },
      -- log_level = 'debug',
    }
  },

  -- Flutter plugin for starting, stopping, etc.
  {
    'akinsho/flutter-tools.nvim',
    ft = "dart",
    dependencies = {
      'nvim-lua/plenary.nvim',
    },
    config = true,
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      -- your configuration comes here
      -- or leave it empty to use the default settings
      -- refer to the configuration section below
    },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer Local Keymaps (which-key)",
      },
    },
  },

  {
    "folke/trouble.nvim",
    opts = {
      modes = {
        mydiags = {
          mode = "diagnostics", -- inherit from diagnostics mode
          filter = {
            any = {
              buf = 0, -- current buffer
              {
                severity = vim.diagnostic.severity.WARN,
                -- limit to files in the current project
                function(item)
                  return item.filename:find(vim.uv.cwd(), 1, true)
                end,
              },
            },
          },
        },
      },
    },
    cmd = "Trouble",
    keys = {
      {
        "<leader>xx",
        "<cmd>Trouble diagnostics toggle<cr>",
        desc = "Diagnostics (Trouble)",
      },
      {
        "<leader>xX",
        "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
        desc = "Buffer Diagnostics (Trouble)",
      },
      {
        "<leader>cs",
        "<cmd>Trouble symbols toggle focus=false<cr>",
        desc = "Symbols (Trouble)",
      },
      {
        "<leader>cl",
        "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
        desc = "LSP Definitions / references / ... (Trouble)",
      },
      {
        "<leader>xL",
        "<cmd>Trouble loclist toggle<cr>",
        desc = "Location List (Trouble)",
      },
      {
        "<leader>xQ",
        "<cmd>Trouble qflist toggle<cr>",
        desc = "Quickfix List (Trouble)",
      },
    },
  },
})
