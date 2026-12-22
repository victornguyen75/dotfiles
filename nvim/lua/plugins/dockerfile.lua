-- Disable autoformat-on-save for Dockerfiles.
--
-- LazyVim handles format-on-save itself (LazyVim.format), not through
-- conform.nvim's `format_on_save` option, which LazyVim strips out. With no
-- dedicated Dockerfile formatter, it falls back to the attached LSP
-- (`dockerls`), which reindents multi-line RUN continuations on every save
-- and creates unrelated whitespace churn in diffs.
--
-- `vim.b.autoformat = false` is LazyVim's per-buffer switch. dockerls keeps
-- its diagnostics/hover/completion, and you can still format manually with
-- <leader>cf. Defined here (plugin specs load at startup) rather than in
-- config/autocmds.lua (loads on VeryLazy) so it also applies when nvim is
-- launched directly on a Dockerfile (`nvim Dockerfile`).
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("dockerfile_no_autoformat", { clear = true }),
  pattern = "dockerfile",
  callback = function(args)
    vim.b[args.buf].autoformat = false
  end,
})

return {}
