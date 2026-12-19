# Treesitter Textobjects Keybindings

Vim's built-in motions (`w`, `b`, `e`, `{`, `}`) operate on syntactic tokens — words, sentences, paragraphs. Treesitter textobjects go further: they let you select, move, and swap based on the **semantic structure** of your code. Instead of thinking "delete the next 3 lines", you think "delete this function", "swap these two arguments", or "jump to the next conditional". This makes editing intent-driven rather than positional, and the same keys work across every language treesitter supports.

Provided by [nvim-treesitter-textobjects](https://github.com/nvim-treesitter/nvim-treesitter-textobjects). Configured in `lua/plugins/lang/treesitter.lua`.

---

## Select

Use with operators (`d`, `c`, `y`, `v`). Prefix `a` = around, `i` = inside.

| Key   | Object                  |
|-------|-------------------------|
| `af`  | Function call (outer)   |
| `if`  | Function call (inner)   |
| `am`  | Method/function def     |
| `im`  | Method/function def     |
| `ac`  | Class                   |
| `ic`  | Class                   |
| `ai`  | Conditional             |
| `ii`  | Conditional             |
| `al`  | Loop                    |
| `il`  | Loop                    |
| `aa`  | Parameter/argument      |
| `ia`  | Parameter/argument      |
| `a=`  | Assignment (outer)      |
| `i=`  | Assignment (inner)      |
| `ik`  | Assignment name or key  |
| `iv`  | Assignment value        |

Assignments include object key/value pairs. `i=` selects whichever side the cursor is on; `ik` and `iv` select the name or value side from anywhere in the assignment.

Example: `daf` deletes a function call, `cim` changes the body of a function, `via` selects an argument, `civ` changes an assigned value.

---

## Move

Navigate between code elements using `]` (next) and `[` (previous). Lowercase = jump to start, uppercase = jump to end. All movements are added to the jumplist (`<C-o>` to go back).

| Next start | Prev start | Next end | Prev end | Object              |
|------------|------------|----------|----------|---------------------|
|            |            | `]F`     | `[F`     | Function call       |
| `]o`       | `[o`       | `]O`     | `[O`     | Loop                |
| `]x`       | `[x`       |          |          | Scope               |

Example: `]o` jumps to the next loop, `[x` jumps back to the previous scope.

Only bracket keys Neovim leaves free are mapped, until the Tree-sitter keys are remapped. The method, class, conditional and fold motions, and the start of function calls, are unmapped for now, so Neovim's own keys keep their meaning:

| Keys | Neovim's meaning |
|---|---|
| `]f` / `[f` | Same as `gf` |
| `]m` / `[m`, `]M` / `[M` | Next / previous start and end of a method |
| `]c` / `[c` | Next / previous diff change |
| `]C` / `[C` | Next / previous cursor (multicursor) |
| `]i` / `[i`, `]I` / `[I` | Show first / list all lines containing the word under the cursor, in this file and included files |
| `]z` / `[z` | End / start of the current open fold |
| `]s` / `[s` | Next / previous misspelling |
| `]l` / `[l`, `]L` / `[L` | Location list |

---

## Swap

Reorder adjacent code elements. `<leader>sx` prefix. Lowercase = swap with next, uppercase = swap with previous.

| Next           | Previous       | Object            |
|----------------|----------------|-------------------|
| `<leader>sxa`   | `<leader>sxA`   | Parameter/argument |
| `<leader>sxm`   | `<leader>sxM`   | Method/function    |

Example: with the cursor on a function argument, `<leader>sxa` swaps it with the next argument.
