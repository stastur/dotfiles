local home = os.getenv("HOME")
local terminal = "com.superlogical.terminal"
local prev_session_id

local split_str = function(s, delimiter)
  local chunks = {}

  for v in string.gmatch(s, "[^" .. delimiter .. "]+") do
    table.insert(chunks, v)
  end

  return chunks
end

-- /users/x/dir -> dir
local path_title = function(path)
  return string.match(path, "([^/]+)/*$")
end

-- /users/x/dir -> ~/dir
local path_subtitle = function(path)
  return "~" .. string.sub(path, #home + 1)
end

local switch_session = function(from, to)
  prev_session_id = from
  rex.client.queue('session.select', { session_id = to })
end

local pick_project = function()
  local r, err = rex.exec {
    "find",
    home .. "/workspace",
    home .. "/personal-projects",
    home,
    "-mindepth", "1",
    "-maxdepth", "1",
    "-type", "d",
  }

  assert(r.ok, err)

  local paths = split_str(r.stdout, "\n")
  local items = {}

  for _, path in pairs(paths) do
    table.insert(items, {
      id = path,
      title = path_title(path),
      subtitle = path_subtitle(path),
    })
  end

  local pick = rex.ui.pick {
    title       = "Open project",
    placeholder = "Filter projects",
    items       = items,
  }

  return pick
end

local get_or_create_session = function(path)
  local label = path_title(path)
  local listed = rex.call("session.list")

  for _, s in pairs(listed.sessions or {}) do
    if s.label == label then return s end
  end

  local shell = function(input)
    return rex.layout.block {
      flavor = "com.superlogical.terminal.shell",
      options = { cwd = path, initial_input = input },
    }
  end

  local created, err = rex.call("session.create", {
    label = label,
    initial_windows = {
      { layout = shell("nvim .\n") },
      { layout = shell() },
    }
  })
  assert(created, err)

  rex.call("session.focus_window", { session_id = created.session_id, window_id = created.initial_windows[1].window_id })

  return created
end

rex.action {
  name = "sessionizer",
  title = "Open Project",
  run = function(ctx)
    local path = pick_project()
    if not path then return end

    local session = get_or_create_session(path)

    switch_session(ctx.session_id, session.session_id)
  end
}

rex.action {
  name = "scratch",
  title = "Scratch",
  run = function(ctx)
    local label = "scratch"
    local listed = rex.call("session.list")

    local scratch_session
    for _, s in pairs(listed.sessions or {}) do
      if s.label == label then scratch_session = s end
    end

    if not scratch_session then
      local created, err = rex.call("session.create", {
        label = label,
        initial_windows = {
          { layout = rex.layout.block { flavor = "com.superlogical.terminal.shell", } },
        }
      })

      assert(created, err)

      scratch_session = created
    end

    switch_session(ctx.session_id, scratch_session.session_id)
  end
}

rex.action {
  name = "close_other_sessions",
  title = "Close Other Sessions",
  run = function(ctx)
    local listed = rex.call("session.list")

    for _, s in pairs(listed.sessions or {}) do
      if s.session_id ~= ctx.session_id then
        rex.call("session.destroy", { session_id = s.session_id })
      end
    end
  end
}

rex.action {
  name = "recent_session",
  title = "Recent session",
  run = function(ctx)
    if not prev_session_id then return end

    switch_session(ctx.session_id, prev_session_id)
  end
}

rex.bind("ctrl+f", "sessionizer")
rex.bind("ctrl+b>s", "scratch")
rex.bind("ctrl+b>shift+l", "recent_session")

rex.bind("ctrl+b>r", "client.config.reload")
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>x", "client.tab.close")
for i = 0, 8 do rex.bind("ctrl+b>" .. tostring(i), "client.tab.goto", { index = i + 1 }) end
