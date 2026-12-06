return {
  {
    'rose-pine/neovim',
    name = 'rose-pine',
    priority = 1000,
    lazy = false,
    config = function()
      require('rose-pine').setup {
        styles = {
          italic = false
        },
        highlight_groups = {
          Whitespace = { fg = "highlight_med" },
        },
      }
      vim.cmd.colorscheme('rose-pine-moon')
    end
  }
}
