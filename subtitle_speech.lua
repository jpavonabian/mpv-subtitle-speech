-- subtitle_speech: speaks mpv's subtitles through speech-dispatcher, the
-- speech system Orca uses on Linux, so they can be followed without seeing
-- them. Works with every subtitle mpv can show: .srt and .ass files and
-- tracks inside the video (.mkv).
--
-- Settings: ~/.config/mpv/script-opts/subtitle_speech.conf (see the README).
-- Keys (change them in input.conf with script-binding subtitle_speech/...):
--   Ctrl+Alt+s   speech on or off           (subtitle_speech/toggle)
--   Ctrl+Alt+r   say the current subtitle   (subtitle_speech/repeat)
--
-- Copyright (C) 2026 Jesús Pavón Abián. GPL-3.0-or-later.

local mp = require "mp"
local options = require "mp.options"

local opts = {
  -- Speak subtitles from the start (yes) or only after Ctrl+Alt+s (no)
  enabled = true,
  -- speech-dispatcher output module: espeak-ng, openevv, ... (empty: default)
  module = "",
  -- Voice of that module, as spd-say -L lists it (empty: default)
  voice = "",
  -- Language, such as es or en (empty: default)
  language = "",
  -- Rate, pitch and volume, from -100 to 100 (0: default)
  rate = 0,
  pitch = 0,
  volume = 0,
  -- yes: a new subtitle cuts the one being spoken, to keep up with the video.
  -- no: each one is spoken to the end, even if speech falls behind.
  interrupt = true,
  -- The spd-say program
  spd_say = "spd-say",
}
options.read_options(opts, "subtitle_speech")

-- Messages in the user's language (Spanish or English)
local lang = os.getenv("LC_ALL") or os.getenv("LC_MESSAGES") or os.getenv("LANG") or ""
local spanish = lang:sub(1, 2) == "es"
local msg = {
  on = spanish and "Lectura de subtítulos activada" or "Subtitle speech on",
  off = spanish and "Lectura de subtítulos desactivada" or "Subtitle speech off",
  none = spanish and "No hay subtítulo" or "No subtitle",
}

local function speak(text, priority)
  local args = { opts.spd_say, "-P", priority }
  local function add(flag, value)
    table.insert(args, flag)
    table.insert(args, tostring(value))
  end
  if opts.module ~= "" then add("-o", opts.module) end
  if opts.voice ~= "" then add("-y", opts.voice) end
  if opts.language ~= "" then add("-l", opts.language) end
  if opts.rate ~= 0 then add("-r", opts.rate) end
  if opts.pitch ~= 0 then add("-p", opts.pitch) end
  if opts.volume ~= 0 then add("-i", opts.volume) end
  table.insert(args, "--")
  table.insert(args, text)
  mp.command_native_async({
    name = "subprocess",
    args = args,
    playback_only = false,
  }, function() end)
end

-- speech-dispatcher priorities: a "text" message cancels the "text" message
-- being spoken; "message" ones wait their turn.
local function priority()
  return opts.interrupt and "text" or "message"
end

-- One line, without the line breaks of multi-line subtitles
local function clean(text)
  if not text then return "" end
  text = text:gsub("[\r\n]+", " "):gsub("%s+", " ")
  return text:match("^%s*(.-)%s*$")
end

local last = ""
mp.observe_property("sub-text", "string", function(_, text)
  text = clean(text)
  -- Some subtitles repeat the same text (effects, karaoke): say it once
  if text == "" or text == last then
    if text == "" then last = "" end
    return
  end
  last = text
  if opts.enabled then speak(text, priority()) end
end)

mp.add_key_binding("Ctrl+Alt+s", "toggle", function()
  opts.enabled = not opts.enabled
  local text = opts.enabled and msg.on or msg.off
  mp.osd_message(text)
  speak(text, "important")
end)

mp.add_key_binding("Ctrl+Alt+r", "repeat", function()
  local text = clean(mp.get_property("sub-text"))
  speak(text ~= "" and text or msg.none, "text")
end)
