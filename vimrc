" ============================================================================
" Ported from ~/.config/nvim/init.lua
" Vim 9.2+ reads this from ~/.config/vim/vimrc
" Older Vim reads ~/.vim/vimrc
" ============================================================================

set nocompatible
set encoding=utf-8
scriptencoding utf-8

" ---------------------------------------------------------------------------
" Syntax and indent
" Vim has no tree-sitter; this is the regex-based highlighter instead.
" ---------------------------------------------------------------------------
syntax on
filetype plugin indent on

" ---------------------------------------------------------------------------
" Colorscheme
" Needs a Vim port of gruber-darker installed under ~/.vim/pack/*/start/
" silent! so a missing scheme does not abort the rest of this file.
" ---------------------------------------------------------------------------
set termguicolors
silent! colorscheme gruber-darker

" ---------------------------------------------------------------------------
" Line numbers
" ---------------------------------------------------------------------------
set number                      " absolute number on the cursor line
set relativenumber              " relative offsets elsewhere, for {count}j/k

" ---------------------------------------------------------------------------
" Indentation (4-space)
" ---------------------------------------------------------------------------
set tabstop=4                   " columns per literal \t
set softtabstop=4
set shiftwidth=4                " columns per >>, <<, cindent step
set expandtab                   " tabs expand to spaces on insert
set autoindent                  " carry indent to new line
set nosmartindent               " cindent supersedes it here
set cindent                     " full C indentation state machine

" ---------------------------------------------------------------------------
" Statusline / cursor / guides
" ---------------------------------------------------------------------------
set ruler                       " line,col + %-through-file
set nocursorline                " no current-line highlight
set colorcolumn=101             " column limit guide
set scrolloff=10                " context lines before scrolling

" 'guicursor' only applies to GUI Vim. Terminal Vim leaves the shape alone,
" so foot's own block cursor carries over untouched. To force it regardless:
" let &t_SI = "\e[2 q"
" let &t_EI = "\e[2 q"
" let &t_SR = "\e[2 q"

" ---------------------------------------------------------------------------
" gj/gk operate on screen lines; fall through to j/k when a count is given,
" so numbered motions (5j) stay on logical lines
" ---------------------------------------------------------------------------
nnoremap <expr> <silent> j v:count == 0 ? 'gj' : 'j'
nnoremap <expr> <silent> k v:count == 0 ? 'gk' : 'k'

" ---------------------------------------------------------------------------
" Match pairs
" ---------------------------------------------------------------------------
set showmatch

" ---------------------------------------------------------------------------
" Search
" ---------------------------------------------------------------------------
set ignorecase
set smartcase
set incsearch
set hlsearch

" ---------------------------------------------------------------------------
" Input latency
" ---------------------------------------------------------------------------
set timeoutlen=300

" ---------------------------------------------------------------------------
" Clipboard
" Needs +clipboard or +wayland_clipboard. Check with:
"   :echo has('clipboard') has('wayland_clipboard')
"   :echo v:clipmethod
" ---------------------------------------------------------------------------
set clipboard=unnamedplus

" ---------------------------------------------------------------------------
" Whitespace indicator
" Must come after :colorscheme, which resets highlight groups.
" ---------------------------------------------------------------------------
set list
set listchars=space:·
highlight Whitespace guifg=#282828
highlight SpecialKey guifg=#282828

" ---------------------------------------------------------------------------
" Hollow cursor in inactive windows
" matchaddpos() replaces Neovim's extmarks; matches are window-local.
" ---------------------------------------------------------------------------
highlight GhostCursor gui=underline guisp=#ffdd33 cterm=underline

function! s:GhostOn() abort
  if exists('w:nyx_ghost_id')
    return
  endif
  let w:nyx_ghost_id = matchaddpos('GhostCursor', [[line('.'), col('.'), 1]])
endfunction

function! s:GhostOff() abort
  if exists('w:nyx_ghost_id')
    silent! call matchdelete(w:nyx_ghost_id)
    unlet w:nyx_ghost_id
  endif
endfunction

augroup nyx_ghost_cursor
  autocmd!
  autocmd WinLeave     * call s:GhostOn()
  autocmd CmdlineEnter * call s:GhostOn() | redraw
  autocmd WinEnter     * call s:GhostOff()
  autocmd CmdlineLeave * call s:GhostOff()
augroup END

" ---------------------------------------------------------------------------
" Filetype-scoped indent overrides
" ---------------------------------------------------------------------------
augroup nyx_python_indent
  autocmd!
  " off-side rule makes brace-driven heuristics wrong; the simpler
  " colon/keyword heuristic is the better fit
  autocmd FileType python setlocal nocindent smartindent
augroup END

" ---------------------------------------------------------------------------
" Per-filetype build commands, driving :make and the quickfix list
" % and %< are expanded by :make, as in the Neovim config
" ---------------------------------------------------------------------------
let s:cflags = '-Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wformat=2 -Werror -g'

let s:build = {
      \ 'c':      {'makeprg': 'gcc ' . s:cflags . ' -o %< %'},
      \ 'cpp':    {'makeprg': 'g++ ' . s:cflags . ' -o %< %'},
      \ 'python': {'compiler': 'pyunit', 'makeprg': 'python3 %'},
      \ 'java':   {'compiler': 'javac',  'makeprg': 'javac %'},
      \ 'rust':   {'compiler': 'cargo',  'makeprg': 'cargo build'},
      \ 'php':    {'compiler': 'php',    'makeprg': 'php -l %'},
      \ 'cs':     {'compiler': 'dotnet', 'makeprg': 'dotnet build'},
      \ }

function! s:SetBuild() abort
  let l:cfg = get(s:build, &filetype, {})
  if empty(l:cfg)
    return
  endif
  if has_key(l:cfg, 'compiler')
    " silent! because a missing compiler plugin would otherwise error here
    silent! execute 'compiler ' . l:cfg.compiler
  endif
  if has_key(l:cfg, 'makeprg')
    let &l:makeprg = l:cfg.makeprg
  endif
endfunction

augroup nyx_build
  autocmd!
  autocmd FileType c,cpp,cs,java,php,python,rust call s:SetBuild()
augroup END

packadd comment
