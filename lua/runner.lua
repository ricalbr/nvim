-- run the current file or its project in a terminal, see the <Leader>r keymaps
--
-- to support a new language, add its shell command to `M.commands`. It starts in the
-- working directory of neovim, with these variables (keep the quotes, for the spaces):
--   $file  full path of the file      /home/me/code/main.cpp
--   $dir   directory of the file      /home/me/code
--   $stem  file name, no extension    main
local M = {}

-- filetype -> shell command
M.commands = {
    python = 'python3 -u "$file"', -- -u: print the output immediately
    sh = 'bash "$file"',
    javascript = 'node "$file"',
    -- compiled languages: `&&` runs the program only if it compiles
    c = 'cd "$dir" && gcc "$file" -o "/tmp/$stem" && "/tmp/$stem"',
    cpp = 'cd "$dir" && g++ -std=c++17 -Wall -Wshadow "$file" -o "$stem" && "./$stem"',
    rust = 'cd "$dir" && rustc "$file" && "./$stem"',
    -- documents: "run" means compile, <Leader>o opens the PDF (zathura reloads it by itself)
    -- latexmk repeats pdflatex and bibtex as needed; -cd: write the output next to the file
    tex = 'latexmk -pdf -cd -interaction=nonstopmode -file-line-error "$file"',
    typst = 'typst compile "$file"',
    -- GitHub flavour (gfm) and look (pandoc/github.lua); typst is faster than pdflatex
    markdown = 'cd "$dir" && pandoc -f gfm "$file" -o "$stem.pdf" --pdf-engine=typst -L "'
        .. vim.fn.stdpath 'config' .. '/pandoc/github.lua"',
}
M.commands.plaintex = M.commands.tex -- filetype of the .tex files without \documentclass

-- { file that marks the root of a project, shell command to run there }
-- the nearest directory wins, then the order of this list
M.projects = {
    { 'Cargo.toml', 'cargo run' },
    { 'go.mod', 'go run .' },
    { 'package.json', 'npm start' },
    { 'Makefile', 'make' },
    { 'CMakeLists.txt', 'cmake -B build && cmake --build build' },
}

local buf -- terminal of the last run: there is only one, each run replaces it

-- close the terminal and stop its program, if still running
function M.close()
    if buf and vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_buf_delete(buf, { force = true }) end
    buf = nil
end

-- save, then run a shell command in a split at the bottom, or in a new tab
-- `cwd` is the directory where it starts, by default the working directory
function M.run(cmd, tab, cwd)
    vim.cmd 'silent update'
    -- read the names now: the current buffer changes with the new window
    local env = { file = vim.fn.expand '%:p', dir = vim.fn.expand '%:p:h', stem = vim.fn.expand '%:t:r' }
    M.close()
    vim.cmd(tab and 'tabnew' or 'botright 12new')
    buf = vim.api.nvim_get_current_buf()
    vim.bo[buf].buflisted = false
    vim.fn.jobstart(cmd, { term = true, cwd = cwd, env = env })
    vim.cmd 'normal! G' -- with the cursor on the last line, the window follows the output
end

-- run a command that compiles to PDF at every save, and go back to the document
-- zathura opens as soon as there is a PDF, and M.close() closes it too
function M.watch(cmd)
    M.run('{ until [ -e "$dir/$stem.pdf" ]; do sleep 0.2; done; exec zathura "$dir/$stem.pdf"; } >/dev/null 2>&1 &\n' .. cmd)
    vim.cmd.wincmd 'p'
end

-- run the current file
function M.file(tab)
    local ft = vim.bo.filetype
    if ft == 'lua' or ft == 'vim' then
        vim.cmd 'silent update | source %' -- neovim runs these by itself
    elseif M.commands[ft] then
        M.run(M.commands[ft], tab)
    else
        vim.notify(('No run command for filetype "%s", see lua/runner.lua'):format(ft), vim.log.levels.WARN)
    end
end

-- run the project of the current file; returns false if there is none
function M.project()
    local markers = vim.tbl_map(function(project) return project[1] end, M.projects)
    local found = vim.fs.find(markers, { upward = true, type = 'file', path = vim.fn.expand '%:p:h' })[1]
    for _, project in ipairs(M.projects) do
        if found and vim.fs.basename(found) == project[1] then
            M.run(project[2], false, vim.fs.dirname(found))
            return true
        end
    end
    return false
end

return M
