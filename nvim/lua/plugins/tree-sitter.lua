return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    dependencies = {
        {
            "nvim-treesitter/nvim-treesitter-textobjects",
            branch = "main",
        },
    },
    config = function()
        local treesitter = require("nvim-treesitter")

        treesitter.setup({
            install_dir = vim.fn.stdpath("data") .. "/treesitter",
        })

        treesitter.install({
            "python",
            "lua",
            "json",
            "yaml",
            "toml",
            "bash",
            "sql",
        })

        require("nvim-treesitter-textobjects").setup({
            select = {
                lookahead = true,
            },
        })
    end,
}