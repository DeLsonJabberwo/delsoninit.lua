local lsp = require("lsp-zero")

lsp.preset("recommended")

local cmp = require('cmp')
local cmp_action = lsp.cmp_action()


local cmp_select = {behavior = cmp.SelectBehavior.Select}
local cmp_mappings = lsp.defaults.cmp_mappings({
  ['<C-p>'] = cmp.mapping.select_prev_item(cmp_select),
  ['<C-n>'] = cmp.mapping.select_next_item(cmp_select),
  ['<C-Space>'] = cmp.mapping.confirm({ select = true }),
  ["<C-y>"] = cmp.mapping.complete(),
})

cmp.setup({
	window = {
		completion = cmp.config.window.bordered({
			border = 'single',
			winhighlight = 'Normal:Pmenu,FloatBorder:FloatBorder,Search:None',
		}),
		documentation = cmp.config.window.bordered({
			border = 'single',
			winhighlight = 'Normal:Pmenu,FloatBorder:FloatBorder,Search:None',
		}),
	},
	mapping = cmp_mappings,
    sources = cmp.config.sources({
        { name = 'nvim_lsp' },
        { name = 'buffer' },
        { name = 'path' },
    }),
})

lsp.set_preferences({
    suggest_lsp_servers = false,
    sign_icons = {
        error = 'E',
        warn = 'W',
        hint = 'H',
        info = 'I'
    }
})

lsp.on_attach(function(client, bufnr)
  local opts = {buffer = bufnr, remap = false}

  vim.keymap.set("n", "gd", function() vim.lsp.buf.definition() end, opts)
  vim.keymap.set("n", "K", function() vim.lsp.buf.hover() end, opts)
  vim.keymap.set("n", "<leader>vws", function() vim.lsp.buf.workspace_symbol() end, opts)
  vim.keymap.set("n", "<leader>vd", function() vim.diagnostic.open_float() end, opts)
  vim.keymap.set("n", "[d", function() vim.diagnostic.goto_next() end, opts)
  vim.keymap.set("n", "]d", function() vim.diagnostic.goto_prev() end, opts)
  vim.keymap.set("n", "<leader>vca", function() vim.lsp.buf.code_action() end, opts)
  vim.keymap.set("n", "<leader>vrr", function() vim.lsp.buf.references() end, opts)
  vim.keymap.set("n", "<leader>vrn", function() vim.lsp.buf.rename() end, opts)
  vim.keymap.set("i", "<C-h>", function() vim.lsp.buf.signature_help() end, opts)
end)

-- local lua_opts = lsp.nvim_lua_ls()
-- require('lspconfig').lua_ls.setup(lua_opts)

-- mason-lspconfig v2 removed `handlers` and uses vim.lsp.enable().
-- Configure servers with vim.lsp.config (merges with nvim-lspconfig defaults).
local capabilities = require("cmp_nvim_lsp").default_capabilities()
vim.lsp.config("*", {
    capabilities = capabilities,
})

vim.lsp.config('pylsp', {
    before_init = function(_, config)
        local plugins = config.settings.pylsp.plugins
        if not config.root_dir or (plugins.jedi and plugins.jedi.environment) then
            return
        end

        for _, name in ipairs({ '.venv', 'venv' }) do
            local python = vim.fs.joinpath(config.root_dir, name, 'bin', 'python')
            if vim.fn.executable(python) == 1 then
                plugins.jedi = vim.tbl_deep_extend('force', plugins.jedi or {}, {
                    environment = python,
                })
                return
            end
        end
    end,
    settings = {
        pylsp = {
            plugins = {
                pycodestyle = { ignore = { 'E501' } },
            },
        },
    },
})

vim.lsp.config("html", {
    filetypes = { "html", "templ" },
    init_options = {
        embedded_languages = {
            javascript = true,
            css = true,
        },
    },
})

vim.lsp.config("gopls", {
    filetypes = { "go", "gomod", "gowork", "gotmpl" },
    settings = {
        gopls = {
            analyses = {
                unusedparams = true,
            },
            staticcheck = true,
            hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
            },
        },
    },
})

vim.lsp.config("templ", {
    filetypes = { "templ" },
})

vim.lsp.config("tailwindcss", {
    filetypes = {
        "html",
        "css",
        "scss",
        "javascript",
        "javascriptreact",
        "typescript",
        "typescriptreact",
        "svelte",
        "vue",
        "templ",
    },
    init_options = {
        userLanguages = {
            templ = "html",
        },
    },
    root_markers = {
        "tailwind.config.js",
        "tailwind.config.cjs",
        "tailwind.config.mjs",
        "tailwind.config.ts",
        "input.css",
        "package.json",
        ".git",
    },
    settings = {
        tailwindCSS = {
            experimental = {
                -- Tailwind v4 CSS-first entry (no tailwind.config.*)
                configFile = "input.css",
                classRegex = {
                    [[class="([^"]*)"]],
                    [[class: "([^"]*)"]],
                },
            },
            validate = true,
            lint = {
                cssConflict = "warning",
                invalidApply = "error",
                invalidConfigPath = "error",
                invalidScreen = "error",
                invalidTailwindDirective = "error",
                invalidVariant = "error",
                recommendedVariantOrder = "warning",
            },
        },
    },
})

vim.lsp.config("ts_ls", {
    filetypes = {
        "javascript",
        "javascriptreact",
        "typescript",
        "typescriptreact",
        "templ",
        "html",
    },
    root_markers = {
        "package.json",
        "tsconfig.json",
        "jsconfig.json",
        ".git",
    },
})

vim.lsp.config("eslint", {
    filetypes = {
        "javascript",
        "javascriptreact",
        "typescript",
        "typescriptreact",
        "html",
        "templ",
    },
    settings = {
        workingDirectory = { mode = "auto" },
    },
})

require("mason").setup({})
require("mason-lspconfig").setup({
    ensure_installed = {
        "gopls",
        "rust_analyzer",
        "lua_ls",
        "jdtls",
        "bashls",
        "cmake",
        "clangd",
        "html",
        "pylsp",
        "cssls",
        "ts_ls",
        "tailwindcss",
        "eslint",
        "htmx",
        "templ",
        "marksman",
        "jsonls",
        "yamlls",
    },
})

lsp.setup()

vim.diagnostic.config({
    virtual_text = true,
})
