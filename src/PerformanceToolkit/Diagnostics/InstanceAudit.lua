--!strict
-- Read-only scene audit. Scans descendants only; it never edits Instances.

local InstanceAudit = {}

export type Report = {
    total: number,
    models: number,
    baseParts: number,
    anchoredParts: number,
    unanchoredParts: number,
    collidableParts: number,
    touchableParts: number,
    queryableParts: number,
    scripts: number,
    particleEmitters: number,
}

function InstanceAudit.Scan(root: Instance): Report
    assert(typeof(root) == "Instance", "root must be an Instance")

    local report: Report = {
        total = 0,
        models = 0,
        baseParts = 0,
        anchoredParts = 0,
        unanchoredParts = 0,
        collidableParts = 0,
        touchableParts = 0,
        queryableParts = 0,
        scripts = 0,
        particleEmitters = 0,
    }

    for _, item in ipairs(root:GetDescendants()) do
        report.total += 1

        if item:IsA("Model") then
            report.models += 1
        end

        if item:IsA("BasePart") then
            report.baseParts += 1

            if item.Anchored then
                report.anchoredParts += 1
            else
                report.unanchoredParts += 1
            end

            if item.CanCollide then
                report.collidableParts += 1
            end

            if item.CanTouch then
                report.touchableParts += 1
            end

            if item.CanQuery then
                report.queryableParts += 1
            end
        end

        if item:IsA("LuaSourceContainer") then
            report.scripts += 1
        end

        if item:IsA("ParticleEmitter") then
            report.particleEmitters += 1
        end
    end

    return report
end

return InstanceAudit
