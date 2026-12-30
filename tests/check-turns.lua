-- Checks that .docx renders at once take turns with the reference document
-- (take_turn in _extensions/apaquarto/referencedoc.lua).
--
--   quarto pandoc lua tests/check-turns.lua
--
-- What goes wrong here goes wrong for a few milliseconds, on macOS and Linux,
-- when two renders look at the turn of a third just as it ends, so rendering
-- documents seldom shows it. The module itself is run instead, several times
-- over at once, on a file system, a clock and processes made up here. Each
-- render stops before every step it takes outside of itself, and which goes on
-- next is drawn at random, from a seed, so that a failure can be repeated.

local file = arg[1] or "_extensions/apaquarto/referencedoc.lua"
local runs = tonumber(arg[2]) or 3000
local seed_only = tonumber(arg[3])

local function simulate(system, seed)
  math.randomseed(seed)
  local now, files, folders = 0, {}, {}
  local alive, renders, log = {}, {}, {}
  local turn, clash, warned = nil, nil, 0

  local function world(me)
    local function step() coroutine.yield(0) end
    local function parent(path) return path:match("^(.*)/[^/]*$") end
    local function open(path, mode)
      step()
      if mode:find("r") then
        local f = files[path]
        if not f then return nil end
        return { read = function() step() return f.text end, close = function() end }
      end
      if not folders[parent(path)] then return nil end
      -- Opened for writing and written are two steps, as they are on a disk
      local f = { text = "", open = me }
      files[path] = f
      log[#log + 1] = me .. " makes " .. path:match("[^/]*$")
      return {
        write = function(_, text) step() f.text = text end,
        flush = function() end,
        close = function() f.open = nil end,
      }
    end
    local function remove(path)
      step()
      local f = files[path]
      if not f then return nil end
      if system == "mingw32" and f.open and alive[f.open] then return nil end
      files[path] = nil
      log[#log + 1] = me .. " deletes " .. path:match("[^/]*$")
      return true
    end
    local function inside(folder)
      local names = {}
      for path in pairs(files) do
        if parent(path) == folder then names[#names + 1] = path:match("[^/]*$") end
      end
      return names
    end
    local env = setmetatable({}, { __index = _G })
    env.PANDOC_WRITER_OPTIONS = { reference_doc = "/x/apaquarto.docx" }
    env.quarto = { log = { warning = function() warned = warned + 1 end } }
    env.io = { open = open }
    env.os = {
      getenv = function() return "/tmp" end, remove = remove,
      time = function() return math.floor(now) end,
      -- A loop that waits for the clock is a sleep
      clock = function() coroutine.yield(0.05) return now end,
    }
    env.pandoc = {
      utils = { sha1 = function() return ("0"):rep(40) end },
      pipe = function(command, args)
        if command == "sleep" then coroutine.yield(tonumber(args[1])) return "" end
        step()
        if command == "sh" then return me .. "\n" end
        if command == "ps" then
          if alive[args[2]] then return "pandoc\n" end
          error("no such process")
        end
        error("no " .. command)
      end,
      system = {
        os = system,
        get_working_directory = function() return "/x" end,
        make_directory = function(path)
          step()
          if folders[path] then error("exists") end
          folders[path] = true
        end,
        list_directory = function(path)
          step()
          if not folders[path] then error("none") end
          return inside(path)
        end,
        remove_directory = function(path, all)
          step()
          if not folders[path] then error("none") end
          local names = inside(path)
          if #names > 0 and not all then error("not empty") end
          for _, name in ipairs(names) do
            local f = files[path .. "/" .. name]
            if system == "mingw32" and f.open and alive[f.open] then error("open") end
          end
          for _, name in ipairs(names) do files[path .. "/" .. name] = nil end
          folders[path] = nil
          log[#log + 1] = me .. " removes the folder"
        end,
      },
    }
    return env
  end

  for i = 1, 5 do
    local me = tostring(100 + i)
    local env = world(me)
    local module = assert(loadfile(file, "t", env))()
    alive[me] = true
    renders[i] = { me = me, wake = math.random() * 0.5, run = coroutine.create(function()
      -- One is stopped now and then, wherever it is
      local before = warned
      module.take_turn()
      if warned > before then return end
      log[#log + 1] = me .. " has its turn"
      if turn and alive[turn] then clash = clash or (turn .. " and " .. me) end
      turn = me
      coroutine.yield(math.random() * 0.4)
    end) }
  end
  local stopped = math.random() < 0.2 and math.random(5) or nil
  local stop_at = math.random() * 0.6

  for _ = 1, 200000 do
    local ready, soonest = {}, nil
    for i, r in ipairs(renders) do
      if stopped == i and now >= stop_at then r.done = true alive[r.me] = nil end
      if not r.done then
        if r.wake <= now then ready[#ready + 1] = r end
        if not soonest or r.wake < soonest then soonest = r.wake end
      end
    end
    if not soonest then return clash, warned, log, now end
    if #ready == 0 then now = soonest else
      local r = ready[math.random(#ready)]
      now = now + 0.0005
      local ok, wait = coroutine.resume(r.run)
      if not ok then error(wait) end
      if coroutine.status(r.run) == "dead" then
        r.done = true alive[r.me] = nil
        log[#log + 1] = r.me .. " is over"
      else r.wake = now + wait end
    end
  end
  return "never finished", warned, log, now
end

local failed = false
for _, system in ipairs({ "linux", "mingw32" }) do
  local clashes, warnings, longest, first = 0, 0, 0, nil
  for seed = seed_only or 1, seed_only or runs do
    local clash, warned, log, took = simulate(system, seed)
    warnings = warnings + warned
    longest = math.max(longest, took)
    if clash then
      clashes = clashes + 1
      first = first or { seed = seed, clash = clash, log = log }
    end
  end
  print(("%s: %d of %d runs had two renders with a turn at once; %d gave up waiting; longest %.1f s")
    :format(system == "linux" and "macOS and Linux" or "Windows", clashes,
      seed_only and 1 or runs, warnings, longest))
  if first then
    failed = true
    print("  first, seed " .. first.seed .. ": " .. first.clash)
    print("    " .. table.concat(first.log, "\n    "))
  end
end
os.exit(failed and 1 or 0)
