local conform = require("conform")

-- Formatter assignments and overrides come from languages.lua.
local by_ft, formatters = {}, {}
for _, lang in ipairs(require("languages")) do
  for ft, names in pairs(lang.format or {}) do by_ft[ft] = names end
  for name, spec in pairs(lang.formatters or {}) do formatters[name] = spec end
end

conform.setup({
  formatters_by_ft = by_ft,
  formatters = formatters,
  format_on_save = function(buf)
    -- Off by default; opt in per buffer with Space u f.
    if vim.b[buf].invisible_format_on_save then return { timeout_ms = 1500, lsp_format = "never" } end
  end,
})
vim.keymap.set({ "n", "v" }, "<leader>cf", function()
  conform.format({ async = true, lsp_format = "never" })
end, { desc = "Format buffer or selection" })
vim.keymap.set("n", "<leader>uf", function()
  vim.b.invisible_format_on_save = not vim.b.invisible_format_on_save
  vim.notify("Format on save: " .. (vim.b.invisible_format_on_save and "on (this buffer)" or "off"))
end, { desc = "Toggle format on save for this buffer" })
