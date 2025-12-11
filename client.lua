local isNearSlide = false
local showPrompt = false

for _, slidepath in pairs(Config.Slides) do
    exports.ox_target:addSphereZone({
        coords = slidepath.Start,
        name = slidepath.name,
        radius = Config.Distance,
        options = {
            {
                icon = 'water',
                label = 'Descer escorrega',
                onSelect = function()
                    StartSlide(slidepath)
                end,
            },
        },
    }

    )
end

function MoveSmoothly(buoy, path, duration)
    for i = 1, #path - 1 do
        local start = path[i]
        local dest = path[i+1]
        local steps = 20 -- mais passos = mais suave
        local stepTime = duration / steps

        for s = 1, steps do
            local x = start.x + (dest.x - start.x) * (s / steps)
            local y = start.y + (dest.y - start.y) * (s / steps)
            local z = start.z + (dest.z - start.z) * (s / steps)
            SetEntityHeading(buoy, GetHeadingFromVector_2d(dest.x - start.x, dest.y - start.y))
            SetEntityCoordsNoOffset(buoy, x, y, z, true, true, true)
            Wait(stepTime)
        end
    end
end

-- Função para iniciar a "descida"
function StartSlide(slidePath)
    local ped = PlayerPedId()
    local buoyModel = GetHashKey("prop_beach_ring_01") -- bóia padrão (substitui se tiver outro modelo)

    RequestModel(buoyModel)
    while not HasModelLoaded(buoyModel) do
        Wait(10)
    end

    -- Criar bóia e colar ao jogador
    local buoy = CreateObject(buoyModel, slidePath.Checkpoints[1], true, true, false)
    AttachEntityToEntity(ped, buoy, 0, 0.0, 0.0, 0.8, 0.0, 0.0, 0.0, false, false, false, false, 2, true)

    RequestAnimDict("anim@amb@business@bgen@bgen_no_work@")
    while not HasAnimDictLoaded("anim@amb@business@bgen@bgen_no_work@") do
        Wait(10)
    end

    TaskPlayAnim(PlayerPedId(), "anim@amb@business@bgen@bgen_no_work@", "sit_phone_phoneputdown_idle_nowork", 8.0, -8.0, -1, 1, 0, false, false, false)

    MoveSmoothly(buoy, slidePath.Checkpoints, slidePath.timeBetweenCheckpoints) -- 500ms por segmento (ajusta à vontade)

    -- Libertar o jogador
    ClearPedTasks(ped)
    DetachEntity(ped, true, true)
    DeleteEntity(buoy)
end
