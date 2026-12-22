vim.pack.add({
    "https://github.com/nvim-lua/plenary.nvim",
    "https://github.com/nvim-telescope/telescope.nvim",
    "https://github.com/gremble0/yellowbeans.nvim",
    "https://github.com/MunifTanjim/nui.nvim",
    "https://github.com/X3eRo0/dired.nvim",
    "https://github.com/nvim-treesitter/nvim-treesitter",
    "https://github.com/folke/which-key.nvim",
    { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
    "https://github.com/stevearc/conform.nvim",
    "https://github.com/nvim-mini/mini.pairs",
}, { confirm = false })

pcall(vim.cmd.colorscheme, "yellowbeans")

local ok, telescope = pcall(require, "telescope")
if ok then
    local actions = require("telescope.actions")
    telescope.setup({
        defaults = {
            mappings = {
                i = {
                    ["<C-j>"] = actions.move_selection_next,
                    ["<C-k>"] = actions.move_selection_previous,
                    ["<Esc>"] = actions.close,
                },
            },
        },
        pickers = {
            buffers = {
                sort_mru = true,
                ignore_current_buffer = false,
                mappings = {
                    i = {
                        ["<C-d>"] = actions.delete_buffer,
                    },
                    n = {
                        ["d"] = actions.delete_buffer,
                    },
                },
            },
        },
    })
end

local ok_wk, wk = pcall(require, "which-key")
if ok_wk then
    wk.setup({
        delay = 300,
        icons = {
            mappings = false,
        },
        spec = {
            { "<leader>s", group = "search" },
            { "<leader>b", group = "buffer" },
            { "<leader>f", group = "file" },
            { "<leader>w", group = "window" },
            { "<leader>c", group = "code" },
            { "<leader>q", group = "quit" },
        },
    })
end

local ok_blink, blink = pcall(require, "blink.cmp")
if ok_blink then
    blink.setup({
        keymap = {
            preset = "enter",
            ["<C-j>"] = { "select_next", "fallback" },
            ["<C-k>"] = { "select_prev", "fallback" },
        },
        completion = {
            documentation = {
                auto_show = true,
                auto_show_delay_ms = 200,
            },
        },
        sources = {
            default = { "lsp", "path", "snippets", "buffer" },
        },
        fuzzy = {
            implementation = "prefer_rust_with_warning",
        },
    })
end

local ok_conform, conform = pcall(require, "conform")
if ok_conform then
    conform.setup({
        default_format_opts = {
            lsp_format = "fallback",
        },
        format_on_save = {
            timeout_ms = 500,
            lsp_format = "fallback",
        },
        formatters = {
            ["clang-format"] = {
                prepend_args = function(_, ctx)
                    if vim.fs.find({ ".clang-format", "_clang-format" }, { path = ctx.dirname, upward = true })[1] then
                        return { "--style=file" }
                    end
                    return { "--style={BasedOnStyle: LLVM, IndentWidth: 4, TabWidth: 4}" }
                end,
            },
        },
        formatters_by_ft = {
            c = { "clang-format" },
            cpp = { "clang-format" },
            rust = { "rustfmt", lsp_format = "fallback" },
            python = { "ruff_format", "black", stop_after_first = true },
            lua = { "stylua" },
            go = { "gofmt" },
            sh = { "shfmt" },
            bash = { "shfmt" },
            javascript = { "prettierd", "prettier", stop_after_first = true },
            typescript = { "prettierd", "prettier", stop_after_first = true },
            javascriptreact = { "prettierd", "prettier", stop_after_first = true },
            typescriptreact = { "prettierd", "prettier", stop_after_first = true },
            json = { "prettierd", "prettier", stop_after_first = true },
            yaml = { "prettierd", "prettier", stop_after_first = true },
            html = { "prettierd", "prettier", stop_after_first = true },
            css = { "prettierd", "prettier", stop_after_first = true },
            markdown = { "prettierd", "prettier", stop_after_first = true },
        },
    })
    vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
end

local ok_pairs, mini_pairs = pcall(require, "mini.pairs")
if ok_pairs then
    mini_pairs.setup()
end
