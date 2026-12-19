" Vim filetype plugin file
" Language:     按键精灵 Q 语言 (ft=q)

if exists("b:did_ftplugin")
    finish
endif
let b:did_ftplugin = 1

" ---- comments: // style ----
setlocal comments=sl://,mx:0,fx:0
setlocal commentstring=//\ %s

" ---- [[ / ]] jump between Sub / Function / Event ----
" (nvim 0.13's 'sections' option is an nroff macro table, not a regex, so use
"  explicit buffer mappings like runtime/ftplugin/vb.vim does; this also
"  shadows the global nvim-treesitter-textobjects ]] [[ maps, useless for q)
function! s:q_section(back) abort
    let l:pat = '^\s*\%(Sub\|Function\|Event\)\>'
    let l:from = line('.')
    if a:back
        if getline(l:from) =~# l:pat
            call cursor(l:from - 1, 1)
        endif
        call search(l:pat, 'bW')
    else
        if getline(l:from) =~# l:pat
            call cursor(l:from, col('$'))
        endif
        call search(l:pat, 'W')
    endif
endfunction
nnoremap <buffer> <silent> ]] <Cmd>call <SID>q_section(0)<CR>
nnoremap <buffer> <silent> [[ <Cmd>call <SID>q_section(1)<CR>

" ---- % / g% : word-pair matching via matchit (b:match_words below) ----
" (matchit's own nmaps are blocked by g:no_plugin_maps, so map the <Plug>s here;
"  note: exists("*matchit#Match_wrapper") is 0 until the autoload is sourced,
"  so gate on loaded_matchit instead -- qlang.lua does the packadd)
if exists("loaded_matchit")
    nnoremap <buffer> <silent> %  <Plug>(MatchitNormalForward)
    nnoremap <buffer> <silent> g% <Plug>(MatchitNormalBackward)
    xnoremap <buffer> <silent> %  <Plug>(MatchitVisualForward)
    xnoremap <buffer> <silent> g% <Plug>(MatchitVisualBackward)
    omap <buffer> <silent> %  <Plug>(MatchitOperationForward)
    omap <buffer> <silent> g% <Plug>(MatchitOperationBackward)
endif

" ---- % matching: block start <-> End (chains separated by ',') ----
let b:match_ignorecase = 1
let b:match_words = join([
      \ '\<Sub\>\|\<Function\>\|\<Event\>:\<End\%(\s\+\%(Sub\|Function\|Event\)\)\=\>',
      \ '\<If\>:\<ElseIf\>,\<Else\>:\<End\s\+If\>',
      \ '\<While\>:\<Wend\>',
      \ '\<Select\>:\<Case\>:\<End\s\+Select\>',
      \ '\<For\>:\<Next\>',
      \ '\<Do\>:\<Loop\>',
      \], ',')

" ---- indent: handled by ~/.config/nvim/indent/q.vim (delegates to vb.vim).
"      NOT here: LoadIndent() in runtime/indent.vim wipes indentexpr after
"      the ftplugin and re-loads indent/q.{vim,lua} instead.

" ---- Chinese identifiers: nvim 0.13+ word motions use Unicode word classes,
"      窗口框架 / 后勤妖精线程ID are whole words out of the box (cword/viw/w work).
"      (iskeyword+=<hex range> is rejected by 0.13: E474, ranges >255 go through
"       the Unicode word class instead)

" ---- legacy regex syntax (buffer-local 'syntax' option in nvim 0.13) ----
if &syntax ==# '' || &syntax ==# 'manual' || &syntax ==# 'off'
    setlocal syntax=on
endif

let b:undo_ftplugin = "setlocal com< cms< | unlet! b:match_words b:match_ignorecase | sil! nunmap <buffer> ]] | sil! nunmap <buffer> [[ | sil! nunmap <buffer> % | sil! nunmap <buffer> g% | sil! xunmap <buffer> % | sil! xunmap <buffer> g% | sil! ounmap <buffer> % | sil! ounmap <buffer> g% | delfunction s:q_section"

" vim: sw=4 ts=4
