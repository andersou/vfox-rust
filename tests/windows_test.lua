local plugin = require("vfox.test").load({ os = "windows", arch = "amd64" })
local fs = require("fs")
local root = "C:/test space & symbols/rust"
local target = "x86_64-pc-windows-msvc"
local suffix = "/lib/rustlib/" .. target .. "/lib"
local ctx = { rootPath = root, sdkInfo = { rust = { path = root, version = "1.85.0" } } }

local copies = 0
fs.copy = function(src, dst)
    assert(src == root .. "/rust-std-" .. target .. suffix)
    assert(dst == root .. "/rustc" .. suffix)
    copies = copies + 1
    return true
end
plugin:PostInstall(ctx)
assert(copies == 1)

-- A missing component must fail installation, not leave an unusable rustc.
fs.copy = function() error("missing rust-std") end
local ok, err = pcall(function() plugin:PostInstall(ctx) end)
assert(not ok and tostring(err):find("missing rust-std", 1, true), tostring(err))
