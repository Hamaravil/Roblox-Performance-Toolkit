--!strict
-- Adds a named MicroProfiler scope and safely closes it on success or error.

local ProfileScope = {}

function ProfileScope.Measure<T...>(label: string, callback: (T...) -> ...any, ...: T...): ...any
    assert(type(label) == "string" and label ~= "", "label must be a non-empty string")
    assert(type(callback) == "function", "callback must be a function")

    debug.profilebegin(label)
    local results = table.pack(xpcall(callback, debug.traceback, ...))
    debug.profileend()

    if not results[1] then
        error(results[2], 0)
    end

    return table.unpack(results, 2, results.n)
end

return ProfileScope
