-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Use zsh for :! and :terminal when available; otherwise keep nvim's default.
-- A hard-coded /bin/zsh breaks on machines where zsh is missing (e.g. fresh WSL).
if vim.fn.executable("zsh") == 1 then
  vim.opt.shell = "zsh"
end
vim.opt.wrap = true
vim.opt.colorcolumn = "120"

-- vim.g.clipboard = {
--   name = "OSC 52",
--   copy = {
--     ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
--     ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
--   },
--   paste = {
--     ["+"] = require("vim.ui.clipboard.osc52").paste("+"),
--     ["*"] = require("vim.ui.clipboard.osc52").paste("*"),
--   },
-- }

-- WSL: bridge the system clipboard to Windows through win32yank.exe
-- (installed into ~/.local/bin by the dotfiles chezmoi wsl profile).
if vim.fn.has("wsl") == 1 and vim.fn.executable("win32yank.exe") == 1 then
  vim.g.clipboard = {
    name = "win32yank-wsl",
    copy = {
      ["+"] = "win32yank.exe -i --crlf",
      ["*"] = "win32yank.exe -i --crlf",
    },
    paste = {
      ["+"] = "win32yank.exe -o --lf",
      ["*"] = "win32yank.exe -o --lf",
    },
    cache_enabled = 0,
  }
end

-- Enable the option to require a Prettier config file
-- If no prettier config file is found, the formatter will not be used
-- vim.g.lazyvim_prettier_needs_config = false
