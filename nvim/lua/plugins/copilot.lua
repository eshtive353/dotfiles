return {
  {
    "github/copilot.vim",
    event = "InsertEnter",
    config = function()
      -- Remap accept to C-J to avoid Tab conflict with nvim-cmp
      vim.g.copilot_no_tab_map = true
      vim.keymap.set("i", "<C-J>", 'copilot#Accept("<CR>")', {
        expr = true,
        replace_keycodes = false,
        desc = "Accept Copilot suggestion",
      })
      vim.keymap.set("i", "<C-]>", "<Plug>(copilot-dismiss)", { desc = "Dismiss Copilot" })
      vim.keymap.set("i", "<M-]>", "<Plug>(copilot-next)", { desc = "Next Copilot suggestion" })
      vim.keymap.set("i", "<M-[>", "<Plug>(copilot-previous)", { desc = "Previous Copilot suggestion" })

      vim.g.copilot_filetypes = {
        ["*"] = true,
        ["markdown"] = true,
        ["help"] = false,
        ["gitcommit"] = true,
        ["gitrebase"] = false,
      }
    end,
  },
}
