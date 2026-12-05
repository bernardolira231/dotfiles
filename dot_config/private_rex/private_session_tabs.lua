-- Number tabs within the focused session, not the client's entire sidebar.
return function(api)
  api.action {
    name = 'session_tab_select',
    title = 'Go to Tab in Current Session',
    description = 'Select tab 1..9 within the focused session only.',
    args = {index = 'integer'},
    run = function(ctx, args)
      local sid = ctx.session_id
      if not sid or not ctx.client_id then return end
      if args.index < 1 or args.index > 9 then return end
      local view, err = api.call('session.view', {session_id = sid})
      if not view then
        api.log('warn', 'Rex tab selection: ' .. tostring(err))
        return
      end
      local window = (view.windows or {})[args.index]
      if not window then return end
      -- Server focus does not switch the tab displayed by the Mac app.
      -- Queue the client action with explicit IDs, never a global index.
      api.client.queue('session.select', {
        session_id = sid, window_id = window.window_id,
      })
    end,
  }
  for index = 1, 9 do
    api.bind('ctrl+a>' .. index, 'session_tab_select', {index = index})
  end
end
