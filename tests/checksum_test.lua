local url = "https://static.rust-lang.org/dist/rust-1.85.0-x86_64-unknown-linux-gnu.tar.gz"
local hex = string.rep("0123456789abcdef", 4)
local response, failure
local plugin = require("vfox.test").load({
    os = "linux",
    arch = "amd64",
    http = function(request)
        assert(request.method == "GET" and request.url == url .. ".sha256")
        return response, failure
    end,
})

local function install()
    return plugin:PreInstall({ version = "1.85.0" })
end

response = { status_code = 200, body = hex:upper() .. "  rust-1.85.0-x86_64-unknown-linux-gnu.tar.gz\r\n" }
local archive = install()
assert(archive.url == url and archive.version == "1.85.0")
assert(archive.sha256 == hex)

local function rejects(message)
    local ok, err = pcall(install)
    assert(not ok and tostring(err):find(message, 1, true), tostring(err))
end

for _, body in ipairs({ "", " ", hex:sub(2), hex .. "0", "z" .. hex:sub(2), "<html>oops</html>" }) do
    response.body = body
    rejects("Invalid SHA-256")
end
response = { status_code = 404, body = hex }
rejects("HTTP 404")
response, failure = nil, "connection failed"
rejects("connection failed")
