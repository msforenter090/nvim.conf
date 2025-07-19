-- Language servers, using Neovim's built-in LSP client (no plugins).
-- Each server is a program installed on the system (e.g. clangd from pacman).

-- C / C++: clangd.
-- For projects, clangd needs compile_commands.json in the project root
-- (CMake: -DCMAKE_EXPORT_COMPILE_COMMANDS=ON). Single files work without it.
vim.lsp.config("clangd", {
    cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=never" },
    filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
    root_markers = { "compile_commands.json", "compile_flags.txt", ".clangd", ".git" },
})
vim.lsp.enable("clangd")

-- Completion menu: show while typing, don't auto-pick the first item.
--   <C-n>/<C-p> move, <C-y> accept, <C-e> close.
vim.opt.completeopt = { "menuone", "noselect", "popup" }

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client:supports_method("textDocument/completion") then
            -- Suggestions pop up as you type: from the server first, then words in open buffers.
            vim.bo[ev.buf].autocomplete = true
            vim.bo[ev.buf].complete = "o,.,w,b"
            -- Lets <C-y> also apply extras (e.g. function argument snippets).
            vim.lsp.completion.enable(true, client.id, ev.buf)
        end

        local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
        end
        map("gd", vim.lsp.buf.definition, "Go to definition")
        map("gD", vim.lsp.buf.declaration, "Go to declaration")
        if client and client.name == "clangd" then
            map("<leader>ch", function()
                local params = { uri = vim.uri_from_bufnr(ev.buf) }
                client:request("textDocument/switchSourceHeader", params, function(_, uri)
                    if uri then vim.cmd.edit(vim.uri_to_fname(uri)) end
                end, ev.buf)
            end, "Switch source/header")
        end
        map("<leader>cf", vim.lsp.buf.format, "Format file")
    end,
})

-- Show errors/warnings at the end of the line.
vim.diagnostic.config({ virtual_text = true })
