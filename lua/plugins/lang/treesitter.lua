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

    -- Move keymaps
    local move_modes = { 'n', 'x', 'o' }
    -- Loops use ]o and scopes ]x: Neovim's ]l/[l/]L/[L walk the location list
    -- and ]s/[s jump between misspellings.

    -- In diff mode ]c and [c keep their built-in meaning: next and previous change.
    local function class_or_change(keys, method, description)
      vim.keymap.set(move_modes, keys, function()
        if vim.wo.diff then
          return keys
        end
        return "<Cmd>lua require('nvim-treesitter-textobjects.move')."
          .. method
          .. "('@class.outer', 'textobjects')<CR>"
      end, { expr = true, desc = description })
    end

    -- goto_next_start
    vim.keymap.set(move_modes, ']f', function()
      require('nvim-treesitter-textobjects.move').goto_next_start('@call.outer', 'textobjects')
    end, { desc = 'Next function call start' })
    vim.keymap.set(move_modes, ']m', function()
      require('nvim-treesitter-textobjects.move').goto_next_start('@function.outer', 'textobjects')
    end, { desc = 'Next method/function def start' })
    class_or_change(']c', 'goto_next_start', 'Next class start (next change in diff mode)')
    vim.keymap.set(move_modes, ']i', function()
      require('nvim-treesitter-textobjects.move').goto_next_start('@conditional.outer', 'textobjects')
    end, { desc = 'Next conditional start' })
    vim.keymap.set(move_modes, ']o', function()
      require('nvim-treesitter-textobjects.move').goto_next_start('@loop.outer', 'textobjects')
    end, { desc = 'Next loop start' })
    vim.keymap.set(move_modes, ']x', function()
      require('nvim-treesitter-textobjects.move').goto_next_start('@local.scope', 'locals')
    end, { desc = 'Next scope' })
    vim.keymap.set(move_modes, ']z', function()
      require('nvim-treesitter-textobjects.move').goto_next_start('@fold', 'folds')
    end, { desc = 'Next fold' })

    -- goto_next_end
    vim.keymap.set(move_modes, ']F', function()
      require('nvim-treesitter-textobjects.move').goto_next_end('@call.outer', 'textobjects')
    end, { desc = 'Next function call end' })
    vim.keymap.set(move_modes, ']M', function()
      require('nvim-treesitter-textobjects.move').goto_next_end('@function.outer', 'textobjects')
    end, { desc = 'Next method/function def end' })
    vim.keymap.set(move_modes, ']C', function()
      require('nvim-treesitter-textobjects.move').goto_next_end('@class.outer', 'textobjects')
    end, { desc = 'Next class end' })
    vim.keymap.set(move_modes, ']I', function()
      require('nvim-treesitter-textobjects.move').goto_next_end('@conditional.outer', 'textobjects')
    end, { desc = 'Next conditional end' })
    vim.keymap.set(move_modes, ']O', function()
      require('nvim-treesitter-textobjects.move').goto_next_end('@loop.outer', 'textobjects')
    end, { desc = 'Next loop end' })

    -- goto_previous_start
    vim.keymap.set(move_modes, '[f', function()
      require('nvim-treesitter-textobjects.move').goto_previous_start('@call.outer', 'textobjects')
    end, { desc = 'Prev function call start' })
    vim.keymap.set(move_modes, '[m', function()
      require('nvim-treesitter-textobjects.move').goto_previous_start('@function.outer', 'textobjects')
    end, { desc = 'Prev method/function def start' })
    class_or_change('[c', 'goto_previous_start', 'Prev class start (previous change in diff mode)')
    vim.keymap.set(move_modes, '[i', function()
      require('nvim-treesitter-textobjects.move').goto_previous_start('@conditional.outer', 'textobjects')
    end, { desc = 'Prev conditional start' })
    vim.keymap.set(move_modes, '[o', function()
      require('nvim-treesitter-textobjects.move').goto_previous_start('@loop.outer', 'textobjects')
    end, { desc = 'Prev loop start' })

    vim.keymap.set(move_modes, '[x', function()
      require('nvim-treesitter-textobjects.move').goto_previous_start('@local.scope', 'locals')
    end, { desc = 'Prev scope' })

    -- goto_previous_end
    vim.keymap.set(move_modes, '[F', function()
      require('nvim-treesitter-textobjects.move').goto_previous_end('@call.outer', 'textobjects')
    end, { desc = 'Prev function call end' })
    vim.keymap.set(move_modes, '[M', function()
      require('nvim-treesitter-textobjects.move').goto_previous_end('@function.outer', 'textobjects')
    end, { desc = 'Prev method/function def end' })
    vim.keymap.set(move_modes, '[C', function()
      require('nvim-treesitter-textobjects.move').goto_previous_end('@class.outer', 'textobjects')
    end, { desc = 'Prev class end' })
    vim.keymap.set(move_modes, '[I', function()
      require('nvim-treesitter-textobjects.move').goto_previous_end('@conditional.outer', 'textobjects')
    end, { desc = 'Prev conditional end' })
    vim.keymap.set(move_modes, '[O', function()
      require('nvim-treesitter-textobjects.move').goto_previous_end('@loop.outer', 'textobjects')
    end, { desc = 'Prev loop end' })
  end,
}
