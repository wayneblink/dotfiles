---@brief
---
--- https://github.com/angular/vscode-ng-language-service
--- `angular-language-server` can be installed via npm `npm install -g @angular/language-server`.
---
--- ```lua
--- local project_library_path = "/path/to/project/lib"
--- local cmd = {"ngserver", "--stdio", "--tsProbeLocations", project_library_path , "--ngProbeLocations", project_library_path}
---
--- vim.lsp.config('angularls', {
---   cmd = cmd,
--- })
--- ```

-- npm on Windows creates both an extensionless shell shim and a `.cmd` shim.
-- Neovim's process spawner can only execute the latter.
local function server_exe(name)
  if vim.fn.has("win32") == 1 then
    local cmd = vim.fn.exepath(name .. ".cmd")
    if cmd ~= "" then
      return cmd
    end
  end
  return name
end

-- Resolve the Angular/TypeScript probe locations from the language server's
-- own installation so `require.resolve` works for its dependencies. Works for
-- npm global installs (Windows) as well as the Nix layout.
local function find_extension_path()
  local exe = server_exe("ngserver")
  if exe == "" then
    return ""
  end

  local dir = vim.fs.dirname(vim.uv.fs_realpath(exe) or exe)
  local candidates = vim.iter(vim.fs.parents(dir)):totable()
  table.insert(candidates, 1, dir)
  for _, parent in ipairs(candidates) do
    local pkg = vim.fs.joinpath(parent, "node_modules", "@angular", "language-server")
    if vim.uv.fs_stat(pkg) then
      return vim.fs.joinpath(parent, "node_modules")
    end
  end
  return ""
end

local extension_path = find_extension_path()
local extension_ts_probe = extension_path
local extension_ng_probe = extension_path == "" and ""
  or vim.fs.joinpath(extension_path, "@angular/language-server/node_modules")

---@param paths string[]
---@return string
local function join_probes(paths)
  return vim.iter(paths):filter(function(p) return p ~= "" end):join(",")
end

---@return string
local function get_angular_core_version(root_dir)
  local package_json = vim.fs.joinpath(root_dir, "package.json")
  if not vim.uv.fs_stat(package_json) then
    return ""
  end

  local contents = io.open(package_json):read("*a")
  if not contents then
    return ""
  end
  local json = vim.json.decode(contents)
  local version = (json.dependencies or {})["@angular/core"]
  return version and version:match("%d+%.%d+%.%d+") or ""
end

---@type vim.lsp.Config
return {
  -- `cmd` as a function receives the resolved config (incl. root_dir), so the
  -- probe paths and Angular version are computed per project, not at startup.
  ---@param dispatchers vim.lsp.rpc.Dispatchers
  ---@param config vim.lsp.ClientConfig
  cmd = function(dispatchers, config)
    local root = config.root_dir or vim.fn.getcwd()
    local project_probe = vim.fs.joinpath(root, "node_modules")
    local ng_probe = vim.fs.joinpath(project_probe, "@angular/language-server/node_modules")

    return vim.lsp.rpc.start({
      server_exe("ngserver"),
      "--stdio",
      "--tsProbeLocations",
      join_probes({ extension_ts_probe, project_probe }),
      "--ngProbeLocations",
      join_probes({ extension_ng_probe, ng_probe }),
      "--angularCoreVersion",
      get_angular_core_version(root),
    }, dispatchers)
  end,
  filetypes = { "typescript", "html", "typescriptreact", "typescript.tsx", "htmlangular" },
  root_markers = { "angular.json", "nx.json" },
}
