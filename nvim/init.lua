-- Must be set before lazy.nvim loads so plugin keymaps pick it up
vim.g.mapleader = " "

require("plugins")
require("editor_config")
require("refactor_actions")
