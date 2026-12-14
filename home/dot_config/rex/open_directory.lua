-- Open the focused pane's directory in Finder, or in Explorer on Windows, on ctrl+a>o.

local pane_cwd = require("pane_cwd")
local unix = require("unix")

rex.action{
  name  = "open_directory",
  title = "Open pane directory in the file manager",
  run   = function(ctx, args)
    -- With ctx.server set the pane is on another machine, so its path means nothing here.
    if ctx.server ~= nil then error("the pane is on another machine", 0) end
    local directory = pane_cwd.of(ctx.block_id)
    if directory == nil then error("the pane reports no working directory", 0) end
    if unix.windows then
      -- explorer.exe exits 1 even when the window opens, so its status says nothing.
      rex.exec{ "wsl.exe", "--cd", directory, "--exec", "explorer.exe", "." }
      return
    end
    local result = rex.exec{ "open", directory }
    if not result.ok then error("open " .. directory .. " failed: " .. result.stderr, 0) end
  end,
}

rex.bind("ctrl+a>o", "open_directory")
