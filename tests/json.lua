-- Tiny JSON writer for test exports.
local function enc(v)
    local t = type(v)
    if t == "number" then return v ~= v and "null" or string.format("%.6g", v) end
    if t == "boolean" then return tostring(v) end
    if t == "string" then return '"'..v:gsub('[%c"\\]', function(c) return string.format("\\u%04x", c:byte()) end)..'"' end
    if t == "table" then
        local out = {}
        if #v > 0 or next(v) == nil then for _, x in ipairs(v) do out[#out + 1] = enc(x) end return "["..table.concat(out, ",").."]" end
        local keys = {} for k in pairs(v) do keys[#keys + 1] = k end table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
        for _, k in ipairs(keys) do out[#out + 1] = enc(tostring(k))..":"..enc(v[k]) end
        return "{"..table.concat(out, ",").."}"
    end
    return "null"
end
return enc
