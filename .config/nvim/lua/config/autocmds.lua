-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

local cleanup = vim.api.nvim_create_augroup("cleanup", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
    group   = cleanup,
    pattern = "org",

    callback = function ()
        vim.wo.wrap = true
        vim.wo.number = false
        vim.wo.sidescrolloff = 2
        vim.wo.spell = true

        vim.bo.complete = ".,w,b,u,t,i"

        vim.cmd.Org('indent_mode');

        -- vim.keymap.set('i', '<S-CR>', '<cmd>lua require("orgmode").action("org_mappings.meta_return")<CR>', {
        --   silent = true,
        --   buffer = true,
        -- })
        -- or
        vim.keymap.set('i', '<S-CR>', '<CR>', {silent=true, buffer=true})

        vim.keymap.set('n', '[{', function ()
            local org = require('orgmode.api')
            local file = org.current()
            local headline = file:get_closest_headline()
            local parent_headine = headline.parent

            local line, col
            local current_line, _ = unpack(vim.api.nvim_win_get_cursor(0))

            if current_line ~= headline.position.start_line then
                line = headline.position.start_line
                col = headline.level + 1
                vim.api.nvim_win_set_cursor(0, { line, col })
                return
            end

            if parent_headine then
                line = parent_headine.position.start_line
                col = parent_headine.level + 1
            else
                line = headline.position.start_line
                col  = headline.level + 1
                vim.notify('No parent available', vim.log.levels.WARN)
            end

            vim.api.nvim_win_set_cursor(0, { line, col })
        end, {desc="Jump to the parent node"})

    end
})
