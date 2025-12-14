-- ======================================================================
-- FILE: ~/.config/nvim/lua/plugins/init.lua
-- DESCRIPTION: All plugin definitions for lazy.nvim
-- ======================================================================

return {
    -- --------------------------------
    -- CORE UI AND UTILITY PLUGINS
    -- --------------------------------

    -- 📦 Plugin Manager Core (Already defined in init.lua but sometimes included here)
    { "folke/lazy.nvim", version = "*" },

    -- 🎨 COLORSCHEME: Catppuccin
    {
        "catppuccin/nvim",
        name = "catppuccin",
        priority = 1000, -- Load this early
        config = function()
            require("catppuccin").setup({
                flavour = "mocha", -- or "latte", "frappe", "macchiato"
            })
            vim.cmd.colorscheme("catppuccin") -- Apply the colorscheme
        end,
    },

    -- 🔍 FUZZY FINDER: Telescope
    {
        "nvim-telescope/telescope.nvim",
        tag = "0.1.5",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            local builtin = require("telescope.builtin")
            -- Map <leader>ff to find files, <leader>fg to live grep
            vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find Files" })
            vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Live Grep" })
        end,
    },

    -- 🌳 FILE EXPLORER: Nvim-Tree
    {
        "nvim-tree/nvim-tree.lua",
        cmd = "NvimTreeToggle",
        keys = { { "<leader>e", "<cmd>NvimTreeToggle<CR>", desc = "Toggle File Explorer" } },
        config = function()
            require("nvim-tree").setup({})
        end,
    },

    -- ⚙️ TREESITTER: Better Syntax Highlighting
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate", -- Command to run after installation
        config = function()
            require("nvim-treesitter.configs").setup({
                ensure_installed = { "c", "cpp", "python", "typst", "lua", "vim", "javascript", "typescript", "html", "css", "markdown" },
                highlight = { enable = true }, -- Enable syntax highlighting
                indent = { enable = true },    -- Enable auto-indentation
            })
        end,
    },

    -- ⚙️ GIT INTEGRATION: Gitsigns
    {
        "lewis6991/gitsigns.nvim",
        config = function()
            require("gitsigns").setup()
        end,
    },

    -- --------------------------------
    -- LSP, COMPLETION, AND DEBUGGING
    -- --------------------------------

    -- 📦 MASON: Language Server Manager
    {
        "williamboman/mason.nvim",
        config = function()
            require("mason").setup()
        end,
    },

    -- 🗣️ LSP CONFIG: Neovim's LSP Client
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "williamboman/mason-lspconfig.nvim", -- Bridges mason and lspconfig
        },
        config = function()
            local lspconfig = require("lspconfig")
            local on_attach = function(client, bufnr)
                -- Enable folding for LSP-supported files
                vim.opt_local.foldmethod = "expr"
                vim.opt_local.foldexpr = "v:lua.vim.lsp.buf.folding_range()"

                -- Simple keybindings for LSP
                local buf_set_keymap = vim.api.nvim_buf_set_keymap
                local opts = { noremap = true, silent = true }

                buf_set_keymap(bufnr, "n", "gd", "<cmd>lua vim.lsp.buf.definition()<CR>", opts) -- Go to Definition
                buf_set_keymap(bufnr, "n", "K", "<cmd>lua vim.lsp.buf.hover()<CR>", opts)       -- Show Documentation
                buf_set_keymap(bufnr, "n", "<leader>ca", "<cmd>lua vim.lsp.buf.code_action()<CR>", opts) -- Code Action
                buf_set_keymap(bufnr, "n", "<leader>rf", "<cmd>lua vim.lsp.buf.references()<CR>", opts) -- Find References
            end

            -- Ensure the servers are installed via Mason and set up via Lspconfig
            require("mason-lspconfig").setup({
                ensure_installed = {
                    "clangd",  -- C/C++ LSP
                    "pyright", -- Python LSP
                    "tinymist", -- typst LSP
                },
                handlers = {
                    function(server_name)
                        lspconfig[server_name].setup({
                            on_attach = on_attach,
                            capabilities = require("cmp_nvim_lsp").default_capabilities(),
                        })
                    end,
                },
            })
        end,
    },

    -- ⌨️ COMPLETION: Auto-completion Engine (Nvim-cmp)
    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp", -- LSP source
            "hrsh7th/cmp-buffer",   -- Current buffer words
            "L3MON4D3/LuaSnip",     -- Snippet engine
            "saadparwaiz1/cmp_luasnip", -- Snippet source for cmp
        },
        config = function()
            local cmp = require("cmp")
            local luasnip = require("luasnip")

            cmp.setup({
                snippet = {
                    expand = function(args)
                        luasnip.lsp_expand(args.body)
                    end,
                },
                mapping = cmp.mapping.preset.insert({
                    ["<C-b>"] = cmp.mapping.scroll_docs(-4),
                    ["<C-f>"] = cmp.mapping.scroll_docs(4),
                    ["<C-Space>"] = cmp.mapping.complete(),
                    ["<CR>"] = cmp.mapping.confirm({ select = true }), -- Accept selected item.
                    ["<Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_next_item()
                        elseif luasnip.expandable() or luasnip.locally_jumpable() then
                            luasnip.jump(1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                }),
                sources = cmp.config.sources({
                    { name = "nvim_lsp" },
                    { name = "luasnip" },
                    { name = "buffer" },
                }),
            })
        end,
    },

    -- 🐛 DEBUGGING: DAP (Debug Adapter Protocol) Core
    {
        "mfussenegger/nvim-dap",
        config = function()
            local dap = require("dap")

            -- C++ Debugging using a debugger like GDB or LLDB (requires installation of a DAP server like 'codelldb' via Mason)
            dap.adapters.cpp = {
                type = 'executable',
                command = 'node',
                args = { 'path/to/vscode-cpptools/extension/debugAdapters/bin/cpptools', 'gdb' } -- PLACEHOLDER PATH
            }
            dap.configurations.cpp = {
                {
                    name = "Launch",
                    type = "cpp",
                    request = "launch",
                    program = function()
                        return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
                    end,
                    cwd = '${workspaceFolder}',
                    stopOnEntry = true,
                },
            }

            -- Python configurations will be inherited from nvim-dap-python
            dap.configurations.python = {
                {
                    type = 'python',
                    request = 'launch',
                    name = "Launch File",
                    program = "${file}",
                    pythonPath = function()
                        return 'python' -- Use the 'python' executable in your environment
                    end,
                },
            }

            -- Keymaps for debugging
            vim.keymap.set({'n', 'v'}, '<leader>b', ':DapToggleBreakpoint<CR>', { desc = 'Toggle Breakpoint' })
            vim.keymap.set('n', '<leader>dr', ':DapContinue<CR>', { desc = 'Run/Continue Debugger' })
            vim.keymap.set('n', '<leader>ds', ':DapStepOver<CR>', { desc = 'Step Over' })
        end,
    },

    -- 🐛 PYTHON DEBUGGING EXTENSION
    {
        "mfussenegger/nvim-dap-python",
        ft = "python", -- Load only for Python files
        dependencies = { "mfussenegger/nvim-dap" },
        config = function()
            -- Set the path to your python environment's 'python' executable for DAP
            require("dap-python").setup(os.getenv("VIRTUAL_ENV") and os.getenv("VIRTUAL_ENV") .. "/bin/python" or "python")
        end,
    },
  -- 📄 TYPST LIVE PREVIEW
    {
        "chomosuke/typst-preview.nvim",
        ft = "typst", -- Only load this plugin for Typst files
        cmd = { "TypstPreview", "TypstPreviewToggle" },
        keys = {
            { "<leader>tp", ft = "typst", "<cmd>TypstPreviewToggle<cr>", desc = "Toggle Typst Preview" },
        },
        config = function()
            require("typst-preview").setup({
                -- This will ensure the needed tinymist-preview binary is downloaded
                dependencies_bin = { tinymist = "tinymist" },
                -- Other optional settings:
                -- follow_cursor = true,
            })
        end,
    },

}
