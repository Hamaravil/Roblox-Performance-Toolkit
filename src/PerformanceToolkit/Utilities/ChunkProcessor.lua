--!strict
-- Processes arrays in chunks and yields between chunks to spread work across frames.

local ChunkProcessor = {}

export type Options = {
    batchSize: number?,
    yieldDuration: number?,
    shouldCancel: (() -> boolean)?,
    onProgress: ((number, number) -> ())?,
}

function ChunkProcessor.Process<T>(
    items: {T},
    processItem: (T, number) -> (),
    options: Options?
): (number, number, boolean)
    assert(type(items) == "table", "items must be an array")
    assert(type(processItem) == "function", "processItem must be a function")

    options = options or {}
    local batchSize = options.batchSize or 50
    local yieldDuration = options.yieldDuration or 0

    assert(type(batchSize) == "number" and batchSize >= 1 and batchSize % 1 == 0, "batchSize must be a positive integer")
    assert(type(yieldDuration) == "number" and yieldDuration >= 0, "yieldDuration must be >= 0")
    assert(options.shouldCancel == nil or type(options.shouldCancel) == "function", "shouldCancel must be a function")
    assert(options.onProgress == nil or type(options.onProgress) == "function", "onProgress must be a function")

    local total = #items
    local processed = 0

    for index, item in ipairs(items) do
        if options.shouldCancel and options.shouldCancel() then
            return processed, total, true
        end

        processItem(item, index)
        processed += 1

        if processed % batchSize == 0 then
            if options.onProgress then
                options.onProgress(processed, total)
            end

            if processed < total then
                task.wait(yieldDuration)
            end
        end
    end

    if options.onProgress and processed > 0 and processed % batchSize ~= 0 then
        options.onProgress(processed, total)
    end

    return processed, total, false
end

return ChunkProcessor
