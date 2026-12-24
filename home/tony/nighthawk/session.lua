-- session
local M = {}

function M.start(steps, done)
  local opened = {}
  local i = 0
  local sub

  local function next_step()
    i = i + 1
    local s = steps[i]
    if not s then
      sub:remove()
      done()
      return
    end
    if s.workspace then
      hl.dispatch(hl.dsp.focus({ workspace = s.workspace }))
    end
    if s.focus and opened[s.focus] then
      hl.dispatch(hl.dsp.focus({ window = opened[s.focus] }))
    end
    if s.preselect then
      hl.dispatch(hl.dsp.layout("preselect " .. s.preselect))
    end
    if s.group then
      local w = hl.get_active_window()
      if w and not w.group then
        hl.dispatch(hl.dsp.group.toggle())
      end
    end
    hl.exec_cmd("uwsm app -- " .. s.cmd)
    local mine = i
    hl.timer(function()
      if i == mine then
        next_step()
      end
    end, { timeout = 15000, type = "oneshot" })
  end

  sub = hl.on("window.open", function(w)
    local s = steps[i]
    if not s or w.class ~= s.class or opened[s.class] then
      return
    end
    opened[s.class] = w
    if s.group and opened[s.focus] and opened[s.focus].group then
      opened[s.focus].group:add(w)
    end
    if s.ratio then
      hl.dispatch(hl.dsp.focus({ window = w }))
      hl.dispatch(hl.dsp.layout("splitratio " .. s.ratio .. " exact"))
    end
    next_step()
  end)

  next_step()
end

return M
