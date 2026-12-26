-- pyright cannot follow the import hooks of `pip install -e .`: ask python where those packages are
local script = [[
import sys, pathlib
print(sys.executable)
for finder in sys.meta_path:
    module = sys.modules.get(getattr(finder, '__module__', ''))
    for name, path in getattr(module, 'MAPPING', {}).items():
        print(pathlib.Path(path).parents[name.count('.')])
]]

local markers = {
    'pyproject.toml',
    'setup.py',
    'setup.cfg',
    'requirements.txt',
    'Pipfile',
    'pyrightconfig.json',
    '.git',
}

local python = {} -- output of the script for each project: path of python, then the directories of the packages

return {
    -- pyright starts when python has answered: it takes 0.3 s, waiting for it would freeze neovim
    -- `python` from the project root is the pyenv one: activated environment, `.python-version`, global
    root_dir = function(buf, on_dir)
        local root = vim.fs.root(buf, markers)
        vim.system({ 'python', '-c', script }, { cwd = root, text = true, timeout = 2000 }, function(out)
            python[root or ''] = out.code == 0 and vim.split(vim.trim(out.stdout), '\n') or nil
            on_dir(root)
        end)
    end,
    before_init = function(_, config)
        local paths = python[config.root_dir or '']
        if not paths then return end
        config.settings.python.pythonPath = paths[1]
        config.settings.python.analysis.extraPaths = vim.list_slice(paths, 2)
    end,
    settings = {
        python = {
            analysis = {
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = 'openFilesOnly',
                typeCheckingMode = 'basic',
            },
        },
    },
}
