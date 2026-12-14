-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.vimrc")

-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    -- import your plugins
    { import = "plugins" },
  },
  -- Configure any other settings here. See the documentation for more details.
  -- colorscheme that will be used when installing plugins.
  -- install = { colorscheme = { "" } },
  -- automatically check for plugin updates
  checker = { enabled = true },
  -- Note: backdrop is skipped when Normal has no bg (transparent colorscheme),
  -- so give the popup an opaque bg instead (see below).
})

-- Make floating windows (:Lazy etc.) stand out on a transparent colorscheme
local function float_hl()
  vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#30373b" })
  vim.api.nvim_set_hl(0, "LazyNormal", { bg = "#30373b" })
end
float_hl()
vim.api.nvim_create_autocmd("ColorScheme", { callback = float_hl })

-- :Lazy window transparency (0 = opaque, 100 = fully transparent; see :help 'winblend')
vim.api.nvim_create_autocmd("FileType", {
  pattern = "lazy",
  callback = function()
    vim.wo.winblend = 40
  end,
})

-- Setup lualine.nvim
require("lualine").setup({
  options = { 
    icons_enabled = true,
  },
})
