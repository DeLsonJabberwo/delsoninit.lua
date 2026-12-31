vim.opt_local.wrap = true
vim.opt_local.linebreak = true
vim.opt_local.conceallevel = 2          -- hide most syntax noise
vim.opt_local.spell = true              -- optional but nice
vim.opt_local.textwidth = 80             -- or 80 if you prefer hard wraps

-- Heading-based folding (Treesitter or classic)
vim.opt_local.foldmethod = "expr"
vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt_local.foldlevel = 99            -- start expanded
