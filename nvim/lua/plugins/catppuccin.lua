local function query_background()
  local osc11 = "\027]11;?\007"

  if vim.env.TMUX then
    -- tmux caches OSC 11 from attach time. A passthrough query refreshes that
    -- cache; the plain query then returns the updated value to Neovim.
    pcall(vim.api.nvim_ui_send, "\027Ptmux;\027" .. osc11 .. "\027\\")
    vim.defer_fn(function()
      pcall(vim.api.nvim_ui_send, osc11)
    end, 100)
  else
    pcall(vim.api.nvim_ui_send, osc11)
  end
end

return {
  "catppuccin/nvim",
  name = "catppuccin",
  lazy = false,
  priority = 1000,
  keys = {
    { "<leader>tb", function() vim.o.background = vim.o.background == "dark" and "light" or "dark" end, desc = "Toggle light/dark theme" },
  },
  opts = {
    flavour = "auto", -- latte when 'background' is light, mocha when dark
  },
  config = function(_, opts)
    require("catppuccin").setup(opts)
    vim.cmd.colorscheme("catppuccin")

    local group = vim.api.nvim_create_augroup("CatppuccinThemeSync", { clear = true })

    -- Reload with the matching flavour when Neovim updates 'background'.
    vim.api.nvim_create_autocmd("OptionSet", {
      group = group,
      pattern = "background",
      callback = function()
        vim.cmd.colorscheme("catppuccin")
      end,
    })

    vim.api.nvim_create_autocmd({ "VimEnter", "FocusGained", "VimResume" }, {
      group = group,
      callback = query_background,
    })
  end,
}
