-- Recent files (`v:oldfiles`) that belong to a workspace directory: readable
-- files below it, excluding files inside a nested git repository, which is a
-- workspace of its own (e.g. ~/.config/nvim when the workspace is ~/.config).
--
-- Paths are compared and returned with symlinks resolved. A workspace reached
-- through a symlink then matches its files however they were opened, and the
-- dashboard's own `cwd_only` filter, which uses the resolved working
-- directory, keeps them.
local M = {}

---@param directory string
---@return string[]
function M.in_directory(directory)
  directory = vim.fn.fnamemodify(directory, ':p')
  directory = vim.fs.normalize(vim.uv.fs_realpath(directory) or directory)
  local prefix = directory:gsub('/$', '') .. '/'
  local files, seen = {}, {}
  for _, recent_file in ipairs(vim.v.oldfiles or {}) do
    -- Missing files do not resolve and are left out.
    local resolved = vim.uv.fs_realpath(vim.fn.fnamemodify(recent_file, ':p'))
    local path = resolved and vim.fs.normalize(resolved)
    if path and not seen[path] and path:sub(1, #prefix) == prefix and vim.fn.filereadable(path) == 1 then
      seen[path] = true
      local repository = vim.fs.root(path, '.git')
      -- A repository root strictly inside the workspace marks a separate project.
      local nested = repository ~= nil and repository:sub(1, #prefix) == prefix
      if not nested then
        table.insert(files, path)
      end
    end
  end
  return files
end

return M
