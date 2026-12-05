-- Let Vim/Neovim handle Ctrl+HJKL first. Its boundary mappings hand focus
-- back to Rex only when there is no editor window in that direction.
return function(api)
  local editor_names = {
    nvim = true, vim = true, vi = true, view = true, nview = true,
    vimdiff = true, nvimdiff = true, gvim = true, gview = true,
    rvim = true, rview = true, [".nvim-wrapped"] = true, [".vim-wrapped"] = true,
  }
  local function editor(process)
    if type(process) ~= "table" then return false end
    for _, field in ipairs({"name", "argv0", "path", "invoked_path"}) do
      local value = process[field]
      if type(value) == "string" and editor_names[value:match("([^/]+)$")] then
        return true
      end
    end
    return false
  end

  for key, direction in pairs({h = "left", j = "down", k = "up", l = "right"}) do
    local target = direction
    api.bind("ctrl+" .. key, function(ctx)
      if not ctx.block_id then return false end
      local process = api.block.call("com.superlogical.terminal", "process", {
        block_id = ctx.block_id,
      })
      -- On an unavailable process query, preserve the application's key.
      if not process then return false end
      if editor(process.foreground) then return false end
      for _, ancestor in ipairs(process.ancestors or {}) do
        if editor(ancestor) then return false end
      end
      local result, err = api.session.focus_direction({ direction = target, wrap = false })
      if not result then api.log("warn", "Rex pane navigation: " .. tostring(err)) end
      return true
    end)
  end
end
