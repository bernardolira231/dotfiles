-- Confirmed, ID-pinned Herdr-style closing. No noninteractive consent bypass.
return function(api)
  local function call(method, args)
    local value, err = api.call(method, args)
    if value == nil then error(err or (method .. " failed"), 0) end
    return value
  end

  local function inventory(session_id)
    local result = call("session.list_blocks", { session_id = session_id })
    local ids = {}
    for _, block in ipairs(result.blocks or {}) do
      ids[#ids + 1] = table.concat({block.block_id or "", block.placement or "",
                                  block.window_id or ""}, "|")
    end
    table.sort(ids)
    return table.concat(ids, "\n"), #(result.blocks or {})
  end

  local function close(ctx, requested)
    -- Freeze IDs before yielding to the confirmation dialog. Never queue a
    -- focus-relative close: the person may switch tabs while it is open.
    local sid = ctx.session_id
    if not sid then error("No session selected; nothing was closed.", 0) end
    local view = call("session.view", { session_id = sid })
    local signature, total = inventory(sid)
    local target, block_count
    local bid = ctx.block_id
    for _, window in ipairs(view.windows or {}) do
      local count, found = 0, false
      for _, layer in ipairs(window.layers or {}) do
        for _, block in ipairs(layer.blocks or {}) do
          count = count + 1
          if bid and block.block_id == bid then found = true end
        end
      end
      if found or (not bid and window.window_id == view.active_window_id) then
        target, block_count = window, count
      end
    end
    if requested ~= "session" and not target then
      error("The original pane is no longer available; nothing was closed.", 0)
    end
    if not bid and target then bid = target.focused_block_id end
    if requested == "pane" and not bid then
      error("No pane selected; nothing was closed.", 0)
    end

    local kind = requested
    -- Detached blocks are real work: never destroy them through a last-tab
    -- cascade. Only an explicit session-close request may include them.
    if target and #(view.windows or {}) == 1 and total == block_count and
       (requested == "tab" or (requested == "pane" and block_count == 1)) then
      kind = "session"
    end
    local label = kind == "session" and (view.label or sid) or
                  kind == "tab" and (target.label or target.window_id) or bid
    local answer = api.ui.pick {
      title = "Close " .. kind .. " '" .. label .. "'?",
      items = {
        { id = "close", title = "Close " .. kind,
          subtitle = "Programs in this " .. kind .. " will close. Unsaved work may be lost." },
        { id = "cancel", title = "Cancel", subtitle = "Keep everything running" },
      },
    }
    if answer ~= "close" then return end

    -- Refuse stale consent rather than extending it to newly opened work.
    local current = call("session.view", { session_id = sid })
    local current_signature = inventory(sid)
    if current.revision ~= view.revision or current_signature ~= signature then
      api.log("warn", "The session changed while confirming; nothing was closed. Try again.")
      return
    end
    if kind == "session" then
      call("session.destroy", { session_id = sid, undoable = true })
    elseif kind == "tab" then
      call("session.close_window", { session_id = sid,
        window_id = target.window_id, undoable = true })
    else
      -- Native block.close also removes the tab if this was its last pane.
      call("block.close", { session_id = sid, block_id = bid, undoable = true })
    end
  end

  for _, entry in ipairs({
    { "pane", "Close Pane (Herdr, Confirm)" },
    { "tab", "Close Tab (Herdr, Confirm)" },
    { "session", "Close Session (Herdr, Confirm)" },
  }) do
    local scope = entry[1]
    api.action {
      name = "herdr_close_" .. scope,
      title = entry[2],
      description = "Confirm closing the original " .. scope .. "; the last pane/tab closes its session.",
      args = { type = "object", additionalProperties = false },
      run = function(ctx) return close(ctx, scope) end,
    }
  end
end
