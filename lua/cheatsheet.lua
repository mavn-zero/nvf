local function open_cheatsheet()
  local path = vim.g.nvf_cheatsheet_path
  if not path or vim.fn.filereadable(path) == 0 then
    vim.notify("README.md not found", vim.log.levels.WARN)
    return
  end

  local lines = {}
  for _, line in ipairs(vim.fn.readfile(path)) do
    if not line:match("^%s*</?details>%s*$") then
      local title = line:match("<summary><strong>(.-)</strong></summary>")
      if title then
        table.insert(lines, "### " .. title:gsub("&amp;", "&"))
      else
        table.insert(lines, line)
      end
    end
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].filetype = "markdown"
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"

  local width = math.min(100, math.floor(vim.o.columns * 0.82))
  local height = math.min(#lines + 2, math.floor(vim.o.lines * 0.82))
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
    title = " NVF Cheatsheet (q to close) ",
    title_pos = "center",
  })

  vim.wo[win].wrap = true
  vim.wo[win].conceallevel = 2
  vim.wo[win].concealcursor = "nvc"
  vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = buf, silent = true })
  vim.keymap.set("n", "<Esc>", "<cmd>close<CR>", { buffer = buf, silent = true })
end

vim.api.nvim_create_user_command("Cheatsheet", open_cheatsheet, { desc = "Open NVF Cheatsheet" })
vim.keymap.set("n", "<leader>?", open_cheatsheet, { silent = true, desc = "NVF Cheatsheet" })
