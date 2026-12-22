local modes = {
    n = "NORMAL",
    no = "OP-PENDING",
    v = "VISUAL",
    V = "V-LINE",
    ["\22"] = "V-BLOCK",
    s = "SELECT",
    S = "S-LINE",
    ["\19"] = "S-BLOCK",
    i = "INSERT",
    ic = "INSERT",
    R = "REPLACE",
    Rv = "V-REPLACE",
    c = "COMMAND",
    cv = "EX",
    ce = "EX",
    r = "PROMPT",
    rm = "MORE",
    ["r?"] = "CONFIRM",
    ["!"] = "SHELL",
    t = "TERMINAL",
}

local git_cache = {}

local function update_git_branch(buf)
    local name = vim.api.nvim_buf_get_name(buf)
    local dir = name ~= "" and vim.fs.dirname(name) or vim.fn.getcwd()
    vim.system({ "git", "-C", dir, "branch", "--show-current" }, { text = true }, function(res)
        local branch = ""
        if res.code == 0 and res.stdout then
            branch = vim.trim(res.stdout)
        end
        git_cache[buf] = branch
        vim.schedule(function()
            vim.cmd.redrawstatus()
        end)
    end)
end

local group = vim.api.nvim_create_augroup("UserStatusline", { clear = true })

vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "DirChanged" }, {
    group = group,
    callback = function(args)
        update_git_branch(args.buf)
    end,
})

vim.api.nvim_create_autocmd("BufDelete", {
    group = group,
    callback = function(args)
        git_cache[args.buf] = nil
    end,
})

local function mode_segment()
    local m = vim.api.nvim_get_mode().mode
    return " " .. (modes[m] or m) .. " "
end

local function file_segment()
    local name = vim.fn.expand("%:.")
    if name == "" then
        name = "[No Name]"
    end
    local flags = ""
    if vim.bo.modified then
        flags = flags .. " [+]"
    end
    if vim.bo.readonly or not vim.bo.modifiable then
        flags = flags .. " [RO]"
    end
    return name .. flags
end

local function diagnostics_segment()
    local counts = vim.diagnostic.count(0)
    local e = counts[vim.diagnostic.severity.ERROR] or 0
    local w = counts[vim.diagnostic.severity.WARN] or 0
    local parts = {}
    if e > 0 then
        table.insert(parts, "E:" .. e)
    end
    if w > 0 then
        table.insert(parts, "W:" .. w)
    end
    if #parts == 0 then
        return ""
    end
    return table.concat(parts, " ") .. "  "
end

local function encoding_segment()
    local enc = vim.bo.fileencoding ~= "" and vim.bo.fileencoding or vim.o.encoding
    local ff = vim.bo.fileformat
    local parts = {}
    if enc ~= "utf-8" then
        table.insert(parts, enc)
    end
    if ff ~= "unix" then
        table.insert(parts, ff)
    end
    if #parts == 0 then
        return ""
    end
    return table.concat(parts, ":") .. "  "
end

local function git_segment()
    local branch = git_cache[vim.api.nvim_get_current_buf()]
    if not branch or branch == "" then
        return ""
    end
    return "git:" .. branch .. "  "
end

local function filetype_segment()
    local ft = vim.bo.filetype
    if ft == "" then
        return ""
    end
    return ft .. "  "
end

local function size_segment()
    local bytes = vim.fn.line2byte(vim.fn.line("$") + 1) - 1
    if bytes < 0 then
        return ""
    elseif bytes < 1024 then
        return bytes .. "B"
    elseif bytes < 1024 * 1024 then
        return string.format("%.1fK", bytes / 1024)
    else
        return string.format("%.1fM", bytes / (1024 * 1024))
    end
end

function _G.user_statusline()
    return table.concat({
        "%#StatusLine#",
        mode_segment(),
        " ",
        file_segment(),
        "  %l:%c  %p%%  ",
        size_segment(),
        "%=",
        diagnostics_segment(),
        encoding_segment(),
        git_segment(),
        filetype_segment(),
    })
end

vim.opt.statusline = "%!v:lua.user_statusline()"
