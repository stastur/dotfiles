local home = os.getenv("HOME")
local terminal = "com.superlogical.terminal"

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

  if err then return nil end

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

  return created
end

rex.action {
  name = "sessionizer",
  title = "Open Project",
  run = function()
    local path = pick_project()
    if not path then return end

    local session = get_or_create_session(path)

    rex.client.queue('session.select', { session_id = session.session_id })
  end
}

rex.bind("ctrl+f", "sessionizer")

rex.bind("ctrl+b>r", "client.config.reload")
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>x", "client.tab.close")
rex.bind("ctrl+b>shift+l", "session.recent")
