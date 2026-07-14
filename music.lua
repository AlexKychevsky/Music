local args = {...}

if not args[1] then
    print("Usage: music <file>")
    return
end

local speakerList = { peripheral.find("speaker") }

if #speakerList == 0 then
    print("No speakers found!")
    return
end

print("Found "..#speakerList.." speakers")

local file = fs.open(args[1], "rb")
if not file then
    print("Cannot open "..args[1])
    return
end

local dfpwm = require("cc.audio.dfpwm")
local decoder = dfpwm.make_decoder()

while true do
    local chunk = file.read(16 * 1024)

    if not chunk then
        break
    end

    local buffer = decoder(chunk)

    local playing = {}

    for i, speaker in ipairs(speakerList) do
        playing[i] = function()
            while not speaker.playAudio(buffer) do
                os.pullEvent("speaker_audio_empty")
            end
        end
    end

    parallel.waitForAll(table.unpack(playing))
end

file.close()

print("Finished!")
