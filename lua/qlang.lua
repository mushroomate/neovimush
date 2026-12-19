-- 按键精灵 Q 语言支持 (ft=q)
-- 语法高亮: syntax/q.vim (基于内置 vb.vim + Q 扩展)
-- 导航/缩进: after/ftplugin/q.vim
-- LSP: lsp.lua 里的 servers.q_oss (lsp/q_server.py, 只提供大纲符号)
-- 注: .qmn 是二进制 zip 包, 不参与

vim.filetype.add({
    extension = {
        q = 'q',
        Q = 'q',
    },
})

-- matchit: nvim 0.13 里 normal 模式 % 对 b:match_words 的支持靠 matchit 插件,
-- 而它在 pack/dist/opt 下默认不加载。qlang 需要它来做 If/End If、Sub/End Sub
-- 的 % 跳转 (after/ftplugin/q.vim 里有对应的 buffer 级映射)。
-- 全局 % 映射不受影响: 配置里的 no_plugin_maps=true 挡住了 matchit 的 nmap。
vim.cmd("packadd matchit")