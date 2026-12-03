-- Only load Java support (jdtls + treesitter parser) if Java is enabled
local lang_support = require("utils.language-support")

if not lang_support.is_supported("java") then
  return {}
end

-- JDKs come from mise. jdtls itself needs `mise use -g java@temurin-25`; projects bring their own.
local mise_java = vim.fn.expand("~/.local/share/mise/installs/java/")

-- Register every temurin JDK mise has installed (temurin-21 -> JavaSE-21), so a project compiles
-- against the JDK it targets instead of the one that runs jdtls.
local function mise_runtimes()
  local runtimes = {}
  for name in vim.fs.dir(mise_java) do
    local major = name:match("^temurin%-(%d+)$")
    if major then
      runtimes[#runtimes + 1] = { name = "JavaSE-" .. major, path = mise_java .. name }
    end
  end
  return runtimes
end

-- m2e inside jdtls ignores MAVEN_ARGS. When a project relocates the local repository with
-- -Dmaven.repo.local, hand jdtls a matching settings.xml; otherwise it downloads every
-- dependency a second time into ~/.m2.
local function maven_user_settings()
  local repo = (vim.env.MAVEN_ARGS or ""):match("%-Dmaven%.repo%.local=(%S+)")
  if not repo then
    return nil
  end
  local file = ("%s/jdtls/maven-settings-%s.xml"):format(vim.fn.stdpath("cache"), vim.fn.sha256(repo):sub(1, 8))
  if not vim.uv.fs_stat(file) then
    vim.fn.mkdir(vim.fs.dirname(file), "p")
    vim.fn.writefile({ "<settings><localRepository>" .. repo .. "</localRepository></settings>" }, file)
  end
  return file
end

local jdtls_settings = {
  java = {
    configuration = {
      runtimes = mise_runtimes(),
      maven = { userSettings = maven_user_settings() },
    },
  },
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "java" } },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        jdtls = {
          -- jdtls 1.62+ itself needs Java 25 to start.
          cmd_env = { JAVA_HOME = mise_java .. "temurin-25" },
          settings = jdtls_settings,
          -- Settings sent after startup arrive too late for the first Maven import, so send them on initialize too.
          init_options = { settings = jdtls_settings },
        },
      },
    },
  },
}
