-- Disable autoformat-on-save for docker-compose files.
--
-- They open as filetype `yaml`, so match by filename instead (disabling all yaml would be
-- too broad). The attached `yamlls` reindents on save and creates whitespace churn in diffs.
-- `vim.b.autoformat = false` is LazyVim's per-buffer switch; <leader>cf still formats manually.
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  group = vim.api.nvim_create_augroup("docker_compose_no_autoformat", { clear = true }),
  pattern = { "docker-compose*.yml", "docker-compose*.yaml", "compose*.yml", "compose*.yaml" },
  callback = function(args)
    vim.b[args.buf].autoformat = false
  end,
})

return {}
