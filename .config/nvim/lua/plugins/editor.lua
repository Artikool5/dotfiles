return {
  { "folke/flash.nvim", opts = {
    labels = "nrtshaeibmwoduluzfxqyp",
  } },
  {
    "barrett-ruth/live-server.nvim",
    build = "pnpm add -g live-server",
    cmd = { "LiveServerStart", "LiveServerStop" },
    config = true,
  },
  {
    "saghen/blink.cmp",
    -- Stick to stable version to get binaries for faster fuzzy matching
    version = "*",
    opts = {
      keymap = { preset = "default" },
      -- sources = {
      --   default = { 'lsp', 'path', 'snippets', 'buffer' },
      --   providers = {
      --     buffer = {
      --       name = 'buffer',
      --       module = 'blink.cmp.sources.buffer',
      --       enabled = function()
      --         local filepath = vim.api.nvim_buf_get_name(0)
      --         return filepath:match(vim.env.HOME .. "/documents/orgfiles/") ~= nil
      --       end,
      --       opts = {
      --         get_bufnrs = function()
      --           return vim.api.nvim_list_bufs()
      --         end,
      --       }
      --     }
      --   }
      -- }
    },
  },
  { "nvim-mini/mini.align" },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        -- Languages
        "fish",
        "bash",
        "asm",
        "c",
        "cpp",
        "html",
        "css",
        "javascript",
        "tsx",
        "graphql",
        "lua",
        "markdown",
        "odin",
        "sql",

        -- Configs
        "desktop",
        "dockerfile",
        "dot",
        "git_config",
        "make",
        "cmake",
        "toml",
        "yaml",
        "json",
        "ini",
        "kitty",

        -- Misc / Other
        "doxygen",
        "comment",
        "disassembly",
        "git_rebase",
        "luadoc",
        "http",
        "objdump",
      },
    },
  },
}
