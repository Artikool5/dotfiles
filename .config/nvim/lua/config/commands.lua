local default_session = vim.fn.stdpath("state") .. "/sessions/default.session"

local function get_session_path(session)
    if session then
        return vim.fn.stdpath("state") .. "/sessions/" .. session .. ".session"
    else
        return default_session
    end
end

vim.api.nvim_create_user_command("RestoreSession", function(opts)
    vim.cmd.source(get_session_path(opts.fargs[1]))
end, { nargs = "?", })

vim.api.nvim_create_user_command("StoreSession", function(opts)
    vim.cmd.mksession({ get_session_path(opts.fargs[1]), bang = true })
end, { nargs = "?", })
