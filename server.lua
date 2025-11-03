ESX = exports["es_extended"]:getSharedObject()

local WEBHOOK_LSPD = ""
local WEBHOOK_BCSO = ""

local function webhook(dept,data)
    local url = (dept=="sheriff" and WEBHOOK_BCSO or WEBHOOK_LSPD)
    if url == "" then return end
    
    PerformHttpRequest(url, function() end, "POST", json.encode({
        username = "Plaintes",
        embeds = {{
            title = "Nouvelle plainte - " .. dept:upper(),
            color = (dept == "sheriff" and 3066993 or 3447003),
            fields = {
                { name="Victime", value=data.victim_name or "?" },
                { name="Sexe",   value=data.victim_gender or "?" },
                { name="Contre", value=data.target_name or "Inconnu" },
                { name="Détails", value=data.reason or "?" }
            }
        }}
    }), { ['Content-Type'] = 'application/json' })
end

RegisterNetEvent("plainte:saveComplaint", function(data)
    local src = source
    local dept = data.department or "police"

    MySQL.insert([[
        INSERT INTO plaintes (department, victim_name, victim_dob, victim_gender, victim_phone,
        target_name, description, image_url, reason, incident_date, status, date_submitted)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'open', NOW())
    ]], {
        dept,
        data.victim_name or "",
        data.victim_dob or "",
        data.victim_gender or "",
        data.victim_phone or "",
        data.target_name or "",
        data.description or "",
        data.image_url or "",
        data.reason or "",
        data.incident_date or ""
    })

    TriggerClientEvent("esx:showNotification", src, "✅ Plainte déposée au service : " .. dept:upper())
    webhook(dept, data)
end)

RegisterNetEvent("plainte:fetchPolice", function(filter)
    local src = source
    local xP = ESX.GetPlayerFromId(src)
    if not xP or not xP.job then return end

    local dept = (xP.job.name == "sheriff" and "sheriff" or "police")
    local sql = "SELECT * FROM plaintes WHERE department = ?"
    local params = { dept }

    if filter.q ~= "" then
        sql = sql .. " AND (victim_name LIKE ? OR target_name LIKE ? OR reason LIKE ?)"
        local like = "%" .. filter.q .. "%"
        params[#params+1] = like
        params[#params+1] = like
        params[#params+1] = like
    end

    if filter.status == "open" then sql = sql .. " AND status='open'"
    elseif filter.status == "closed" then sql = sql .. " AND status='closed'" end

    sql = sql .. " ORDER BY id DESC"

    MySQL.query(sql, params, function(rows)
        TriggerClientEvent("plainte_ui:updateList", src, rows)
    end)
end)

RegisterNetEvent("plainte:closeCase", function(id)
    MySQL.update("UPDATE plaintes SET status='closed', date_closed=NOW() WHERE id=?", {id})
end)

CreateThread(function()
    while true do
        MySQL.update("DELETE FROM plaintes WHERE status='closed' AND TIMESTAMPDIFF(HOUR,date_closed,NOW()) > 12")
        Wait(3600000)
    end
end)
