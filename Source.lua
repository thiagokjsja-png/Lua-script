-- FlyModule
local FlyModule = {}

-- Config
FlyModule.Speed = 70      -- velocidad horizontal
FlyModule.UpDownSpeed = 50 -- velocidad vertical al subir/bajar
FlyModule.MaxForce = Vector3.new(1e5, 1e5, 1e5) -- fuerza máxima

-- Internal
local players = game:GetService("Players")

function FlyModule:Enable(character)
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    if character:FindFirstChild("__FlyBody") then return end -- ya volando

    local root = character.HumanoidRootPart

    -- BodyVelocity para movimiento
    local bodyVel = Instance.new("BodyVelocity")
    bodyVel.Name = "__FlyBody"
    bodyVel.MaxForce = FlyModule.MaxForce
    bodyVel.Velocity = Vector3.new(0,0,0)
    bodyVel.P = 3000
    bodyVel.Parent = root

    -- BodyGyro para mantener orientación estable (opcional)
    local bodyGyro = Instance.new("BodyGyro")
    bodyGyro.Name = "__FlyGyro"
    bodyGyro.MaxTorque = Vector3.new(4e5,4e5,4e5)
    bodyGyro.P = 3000
    bodyGyro.CFrame = root.CFrame
    bodyGyro.Parent = root

    -- Desactivar Humanoid de salto para evitar conflictos (no destruir)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.PlatformStand = true
    end
end

function FlyModule:Disable(character)
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    local root = character.HumanoidRootPart

    local bodyVel = root:FindFirstChild("__FlyBody")
    if bodyVel then bodyVel:Destroy() end
    local bodyGyro = root:FindFirstChild("__FlyGyro")
    if bodyGyro then bodyGyro:Destroy() end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.PlatformStand = false
    end
end

-- Actualiza la velocidad (llamar frecuentemente desde un LocalScript)
-- moveVector: Vector3 local move (relative to camera) donde Y controla vertical (subir/bajar)
function FlyModule:UpdateVelocity(character, moveVector)
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    local root = character.HumanoidRootPart
    local bodyVel = root:FindFirstChild("__FlyBody")
    if not bodyVel then return end

    -- moveVector esperado en la forma Vector3(x, y, z) donde y = -1..1 (arriba/abajo)
    local cam = workspace.CurrentCamera
    local forward = cam.CFrame.LookVector
    local right = cam.CFrame.RightVector

    local horizontal = (forward * moveVector.Z) + (right * moveVector.X)
    horizontal = Vector3.new(horizontal.X, 0, horizontal.Z).Unit
    if horizontal ~= horizontal then horizontal = Vector3.new(0,0,0) end -- NaN guard

    local horizontalVel = horizontal * (FlyModule.Speed * math.clamp(moveVector.Z ~= 0 or moveVector.X ~= 0 and 1 or 0, 0, 1))
    local verticalVel = moveVector.Y * FlyModule.UpDownSpeed

    bodyVel.Velocity = Vector3.new(horizontalVel.X, verticalVel, horizontalVel.Z)
end

return FlyModule
