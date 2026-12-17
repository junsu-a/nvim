return {
  -- Make lualine follow the terminal's 16-color ANSI palette and background
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      if not vim.o.termguicolors then
        local c = { fg = "NONE", bg = "NONE" }
        local b = { fg = 7, bg = "NONE" }
        opts.options = opts.options or {}
        opts.options.theme = {
          normal = { a = { fg = 0, bg = 4, gui = "bold" }, b = b, c = c },
          insert = { a = { fg = 0, bg = 2, gui = "bold" }, b = b, c = c },
          visual = { a = { fg = 0, bg = 5, gui = "bold" }, b = b, c = c },
          replace = { a = { fg = 0, bg = 1, gui = "bold" }, b = b, c = c },
          command = { a = { fg = 0, bg = 3, gui = "bold" }, b = b, c = c },
          inactive = { a = { fg = 8, bg = "NONE" }, b = { fg = 8, bg = "NONE" }, c = { fg = 8, bg = "NONE" } },
        }
      end
    end,
  },
}
