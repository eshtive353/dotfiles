return {
  -- Mason: automatic LSP/tool installer
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    opts = {
      ui = {
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    },
  },

  -- Bridge between mason and lspconfig
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = {
        "ansiblels",
        "bashls",
        "cssls",
        "docker_compose_language_service",
        "dockerls",
        "eslint",
        "golangci_lint_ls",
        "gopls",
        "html",
        "jedi_language_server",
        "jinja_lsp",
        "jsonls",
        "lua_ls",
        "marksman",
        "pylsp",
        "pyright",
        "ruff",
        "terraformls",
        "ts_ls",
        "vimls",
        "yamlls",
      },
      automatic_installation = true,
    },
  },

  -- LSP Configuration
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      local lspconfig = require("lspconfig")
      local cmp_lsp = require("cmp_nvim_lsp")

      local capabilities = vim.tbl_deep_extend(
        "force",
        {},
        vim.lsp.protocol.make_client_capabilities(),
        cmp_lsp.default_capabilities()
      )

      local on_attach = function(_, bufnr)
        local opts = function(desc)
          return { buffer = bufnr, desc = desc }
        end
        local map = vim.keymap.set

        map("n", "gd", vim.lsp.buf.definition, opts("Go to definition"))
        map("n", "gD", vim.lsp.buf.declaration, opts("Go to declaration"))
        map("n", "gi", vim.lsp.buf.implementation, opts("Go to implementation"))
        map("n", "gr", vim.lsp.buf.references, opts("Show references"))
        map("n", "K", vim.lsp.buf.hover, opts("Hover documentation"))
        map("n", "<leader>la", vim.lsp.buf.code_action, opts("Code action"))
        map("n", "<leader>lr", vim.lsp.buf.rename, opts("Rename symbol"))
        map("n", "<leader>ls", vim.lsp.buf.signature_help, opts("Signature help"))
        map("n", "<leader>lf", function()
          vim.lsp.buf.format({ async = true })
        end, opts("Format"))
        map("n", "[d", vim.diagnostic.goto_prev, opts("Previous diagnostic"))
        map("n", "]d", vim.diagnostic.goto_next, opts("Next diagnostic"))
        map("n", "<leader>ld", vim.diagnostic.open_float, opts("Line diagnostics"))
      end

      local default_config = {
        on_attach = on_attach,
        capabilities = capabilities,
      }

      -- Servers with default config
      local servers = {
        "ansiblels",
        "bashls",
        "cssls",
        "docker_compose_language_service",
        "dockerls",
        "eslint",
        "golangci_lint_ls",
        "gopls",
        "html",
        "jedi_language_server",
        "jinja_lsp",
        "jsonls",
        "marksman",
        "pylsp",
        "pyright",
        "ruff",
        "terraformls",
        "ts_ls",
        "vimls",
        "yamlls",
      }

      for _, server in ipairs(servers) do
        lspconfig[server].setup(default_config)
      end

      -- lua_ls with neovim-specific settings
      lspconfig.lua_ls.setup(vim.tbl_deep_extend("force", default_config, {
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
            workspace = {
              library = vim.api.nvim_get_runtime_file("", true),
              checkThirdParty = false,
            },
            telemetry = { enable = false },
          },
        },
      }))

      -- Diagnostic appearance
      vim.diagnostic.config({
        virtual_text = { prefix = "●" },
        signs = true,
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        float = {
          border = "rounded",
          source = true,
        },
      })

      -- Rounded borders for hover/signature help
      vim.lsp.handlers["textDocument/hover"] = vim.lsp.with(vim.lsp.handlers.hover, { border = "rounded" })
      vim.lsp.handlers["textDocument/signatureHelp"] =
        vim.lsp.with(vim.lsp.handlers.signature_help, { border = "rounded" })
    end,
  },
}
