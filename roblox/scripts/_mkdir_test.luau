local fs = require("@lune/fs")
local path = "/tmp/lune_mkdir_test/deep/nested"
local ok, err = pcall(function()
	fs.writeDir(path)
end)
print("ok", ok, err)
print("isDir", fs.isDir(path))