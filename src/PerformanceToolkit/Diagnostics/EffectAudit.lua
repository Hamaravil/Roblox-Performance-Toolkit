--!strict
-- Read-only visual-effects audit.

local EffectAudit = {}

export type Report = {
    particleEmitters: number,
    enabledParticleEmitters: number,
    activeParticleRate: number,
    trails: number,
    enabledTrails: number,
    beams: number,
    enabledBeams: number,
    lights: number,
    enabledLights: number,
    smoke: number,
    fire: number,
    sparkles: number,
}

function EffectAudit.Scan(root: Instance): Report
    assert(typeof(root) == "Instance", "root must be an Instance")

    local report: Report = {
        particleEmitters = 0,
        enabledParticleEmitters = 0,
        activeParticleRate = 0,
        trails = 0,
        enabledTrails = 0,
        beams = 0,
        enabledBeams = 0,
        lights = 0,
        enabledLights = 0,
        smoke = 0,
        fire = 0,
        sparkles = 0,
    }

    for _, item in ipairs(root:GetDescendants()) do
        if item:IsA("ParticleEmitter") then
            report.particleEmitters += 1
            if item.Enabled then
                report.enabledParticleEmitters += 1
                report.activeParticleRate += item.Rate
            end
        elseif item:IsA("Trail") then
            report.trails += 1
            if item.Enabled then
                report.enabledTrails += 1
            end
        elseif item:IsA("Beam") then
            report.beams += 1
            if item.Enabled then
                report.enabledBeams += 1
            end
        elseif item:IsA("Light") then
            report.lights += 1
            if item.Enabled then
                report.enabledLights += 1
            end
        elseif item:IsA("Smoke") then
            report.smoke += 1
        elseif item:IsA("Fire") then
            report.fire += 1
        elseif item:IsA("Sparkles") then
            report.sparkles += 1
        end
    end

    return report
end

return EffectAudit
