local AptNames = {
    ['apartment1'] = "South Rockford Drive",
    ["apartment2"] = "Morningwood Blvd",
    ["apartment3"] = "Integrity Way",
    ["apartment4"] = "Tinsel Towers",
    ["apartment5"] = "Fantastic Plaza",
    ["apartment6"] = HousingT("Modern 1 Apartment"),
}

local Shells = {
    [1] = joaat("shell_v16low"),
    [2] = joaat("shell_v16mid"),
    [3] = joaat("shell_trevor"),
    [4] = joaat("shell_trailer"),
    [5] = joaat("shell_lester"),
    [6] = joaat("shell_ranch"),
    [7] = joaat("container_shell"),
    [8] = joaat("furnitured_midapart"),
    [9] = joaat("modernhotel_shell"),
    [10] = joaat("shell_frankaunt"),
    [11] = joaat("shell_garagem"),
    [12] = joaat("shell_michael"),
    [13] = joaat("shell_office1"),
    [14] = joaat("shell_store1"),
    [15] = joaat("shell_warehouse1")
}

pr_lib.addCommand("migrateapartments", {
    help = "Migrar apartamentos antigos",
    access = "admin",
    restricted = true,
    ace = "forge-core.admin",
    canAccess = function(src) return src == 0 or HousingAdminAllowed(src) end,
    suggestionAccess = HousingAdminAllowed,
}, function(src)
    if src ~= 0 and not HousingAdminAllowed(src) then return end
    local qbApt = MySQL.Sync.fetchAll("SELECT * FROM apartments")

    CreateThread(function()
        for i = 1, #qbApt do
            local apt = qbApt[i]

            local aptName = AptNames[apt.type]
            local propertyData = {
                owner = apt.citizenid,
                label = aptName .. " Apartment " .. tostring(i),
                description = HousingT("This is ") .. aptName .. " Apartment " .. tostring(i),
                for_sale = 0,    
                shell = Config.Apartments[aptName].shell,
                apartment = aptName,
            }

            RegisterProperty(propertyData)
        end
        print(HousingT("Finished migrating apartments"))
    end)
end)

pr_lib.addCommand("migratehouses", {
    help = "Migrar casas antigas",
    access = "admin",
    restricted = true,
    ace = "forge-core.admin",
    canAccess = HousingAdminAllowed,
    suggestionAccess = HousingAdminAllowed,
}, function(src)
    if not HousingAdminAllowed(src) then return end
    local qbHouses = MySQL.Sync.fetchAll("SELECT * FROM player_houses")
    local qbHouseLocations = MySQL.Sync.fetchAll("SELECT * FROM houselocations")

    local formattedHouses = {}
    for _,v in pairs(qbHouses) do
        formattedHouses[v.house] = v
    end

    CreateThread(function()
        for i = 1, #qbHouseLocations do
            local house = qbHouseLocations[i]
            local ownedHouse = formattedHouses[house.name]
            local owner = ownedHouse and ownedHouse.citizenid
            local sale = 0
            local keyholders = ownedHouse and json.decode(ownedHouse.keyholders) or {}
            if not ownedHouse then
                sale = 1
            end

            local houseCoords = json.decode(house.coords)
            local clientData = pr_lib.callback.awaitClient(src, "forge-housing:client:getclientdata", 10000, {coords = houseCoords.enter})

            local door = {
                x = math.floor(houseCoords.enter.x * 10000) / 10000,
                y = math.floor(houseCoords.enter.y * 10000) / 10000,
                z = math.floor(houseCoords.enter.z * 10000) / 10000,
                h = math.floor(houseCoords.enter.h * 10000) / 10000,
                length = 1.5,
                width = 2.2,
                locked = true
            }

            local garageCoords = json.decode(house.garage)
            local garage = nil
            if garageCoords then
                garage = {
                    x = math.floor(garageCoords.x * 10000) / 10000,
                    y = math.floor(garageCoords.y * 10000) / 10000,
                    z = math.floor(garageCoords.z * 10000) / 10000,
                    h = math.floor(garageCoords.h * 10000) / 10000,
                    length = 3.0,
                    width = 5.0,
                }
            end

            local shell = HousingT("Apartment Unfurnished")
            for k,v in pairs(Config.Shells) do
                if v.hash == Shells[house.tier] then
                    shell = k
                end
            end

            local propertyData = {
                owner = owner,
                street = clientData.street,
                region = clientData.region,
                description = house.label,
                has_access = keyholders,
                for_sale = sale,
                price = house.price,
                shell = shell,
                door_data = door,
                garage_data = garage
            }

            RegisterProperty(propertyData)
        end
        print(HousingT("Finished migrating houses"))
    end)
end)
