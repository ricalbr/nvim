-- pyright cannot follow the import hooks of `pip install -e .`: ask python where those packages are
local script = [[
import sys, pathlib
print(sys.executable)
for finder in sys.meta_path:
    module = sys.modules.get(getattr(finder, '__module__', ''))
    for name, path in getattr(module, 'MAPPING', {}).items():
        print(pathlib.Path(path).parents[name.count('.')])
]]

return {
    cmd = { 'pyright-langserver', '--stdio' },
    filetypes = { 'python' },
    root_markers = {
        'pyproject.toml',
        'setup.py',
        'setup.cfg',
        'requirements.txt',
        'Pipfile',
        'pyrightconfig.json',
        '.git',
    },
    -- `python` from the project root is the pyenv one: activated environment, `.python-version`, global
    before_init = function(_, config)
        local root = config.root_dir or vim.fn.getcwd()
        local out = vim.system({ 'python', '-c', script }, { cwd = root, text = true }):wait(2000)
        if out.code ~= 0 then return end
        local paths = vim.split(vim.trim(out.stdout), '\n')
        config.settings.python.pythonPath = table.remove(paths, 1)
        config.settings.python.analysis.extraPaths = paths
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
