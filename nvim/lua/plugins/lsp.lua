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

  -- LSP Configuration (nvim 0.11+ native API)
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      local cmp_lsp = require("cmp_nvim_lsp")

      local capabilities = vim.tbl_deep_extend(
        "force",
        {},
        vim.lsp.protocol.make_client_capabilities(),
        cmp_lsp.default_capabilities()
      )

      -- Keymaps on LSP attach
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lsp-keymaps", { clear = true }),
        callback = function(event)
          local opts = function(desc)
            return { buffer = event.buf, desc = desc }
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
        end,
      })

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

      -- Configure each server using vim.lsp.config (nvim 0.11+)
      for _, server in ipairs(servers) do
        vim.lsp.config(server, {
          capabilities = capabilities,
        })
      end

      -- lua_ls with neovim-specific settings
      vim.lsp.config("lua_ls", {
        capabilities = capabilities,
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
      })

      -- Enable all configured servers
      vim.lsp.enable(servers)
      vim.lsp.enable("lua_ls")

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
    end,
  },
}
