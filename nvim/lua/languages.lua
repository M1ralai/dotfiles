-- One entry per language. Adding a language = adding an entry here; lsp.lua,
-- formatting.lua and :Lang read everything from this table.
--
--   name        label shown by :Lang
--   extensions  extra vim.filetype.add() extension mappings
--   lsp         server name -> vim.lsp.config table (cmd[1] is resolved by toolchain.find)
--               managed = true: a plugin provides the server (no executable check)
--               setup = function(config) -> config, for platform-specific tweaks
--   format      filetype -> conform formatter names
--   formatters  conform formatter overrides
--   install     executable -> package name per source (mason / brew / apt), used by :Lang
local tc = require("toolchain")

return {
  {
    name = "C/C++",
    lsp = {
      clangd = {
        cmd = { "clangd", "--header-insertion=never" },
        filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
        root_markers = { ".clangd", "compile_commands.json", "compile_flags.txt", "platformio.ini", ".git" },
        setup = tc.clangd,
      },
    },
    format = { c = { "clang_format" }, cpp = { "clang_format" } },
    formatters = {
      clang_format = {
        command = function() return tc.find("clang-format") or "clang-format" end,
        prepend_args = function(_, ctx)
          -- Respect project styles; otherwise match this editor's C/C++ indentation.
          local style = vim.fs.find({ ".clang-format", "_clang-format" }, { path = ctx.dirname, upward = true })[1]
          if style then return {} end
          return { "--style={BasedOnStyle: LLVM, IndentWidth: 4, TabWidth: 4, UseTab: Never}" }
        end,
      },
    },
    install = {
      clangd = { mason = "clangd", brew = "llvm", apt = "clangd" },
      ["clang-format"] = { mason = "clang-format", brew = "clang-format", apt = "clang-format" },
    },
  },
  {
    name = "Go",
    lsp = {
      gopls = {
        cmd = { "gopls" },
        filetypes = { "go", "gomod", "gowork", "gotmpl" },
        root_markers = { "go.work", "go.mod", ".git" },
        settings = { gopls = { semanticTokens = false, completeUnimported = true } },
      },
    },
    format = { go = { "gofmt" } },
    install = {
      gopls = { mason = "gopls", brew = "gopls", other = "go install golang.org/x/tools/gopls@latest" },
      gofmt = { brew = "go", apt = "golang-go" },
    },
  },
  {
    name = "Rust",
    lsp = {
      rust_analyzer = {
        cmd = { "rust-analyzer" },
        filetypes = { "rust" },
        root_markers = { "Cargo.toml", "rust-project.json", ".git" },
        settings = { ["rust-analyzer"] = { checkOnSave = false } },
      },
    },
    format = { rust = { "rustfmt" } },
    install = {
      ["rust-analyzer"] = { mason = "rust-analyzer", other = "rustup component add rust-analyzer" },
      rustfmt = { other = "rustup component add rustfmt" },
    },
  },
  {
    name = "Zig",
    lsp = {
      zls = { cmd = { "zls" }, filetypes = { "zig", "zir" }, root_markers = { "build.zig", "build.zig.zon", ".git" } },
    },
    format = { zig = { "zigfmt" } },
    install = { zls = { mason = "zls", brew = "zls" }, zig = { brew = "zig", other = "https://ziglang.org/download" } },
  },
  {
    name = "Lua",
    lsp = {
      lua_ls = {
        cmd = { "lua-language-server" },
        filetypes = { "lua" },
        root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
        settings = { Lua = { telemetry = { enable = false }, hint = { enable = false },
          workspace = { checkThirdParty = false } } },
        setup = function(config)
          local state = vim.fn.stdpath("state")
          vim.list_extend(config.cmd, { "--logpath=" .. state .. "/lua-ls", "--metapath=" .. state .. "/lua-ls/meta" })
          config.on_init = function(client)
            local folder = client.config.root_dir or ""
            -- Neovim globals belong only to this config, not to unrelated Lua projects.
            local nvim_config = vim.fn.stdpath("config")
            local name = vim.api.nvim_buf_get_name(0)
            if name:sub(1, #nvim_config + 1) == nvim_config .. "/" and not vim.uv.fs_stat(folder .. "/.luarc.json")
              and not vim.uv.fs_stat(folder .. "/.luarc.jsonc") then
              client.config.settings.Lua.runtime = { version = "LuaJIT" }
              client.config.settings.Lua.diagnostics = { globals = { "vim" } }
              client.config.settings.Lua.workspace.library = { vim.env.VIMRUNTIME }
              client:notify("workspace/didChangeConfiguration", { settings = client.config.settings })
            end
          end
          return config
        end,
      },
    },
    format = { lua = { "stylua" } },
    install = {
      ["lua-language-server"] = { mason = "lua-language-server", brew = "lua-language-server" },
      stylua = { mason = "stylua", brew = "stylua", other = "cargo install stylua" },
    },
  },
  {
    name = "C#",
    extensions = { cshtml = "razor", razor = "razor" },
    -- roslyn.nvim (plugins.lua) locates and starts the server itself.
    lsp = { roslyn = { managed = true } },
    install = { roslyn = { mason = "roslyn" } },
  },
}
