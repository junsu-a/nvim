-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.opt.termguicolors = false
vim.opt.colorcolumn = "80,100"

-- Backport Neovim 0.12+ vim.lsp.codelens.enable / is_enabled for Neovim 0.11.x
-- (required by newer nvim-lspconfig server configs such as terraformls)
if vim.lsp and vim.lsp.codelens and not vim.lsp.codelens.enable then
  local enabled_bufs = {} ---@type table<integer, boolean>
  local global_enabled = false

  ---@param filter? { bufnr?: integer }
  vim.lsp.codelens.is_enabled = function(filter)
    local bufnr = filter and filter.bufnr
    if bufnr then
      bufnr = bufnr == 0 and vim.api.nvim_get_current_buf() or bufnr
      if enabled_bufs[bufnr] ~= nil then
        return enabled_bufs[bufnr]
      end
    end
    return global_enabled
  end

  ---@param enable? boolean
  ---@param filter? { bufnr?: integer, client_id?: integer }
  vim.lsp.codelens.enable = function(enable, filter)
    enable = enable == nil or enable
    filter = filter or {}
    local bufnr = filter.bufnr and (filter.bufnr == 0 and vim.api.nvim_get_current_buf() or filter.bufnr) or nil
    if bufnr then
      enabled_bufs[bufnr] = enable
    else
      global_enabled = enable
    end

    local group = vim.api.nvim_create_augroup("nvim_compat_codelens", { clear = false })
    if bufnr then
      vim.api.nvim_clear_autocmds({ group = group, buffer = bufnr })
    else
      vim.api.nvim_clear_autocmds({ group = group })
    end

    if not enable then
      vim.lsp.codelens.clear(filter.client_id, bufnr)
      return
    end

    vim.lsp.codelens.refresh({ bufnr = bufnr })
    vim.api.nvim_create_autocmd({ "BufEnter", "CursorHold", "InsertLeave" }, {
      group = group,
      buffer = bufnr,
      callback = function(ev)
        if vim.api.nvim_buf_is_valid(ev.buf) then
          vim.lsp.codelens.refresh({ bufnr = ev.buf })
        end
      end,
    })
  end
end
