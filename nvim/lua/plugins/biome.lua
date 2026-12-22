-- Projects that ship a biome.json/biome.jsonc (e.g. graphql-mocker) use Biome
-- instead of Prettier/ESLint, mirroring their VSCode workspace settings
-- ("editor.defaultFormatter": "biomejs.biome", "prettier.enable": false).
--
-- The explicit `condition` below (requiring biome.json{,c} to exist) makes
-- this a no-op in repos that don't use Biome, so Prettier/ESLint (set up by
-- the formatting.prettier / linting.eslint extras) keep working there. This
-- guard is required because conform's bundled "biome" formatter falls back
-- to a bare `biome` on $PATH when node_modules/.bin/biome is absent, and
-- Mason installs `biome` globally for the LSP server below -- without the
-- condition, non-Biome repos would still get formatted with Biome's default
-- style (double quotes, semicolons).
-- Prettier (wired up by lazyvim.plugins.extras.formatting.prettier) runs
-- whenever it can infer a parser, even with no .prettierrc in the repo --
-- it then falls back to its own defaults (semi=true, singleQuote=false),
-- which clobbers repos like admin/ that use oxfmt/.oxfmtrc.json instead.
-- Require a real Prettier config before it's allowed to run; oxfmt/biome
-- above still cover their own repos regardless of this setting.
vim.g.lazyvim_prettier_needs_config = true

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        biome = {},
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      for _, ft in ipairs({ "javascript", "javascriptreact", "typescript", "typescriptreact", "json", "jsonc" }) do
        local existing = opts.formatters_by_ft[ft] or {}
        -- oxfmt first (repos like admin/ that ship .oxfmtrc.json), then
        -- biome (repos with biome.json), then whatever was already wired
        -- up (e.g. prettier/eslint) as the final fallback.
        local merged = { "oxfmt", "biome" }
        for _, formatter in ipairs(existing) do
          table.insert(merged, formatter)
        end
        merged.stop_after_first = true -- use the first available/condition-matching formatter
        opts.formatters_by_ft[ft] = merged
      end

      -- Mason installs a `biome` CLI globally alongside the `biome` LSP
      -- server (see below), so conform's bundled "biome" formatter can
      -- resolve to that global binary via $PATH even in repos with no
      -- local node_modules/.bin/biome. Without this guard, projects that
      -- don't use Biome at all (no biome.json) would silently get
      -- formatted with Biome's default style (double quotes, semicolons)
      -- instead of falling back to Prettier/ESLint as intended.
      opts.formatters = opts.formatters or {}
      opts.formatters.biome = vim.tbl_deep_extend("force", opts.formatters.biome or {}, {
        condition = function(_, ctx)
          return vim.fs.find({ "biome.json", "biome.jsonc" }, { path = ctx.dirname, upward = true })[1] ~= nil
        end,
      })

      -- conform.nvim bundles an `oxfmt` formatter (oxc-project's
      -- Prettier-compatible formatter), but doesn't wire it into any
      -- filetype by default. Gate it the same way as biome above: only
      -- run it in repos that actually ship an oxfmt config, so unrelated
      -- repos aren't affected. Without this, TS/JS files in oxfmt repos
      -- (e.g. admin/, which sets semi=false, singleQuote=true) fall
      -- through to Prettier's own defaults (semicolons, double quotes)
      -- whenever no .prettierrc exists, silently reformatting against
      -- the repo's actual style.
      opts.formatters.oxfmt = vim.tbl_deep_extend("force", opts.formatters.oxfmt or {}, {
        condition = function(_, ctx)
          return vim.fs.find(
            { ".oxfmtrc.json", ".oxfmtrc.jsonc", "oxfmt.config.ts" },
            { path = ctx.dirname, upward = true }
          )[1] ~= nil
        end,
      })

      return opts
    end,
  },
}
