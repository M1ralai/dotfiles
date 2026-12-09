-- :Lang — which tools each language needs, where they were found, how to install the rest.
local M = {}

local function install_hint(pkg, tc)
  local hints = {}
  if tc.os == "mac" and pkg.brew then hints[#hints + 1] = "brew install " .. pkg.brew end
  if tc.os == "linux" and pkg.apt and vim.fn.executable("apt-get") == 1 then
    hints[#hints + 1] = "sudo apt install " .. pkg.apt
  end
  if pkg.mason then hints[#hints + 1] = ":MasonInstall " .. pkg.mason .. " (LazyVim)" end
  if pkg.other then hints[#hints + 1] = pkg.other end
  return table.concat(hints, "  |  ")
end

function M.show()
  local tc = require("toolchain")
  local active = {}
  for _, client in ipairs(vim.lsp.get_clients()) do active[client.name] = true end

  local chunks = { { ("Languages (%s)\n"):format(tc.os), "Title" } }
  for _, lang in ipairs(require("languages")) do
    local servers = vim.tbl_keys(lang.lsp or {})
    table.sort(servers)
    local running = vim.tbl_filter(function(name) return active[name] end, servers)
    chunks[#chunks + 1] = { "\n" .. lang.name, "Title" }
    if #running > 0 then chunks[#chunks + 1] = { "  (running: " .. table.concat(running, ", ") .. ")", "Comment" } end
    chunks[#chunks + 1] = { "\n" }
    local tools = vim.tbl_keys(lang.install or {})
    table.sort(tools)
    for _, tool in ipairs(tools) do
      local path = tc.find(tool)
      if path then
        chunks[#chunks + 1] = { ("  ok       %-22s %s\n"):format(tool, path), "DiagnosticOk" }
      else
        chunks[#chunks + 1] = { ("  missing  %-22s %s\n"):format(tool, install_hint(lang.install[tool], tc)), "DiagnosticWarn" }
      end
    end
  end

  local gen
  for _, g in ipairs(tc.generators) do
    if vim.fs.root(0, g.markers) then gen = g break end
  end
  if gen then
    local root = vim.fs.root(0, gen.markers)
    local db = vim.uv.fs_stat(root .. "/compile_commands.json") or vim.uv.fs_stat(root .. "/build/compile_commands.json")
    chunks[#chunks + 1] = { ("\nBuild system: %s  ->  %s\n"):format(gen.name,
      db and "compile_commands.json found" or "no compile_commands.json yet, run :CompileDb"), db and "Comment" or "DiagnosticWarn" }
  end
  vim.api.nvim_echo(chunks, true, {})
end

return M
