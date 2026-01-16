-- =========================
-- SubDL VLC Subtitle Loader
-- =========================

local SUBDL_API_KEY = load_api_key()
if not SUBDL_API_KEY then
    return
end

function load_api_key()
    local path = vlc.config.userdatadir() .. "/subdl/api_key.txt"
    local f = io.open(path, "r")
    if not f then
        vlc.msg.err("[SubDL] API key file not found: " .. path)
        return nil
    end

    local key = f:read("*l")
    f:close()

    if not key or key == "" then
        vlc.msg.err("[SubDL] API key file is empty")
        return nil
    end

    return key
end

------------------------------------------------------------
-- Extension descriptor
------------------------------------------------------------
function descriptor()
    return {
        title = "SubDL Subtitles",
        version = "1.0",
        author = "You",
        shortdesc = "Download subtitles from SubDL",
        description = "Searches and downloads subtitles from SubDL",
        capabilities = {"menu"}
    }
end

function activate()
    vlc.msg.info("[SubDL] Activated")
end

function deactivate() end
function close() vlc.deactivate() end

function menu()
    return { "Download Subtitles" }
end

function trigger_menu(id)
    if id == 1 then
        main()
    end
end

------------------------------------------------------------
-- Main logic
------------------------------------------------------------
function main()
    local item = vlc.input.item()
    if not item then
        vlc.msg.err("[SubDL] No media playing")
        return
    end

    local name = item:name()
    if not name then
        vlc.msg.err("[SubDL] Could not get filename")
        return
    end

    vlc.msg.info("[SubDL] Searching subtitles for: " .. name)

    local json = subdl_search(name)
    if not json then return end

    local zip_url = extract_zip_url(json)
    if not zip_url then
        vlc.msg.err("[SubDL] No subtitles found")
        return
    end

    local zip_path = vlc.config.userdatadir() .. "/subdl.zip"
    if not download_file(zip_url, zip_path) then return end

    local srt_path = unzip_srt(zip_path)
    if not srt_path then return end

    vlc.input.add_subtitle(srt_path)
    vlc.msg.info("[SubDL] Subtitle loaded")
end

------------------------------------------------------------
-- SubDL API
------------------------------------------------------------
function subdl_search(query)
    local url =
        "https://api.subdl.com/api/v1/subtitles?" ..
        "api_key=" .. SUBDL_API_KEY ..
        "&file_name=" .. vlc.strings.encode_uri_component(query)

    local stream = vlc.stream(url)
    if not stream then
        vlc.msg.err("[SubDL] API request failed")
        return nil
    end

    local data = ""
    while true do
        local chunk = stream:read(4096)
        if not chunk then break end
        data = data .. chunk
    end

    return data
end

function extract_zip_url(json)
    local id = json:match('"id"%s*:%s*(%d+)')
    if not id then return nil end
    return "https://dl.subdl.com/subtitle/" .. id .. ".zip"
end

------------------------------------------------------------
-- Download file
------------------------------------------------------------
function download_file(url, path)
    local stream = vlc.stream(url)
    if not stream then
        vlc.msg.err("[SubDL] Download failed")
        return false
    end

    local f = io.open(path, "wb")
    if not f then return false end

    while true do
        local chunk = stream:read(8192)
        if not chunk then break end
        f:write(chunk)
    end

    f:close()
    return true
end

------------------------------------------------------------
-- Minimal ZIP extractor (SRT only)
------------------------------------------------------------
function unzip_srt(zipfile)
    local f = io.open(zipfile, "rb")
    if not f then return nil end

    local data = f:read("*all")
    f:close()

    -- Find .srt file in zip
    local name = data:match("([%w%-%_%.]+%.srt)")
    if not name then
        vlc.msg.err("[SubDL] No SRT in archive")
        return nil
    end

    -- Extract uncompressed data
    local offset = data:find(name, 1, true)
    if not offset then return nil end

    local start = offset + #name + 30
    local srt = data:sub(start)

    local out = vlc.config.userdatadir() .. "/" .. name
    local o = io.open(out, "wb")
    o:write(srt)
    o:close()

    return out
end
