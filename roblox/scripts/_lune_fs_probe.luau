local fs = require("@lune/fs")
for k, v in pairs(fs) do
	if type(v) == "function" then
		print(k)
	end
end