-- Language Support Detection Utility
-- Reads /root/.language-support file created during Docker build

local M = {}

-- Cache for language support status
local language_cache = nil

local function is_readable(path)
  return vim.fn.filereadable(path) == 1
end

-- Read language support configuration from file
function M.read_config()
  if language_cache then
    return language_cache
  end

  local config = {
    python = false,
    nodejs = false,
    go = false,
    rust = false,
    php = false,
    java = false,
    lua = true,
    rsync = false,
  }

  -- Per-machine override first (~/.language-support, e.g. deployed by chezmoi on WSL
  -- to turn off PHP/Rust there), then the repo default shipped in the config directory.
  local config_file = vim.fn.expand("~/.language-support")

  if not is_readable(config_file) then
    config_file = vim.fn.stdpath("config") .. "/.language-support"
  end

  -- Check if file not exists
  if not is_readable(config_file) then
    language_cache = config
    return config
  end

  -- Read file line by line
  local file = io.open(config_file, "r")
  if not file then
    language_cache = config
    return config
  end

  for line in file:lines() do
    -- Skip comments and empty lines
    if not line:match("^%s*#") and not line:match("^%s*$") then
      -- Parse KEY=VALUE format
      local key, value = line:match("^([^=]+)=(.+)$")
      if key and value then
        key = key:lower():gsub("^%s*(.-)%s*$", "%1") -- trim and lowercase
        value = value:gsub("^%s*(.-)%s*$", "%1") -- trim

        if config[key] ~= nil then
          config[key] = (value == "true")
        end
      end
    end
  end

  file:close()
  language_cache = config
  return config
end

-- Check if a specific language is supported
function M.is_supported(language)
  local config = M.read_config()
  language = language:lower()
  return config[language] == true
end

-- Get list of supported languages
function M.get_supported_languages()
  local config = M.read_config()
  local supported = {}

  for lang, enabled in pairs(config) do
    if enabled then
      table.insert(supported, lang)
    end
  end

  return supported
end

-- Check if rsync is available
function M.has_rsync()
  return M.is_supported("rsync") and vim.fn.executable("rsync") == 1
end

return M
