local root = vim.fn.fnamemodify(
    debug.getinfo(1, "S").source:sub(2),
    ":p:h:h:h"
)

local lazypath = root .. "/.local/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        "https://github.com/folke/lazy.nvim.git",
        lazypath,
    })
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    spec = {
        { import = "plugins" },
    },
    root = root .. "/.local/plugins",
    lockfile = root .. "/lazy-lock.json",
    performance = {
        rtp = {
            reset = false,
        },
    },
    checker = {
        enabled = false,
    },
})