-- Servers come from languages.lua; this file only wires them up and sets keymaps.
local capabilities = require("blink.cmp").get_lsp_capabilities()
local tc = require("toolchain")

for _, lang in ipairs(require("languages")) do
  if lang.extensions then vim.filetype.add({ extension = lang.extensions }) end
  for name, spec in pairs(lang.lsp or {}) do
    local config = vim.deepcopy(spec)
    config.managed, config.setup = nil, nil
    config.capabilities = capabilities
    if spec.managed then
      vim.lsp.config(name, config)
      vim.lsp.enable(name)
    else
      local exe = tc.find(config.cmd[1])
      if exe then
        config.cmd[1] = exe
        if spec.setup then config = spec.setup(config) end
        vim.lsp.config(name, config)
        vim.lsp.enable(name)
      end
    end
  end
end

vim.api.nvim_create_user_command("CompileDb", tc.compile_db,
  { desc = "Generate compile_commands.json for this project (PlatformIO, CMake, Meson, Make)" })
vim.api.nvim_create_user_command("Lang", function() require("lang_status").show() end,
  { desc = "Show language servers/formatters found on this machine and how to install missing ones" })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client then
      -- Use the established Treesitter palette instead of higher-priority token recoloring.
      client.server_capabilities.semanticTokensProvider = nil
    end
    vim.lsp.inlay_hint.enable(false, { bufnr = ev.buf })
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
    end
    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("gr", function() require("mini.extra").pickers.lsp({ scope = "references" }) end, "References")
    map("gI", vim.lsp.buf.implementation, "Implementation")
    map("gy", vim.lsp.buf.type_definition, "Type definition")
    map("K", function() vim.lsp.buf.hover({ border = "rounded", max_width = 80, max_height = 16 }) end, "Hover documentation")
    map("gK", function() vim.lsp.buf.signature_help({ border = "rounded", max_width = 80, max_height = 8 }) end, "Signature help")
    map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action")
  end,
})
vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1, float = false }) end, { desc = "Next diagnostic" })
vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1, float = false }) end, { desc = "Previous diagnostic" })
