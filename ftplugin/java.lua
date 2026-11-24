local jdtls = require("jdtls")
local root_dir = require("jdtls.setup").find_root({ ".git", "mvnw", "gradlew", "pom.xml", "build.gradle", "build.gradle.kts" })
  or vim.fn.expand("%:p:h")
local project_name = vim.fn.fnamemodify(root_dir, ":t") .. "-" .. vim.fn.sha256(root_dir):sub(1, 12)
local workspace_dir = vim.fn.stdpath("data") .. "/site/java-workspaces/" .. project_name

local capabilities = require("cmp_nvim_lsp").default_capabilities()

local bundles = {}
local mason_path = vim.fn.stdpath("data") .. "/mason/packages"

local java_debug_path = vim.fn.glob(mason_path .. "/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar", false, true)
if java_debug_path[1] then
  table.insert(bundles, java_debug_path[1])
end

local java_test_path = vim.fn.glob(mason_path .. "/vscode-java-test/server/*.jar", false, true)
for _, jar in ipairs(java_test_path) do
  table.insert(bundles, jar)
end

local java_configuration = { updateBuildConfiguration = "interactive" }
local jdk_path = "/usr/lib/jvm/java-27-openjdk"
local jdk_sources = vim.fn.stdpath("data") .. "/java-sources/openjdk-27.zip"
if vim.uv.fs_realpath("/usr/lib/jvm/default") == jdk_path and vim.fn.filereadable(jdk_sources) == 1 then
  java_configuration.runtimes = {
    { name = "JavaSE-27", path = jdk_path, sources = jdk_sources, default = true },
  }
end

local config = {
  cmd = { "jdtls", "-data", workspace_dir },
  root_dir = root_dir,
  capabilities = capabilities,
  settings = {
    java = {
      eclipse = { downloadSources = true },
      configuration = java_configuration,
      maven = { downloadSources = true },
      project = { sourcePaths = { "src" } },
      referencesCodeLens = { enabled = true, includeFields = false },
      implementationCodeLens = "none",
      inlayHints = {
        parameterNames = { enabled = "all" },
        variableTypes = { enabled = false },
        parameterTypes = { enabled = false },
        formatParameters = { enabled = false },
      },
      completion = { importOrder = { "java", "javax", "com", "org" } },
    },
  },
  init_options = {
    bundles = bundles,
  },
  on_attach = function(_, bufnr)
    vim.lsp.codelens.enable(true, { bufnr = bufnr })
    vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })

    -- Somente carrega o DAP do JDTLS se o nvim-dap principal existir
    local dap_is_ready, _ = pcall(require, "dap")
    if dap_is_ready and #java_debug_path > 0 then
      require("jdtls").setup_dap({ hotcodereplace = "auto" })
    end
  end,
}

local opts = { buffer = true, silent = true }
vim.keymap.set("n", "<leader>jo", require("jdtls").organize_imports, opts)
vim.keymap.set("n", "<leader>jc", vim.lsp.buf.code_action, opts)
vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, { buffer = true, silent = true, desc = "Ver Erro" })

if vim.fn.executable("jdtls") == 1 then
  jdtls.start_or_attach(config)
else
  vim.notify("Java: instale jdtls com :MasonInstall jdtls.", vim.log.levels.WARN)
end

vim.keymap.set("n", "<F5>", function()
  vim.cmd("write")

  local package_name = ""
  for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    local match = line:match("^%s*package%s+([%w_%.]+)%s*;")
    if match then package_name = match; break end
  end

  local class_name = vim.fn.expand("%:t:r")
  local full_class_name = (package_name ~= "") and (package_name .. "." .. class_name) or class_name
  local has_src = vim.fn.isdirectory(root_dir .. "/src") == 1
  local source_flag = has_src and "-sourcepath src" or ""
  local find_path = has_src and "src" or "."

  local cmd = "mkdir -p bin && find " .. vim.fn.shellescape(find_path)
    .. " -type f -name '*.java' -print0 | xargs -0 javac " .. source_flag
    .. " -d bin && java -cp bin " .. vim.fn.shellescape(full_class_name)
  require("chep.core.runner").terminal(cmd, root_dir, 15)
end, { buffer = true, silent = true, desc = "Compilar e Executar Java" })
