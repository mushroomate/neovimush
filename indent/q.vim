" Vim indent file
" Language:     按键精灵 Q 语言 (ft=q)
" Note:         runtime/indent.vim's LoadIndent() wipes indentexpr (via
"               b:undo_indent) after the ftplugin runs, then loads
"               indent/q.{vim,lua} -- so the indent must live HERE, not in
"               after/ftplugin/q.vim. This file delegates to the bundled
"               Visual Basic indent (Q is VB-flavored: Sub/Function/If/
"               While/Select/Do blocks with End/Wend/Next/Loop closers).

if exists("b:did_indent")
    finish
endif

runtime indent/vb.vim

" fallback if the bundled vb indent is ever missing
if !exists("b:did_indent")
    let b:did_indent = 1
    setlocal autoindent
endif

" vim: sw=4 ts=4