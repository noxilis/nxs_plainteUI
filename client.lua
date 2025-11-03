ESX = exports["es_extended"]:getSharedObject()

local nuiOpen = false

-- MARKERS
local citizenLSPD = vector3(381.5323, 792.0389, 190.4082)
local citizenBCSO = vector3(1852.18, 3689.25, 34.26)
local policeLSPD  = vector3(230.6060, 758.1848, 209.0684)
local policeBCSO  = vector3(1850.98, 3684.04, 34.26)

-- OUVERTURE UI
function OpenUI(dept, view)
    nuiOpen = true
    SetNuiFocus(true, true)

    SendNUIMessage({
        action = view == "police" and "openPolice" or "openCitizen",
        department = dept
    })
end

RegisterNUICallback("close", function(_,cb)
    nuiOpen = false
    SetNuiFocus(false, false)
    cb({})
end)

RegisterNUICallback("sendComplaint", function(data, cb)
    TriggerServerEvent("plainte:saveComplaint", data)
    cb({})
end)

RegisterNUICallback("policeFetch", function(data, cb)
    TriggerServerEvent("plainte:fetchPolice", data)
    cb({})
end)

RegisterNUICallback("policeClose", function(data, cb)
    TriggerServerEvent("plainte:closeCase", data.id)
    cb({})
end)

RegisterNetEvent("plainte_ui:updateList", function(rows)
    SendNUIMessage({ action="listData", items=rows })
end)

-- FERMETURE ESC
CreateThread(function()
    while true do
        if nuiOpen then
            if IsControlJustPressed(0, 322) or IsControlJustPressed(0, 200) then
                nuiOpen = false
                SetNuiFocus(false, false)
                SendNUIMessage({ action="forceClose" })
            end
        end
        Wait(0)
    end
end)

-- MARKER LOOP OPTIMISÉ
CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        -- LSPD DÉPOT
        if #(coords - citizenLSPD) < 2.0 then
            sleep = 0
            DrawMarker(25, citizenLSPD.x, citizenLSPD.y, citizenLSPD.z+0.2, 0,0,0,0,0,0, 0.25,0.25,0.25, 0,150,255,180)
            ESX.ShowHelpNotification("~INPUT_CONTEXT~ Déposer une plainte au ~b~LSPD")
            if IsControlJustReleased(0, 38) then
                OpenUI("police", "citizen")
            end
        end

        -- BCSO DÉPOT
        if #(coords - citizenBCSO) < 2.0 then
            sleep = 0
            DrawMarker(25, citizenBCSO.x, citizenBCSO.y, citizenBCSO.z+0.2, 0,0,0,0,0,0, 0.25,0.25,0.25, 0,255,100,180)
            ESX.ShowHelpNotification("~INPUT_CONTEXT~ Déposer une plainte au ~g~BCSO")
            if IsControlJustReleased(0, 38) then
                OpenUI("sheriff", "citizen")
            end
        end

        -- LSPD CONSULT
        if #(coords - policeLSPD) < 2.0 then
            sleep = 0
            DrawMarker(25, policeLSPD.x, policeLSPD.y, policeLSPD.z+0.2, 0,0,0,0,0,0, 0.25,0.25,0.25, 0,150,255,180)
            ESX.ShowHelpNotification("~INPUT_CONTEXT~ Consulter les plaintes")
            if IsControlJustReleased(0, 38) then
                local job = ESX.GetPlayerData().job
                if job and job.name == "police" then
                    OpenUI("police", "police")
                else
                    ESX.ShowNotification("Vous n'avez pas l'habilitation LSPD")
                end
            end
        end

        -- BCSO CONSULT
        if #(coords - policeBCSO) < 2.0 then
            sleep = 0
            DrawMarker(25, policeBCSO.x, policeBCSO.y, policeBCSO.z+0.2, 0,0,0,0,0,0, 0.25,0.25,0.25, 0,255,100,180)
            ESX.ShowHelpNotification("~INPUT_CONTEXT~ Consulter les plaintes")
            if IsControlJustReleased(0, 38) then
                local job = ESX.GetPlayerData().job
                if job and job.name == "sheriff" then
                    OpenUI("sheriff", "police")
                else
                    ESX.ShowNotification("Vous n'avez pas l'habilitation BCSO")
                end
            end
        end

        Wait(sleep)
    end
end)

function OpenTabletAnim()
    local playerPed = PlayerPedId()

    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Wait(0)
    end
    
    -- Création de la tablette
    local x, y, z = table.unpack(GetEntityCoords(playerPed))
    tabletProp = CreateObject(`prop_tablet_01`, x, y, z + 0.2, true, true, false)
    tabletNet = ObjToNet(tabletProp)

    -- Attache à la main
    AttachEntityToEntity(tabletProp, playerPed, GetPedBoneIndex(playerPed, 57005),
        0.13, 0.02, -0.02,   -- position
        10.0, 160.0, 0.0,    -- rotation
        true, true, false, true, 1, true)

    -- Animation
    TaskPlayAnim(playerPed, animDict, animName, 8.0, 8.0, -1, 49, 0, false, false, false)
end


-- COMMANDES
RegisterCommand("plainte",       function() OpenUI("police", "citizen") end)
RegisterCommand("plaintebcso",   function() OpenUI("sheriff", "citizen") end)
RegisterCommand("dossiers",      function() OpenUI("police", "police") end)
