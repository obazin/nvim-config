return { -- Highlight, edit, and navigate code
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  -- The main branch explicitly does not support lazy-loading; load eagerly and
  -- let `:TSUpdate` (run on install/update) keep parsers in sync with the
  -- pinned plugin revision, per the upstream README.
  lazy = false,
  build = ':TSUpdate',
  dependencies = {
    { 'windwp/nvim-ts-autotag', opts = {} },
    { 'nvim-treesitter/nvim-treesitter-textobjects', branch = 'main' },
  },
  config = function()
    if vim.fn.executable 'tree-sitter' == 0 then
      vim.notify(
        'tree-sitter-cli not found. Install it (e.g. `brew install tree-sitter-cli`) for parser compilation.',
        vim.log.levels.WARN
      )
    end

    -- Install parsers
    require('nvim-treesitter').install {
      'bash',
      'c',
      'css',
      'diff',
      'dockerfile',
      'html',
      'git_rebase',
      'javascript',
      'json',
      'lua',
      'luadoc',
      'markdown',
      'markdown_inline',
      'python',
      'regex',
      'rust',
      'slint',
      'svelte',
      'typescript',
      'tsx',
      'vim',
      'vimdoc',
      'yaml',
    }

    -- Enable treesitter highlighting and indentation for all filetypes
    vim.api.nvim_create_autocmd('FileType', {
      callback = function(args)
        if pcall(vim.treesitter.start, args.buf) then
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })

    -- Configure textobjects
    require('nvim-treesitter-textobjects').setup {
      select = { lookahead = true },
      move = { set_jumps = true },
    }

    -- Helper to create select textobject keymap
    local function sel(lhs, query, desc, query_group)
      vim.keymap.set({ 'x', 'o' }, lhs, function()
        require('nvim-treesitter-textobjects.select').select_textobject(query, query_group or 'textobjects')
      end, { desc = desc })
    end

    -- Select keymaps
    sel('a=', '@assignment.outer', 'Select outer part of an assignment')
    sel('i=', '@assignment.inner', 'Select inner part of an assignment')
    -- Name/key and value sides, from anywhere in an assignment or object pair.
    -- Kept under i: an l or r prefix would make those keys wait in Visual and
    -- Operator-pending modes. No language defines @property captures; object
    -- pairs are @assignment captures.
    sel('ik', '@assignment.lhs', 'Select the name or key side of an assignment')
    sel('iv', '@assignment.rhs', 'Select the value side of an assignment')
    sel('aa', '@parameter.outer', 'Select outer part of a parameter/argument')
    sel('ia', '@parameter.inner', 'Select inner part of a parameter/argument')
    sel('ai', '@conditional.outer', 'Select outer part of a conditional')
    sel('ii', '@conditional.inner', 'Select inner part of a conditional')
    sel('al', '@loop.outer', 'Select outer part of a loop')
    sel('il', '@loop.inner', 'Select inner part of a loop')
    sel('af', '@call.outer', 'Select outer part of a function call')
    sel('if', '@call.inner', 'Select inner part of a function call')
    sel('am', '@function.outer', 'Select outer part of a method/function definition')
    sel('im', '@function.inner', 'Select inner part of a method/function definition')
    sel('ac', '@class.outer', 'Select outer part of a class')
    sel('ic', '@class.inner', 'Select inner part of a class')

    -- Swap keymaps
    vim.keymap.set('n', '<leader>sxa', function()
      require('nvim-treesitter-textobjects.swap').swap_next '@parameter.inner'
    end, { desc = 'Swap next parameter' })
    vim.keymap.set('n', '<leader>sxm', function()
      require('nvim-treesitter-textobjects.swap').swap_next '@function.outer'
    end, { desc = 'Swap next function' })
    vim.keymap.set('n', '<leader>sxA', function()
      require('nvim-treesitter-textobjects.swap').swap_previous '@parameter.inner'
    end, { desc = 'Swap prev parameter' })
    vim.keymap.set('n', '<leader>sxM', function()
      require('nvim-treesitter-textobjects.swap').swap_previous '@function.outer'
    end, { desc = 'Swap prev function' })

    -- Move keymaps: ]g (next) or [g (previous), then the selection's letter
    -- (af, am, ac, ai, al); uppercase jumps to the end. Neovim keeps every
    -- other bracket key. Folds use the built-in zj and zk.
    local move_modes = { 'n', 'x', 'o' }
    local function move(keys, method, query, query_group, description)
      vim.keymap.set(move_modes, keys, function()
        require('nvim-treesitter-textobjects.move')[method](query, query_group)
      end, { desc = description })
    end
    for _, object in ipairs {
      { letter = 'f', query = '@call.outer', name = 'function call' },
      { letter = 'm', query = '@function.outer', name = 'function definition' },
      { letter = 'c', query = '@class.outer', name = 'class' },
      { letter = 'i', query = '@conditional.outer', name = 'conditional' },
      { letter = 'l', query = '@loop.outer', name = 'loop' },
    } do
      local start, finish = object.letter, object.letter:upper()
      move(']g' .. start, 'goto_next_start', object.query, 'textobjects', 'Next ' .. object.name .. ' start')
      move('[g' .. start, 'goto_previous_start', object.query, 'textobjects', 'Previous ' .. object.name .. ' start')
      move(']g' .. finish, 'goto_next_end', object.query, 'textobjects', 'Next ' .. object.name .. ' end')
      move('[g' .. finish, 'goto_previous_end', object.query, 'textobjects', 'Previous ' .. object.name .. ' end')
    end
    move(']gs', 'goto_next_start', '@local.scope', 'locals', 'Next scope')
    move('[gs', 'goto_previous_start', '@local.scope', 'locals', 'Previous scope')
  end,
}
