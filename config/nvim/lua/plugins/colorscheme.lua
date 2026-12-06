return {
  {
    "masisz/wisteria.nvim",
    name = "wisteria",
    lazy = false,
    priority = 1000,
    opts = {
      transparent = true,
    },
    config = function(_, opts)
      require("wisteria").setup(opts)
      vim.cmd.colorscheme("wisteria")
    end,
  },
  {
    "vague2k/vague.nvim",
    lazy = false,
    priority = 900,
    opts = {},
  },
  {
    "EdenEast/nightfox.nvim",
    lazy = false,
    priority = 900,
    opts = {
      styles = {
        comment = "italic",
      },
    },
  },
}
