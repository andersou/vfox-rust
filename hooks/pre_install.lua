local utils = require("utils")
local http = require("http")

local function archiveChecksum(url)
    local checksumUrl = url .. ".sha256"
    local response, err = http.get({ url = checksumUrl })
    if err then
        error("Failed to fetch " .. checksumUrl .. ": " .. tostring(err))
    end
    if response.status_code ~= 200 then
        error("Failed to fetch " .. checksumUrl .. ": HTTP " .. response.status_code)
    end

    -- Rust publishes a sha256sum line. vfox needs only the lowercase digest.
    local digest = response.body:match("^%s*(%S+)")
    if not digest or #digest ~= 64 or not digest:match("^%x+$") then
        error("Invalid SHA-256 digest in " .. checksumUrl)
    end
    return digest:lower()
end

--- Returns some pre-installed information, such as version number, download address, local files, etc.
--- If checksum is provided, vfox will automatically check it for you.
--- @param ctx table
--- @field ctx.version string User-input version
--- @return table Version information
function PLUGIN:PreInstall(ctx)
    local version = ctx.version
    local osType = RUNTIME.osType:lower()
    local archType = RUNTIME.archType:lower()

    if not version then
        error("Version is required")
    end

    local url = utils:getPrebuiltVersionUrl(osType, archType, version)

    return {
        version = version,
        url = url,
        sha256 = archiveChecksum(url),
    }
end
