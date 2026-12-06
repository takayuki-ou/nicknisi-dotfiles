-- Salesforce用の拡張子をNeovimに認識させる
vim.filetype.add({
  extension = {
    cls = "apex",
    trigger = "apex",
    page = "visualforce",
    component = "visualforce",
    cmp = "aura",
    app = "aura",
    evt = "aura",
    intf = "aura",
  },
})

-- Mason と LSP のプラグイン設定
return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      local mason_path = vim.fn.stdpath("data") .. "/mason"

      local ok_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
      if ok_cmp then
        vim.lsp.config("*", {
          capabilities = cmp_nvim_lsp.default_capabilities(),
        })
      end

      -- Apex LSP
      vim.lsp.config("apex_ls", {
        apex_jar_path = mason_path .. "/share/apex-language-server/apex-jorje-lsp.jar",
        apex_enable_semantic_errors = true,
        apex_enable_completion_statistics = false,
      })
      vim.lsp.enable("apex_ls")

      -- Visualforce LSP
      vim.lsp.enable("visualforce_ls")

      -- Aura LSP
      vim.lsp.config("aura_ls", {
        cmd = { "aura-language-server", "--stdio" },
        filetypes = { "aura" },
        root_markers = { "sfdx-project.json", ".git" },
      })
      vim.lsp.enable("aura_ls")
    end,
  },
}

