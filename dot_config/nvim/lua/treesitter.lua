local ok, ts = pcall(require, "nvim-treesitter")

if ok then
    ts.setup({})
end

local available = nil
local installing = {}

local function is_available(lang)
    if not ok or not lang or lang == "" then
        return false
    end
    if not available then
        available = {}
        for _, name in ipairs(ts.get_available()) do
            available[name] = true
        end
    end
    return available[lang] == true
end

local function enable_for_buffer(buf)
    if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_buf_is_loaded(buf) then
        return false
    end
    if vim.bo[buf].buftype ~= "" then
        return false
    end
    if pcall(vim.treesitter.start, buf) then
        if ok then
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
        return true
    end
    return false
end

local group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
    group = group,
    callback = function(args)
        local buf = args.buf
        if vim.bo[buf].buftype ~= "" then
            return
        end
        if enable_for_buffer(buf) then
            return
        end
        if not ok or vim.fn.executable("tree-sitter") ~= 1 then
            return
        end
        local ft = vim.bo[buf].filetype
        local lang = vim.treesitter.language.get_lang(ft) or ft
        if not is_available(lang) or installing[lang] then
            return
        end
        installing[lang] = true
        local task = ts.install({ lang })
        if task and task.await then
            task:await(function(err)
                installing[lang] = nil
                if err then
                    return
                end
                vim.schedule(function()
                    for _, b in ipairs(vim.api.nvim_list_bufs()) do
                        if vim.api.nvim_buf_is_loaded(b) and vim.bo[b].buftype == "" then
                            local bft = vim.bo[b].filetype
                            local blang = vim.treesitter.language.get_lang(bft) or bft
                            if blang == lang then
                                enable_for_buffer(b)
                            end
                        end
                    end
                end)
            end)
        else
            installing[lang] = nil
        end
    end,
})

vim.api.nvim_create_autocmd("PackChanged", {
    group = group,
    callback = function(ev)
        if ev.data.spec.name == "nvim-treesitter" and (ev.data.kind == "install" or ev.data.kind == "update") then
            if vim.fn.executable("tree-sitter") == 1 then
                vim.cmd("TSUpdate")
            end
        end
    end,
})
