" Vim syntax file
" Language:     按键精灵 Q 语言 (ft=q)
" Note:         built on top of the bundled Visual Basic syntax (Q is VB-flavored)

if exists("b:current_syntax") && b:current_syntax !=# "vb"
    finish
endif

" ---- base: Visual Basic (keywords / strings / ' & REM comments) ----
runtime! syntax/vb.vim
let b:current_syntax = "q"
" vb.vim already did `syn case ignore`; Q is case-insensitive too.

" ---- Q-specific comment: // ----
syntax match qComment "//.*" contains=@Spell,vbTodo

" ---- Q statements ----
syntax keyword qStatement Dimenv
syntax keyword qStatement Event

" ---- Q builtin commands (collected from real scripts) ----
syntax keyword qFunction FindPic FindPicEx FindStr FindColor FindColorEx
syntax keyword qFunction GetPixelColor GetColor IfColor IfPic
syntax keyword qFunction Delay MoveTo MoveR LeftClick LeftDblClick
syntax keyword qFunction LeftClickDown LeftClickUp RightClick RightDblClick
syntax keyword qFunction RightClickDown RightClickUp MiddleClick
syntax keyword qFunction KeyPress KeyDown KeyUp SayString
syntax keyword qFunction BeginThread EndThread PauseThread ContinueThread KillThread
syntax keyword qFunction TracePrint Log UINotification ShowMessage
syntax keyword qFunction Rnd Randomize Now Hour Minute Second Date Timer

hi def link qComment   Comment
hi def link qStatement Statement
hi def link qFunction  Function

" vim: sw=4 ts=4