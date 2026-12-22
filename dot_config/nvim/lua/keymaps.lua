local map = vim.keymap.set

local function tb(fn, opts)
    return function()
        local ok, builtin = pcall(require, "telescope.builtin")
        if not ok then
            vim.notify("telescope.nvim is not loaded", vim.log.levels.WARN)
            return
        end
        builtin[fn](opts or {})
    end
end

local function project_root()
    local root = vim.fs.root(0, { ".git", "Cargo.toml" })
    return root or vim.fn.getcwd()
end

local function live_grep_directory()
    vim.ui.input({ prompt = "Search directory: ", default = vim.fn.getcwd(), completion = "dir" }, function(dir)
        if dir and dir ~= "" then
            tb("live_grep", { cwd = vim.fn.expand(dir) })()
        end
    end)
end

local function open_terminal_horizontal()
    vim.cmd("botright split | terminal")
end

local function switch_to_scratch_buffer()
    vim.cmd("vsplit")
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_valid(buf) and vim.b[buf].is_scratch then
            vim.api.nvim_win_set_buf(0, buf)
            return
        end
    end
    vim.cmd("enew")
    vim.bo.buftype = "nofile"
    vim.bo.bufhidden = "hide"
    vim.bo.swapfile = false
    vim.b.is_scratch = true
    pcall(vim.api.nvim_buf_set_name, 0, "*scratch*")
end

local function kill_current_buffer()
    local buf = vim.api.nvim_get_current_buf()
    local target = vim.b[buf].prev_buf
    if not (target and target ~= buf and vim.api.nvim_buf_is_valid(target) and vim.bo[target].buflisted) then
        local alt = vim.fn.bufnr("#")
        if alt > 0 and alt ~= buf and vim.api.nvim_buf_is_valid(alt) and vim.bo[alt].buflisted then
            target = alt
        else
            target = nil
        end
    end
    if target then
        vim.g._closing_buf = buf
        vim.api.nvim_set_current_buf(target)
        pcall(vim.api.nvim_buf_delete, buf, {})
        vim.g._closing_buf = nil
        return
    end
    vim.cmd("bdelete")
end

local function kill_other_buffers()
    local current = vim.api.nvim_get_current_buf()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if buf ~= current and vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buflisted then
            pcall(vim.api.nvim_buf_delete, buf, {})
        end
    end
end

local function delete_trailing_whitespace()
    local view = vim.fn.winsaveview()
    vim.cmd([[keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
end

local function find_file()
    local dir
    if vim.bo.filetype == "dired" and vim.g.current_dired_path and vim.g.current_dired_path ~= "" then
        dir = vim.g.current_dired_path
    else
        dir = vim.fn.expand("%:p:h")
        if dir == "" then
            dir = vim.fn.getcwd()
        end
    end
    if not vim.endswith(dir, "/") then
        dir = dir .. "/"
    end
    vim.ui.input({ prompt = "Find file: ", default = dir, completion = "file" }, function(input)
        if not input or input == "" then
            return
        end
        local target = vim.fs.normalize(vim.fn.expand(input))
        if vim.fn.isdirectory(target) == 1 then
            local ok, dired = pcall(require, "dired")
            if ok then
                dired.open(target)
            else
                vim.cmd.edit(vim.fn.fnameescape(target))
            end
            return
        end
        vim.fn.mkdir(vim.fs.dirname(target), "p")
        vim.cmd.edit(vim.fn.fnameescape(target))
    end)
end

local function explore_dir(path, vertical)
    return function()
        local expanded = vim.fn.expand(path)
        if vertical then
            vim.cmd("vsplit")
        end
        local ok, dired = pcall(require, "dired")
        if ok then
            dired.open(expanded)
        else
            vim.cmd("edit " .. vim.fn.fnameescape(expanded))
        end
    end
end

for _, lhs in ipairs({ "grn", "gra", "grr", "gri", "grt" }) do
    pcall(vim.keymap.del, "n", lhs)
    pcall(vim.keymap.del, "x", lhs)
end

map("n", "<Esc>", "<Cmd>nohlsearch<CR>", { silent = true })
map("t", "<Esc>", [[<C-\><C-n>]], { silent = true, desc = "Exit terminal mode" })
map({ "n", "i", "v" }, "<C-z>", "<Nop>")

map("n", "gr", vim.lsp.buf.references, { desc = "References" })
map("n", "gd", vim.lsp.buf.definition, { desc = "Definition" })
map("n", "gi", vim.lsp.buf.implementation, { desc = "Implementation" })
map("n", "K", function()
    vim.lsp.buf.hover({ border = "rounded" })
end, { desc = "Hover documentation" })

map("n", "<M-m>", ":!", { desc = "Shell command" })
map("n", "<C-/>", "gcc", { remap = true, desc = "Toggle comment" })
map("v", "<C-/>", "gc", { remap = true, desc = "Toggle comment" })
map("n", "<C-_>", "gcc", { remap = true, desc = "Toggle comment" })
map("v", "<C-_>", "gc", { remap = true, desc = "Toggle comment" })

map("n", "?", tb("current_buffer_fuzzy_find"), { desc = "Search current buffer" })

map("n", "<C-w>d", "<C-w>c", { desc = "Close window" })
map("n", "<C-w><C-l>", "<C-w>l", { desc = "Window right" })
map("n", "<C-w><C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-w>a", "<C-w>w", { desc = "Next window" })

map("n", "<leader>/", open_terminal_horizontal, { desc = "Open terminal" })
map("n", "<leader>x", switch_to_scratch_buffer, { desc = "Open scratch buffer" })

map("n", "<leader>ss", tb("current_buffer_fuzzy_find"), { desc = "Search current buffer" })
map("n", "<leader>sS", tb("live_grep", { grep_open_files = true }), { desc = "Search all buffers" })
map("n", "<leader>so", tb("lsp_document_symbols"), { desc = "Search outline" })
map("n", "<leader>si", tb("lsp_document_symbols"), { desc = "Search symbols" })
map("n", "<leader>sI", tb("lsp_dynamic_workspace_symbols"), { desc = "Search workspace symbols" })
map("n", "<leader>sp", function()
    tb("live_grep", { cwd = project_root() })()
end, { desc = "Search project" })
map("n", "<leader>sd", live_grep_directory, { desc = "Search directory" })
map("n", "<leader>sg", tb("grep_string"), { desc = "Grep word" })
map("n", "<leader>sf", tb("find_files"), { desc = "Find file" })
map("n", "<leader>sF", tb("find_files", { hidden = true, no_ignore = true }), { desc = "Locate file" })
map("n", "<leader>sr", tb("live_grep"), { desc = "Ripgrep" })
map("n", "<leader>sh", tb("command_history"), { desc = "Command history" })
map("n", "<leader>sm", tb("marks"), { desc = "Search marks" })
map("n", "<leader>sM", tb("marks"), { desc = "Search global marks" })
map("n", "<leader>sR", tb("registers"), { desc = "Search registers" })
map("n", "<leader>sc", tb("commands"), { desc = "Search commands" })
map("n", "<leader>se", tb("search_history"), { desc = "Search history" })
map("n", "<leader>sy", tb("registers"), { desc = "Search yank ring" })

map("n", "<leader>bb", tb("buffers"), { desc = "Switch buffer" })
map("n", "<leader>b[", "<Cmd>bprevious<CR>", { silent = true, desc = "Previous buffer" })
map("n", "<leader>b]", "<Cmd>bnext<CR>", { silent = true, desc = "Next buffer" })
map("n", "<leader>bd", kill_current_buffer, { silent = true, desc = "Kill buffer" })
map("n", "<leader>bk", kill_current_buffer, { silent = true, desc = "Kill buffer" })
map("n", "<leader>bl", "<C-^>", { silent = true, desc = "Last buffer" })
map("n", "<leader>br", "<Cmd>edit!<CR>", { silent = true, desc = "Revert buffer" })
map("n", "<leader>bK", kill_other_buffers, { desc = "Kill other buffers" })

map("n", "<leader>ff", find_file, { silent = true, desc = "Find file" })
map("n", "<leader>fs", "<Cmd>write<CR>", { silent = true, desc = "Save buffer" })
map("n", "<leader>fS", "<Cmd>wall<CR>", { silent = true, desc = "Save all buffers" })
map("n", "<leader>fp", explore_dir(vim.fn.stdpath("config"), false), { desc = "Open config" })
map("n", "<leader>fP", explore_dir(vim.fn.stdpath("config"), true), { desc = "Open config in split" })
map("n", "<leader>fn", explore_dir("~/notes/", true), { desc = "Open notes" })
map("n", "<leader>fc", explore_dir("~/braindumps/", false), { desc = "Open braindumps" })
map("n", "<leader>fb", explore_dir("~/bvtuhan.github.io/", false), { desc = "Open blog" })

map("n", "<leader>w", "<C-w>", { remap = true, desc = "Window" })

map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
map("n", "<leader>cr", vim.lsp.buf.rename, { desc = "LSP rename" })
map({ "n", "v" }, "<leader>cf", function()
    local ok_conform, conform = pcall(require, "conform")
    if ok_conform then
        conform.format({ async = true, lsp_format = "fallback" })
    else
        vim.lsp.buf.format({ async = true })
    end
end, { desc = "Format buffer" })
map("n", "<leader>ch", function()
    local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
    vim.lsp.inlay_hint.enable(not enabled, { bufnr = 0 })
end, { desc = "Toggle inlay hints" })
map("n", "<leader>cd", vim.lsp.buf.definition, { desc = "Jump to definition" })
map("n", "<leader>cD", vim.lsp.buf.references, { desc = "Jump to references" })
map("n", "<leader>ci", vim.lsp.buf.implementation, { desc = "Find implementations" })
map("n", "<leader>ck", function()
    vim.lsp.buf.hover({ border = "rounded" })
end, { desc = "Hover documentation" })
map("n", "<leader>cc", ":make ", { desc = "Compile" })
map("n", "<leader>cC", "<Cmd>make<CR>", { desc = "Recompile" })
map("n", "<leader>cw", delete_trailing_whitespace, { desc = "Delete trailing whitespace" })
map("n", "<leader>cx", tb("diagnostics"), { desc = "List diagnostics" })

map("n", "<leader>qq", "<Cmd>qa<CR>", { desc = "Quit Neovim" })
