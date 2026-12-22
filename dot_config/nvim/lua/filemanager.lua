local ok, dired = pcall(require, "dired")
if not ok then
    return
end

local dired_core = require("dired.dired")
local display = require("dired.display")
local marker = require("dired.marker")

local orig_flush = display.flush_buffer
display.flush_buffer = function()
    if type(display.cursor_pos) ~= "table" or #display.cursor_pos ~= 2 then
        display.cursor_pos = { math.min(3, math.max(1, #display.buffer)), 0 }
    end
    return orig_flush()
end

local left_buf = nil

local orig_init_dired = dired_core.init_dired
local function wrapped_init_dired(...)
    local res = orig_init_dired(...)
    local buf = vim.api.nvim_get_current_buf()
    vim.bo[buf].bufhidden = "hide"
    vim.bo[buf].buflisted = true
    vim.b[buf].dired_path = vim.g.current_dired_path
    return res
end
dired_core.init_dired = wrapped_init_dired
dired.init = wrapped_init_dired

dired.setup({
    path_separator = "/",
    show_banner = false,
    show_icons = false,
    show_hidden = false,
    show_dot_dirs = true,
    show_colors = true,
    hide_details = false,
    sort_order = "dirs",
    override_cwd = true,
    keybinds = {
        dired_enter = "l",
        dired_back = "_",
        dired_up = "h",
        dired_rename = "R",
        dired_create = "c",
        dired_delete = "D",
        dired_delete_range = "D",
        dired_duplicate = "Y",
        dired_copy = "C",
        dired_copy_range = "C",
        dired_copy_marked = "MC",
        dired_move = "M",
        dired_move_range = "M",
        dired_move_marked = "MM",
        dired_paste = "p",
        dired_mark = "m",
        dired_mark_range = "m",
        dired_unmark = "u",
        dired_unmark_range = "u",
        dired_unmark_all = "U",
        dired_delete_marked = "x",
        dired_shell_cmd = "!",
        dired_shell_cmd_marked = "&",
        dired_toggle_hidden = ".",
        dired_toggle_sort_order = "S",
        dired_toggle_colors = "gC",
        dired_toggle_icons = "*",
        dired_toggle_hide_details = "f",
        dired_quit = "q",
    },
})

local dir_history = {}
local history_index = 0
local navigating_history = false

local function record_history(dir)
    if navigating_history or not dir or dir == "" then
        return
    end
    if dir_history[history_index] == dir then
        return
    end
    while #dir_history > history_index do
        table.remove(dir_history)
    end
    table.insert(dir_history, dir)
    history_index = #dir_history
end

local function history_go(delta)
    local target_idx = history_index + delta
    if target_idx < 1 or target_idx > #dir_history then
        return
    end
    history_index = target_idx
    navigating_history = true
    dired.open(dir_history[history_index])
    navigating_history = false
end

local function history_jump()
    if #dir_history == 0 then
        return
    end
    vim.ui.select(dir_history, { prompt = "Dired history:" }, function(choice)
        if choice then
            dired.open(choice)
        end
    end)
end

local function current_entry_path()
    local dir = vim.g.current_dired_path
    if not dir or dir == "" then
        return nil, nil
    end
    local filename = display.get_filename_from_listing(vim.api.nvim_get_current_line())
    if not filename then
        return dir, nil
    end
    return vim.fs.normalize(dir .. "/" .. filename), filename
end

local function copy_to_clipboard(value)
    if not value then
        return
    end
    vim.fn.setreg("+", value)
    vim.notify(value)
end

local function advance_line()
    local row = vim.api.nvim_win_get_cursor(0)[1]
    local last = vim.api.nvim_buf_line_count(0)
    if row < last then
        vim.api.nvim_win_set_cursor(0, { row + 1, 0 })
    end
end

local function create_directory()
    local dir = vim.g.current_dired_path or vim.fn.getcwd()
    vim.ui.input({ prompt = "Create directory: " }, function(name)
        if not name or name == "" then
            return
        end
        local target = vim.fs.normalize(dir .. "/" .. name)
        vim.fn.mkdir(target, "p")
        display.render(dir)
    end)
end

local function do_copy()
    if #marker.marked_files > 0 then
        dired.clip_marked("copy")
    else
        dired.clip("copy")
    end
end

local function do_delete()
    if #marker.marked_files > 0 then
        dired.delete_marked()
    else
        dired.delete()
    end
end

local function create_link(mode)
    local path, filename = current_entry_path()
    if not path or not filename then
        return
    end
    local dir = vim.g.current_dired_path or vim.fn.getcwd()
    local prompts = {
        symlink = "Symlink to: ",
        relsymlink = "Relative symlink to: ",
        hardlink = "Hardlink to: ",
    }
    vim.ui.input({ prompt = prompts[mode], default = dir .. "/" }, function(dest)
        if not dest or dest == "" then
            return
        end
        local target = vim.fn.expand(dest)
        local ok_link, err
        if mode == "symlink" then
            ok_link, err = vim.uv.fs_symlink(path, target)
        elseif mode == "relsymlink" then
            local res = vim.system({ "ln", "-sr", path, target }):wait()
            ok_link = res.code == 0
            err = res.stderr
        else
            ok_link, err = vim.uv.fs_link(path, target)
        end
        if not ok_link then
            vim.notify(err or "Link failed", vim.log.levels.ERROR)
            return
        end
        display.render(dir)
    end)
end

local function quick_access()
    local bookmarks = {
        { label = "Home (~)",                   path = vim.fn.expand("~") },
        { label = "Neovim config",              path = vim.fn.stdpath("config") },
        { label = "Notes (~/notes)",            path = vim.fn.expand("~/notes") },
        { label = "Braindumps (~/braindumps)",  path = vim.fn.expand("~/braindumps") },
        { label = "Blog (~/bvtuhan.github.io)", path = vim.fn.expand("~/bvtuhan.github.io") },
        { label = "CWD",                        path = vim.fn.getcwd() },
    }
    vim.ui.select(bookmarks, {
        prompt = "Quick access:",
        format_item = function(item)
            return item.label
        end,
    }, function(choice)
        if choice and vim.fn.isdirectory(choice.path) == 1 then
            dired.open(choice.path)
        end
    end)
end

local function toggle_preview()
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.w[win].is_dired_preview then
            vim.api.nvim_win_close(win, true)
            return
        end
    end
    local path, filename = current_entry_path()
    if not path or not filename or vim.fn.isdirectory(path) == 1 then
        return
    end
    local cur = vim.api.nvim_get_current_win()
    vim.cmd("rightbelow vsplit " .. vim.fn.fnameescape(path))
    vim.w.is_dired_preview = true
    vim.api.nvim_set_current_win(cur)
end

local function narrow_directory()
    local ok_tb, builtin = pcall(require, "telescope.builtin")
    if not ok_tb then
        return
    end
    builtin.find_files({ cwd = vim.g.current_dired_path or vim.fn.getcwd() })
end

local function show_help()
    vim.notify(table.concat({
        "h/<Left> up | l/<Right>/<CR> open | q quit | . hidden",
        "m/u/U mark/unmark/unmark-all | d flag | x delete flagged",
        "C/yy copy | M move | p paste | R rename | + mkdir | c create",
        "yn/yp/yl copy name/path/realpath | ss/sS/sh links",
        "[h/]h/<M-b>/<M-f> history | z jump | b bookmarks | S sort | f details | F preview | <M-n> narrow",
    }, "\n"))
end

local function toggle_sidebar()
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.w[win].is_dired_sidebar then
            vim.api.nvim_win_close(win, true)
            return
        end
    end
    local dir = vim.g.current_dired_path or vim.fn.expand("%:p:h")
    if dir == "" then
        dir = vim.fn.getcwd()
    end
    vim.cmd("topleft 35vsplit")
    vim.w.is_dired_sidebar = true
    dired.open(dir)
end

local group = vim.api.nvim_create_augroup("UserDired", { clear = true })

vim.api.nvim_create_autocmd("BufLeave", {
    group = group,
    callback = function(args)
        local buf = args.buf
        if buf == vim.g._closing_buf then
            left_buf = nil
            return
        end
        if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
            if vim.bo[buf].filetype == "dired" or vim.bo[buf].buftype == "" then
                left_buf = buf
            end
        end
    end,
})

vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function(args)
        local buf = args.buf
        if vim.bo[buf].filetype == "dired" then
            vim.bo[buf].bufhidden = "hide"
            vim.bo[buf].buflisted = true
            local dir = vim.b[buf].dired_path
            if dir and dir ~= "" then
                vim.g.current_dired_path = dir
                if vim.g.dired_override_cwd and vim.fn.isdirectory(dir) == 1 then
                    pcall(vim.api.nvim_set_current_dir, dir)
                end
            end
        end
        if vim.bo[buf].buftype == "" or vim.bo[buf].filetype == "dired" then
            if left_buf and left_buf ~= buf and vim.api.nvim_buf_is_valid(left_buf) and vim.bo[left_buf].buflisted then
                vim.b[buf].prev_buf = left_buf
                pcall(vim.fn.setreg, "#", left_buf)
            end
        end
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "dired",
    callback = function(args)
        local buf = args.buf
        vim.bo[buf].bufhidden = "hide"
        vim.bo[buf].buflisted = true
        vim.b[buf].dired_path = vim.g.current_dired_path
        record_history(vim.g.current_dired_path)

        local function bmap(mode, lhs, rhs, opts)
            local o = vim.tbl_extend("force", { buffer = buf, silent = true }, opts or {})
            vim.keymap.set(mode, lhs, rhs, o)
        end

        local ok_wk, wk = pcall(require, "which-key")
        if ok_wk then
            wk.add({
                { "y", group = "copy path", buffer = buf },
                { "s", group = "link",      buffer = buf },
            })
        end

        bmap({ "n", "v" }, "?", show_help, { desc = "Dired help" })
        bmap({ "n", "v" }, "q", "<Plug>(dired_quit)", { remap = true, desc = "Quit dired" })
        bmap({ "n", "v" }, "b", quick_access, { desc = "Quick access" })
        bmap({ "n", "v" }, "f", "<Plug>(dired_toggle_hide_details)", { remap = true, desc = "Toggle details" })
        bmap({ "n", "v" }, "+", create_directory, { desc = "Create directory" })
        bmap({ "n", "v" }, "c", "<Plug>(dired_create)", { remap = true, desc = "Create file" })
        bmap("n", "C", do_copy, { desc = "Copy entry" })
        bmap("v", "C", "<Plug>(dired_copy_range)", { remap = true, desc = "Copy selection" })
        bmap({ "n", "v" }, "R", "<Plug>(dired_rename)", { remap = true, desc = "Rename entry" })
        bmap("n", "d", function()
            dired.mark()
            advance_line()
        end, { desc = "Flag for deletion" })
        bmap("v", "d", "<Plug>(dired_mark_range)", { remap = true, desc = "Flag selection" })
        bmap("n", "m", function()
            dired.mark()
            advance_line()
        end, { desc = "Mark entry" })
        bmap("v", "m", "<Plug>(dired_mark_range)", { remap = true, desc = "Mark selection" })
        bmap("n", "u", function()
            dired.unmark_file()
            advance_line()
        end, { desc = "Unmark entry" })
        bmap("v", "u", "<Plug>(dired_unmark_range)", { remap = true, desc = "Unmark selection" })
        bmap({ "n", "v" }, "U", "<Plug>(dired_unmark_all)", { remap = true, desc = "Unmark all" })
        bmap({ "n", "v" }, "x", do_delete, { desc = "Delete flagged" })
        bmap({ "n", "v" }, "p", "<Plug>(dired_paste)", { remap = true, desc = "Paste" })
        bmap({ "n", "v" }, "h", "<Plug>(dired_up)", { remap = true, desc = "Parent directory" })
        bmap({ "n", "v" }, "<Left>", "<Plug>(dired_up)", { remap = true, desc = "Parent directory" })
        bmap({ "n", "v" }, "l", "<Plug>(dired_enter)", { remap = true, desc = "Open entry" })
        bmap({ "n", "v" }, "<Right>", "<Plug>(dired_enter)", { remap = true, desc = "Open entry" })
        bmap({ "n", "v" }, "<CR>", "<Plug>(dired_enter)", { remap = true, desc = "Open entry" })
        bmap({ "n", "v" }, ".", "<Plug>(dired_toggle_hidden)", { remap = true, desc = "Toggle hidden" })
        bmap({ "n", "v" }, "[h", function()
            history_go(-1)
        end, { desc = "History back" })
        bmap({ "n", "v" }, "]h", function()
            history_go(1)
        end, { desc = "History forward" })
        bmap({ "n", "v" }, "<M-b>", function()
            history_go(-1)
        end, { desc = "History back" })
        bmap({ "n", "v" }, "<M-f>", function()
            history_go(1)
        end, { desc = "History forward" })
        bmap({ "n", "v" }, "z", history_jump, { desc = "History jump" })
        bmap({ "n", "v" }, "S", "<Plug>(dired_toggle_sort_order)", { remap = true, desc = "Cycle sort order" })
        bmap({ "n", "v" }, "F", toggle_preview, { desc = "Toggle preview" })
        bmap({ "n", "v" }, "<M-n>", narrow_directory, { desc = "Narrow directory" })
        bmap({ "n", "v" }, "r", function()
            if vim.g.current_dired_path then
                display.render(vim.g.current_dired_path)
            end
        end, { desc = "Refresh" })
        bmap({ "n", "v" }, "yl", function()
            local path = current_entry_path()
            if path then
                copy_to_clipboard(vim.uv.fs_realpath(path) or path)
            end
        end, { desc = "Copy real path" })
        bmap({ "n", "v" }, "yn", function()
            local _, filename = current_entry_path()
            copy_to_clipboard(filename)
        end, { desc = "Copy file name" })
        bmap({ "n", "v" }, "yp", function()
            local path = current_entry_path()
            copy_to_clipboard(path)
        end, { desc = "Copy file path" })
        bmap({ "n", "v" }, "yy", do_copy, { desc = "Copy entry" })
        bmap({ "n", "v" }, "ss", function()
            create_link("symlink")
        end, { desc = "Create symlink" })
        bmap({ "n", "v" }, "sS", function()
            create_link("relsymlink")
        end, { desc = "Create relative symlink" })
        bmap({ "n", "v" }, "sh", function()
            create_link("hardlink")
        end, { desc = "Create hardlink" })
        bmap({ "n", "v" }, "gx", function()
            local path = current_entry_path()
            if path then
                vim.ui.open(path)
            end
        end, { desc = "Open externally" })
    end,
})

vim.keymap.set("n", "<C-x><C-n>", toggle_sidebar, { silent = true, desc = "Toggle dired sidebar" })
