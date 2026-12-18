-- Recent files (`v:oldfiles`) that belong to a workspace directory: readable
-- files below it, excluding files inside a nested git repository, which is a
-- workspace of its own (e.g. ~/.config/nvim when the workspace is ~/.config).
local M = {}

---@param directory string
---@return string[]
function M.in_directory(directory)
  directory = vim.fs.normalize(vim.fn.fnamemodify(directory, ':p'))
  local prefix = directory:gsub('/$', '') .. '/'
  local files = {}
  for _, recent_file in ipairs(vim.v.oldfiles or {}) do
    local path = vim.fs.normalize(vim.fn.fnamemodify(recent_file, ':p'))
    if path:sub(1, #prefix) == prefix and vim.fn.filereadable(path) == 1 then
      local repository = vim.fs.root(path, '.git')
      -- A repository root strictly inside the workspace marks a separate project.
      local nested = repository ~= nil and repository:sub(1, #prefix) == prefix
      if not nested then
        table.insert(files, recent_file)
      end
    end
  end
  return files
end

return M
