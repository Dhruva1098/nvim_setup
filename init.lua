-- ======================================================================
-- FILE: ~/.config/nvim/init.lua
-- DESCRIPTION: Neovim entry point and lazy.nvim bootstrap
-- ======================================================================

-- Set global leader key to spacebar
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Define the path where lazy.nvim will be installed
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

-- Automatically install lazy.nvim if it's not present
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end

-- Add lazy.nvim to the runtime path so Neovim can find and load it
vim.opt.rtp:prepend(lazypath)

-- Set basic editor options (vim.opt = short for vim.o)
vim.opt.number = true             -- Show line numbers
vim.opt.relativenumber = true     -- Show relative line numbers
vim.opt.expandtab = true          -- Use spaces instead of tabs
vim.opt.shiftwidth = 2            -- Number of spaces to use for auto-indent
vim.opt.tabstop = 2               -- Number of spaces a tab character counts for
vim.opt.termguicolors = true      -- Enable true color support
vim.opt.cmdheight = 1             -- Give more space to the command line
vim.opt.updatetime = 300          -- Faster completion trigger
vim.opt.scrolloff = 8             -- Lines to keep above/below cursor

-- Load the lazy.nvim plugin manager configuration
require("lazy").setup({
    -- Import all plugin definitions from lua/plugins/init.lua
    { import = "plugins" },
}, {
    -- Configuration options for lazy.nvim itself (optional)
    install = {
        colorscheme = { "habamax" }, -- Theme during installation
    },
    ui = {
        border = "rounded",
    },
})
