local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.termguicolors = true
opt.showmode = false
opt.laststatus = 3
opt.cmdheight = 1
opt.shortmess:append("I")

opt.guicursor = "n-v-c-i:block"
opt.visualbell = false
opt.errorbells = false

opt.backup = false
opt.writebackup = false
opt.swapfile = false
opt.undofile = true
opt.undolevels = 10000
opt.autoread = true
opt.confirm = true

opt.clipboard = "unnamedplus"
opt.mouse = "a"

opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.shiftround = false
opt.smartindent = true
opt.wrap = false
opt.linebreak = true
opt.textwidth = 70
opt.formatoptions:remove("t")

opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.hlsearch = true
opt.inccommand = "split"

opt.splitright = true
opt.splitbelow = true
opt.scrolloff = 0
opt.sidescrolloff = 4
opt.whichwrap:append("h,l,<,>,[,]")

opt.updatetime = 250
opt.timeoutlen = 300
opt.completeopt = { "menu", "menuone", "noselect" }
opt.pumheight = 10
opt.fillchars = { eob = " " }

local group = vim.api.nvim_create_augroup("UserCore", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
    group = group,
    callback = function()
        vim.hl.hl_op({ timeout = 100 })
    end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
    group = group,
    callback = function(args)
        local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
        local count = vim.api.nvim_buf_line_count(args.buf)
        if mark[1] > 0 and mark[1] <= count then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
    group = group,
    callback = function()
        if vim.fn.getcmdwintype() == "" then
            vim.cmd("checktime")
        end
    end,
})

vim.api.nvim_create_autocmd("WinEnter", {
    group = group,
    callback = function()
        vim.wo.cursorline = true
    end,
})

vim.api.nvim_create_autocmd("WinLeave", {
    group = group,
    callback = function()
        vim.wo.cursorline = false
    end,
})

vim.api.nvim_create_autocmd("TermOpen", {
    group = group,
    callback = function()
        vim.wo.number = false
        vim.wo.relativenumber = false
        vim.wo.signcolumn = "no"
        vim.cmd.startinsert()
    end,
})
