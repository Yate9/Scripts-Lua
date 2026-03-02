local ESX = nil
local is_managing_item = false

Citizen.CreateThread(function()
	while ESX == nil do
		TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
		Citizen.Wait(0)
	end
end)
PlayerMaxWeight = Config.WeightDefault
RegisterNetEvent("esx:setMaxWeight")
AddEventHandler("esx:setMaxWeight", function(weight)
    if weight then
        local _newWeight = 0.1 * weight
        PlayerMaxWeight = _newWeight + Config.WeightDefault
        TriggerServerEvent("esx:setMaxWeight", PlayerMaxWeight)
    end
end)

RegisterNetEvent("esx_inventory:show")
RegisterNetEvent("esx_inventory:update")
RegisterNetEvent("esx_inventory:use")
RegisterNetEvent("esx_inventory:giveMenu")
RegisterNetEvent("esx_inventory:give")
RegisterNetEvent("esx_inventory:unequip")
RegisterNetEvent("esx_inventory:restartManagingItem")

AddEventHandler("esx_inventory:show", function()
    local inventory, weight = getInventory()
    TriggerEvent('interface:inventory:show', inventory, weight, PlayerMaxWeight)
end)

AddEventHandler("esx_inventory:update", function()
    local inventory, weight = getInventory()
    TriggerEvent('interface:inventory:update', inventory, weight, PlayerMaxWeight)
end)

AddEventHandler("esx_inventory:use", function(item)
    if not is_managing_item then
        is_managing_item = true
        TriggerServerEvent('esx:useItem', item.item)
        Citizen.Wait(300)
        local inventory, weight = getInventory()
        TriggerEvent('interface:inventory:update', inventory, weight, PlayerMaxWeight)
    end
end)

AddEventHandler("esx_inventory:giveMenu", function()
    -- local players      = ESX.Game.GetPlayersInArea(GetEntityCoords(playerPed), 3.0)
    -- local elements     = {}

    local players, nearbyPlayer = ESX.Game.GetPlayersInArea(GetEntityCoords(PlayerPedId()), 3.0)
    local players_nearby = {}

    for i=1, #players, 1 do
        if players[i] ~= PlayerId() then
            table.insert(players_nearby, {
                label = GetPlayerName(players[i]) .. ' [' .. GetPlayerServerId(players[i]) .. ']',
                player = players[i]
            })
        end
    end
    TriggerEvent("interface:inventory:showGiveMenu", players_nearby)
end)

AddEventHandler("esx_inventory:give", function(item, user, quantity)
    if not is_managing_item then
        is_managing_item = true
        if tonumber(quantity) then
            TriggerServerEvent('esx:giveInventoryItem', GetPlayerServerId(user.player), item.item_type, item.item, tonumber(quantity))
            Citizen.Wait(300)
            TriggerEvent('esx_inventory:update')
        else
            ESX.ShowNotification("Introduce una cantidad válida", 1000, "error")
        end
    end
end)

AddEventHandler("esx_inventory:unequip", function(item)
    if not is_managing_item then
        is_managing_item = true
        local hash = GetHashKey(item.item)
        local ped = GetPlayerPed(-1)
        local pedAmmo = GetAmmoInPedWeapon(ped, hash)
        TriggerServerEvent("esx_functions:desmontarArma", item.item, math.floor(GetAmmoInPedWeapon(ped, hash)/25))
        if pedAmmo > 0 then
        TriggerEvent('esx_weaponmaster:giveAmmo', hash)
        end
        Citizen.Wait(500)
        local inventory, weight = getInventory()
        TriggerEvent('interface:inventory:update', inventory, weight, PlayerMaxWeight)
    end
end)

AddEventHandler("esx_inventory:restartManagingItem", function()
    is_managing_item = false
end)

function getInventory()
	local playerPed = PlayerPedId()
    local inventory = {}
    local weight = 0
	table.insert(inventory, {
        name = 'Efectivo:', 
        quantity = ESX.GetPlayerData().money, 
        type = 'item_money', 
        item = 'money', 
        item_type = 'item_money',
        image = "https://images.forasterosroleplay.es/items/money.png",
        can_give = true, 
        canRemove = true
    })


    for i=1, #Config.Weapons, 1 do
		local weaponHash = GetHashKey(Config.Weapons[i].name)
		if HasPedGotWeapon(playerPed, weaponHash, false) and Config.Weapons[i].name ~= 'WEAPON_UNARMED' then
			local ammo = GetAmmoInPedWeapon(playerPed, weaponHash)
			table.insert(inventory, {
				name = Config.Weapons[i].label .. ' [' .. ammo .. ']',
				quantity = 1,
				type = 'item_weapon',
                image = Config.Weapons[i].image,
				item = Config.Weapons[i].name,
                item_type = 'item_weapon',
				ammo = ammo,
                can_use = false,
                can_give = true,
                can_drop = false,
				can_unequip = true
			})
		end
	end
    return inventory, weight
end


Citizen.CreateThread(function()
	while true do
        if exports.interfaceForas:getInventoryState() then
            Citizen.Wait(0)
            if IsControlJustReleased(0, 189) then
                TriggerEvent("interface:inventory:pressKey", 'arrowLeft')
            elseif IsControlJustReleased(0, 190) then
                TriggerEvent("interface:inventory:pressKey", 'arrowRight')
            elseif IsControlJustReleased(0, 188) then
                TriggerEvent("interface:inventory:pressKey", 'arrowUp')
            elseif IsControlJustReleased(0, 187) then
                TriggerEvent("interface:inventory:pressKey", 'arrowDown')
            elseif IsControlJustReleased(0, 201) then
                TriggerEvent("interface:inventory:pressKey", 'enter')
            elseif IsControlJustReleased(0, 202) then
                TriggerEvent("interface:inventory:pressKey", 'escape')
            end
        else
            Citizen.Wait(500)
        end
	end
end)

