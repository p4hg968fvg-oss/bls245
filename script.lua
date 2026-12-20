
--[[
    BALAS HUB V17
    Grow a Fruit to Fight
    P = Afficher / masquer le menu
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local VIM = game:GetService("VirtualInputManager")

local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()

--==================================================
-- CONFIGURATION
--==================================================

local Settings = {
    Farm = false,
    Collect = false,
    ManualFly = false,
    InfiniteJump = false,
    ClickTP = false,

    AntiAFK = false,
    AntiAFKMode = "Jump",
    AntiAFKInterval = 60,

    FlySpeed = 120,
    AttackDelay = 0.25,
    CollectFlyHeight = 20,
    CombatFlyHeight = 6,

    Weapon = "Devil Fruit",
    EnemyTarget = "All Enemies"
}

local ShellData = {
    ["White Shell"]  = {Rarity="Common", Luck="x1"},
    ["Sprout Shell"] = {Rarity="Common", Luck="x3"},
    ["Leaf Shell"]   = {Rarity="Uncommon", Luck="x10"},
    ["Coral Shell"]  = {Rarity="Uncommon", Luck="x30"},
    ["Dew Shell"]    = {Rarity="Rare", Luck="x100"},
    ["Jade Shell"]   = {Rarity="Rare", Luck="x300"},
    ["Amber Shell"]  = {Rarity="Rare", Luck="x1K"},
    ["Ruby Shell"]   = {Rarity="Rare", Luck="x3K"},
    ["Frost Shell"]  = {Rarity="Epic", Luck="x10K"},
    ["Venom Shell"]  = {Rarity="Epic", Luck="x30K"},
    ["Storm Shell"]  = {Rarity="Epic", Luck="x100K"},
    ["Prism Shell"]  = {Rarity="Legendary", Luck="x300K"},
    ["Flame Shell"]  = {Rarity="Legendary", Luck="x1M"},
    ["Soul Shell"]   = {Rarity="Mythic", Luck="x50M"},
    ["Galaxy Shell"] = {Rarity="Divine", Luck="x1B"},
    ["Divine Shell"] = {Rarity="Supreme", Luck="x25B"},
    ["Sakura Shell"] = {Rarity="Supreme", Luck="x100B"},
    ["Abyss Shell"]  = {Rarity="Supreme", Luck="x400B"},
    ["Demon Shell"]  = {Rarity="Demonic", Luck="x2T"}
}

local ShellOrder = {
    "White Shell", "Sprout Shell", "Leaf Shell",
    "Coral Shell", "Dew Shell", "Jade Shell",
    "Amber Shell", "Ruby Shell", "Frost Shell",
    "Venom Shell", "Storm Shell", "Prism Shell",
    "Flame Shell", "Soul Shell", "Galaxy Shell",
    "Divine Shell", "Sakura Shell", "Abyss Shell",
    "Demon Shell"
}

local RarityColors = {
    Common = "#A0A0A0",
    Uncommon = "#22C55E",
    Rare = "#3B82F6",
    Epic = "#A855F7",
    Legendary = "#FFD700",
    Mythic = "#EF4444",
    Divine = "#FFFFFF",
    Supreme = "#EC4899",
    Demonic = "#38BDF8"
}

local Shells = {}
for _, name in ipairs(ShellOrder) do
    Shells[name] = false
end

local Weapons = {
    ["Devil Fruit"] = "Metal",
    ["Melee"] = "Fishman Karate",
    ["Sword"] = "Katana"
}

local running = true
local BasePosition = nil
local manualBV, manualBG, manualConnection
local shellToggles = {}
local enemySelections = {}
local enemyToggles = {}

--==================================================
-- LANGUAGE
-- The selected language is stored locally and applied at next execution.
--==================================================

local languageFile = "BalasHub_Language.json"
local Language = "fr"

pcall(function()
    if isfile and readfile and isfile(languageFile) then
        local saved = HttpService:JSONDecode(readfile(languageFile))
        if saved == "fr" or saved == "en" then
            Language = saved
        end
    end
end)

local Text = {
    fr = {
        Main = "Menu", Collect = "Collecte automatique",
        Attack = "Attaque automatique", Movement = "Mouvement",
        Settings = "Paramètres", Collection = "Collecte",
        ShellSelection = "Sélection des Shells", Base = "Base",
        AutoCollect = "Collecte automatique", SelectAll = "Tout sélectionner",
        DeselectAll = "Tout désélectionner", Rebase = "Re-mémoriser ma base",
        Combat = "Combat", AutoFarm = "Attaque automatique",
        Enemies = "Ennemis à attaquer", ChooseWeapon = "Choisir une arme",
        AntiAFK = "Anti-AFK", AntiAFKMode = "Mode Anti-AFK",
        AntiAFKInterval = "Intervalle Anti-AFK", MovementSettings = "Réglages de mouvement",
        AttackDelay = "Délai entre les attaques", CollectHeight = "Hauteur de vol (collecte)",
        CombatHeight = "Hauteur de vol (combat)", FlySpeed = "Vitesse de vol",
        Character = "Personnage", InfiniteJump = "Saut infini",
        ClickTP = "Téléportation au clic", ManualFly = "Vol manuel",
        ProfileManagement = "Gestion des profils", SelectProfile = "Sélection de profil",
        SaveProfile = "Sauvegarder le profil", LoadProfile = "Charger le profil",
        DeleteProfile = "Supprimer le profil", Language = "Langue",
        French = "Français", English = "English",
        MainMessage = "Plus d'informations très prochainement…",
        MainCredit = "Scripteur français 🇫🇷",
        ShellDesc = "Rareté et multiplicateur de chance.",
        AllShellsOn = "Les 19 Shells sont activés.",
        AllShellsOff = "Tous les Shells sont désactivés.",
        RebaseDesc = "Utilisez cette option en étant sur votre terrain.",
        LanguageReload = "Langue enregistrée. Réexécutez le script pour appliquer la traduction.",
        ProfileSaved = "Profil sauvegardé.", ProfileLoaded = "Profil chargé.",
        ProfileDeleted = "Profil supprimé.", EmptyProfile = "Ce profil est vide.",
        ProfileSaveError = "Impossible de sauvegarder le profil."
    },
    en = {
        Main = "Main", Collect = "Auto Collect", Attack = "Auto Attack",
        Movement = "Movement", Settings = "Settings", Collection = "Collection",
        ShellSelection = "Shell Selection", Base = "Base", AutoCollect = "Auto Collect",
        SelectAll = "Select All", DeselectAll = "Deselect All",
        Rebase = "Remember my base again", Combat = "Combat", AutoFarm = "Auto Farm",
        Enemies = "Enemies to Attack", ChooseWeapon = "Choose Weapon",
        AntiAFK = "Anti-AFK", AntiAFKMode = "Anti-AFK Mode",
        AntiAFKInterval = "Anti-AFK Interval", MovementSettings = "Movement Settings",
        AttackDelay = "Attack Delay", CollectHeight = "Collect Fly Height",
        CombatHeight = "Combat Fly Height", FlySpeed = "Fly Speed",
        Character = "Character", InfiniteJump = "Infinite Jump",
        ClickTP = "Click TP", ManualFly = "Manual Fly",
        ProfileManagement = "Profile Management", SelectProfile = "Select Profile",
        SaveProfile = "Save Profile", LoadProfile = "Load Profile",
        DeleteProfile = "Delete Profile", Language = "Language",
        French = "Français", English = "English",
        MainMessage = "More information coming soon…",
        MainCredit = "French scripter 🇫🇷",
        ShellDesc = "Rarity and Luck multiplier.",
        AllShellsOn = "All 19 Shells are enabled.",
        AllShellsOff = "All Shells are disabled.",
        RebaseDesc = "Use this while standing on your plot.",
        LanguageReload = "Language saved. Re-run the script to apply the translation.",
        ProfileSaved = "Profile saved.", ProfileLoaded = "Profile loaded.",
        ProfileDeleted = "Profile deleted.", EmptyProfile = "This profile is empty.",
        ProfileSaveError = "Unable to save the profile."
    }
}

local function T(key)
    return (Text[Language] and Text[Language][key]) or key
end

local function saveLanguage(value)
    Language = value
    if writefile then
        pcall(function()
            writefile(languageFile, HttpService:JSONEncode(value))
        end)
    end
end

--==================================================
-- WINDUI
--==================================================

local WindUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Footagesus/WindUI/refs/heads/main/dist/main.lua"
))()

local Window = WindUI:CreateWindow({
    Title = "BALAS HUB",
    Author = "Grow a Fruit to Fight",
    Icon = "swords",
    Theme = "Dark",
    NewElements = true,
    Folder = "BalasHub",
    ToggleKey = Enum.KeyCode.P,

    OpenButton = {
        Enabled = true,
        Title = "BALAS HUB",
        Draggable = true
    },

    Topbar = {
        Height = 44,
        ButtonsType = "Mac"
    }
})

Window:Tag({
    Title = "V16",
    Color = Color3.fromHex("#7775F2")
})

local MainTab = Window:Tab({
    Title = T("Main"),
    Icon = "house"
})

local CollectTab = Window:Tab({
    Title = T("Collect"),
    Icon = "package"
})

local AttackTab = Window:Tab({
    Title = T("Attack"),
    Icon = "swords"
})

local MovementTab = Window:Tab({
    Title = T("Movement"),
    Icon = "rocket"
})

local SettingsTab = Window:Tab({
    Title = T("Settings"),
    Icon = "settings"
})

local NotificationEN = {
    ["Position de base mémorisée."] = "Base position remembered.",
    ["Recherche des Shells sélectionnés."] = "Searching for selected Shells.",
    ["Auto Attack activé."] = "Auto Attack enabled.",
    ["Position actuelle mémorisée."] = "Current position remembered.",
    ["Votre position actuelle est mémorisée."] = "Your current position has been remembered.",
    ["Personnage introuvable."] = "Character not found.",
    ["Base enregistrée"] = "Base saved",
    ["Erreur"] = "Error",
    ["Shell détecté"] = "Shell detected",
    ["Shell Found"] = "Shell Found",
    ["Arme introuvable dans l'inventaire."] = "Weapon not found in inventory.",
    ["Arme introuvable"] = "Weapon not found",
    ["sélectionné."] = " selected.",
    ["équipé."] = " equipped.",
    ["Profil sauvegardé."] = "Profile saved.",
    ["Profil chargé."] = "Profile loaded.",
    ["Profil supprimé."] = "Profile deleted.",
    ["Ce profil est déjà vide."] = "This profile is already empty.",
    ["Impossible de sauvegarder le profil."] = "Unable to save the profile.",
    ["writefile indisponible sur cet executor."] = "writefile is unavailable in this executor.",
    ["Script chargé. Touche P pour le menu."] = "Script loaded. Press P to open the menu."
}

local function translateMessage(value)
    if Language == "fr" or type(value) ~= "string" then return value end
    return NotificationEN[value] or value
end

local function notify(title, content)
    WindUI:Notify({
        Title = translateMessage(title),
        Content = translateMessage(content),
        Duration = 4
    })
end

--==================================================
-- HOME / WELCOME
--==================================================

-- Informations principales en haut de la page Menu.
MainTab:Section({
    Title = T("MainMessage"),
    Desc = T("MainCredit")
})

-- Séparateur visuel avant les informations Discord.
MainTab:Section({
    Title = "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
})

MainTab:Section({
    Title = Language == "fr" and "Discord officiel" or "Official Discord",
    Desc = Language == "fr"
        and "Rejoignez le Discord pour poser vos questions ou proposer des jeux pour de futurs scripts."
        or "Join the Discord to ask questions or suggest games for future scripts."
})

MainTab:Button({
    Title = Language == "fr" and "Rejoindre le Discord" or "Join the Discord",
    Desc = "discord.gg/G2FeRvyrq",
    Callback = function()
        local invite = "https://discord.gg/G2FeRvyrq"
        if setclipboard then
            pcall(setclipboard, invite)
            notify("BALAS HUB", Language == "fr" and "Lien Discord copié dans le presse-papiers." or "Discord invite copied to clipboard.")
        else
            notify("BALAS HUB", invite)
        end
    end
})


--==================================================
-- CHARACTER
--==================================================

local function getCharacter()
    return Player.Character
end

local function getHumanoid()
    local char = getCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local char = getCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

task.spawn(function()
    repeat task.wait(0.2) until getRoot()
    BasePosition = getRoot().Position
    notify("BALAS HUB", "Position de base mémorisée.")
end)

--==================================================
-- MOVEMENT ENGINE
--==================================================

local function flyTo(position, stopDistance, keepGoing, speed, timeLimit)
    local root = getRoot()
    if not root then return false end

    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    bv.P = 42000
    bv.Parent = root

    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    bg.P = 26000
    bg.Parent = root

    local character = getCharacter()
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = character and {character} or {}
    rayParams.IgnoreWater = true

    local started = os.clock()
    local lastProgressAt = started
    local lastDistance = math.huge
    local reached = false
    local maxTime = timeLimit or 14
    local obstacleWaypoints = {}
    local waypointIndex = 1
    local lastObstacleAt = 0

    while running do
        root = getRoot()
        if not root or not root.Parent then break end
        if not keepGoing() then break end

        local offset = position - root.Position
        local distance = offset.Magnitude
        if distance <= stopDistance then
            reached = true
            break
        end

        if distance < lastDistance - 0.8 then
            lastDistance = distance
            lastProgressAt = os.clock()
        elseif os.clock() - lastProgressAt > 0.9 then
            -- Reculer avant de monter évite de rester collé contre la façade.
            local away = (root.Position - position)
            if away.Magnitude < 0.1 then away = -root.CFrame.LookVector end
            away = Vector3.new(away.X, 0, away.Z)
            if away.Magnitude < 0.1 then away = Vector3.new(0, 0, 1) end
            away = away.Unit
            obstacleWaypoints = {
                root.Position + away * 12 + Vector3.new(0, 12, 0),
                root.Position + away * 3 + Vector3.new(0, 24, 0),
                position + Vector3.new(0, 18, 0)
            }
            waypointIndex = 1
            lastProgressAt = os.clock()
            lastDistance = distance
        end

        local direction = offset.Unit
        local rayLength = math.min(math.max(distance - stopDistance, 0), 32)
        if rayLength > 4 and os.clock() - lastObstacleAt > 0.45 then
            local hit = Workspace:Raycast(root.Position, direction * rayLength, rayParams)
            if hit and hit.Instance and hit.Instance.CanCollide then
                local away = Vector3.new(-direction.X, 0, -direction.Z)
                if away.Magnitude < 0.1 then away = Vector3.new(0, 0, 1) end
                away = away.Unit
                obstacleWaypoints = {
                    hit.Position - direction * 10 + Vector3.new(0, 12, 0),
                    hit.Position + Vector3.new(0, 25, 0) + direction * 10,
                    position + Vector3.new(0, 16, 0)
                }
                waypointIndex = 1
                lastObstacleAt = os.clock()
            end
        end

        local target = position
        if obstacleWaypoints[waypointIndex] then
            target = obstacleWaypoints[waypointIndex]
            if (target - root.Position).Magnitude <= 5 then
                waypointIndex = waypointIndex + 1
                target = obstacleWaypoints[waypointIndex] or position
                if not obstacleWaypoints[waypointIndex] then
                    obstacleWaypoints = {}
                    waypointIndex = 1
                end
            end
        end

        local steering = target - root.Position
        if steering.Magnitude > 0 then
            local currentSpeed = speed or Settings.FlySpeed
            if math.abs(steering.Y) > steering.Magnitude * 0.45 then
                currentSpeed = currentSpeed * 1.65
            end
            local velocity = math.min(currentSpeed, math.max(20, steering.Magnitude * 2.8))
            bv.Velocity = steering.Unit * velocity
            bg.CFrame = CFrame.lookAt(root.Position, target)
        end

        if os.clock() - started > maxTime then break end
        task.wait(0.025)
    end

    bv:Destroy()
    bg:Destroy()
    return reached
end

local function collectFlightRoute(destination)
    local root = getRoot()
    if not root then return false end

    local height = Settings.CollectFlyHeight + 8
    local cruiseY = math.max(
        root.Position.Y,
        destination.Y,
        BasePosition and BasePosition.Y or destination.Y
    ) + height

    local highStart = Vector3.new(
        root.Position.X,
        cruiseY,
        root.Position.Z
    )

    local highDestination = Vector3.new(
        destination.X,
        cruiseY,
        destination.Z
    )

    local function allowed()
        return Settings.Collect and not Settings.Farm
    end

    -- Monter
    if not flyTo(highStart, 3, allowed, Settings.FlySpeed, 18) then
        return false
    end

    -- Traverser horizontalement
    if not flyTo(highDestination, 4, allowed, Settings.FlySpeed, 22) then
        return false
    end

    -- Descendre
    return flyTo(destination + Vector3.new(0, 2, 0), 3, allowed, Settings.FlySpeed, 18)
end

--==================================================
-- WEAPONS
--==================================================

local function equipWeapon()
    local char = getCharacter()
    local hum = getHumanoid()
    local backpack = Player:FindFirstChild("Backpack")

    if not char or not hum or not backpack then
        return false
    end

    local wanted = Weapons[Settings.Weapon]
    if not wanted then return false end

    local equipped = char:FindFirstChild(wanted)
    if equipped and equipped:IsA("Tool") then
        return true
    end

    local tool = backpack:FindFirstChild(wanted)
    if tool and tool:IsA("Tool") then
        local success = pcall(function()
            hum:EquipTool(tool)
        end)
        return success
    end

    return false
end

--==================================================
-- AUTO ATTACK / ENEMIES
--==================================================

local function getEnemyModels()
    local folder = Workspace:FindFirstChild("Ennemis")
    local results = {}

    if not folder then return results end

    for _, enemy in ipairs(folder:GetChildren()) do
        if enemy:IsA("Model") then
            local hum = enemy:FindFirstChildOfClass("Humanoid")
            local root = enemy:FindFirstChild("HumanoidRootPart")

            if hum and root and hum.Health > 0 then
                table.insert(results, enemy)
            end
        end
    end

    return results
end

local function findEnemy()
    local root = getRoot()
    if not root then return nil end

    local closest = nil
    local shortest = math.huge

    for _, enemy in ipairs(getEnemyModels()) do
        local hum = enemy:FindFirstChildOfClass("Humanoid")
        local enemyRoot = enemy:FindFirstChild("HumanoidRootPart")

        local matches = Settings.EnemyTarget == "All Enemies"
            or (Settings.EnemyTarget == "Selected" and enemySelections[enemy.Name] == true)
            or (Settings.EnemyTarget ~= "Selected" and Settings.EnemyTarget ~= "All Enemies"
                and enemy.Name == Settings.EnemyTarget)

        if matches and hum and enemyRoot and hum.Health > 0 then
            local distance = (root.Position - enemyRoot.Position).Magnitude

            if distance < shortest then
                shortest = distance
                closest = enemyRoot
            end
        end
    end

    return closest
end

local function automaticClick()
    local camera = Workspace.CurrentCamera
    if not camera then return false end

    local size = camera.ViewportSize
    local x = size.X / 2
    local y = size.Y / 2

    local success = pcall(function()
        VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
        task.wait(0.03)
        VIM:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)

    if not success and mouse1click then
        pcall(mouse1click)
    end

    return success
end

--==================================================
-- MANUAL FLY
--==================================================

local function stopManualFly()
    if manualConnection then
        manualConnection:Disconnect()
        manualConnection = nil
    end

    if manualBV then
        manualBV:Destroy()
        manualBV = nil
    end

    if manualBG then
        manualBG:Destroy()
        manualBG = nil
    end

    Settings.ManualFly = false
end

local function humDirection()
    local camera = Workspace.CurrentCamera
    if not camera then return Vector3.zero end

    local direction = Vector3.zero

    if UIS:IsKeyDown(Enum.KeyCode.W) then
        direction += camera.CFrame.LookVector
    end
    if UIS:IsKeyDown(Enum.KeyCode.S) then
        direction -= camera.CFrame.LookVector
    end
    if UIS:IsKeyDown(Enum.KeyCode.A) then
        direction -= camera.CFrame.RightVector
    end
    if UIS:IsKeyDown(Enum.KeyCode.D) then
        direction += camera.CFrame.RightVector
    end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then
        direction += Vector3.yAxis
    end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        direction -= Vector3.yAxis
    end

    return direction.Magnitude > 0 and direction.Unit or Vector3.zero
end

local function startManualFly()
    stopManualFly()

    local root = getRoot()
    if not root then return end

    Settings.ManualFly = true

    manualBV = Instance.new("BodyVelocity")
    manualBV.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    manualBV.P = 25000
    manualBV.Parent = root

    manualBG = Instance.new("BodyGyro")
    manualBG.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    manualBG.P = 15000
    manualBG.Parent = root

    manualConnection = RunService.Heartbeat:Connect(function()
        if not Settings.ManualFly or Settings.Farm or Settings.Collect then
            stopManualFly()
            return
        end

        local camera = Workspace.CurrentCamera
        if not getRoot() or not camera then return end

        manualBV.Velocity = humDirection() * Settings.FlySpeed
        manualBG.CFrame = camera.CFrame
    end)
end

--==================================================
-- SHELL DETECTION
--==================================================

local function normalizeName(value)
    if type(value) ~= "string" then return "" end
    value = string.lower(value)
    value = value:gsub("_", " ")
    value = value:gsub("[%p]", " ")
    value = value:gsub("%s+", " ")
    return value
end

local function identifyShell(prompt)
    if not prompt then return nil end

    local candidates = {}
    local function addCandidate(value)
        if type(value) == "string" and value ~= "" then
            table.insert(candidates, normalizeName(value))
        end
    end

    -- Certains prompts affichent le nom dans ObjectText/ActionText,
    -- d'autres le placent dans le nom de l'objet ou de ses parents.
    pcall(function() addCandidate(prompt.ObjectText) end)
    pcall(function() addCandidate(prompt.ActionText) end)
    pcall(function() addCandidate(prompt.Name) end)

    -- Prend aussi en compte les attributs utilisés par certaines zones.
    pcall(function()
        for _, value in pairs(prompt:GetAttributes()) do
            if type(value) == "string" then addCandidate(value) end
        end
    end)

    local current = prompt.Parent
    local depth = 0
    while current and depth < 10 do
        addCandidate(current.Name)
        pcall(function()
            for _, value in pairs(current:GetAttributes()) do
                if type(value) == "string" then addCandidate(value) end
            end
        end)
        current = current.Parent
        depth += 1
    end

    -- Certains modèles de Shells ont un nom générique, mais un texte
    -- descriptif dans un label ou une StringValue située à proximité.
    local scanRoot = prompt.Parent
    if scanRoot then
        local ok, descendants = pcall(function() return scanRoot:GetDescendants() end)
        if ok and descendants then
            for _, child in ipairs(descendants) do
                if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
                    addCandidate(child.Text)
                elseif child:IsA("StringValue") then
                    addCandidate(child.Value)
                end
            end
        end
    end

    for _, shellName in ipairs(ShellOrder) do
        local fullName = normalizeName(shellName)
        local shortName = fullName:gsub(" shell$", "")
        for _, candidate in ipairs(candidates) do
            if candidate == fullName or candidate == shortName
                or candidate:find(fullName, 1, true)
                or candidate:find(shortName, 1, true) then
                return shellName
            end
        end
    end

    return nil
end

local function getPromptPosition(prompt)
    if not prompt then return nil end

    local parent = prompt.Parent

    if parent and parent:IsA("BasePart") then
        return parent.Position
    end

    if parent and parent:IsA("Attachment") then
        return parent.WorldPosition
    end

    local current = parent
    local depth = 0

    while current and depth < 7 do
        if current:IsA("BasePart") then
            return current.Position
        elseif current:IsA("Model") then
            return current:GetPivot().Position
        end

        current = current.Parent
        depth += 1
    end

    return nil
end

local function getWorldShellPrompts()
    -- Les Shells peuvent être rangées dans différents dossiers selon la zone.
    -- On inspecte donc tous les ProximityPrompts du Workspace et on ne garde
    -- que ceux dont le nom/parent correspond à une Shell connue.
    local prompts = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled then
            if identifyShell(obj) then
                table.insert(prompts, obj)
            end
        end
    end
    return prompts
end

local function findShell()
    local root = getRoot()
    if not root then return nil end

    local closestPrompt = nil
    local shortest = math.huge

    for _, obj in ipairs(getWorldShellPrompts()) do
        if obj.Parent and obj.Enabled then
            local shellName = identifyShell(obj)
            if shellName and Shells[shellName] == true then
                local position = getPromptPosition(obj)
                if position then
                    local distance = (root.Position - position).Magnitude
                    if distance < shortest then
                        shortest = distance
                        closestPrompt = obj
                    end
                end
            end
        end
    end

    return closestPrompt
end

local function collectPrompt(prompt)
    if not prompt or not prompt.Parent or not prompt.Enabled then
        return false
    end

    local duration = math.max(prompt.HoldDuration, 0.6)
    local function stillAvailable()
        return prompt.Parent ~= nil and prompt.Enabled == true
    end

    for attempt = 1, 3 do
        if not stillAvailable() then return true end

        local fired = false
        if fireproximityprompt then
            fired = pcall(function()
                fireproximityprompt(prompt, duration)
            end)
        end

        -- Méthode native de maintien de la touche E, en secours ou en complément.
        if stillAvailable() and prompt.InputHoldBegin then
            pcall(function()
                prompt:InputHoldBegin()
                task.wait(duration + 0.2)
                prompt:InputHoldEnd()
            end)
            pcall(function() prompt:InputHoldEnd() end)
        elseif stillAvailable() and keypress and keyrelease then
            pcall(function()
                keypress(0x45)
                task.wait(duration + 0.25)
                keyrelease(0x45)
            end)
            pcall(keyrelease, 0x45)
        end

        task.wait(duration + 0.35)
        if not stillAvailable() then return true end
        task.wait(0.25)
    end
    return false
end
--==================================================
-- AUTO COLLECT TAB
--==================================================

CollectTab:Section({
    Title = T("Collection")
})

CollectTab:Toggle({
    Title = T("AutoCollect"),
    Desc = "Collecte les Shells sélectionnés et revient à la base.",
    Callback = function(value)
        Settings.Collect = value

        if value then
            stopManualFly()
            notify("Auto Collect", "Recherche des Shells sélectionnés.")
        end
    end
})

CollectTab:Section({
    Title = T("ShellSelection"),
    Desc = T("ShellDesc")
})

CollectTab:Button({
    Title = T("SelectAll"),
    Desc = Language == "fr" and "Activer les 19 Shells." or "Enable all 19 Shells.",
    Callback = function()
        for _, name in ipairs(ShellOrder) do
            Shells[name] = true
            local control = shellToggles[name]
            if control then
                pcall(function() if control.SetValue then control:SetValue(true) end end)
                pcall(function() if control.Set then control:Set(true) end end)
                pcall(function() if control.SetState then control:SetState(true) end end)
            end
        end

        notify(T("ShellSelection"), T("AllShellsOn"))
    end
})

CollectTab:Button({
    Title = T("DeselectAll"),
    Desc = Language == "fr" and "Désactiver les 19 Shells." or "Disable all 19 Shells.",
    Callback = function()
        for _, name in ipairs(ShellOrder) do
            Shells[name] = false
            local control = shellToggles[name]
            if control then
                pcall(function() if control.SetValue then control:SetValue(false) end end)
                pcall(function() if control.Set then control:Set(false) end end)
                pcall(function() if control.SetState then control:SetState(false) end end)
            end
        end

        notify(T("ShellSelection"), T("AllShellsOff"))
    end
})

for _, shellName in ipairs(ShellOrder) do
    local name = shellName
    local data = ShellData[name]
    local color = RarityColors[data.Rarity]

    local rarityNames = Language == "fr" and {
        Common = "Commun", Uncommon = "Peu commun", Rare = "Rare",
        Epic = "Épique", Legendary = "Légendaire", Mythic = "Mythique",
        Divine = "Divin", Supreme = "Suprême", Demonic = "Démoniaque"
    } or {}
    local rarityLabel = rarityNames[data.Rarity] or data.Rarity
    local formattedTitle =
        name ..
        " | <font color='" .. color .. "'>" ..
        rarityLabel ..
        "</font> | " ..
        data.Luck .. " Luck"

    shellToggles[name] = CollectTab:Toggle({
        Title = formattedTitle,
        Callback = function(value)
            Shells[name] = value
        end
    })
end

-- SHELL AVAILABILITY REFRESH
CollectTab:Section({
    Title = Language == "fr" and "Disponibilité des Shells" or "Shell Availability",
    Desc = Language == "fr" and "Actualisez pour voir les Shells présents dans votre partie." or "Refresh to see which Shells are present in your server."
})

local shellStatusParagraph = CollectTab:Paragraph({
    Title = Language == "fr" and "État des Shells" or "Shell Status",
    Content = Language == "fr" and "Appuyez sur « Refresh Shell » pour scanner votre partie." or "Press 'Refresh Shell' to scan your server."
})

CollectTab:Button({
    Title = "Refresh Shell",
    Desc = Language == "fr" and "Scanner les Shells actuellement disponibles." or "Scan currently available Shells.",
    Callback = function()
        -- Compte chaque exemplaire détecté, au lieu de simplement marquer
        -- une Shell comme présente ou absente.
        local shellCounts = {}
        for _, name in ipairs(ShellOrder) do
            shellCounts[name] = 0
        end
        for _, obj in ipairs(getWorldShellPrompts()) do
            local shellName = identifyShell(obj)
            if shellName and shellCounts[shellName] ~= nil then
                shellCounts[shellName] += 1
            end
        end

        local lines = {}
        for _, name in ipairs(ShellOrder) do
            local data = ShellData[name]
            local amount = shellCounts[name] or 0
            local statusColor = amount > 0 and "#22C55E" or "#EF4444"
            local rarityNames = Language == "fr" and {
                Common = "Commun", Uncommon = "Peu commun", Rare = "Rare",
                Epic = "Epique", Legendary = "Legendaire", Mythic = "Mythique",
                Divine = "Divin", Supreme = "Supreme", Demonic = "Demoniaque"
            } or {}
            local rarityLabel = rarityNames[data.Rarity] or data.Rarity
            -- Les couleurs d'origine des raretés sont conservées.
            -- Le compteur est vert si présent, rouge si absent.
            local rarityColor = RarityColors[data.Rarity] or "#FFFFFF"
            local countLabel = tostring(amount) .. "x " .. (amount > 0 and "🟢" or "🔴")
            table.insert(lines,
                "<font color='" .. statusColor .. "'>" .. name .. "</font> | " ..
                "<font color='" .. rarityColor .. "'>" .. rarityLabel .. "</font> | " ..
                data.Luck .. " Luck | " ..
                "<font color='" .. statusColor .. "'>" .. countLabel .. "</font>")
        end

        local content = table.concat(lines, "\n")
        local title = Language == "fr" and "Résultat du scan" or "Scan Results"
        local updated = pcall(function()
            shellStatusParagraph:Set({Title = title, Content = content})
        end)
        if not updated then
            pcall(function()
                shellStatusParagraph:Update({Title = title, Content = content})
            end)
        end

        local total = 0
        for _, amount in pairs(shellCounts) do total += amount end
        notify("Refresh Shell", tostring(total) .. (Language == "fr" and " Shell(s) détectée(s)." or " Shell(s) detected."))
    end
})

CollectTab:Section({
    Title = T("Base")
})

CollectTab:Button({
    Title = T("Rebase"),
    Desc = T("RebaseDesc"),
    Callback = function()
        local root = getRoot()

        if root then
            BasePosition = root.Position
            notify("Base enregistrée", "Votre position actuelle est mémorisée.")
        else
            notify("Erreur", "Personnage introuvable.")
        end
    end
})

--==================================================
-- AUTO ATTACK TAB
--==================================================

AttackTab:Section({
    Title = T("Combat")
})

AttackTab:Toggle({
    Title = T("AutoFarm"),
    Desc = Language == "fr" and "Reste près des ennemis et attaque automatiquement." or "Stays near enemies and attacks automatically.",
    Callback = function(value)
        Settings.Farm = value

        if value then
            stopManualFly()
            Settings.Collect = false
            notify("Auto Farm", "Auto Attack activé.")
        end
    end
})

-- Classement des ennemis : mobs avec niveau, puis section Boss.
local function getEnemyLevel(enemy)
    local candidates = {"Level", "Lvl", "LV", "Niveau", "level", "lvl"}
    for _, key in ipairs(candidates) do
        local value = enemy:GetAttribute(key)
        if tonumber(value) then return tostring(math.floor(tonumber(value))) end
        local object = enemy:FindFirstChild(key, true)
        if object and (object:IsA("IntValue") or object:IsA("NumberValue") or object:IsA("StringValue")) then
            local number = tonumber(object.Value)
            if number then return tostring(math.floor(number)) end
        end
    end
    local nameLevel = enemy.Name:match("[Ll][Vv][Ll]?%.?%s*(%d+)")
        or enemy.Name:match("[Ll]evel%s*(%d+)")
        or enemy.Name:match("[Nn]iveau%s*(%d+)")
    return nameLevel or "?"
end

local function isBossEnemy(enemy)
    local flag = enemy:GetAttribute("IsBoss")
    if flag == nil then flag = enemy:GetAttribute("Boss") end
    if flag == true then return true end
    local bossValue = enemy:FindFirstChild("IsBoss", true) or enemy:FindFirstChild("Boss", true)
    if bossValue and bossValue:IsA("BoolValue") and bossValue.Value then return true end
    return string.find(string.lower(enemy.Name), "boss", 1, true) ~= nil
end

local function getEnemyEntries()
    local mobs, bosses, seen = {}, {}, {}
    for _, enemy in ipairs(getEnemyModels()) do
        if not seen[enemy.Name] then
            seen[enemy.Name] = true
            local entry = {name = enemy.Name, level = getEnemyLevel(enemy)}
            table.insert(isBossEnemy(enemy) and bosses or mobs, entry)
        end
    end
    local function sortEntries(list)
        table.sort(list, function(a, b)
            local la, lb = tonumber(a.level), tonumber(b.level)
            if la and lb and la ~= lb then return la < lb end
            if la and not lb then return true end
            if lb and not la then return false end
            return a.name < b.name
        end)
    end
    sortEntries(mobs)
    sortEntries(bosses)
    return mobs, bosses
end

local function refreshEnemySelections()
    local mobs, bosses = getEnemyEntries()
    local names = {}
    for _, entry in ipairs(mobs) do table.insert(names, entry.name) end
    for _, entry in ipairs(bosses) do table.insert(names, entry.name) end
    return names, mobs, bosses
end

AttackTab:Toggle({
    Title = Language == "fr" and "Tous les ennemis" or "All Enemies",
    Callback = function(value)
        Settings.EnemyTarget = value and "All Enemies" or "Selected"
        for _, name in ipairs(refreshEnemySelections()) do
            enemySelections[name] = value
            local control = enemyToggles[name]
            if control then
                pcall(function() if control.SetValue then control:SetValue(value) end end)
                pcall(function() if control.Set then control:Set(value) end end)
                pcall(function() if control.SetState then control:SetState(value) end end)
            end
        end
    end
})

local _, mobEntries, bossEntries = refreshEnemySelections()
AttackTab:Section({
    Title = Language == "fr" and "Mobs" or "Mobs",
    Desc = Language == "fr" and "Ennemis classiques, avec leur niveau." or "Regular enemies, with their level."
})

for _, entry in ipairs(mobEntries) do
    local name = entry.name
    enemySelections[name] = enemySelections[name] == true
    enemyToggles[name] = AttackTab:Toggle({
        Title = name .. " | Lv. " .. entry.level,
        Callback = function(value)
            enemySelections[name] = value
            Settings.EnemyTarget = "Selected"
        end
    })
end

AttackTab:Section({
    Title = Language == "fr" and "Boss" or "Bosses",
    Desc = Language == "fr" and "Boss détectés dans la partie." or "Bosses detected in the current server."
})

for _, entry in ipairs(bossEntries) do
    local name = entry.name
    enemySelections[name] = enemySelections[name] == true
    enemyToggles[name] = AttackTab:Toggle({
        Title = name .. " | Lv. " .. entry.level,
        Callback = function(value)
            enemySelections[name] = value
            Settings.EnemyTarget = "Selected"
        end
    })
end

AttackTab:Dropdown({
    Title = T("ChooseWeapon"),
    Values = {"Devil Fruit", "Melee", "Sword"},
    Value = "Devil Fruit",
    Callback = function(value)
        Settings.Weapon = value

        task.defer(function()
            if equipWeapon() then
                notify("Weapon", value .. " équipé.")
            else
                notify("Weapon", "Arme introuvable dans l'inventaire.")
            end
        end)
    end
})

--==================================================
-- MOVEMENT TAB
--==================================================

MovementTab:Section({
    Title = T("AntiAFK")
})

MovementTab:Toggle({
    Title = T("AntiAFK"),
    Callback = function(value)
        Settings.AntiAFK = value
    end
})

MovementTab:Dropdown({
    Title = T("AntiAFKMode"),
    Values = {"Jump", "Walk"},
    Value = "Jump",
    Callback = function(value)
        Settings.AntiAFKMode = value
    end
})

MovementTab:Dropdown({
    Title = T("AntiAFKInterval"),
    Values = {"30 seconds", "1 minute", "3 minutes"},
    Value = "1 minute",
    Callback = function(value)
        if value == "30 seconds" then
            Settings.AntiAFKInterval = 30
        elseif value == "3 minutes" then
            Settings.AntiAFKInterval = 180
        else
            Settings.AntiAFKInterval = 60
        end
    end
})

MovementTab:Section({
    Title = T("MovementSettings")
})

MovementTab:Slider({
    Title = T("AttackDelay"),
    Step = 0.05,
    Value = {
        Min = 0.1,
        Max = 2,
        Default = 0.25
    },
    Callback = function(value)
        Settings.AttackDelay = value
    end
})

MovementTab:Slider({
    Title = T("CollectHeight"),
    Desc = Language == "fr" and "Hauteur de passage au-dessus des obstacles." or "Cruising height above obstacles.",
    Step = 1,
    Value = {
        Min = 10,
        Max = 100,
        Default = 20
    },
    Callback = function(value)
        Settings.CollectFlyHeight = value
    end
})

MovementTab:Slider({
    Title = T("CombatHeight"),
    Desc = Language == "fr" and "Hauteur maintenue au-dessus de l'ennemi pendant le combat." or "Height maintained above the enemy during combat.",
    Step = 1,
    Value = {
        Min = 5,
        Max = 40,
        Default = 6
    },
    Callback = function(value)
        Settings.CombatFlyHeight = value
    end
})

MovementTab:Slider({
    Title = T("FlySpeed"),
    Step = 1,
    Value = {
        Min = 20,
        Max = 200,
        Default = 120
    },
    Callback = function(value)
        Settings.FlySpeed = value
    end
})

MovementTab:Section({
    Title = T("Character")
})

MovementTab:Toggle({
    Title = T("InfiniteJump"),
    Callback = function(value)
        Settings.InfiniteJump = value
    end
})

MovementTab:Toggle({
    Title = T("ClickTP"),
    Desc = Language == "fr" and "Ctrl + clic gauche pour se téléporter." or "Ctrl + left-click to teleport.",
    Callback = function(value)
        Settings.ClickTP = value
    end
})

MovementTab:Toggle({
    Title = T("ManualFly"),
    Desc = Language == "fr" and "WASD, Espace pour monter, Ctrl pour descendre." or "WASD to move, Space to rise, Ctrl to descend.",
    Callback = function(value)
        if value then
            if Settings.Farm or Settings.Collect then
                notify("Manual Fly", "Désactivez Auto Farm et Auto Collect.")
                return
            end
            startManualFly()
        else
            stopManualFly()
        end
    end
})

--==================================================
-- PROFILE SYSTEM
--==================================================

local selectedProfile = "Profile 1"
local profileFile = "BalasHub_Profiles.json"

local function defaultProfiles()
    return {
        ["Profile 1"] = nil,
        ["Profile 2"] = nil,
        ["Profile 3"] = nil
    }
end

local Profiles = defaultProfiles()

local function loadProfileFile()
    if not isfile or not readfile then return end

    local success, data = pcall(function()
        if isfile(profileFile) then
            return HttpService:JSONDecode(readfile(profileFile))
        end
    end)

    if success and type(data) == "table" then
        Profiles = data
    end
end

local function saveProfileFile()
    if not writefile then
        notify("Profiles", "writefile indisponible sur cet executor.")
        return false
    end

    local success = pcall(function()
        writefile(profileFile, HttpService:JSONEncode(Profiles))
    end)

    return success
end

local function getCurrentConfig()
    local shellCopy = {}

    for _, name in ipairs(ShellOrder) do
        shellCopy[name] = Shells[name] == true
    end

    return {
        Settings = {
            FlySpeed = Settings.FlySpeed,
            AttackDelay = Settings.AttackDelay,
            CollectFlyHeight = Settings.CollectFlyHeight,
            CombatFlyHeight = Settings.CombatFlyHeight,
            AntiAFK = Settings.AntiAFK,
            AntiAFKMode = Settings.AntiAFKMode,
            AntiAFKInterval = Settings.AntiAFKInterval,
            Weapon = Settings.Weapon,
            EnemyTarget = Settings.EnemyTarget
        },
        Shells = shellCopy
    }
end

local function saveSelectedProfile()
    Profiles[selectedProfile] = getCurrentConfig()

    if saveProfileFile() then
        notify("Profile Saved", selectedProfile .. " sauvegardé.")
    else
        notify("Profile Error", "Impossible de sauvegarder le profil.")
    end
end

local function loadSelectedProfile()
    local profile = Profiles[selectedProfile]

    if type(profile) ~= "table" then
        notify("Profile", "Ce profil est vide.")
        return
    end

    if type(profile.Settings) == "table" then
        for key, value in pairs(profile.Settings) do
            if Settings[key] ~= nil then
                Settings[key] = value
            end
        end
    end

    if type(profile.Shells) == "table" then
        for _, name in ipairs(ShellOrder) do
            Shells[name] = profile.Shells[name] == true
        end
    end

    for _, name in ipairs(ShellOrder) do
        local control = shellToggles[name]
        local value = Shells[name] == true
        if control then
            pcall(function() if control.SetValue then control:SetValue(value) end end)
            pcall(function() if control.Set then control:Set(value) end end)
            pcall(function() if control.SetState then control:SetState(value) end end)
        end
    end

    -- Les modes actifs ne sont pas démarrés automatiquement au chargement.
    Settings.Farm = false
    Settings.Collect = false
    Settings.ManualFly = false

    notify(
        "Profile Loaded",
        selectedProfile .. " chargé. Activez les fonctions souhaitées."
    )
end

local function deleteSelectedProfile()
    if Profiles[selectedProfile] == nil then
        notify("Profile", "Ce profil est déjà vide.")
        return
    end

    Profiles[selectedProfile] = nil

    if saveProfileFile() then
        notify("Profile Deleted", selectedProfile .. " supprimé.")
    else
        notify("Profile Error", "Impossible de supprimer le profil.")
    end
end

loadProfileFile()

SettingsTab:Section({
    Title = T("ProfileManagement")
})

SettingsTab:Dropdown({
    Title = T("SelectProfile"),
    Values = {"Profile 1", "Profile 2", "Profile 3"},
    Value = "Profile 1",
    Callback = function(value)
        selectedProfile = value
    end
})

SettingsTab:Button({
    Title = T("SaveProfile"),
    Desc = Language == "fr" and "Sauvegarder les réglages et les Shells sélectionnés." or "Save settings and selected Shells.",
    Callback = saveSelectedProfile
})

SettingsTab:Button({
    Title = T("LoadProfile"),
    Desc = Language == "fr" and "Charger le profil sélectionné." or "Load the selected profile.",
    Callback = loadSelectedProfile
})

SettingsTab:Button({
    Title = T("DeleteProfile"),
    Desc = Language == "fr" and "Supprimer le profil sélectionné." or "Delete the selected profile.",
    Callback = deleteSelectedProfile
})

SettingsTab:Section({Title = T("Language")})

SettingsTab:Dropdown({
    Title = T("Language"),
    Values = {"Français", "English"},
    Value = Language == "fr" and "Français" or "English",
    Callback = function(value)
        saveLanguage(value == "Français" and "fr" or "en")
        notify(T("Language"), T("LanguageReload"))
    end
})

SettingsTab:Button({
    Title = "Refresh",
    Desc = Language == "fr" and "Enregistrer la langue sélectionnée." or "Save the selected language.",
    Callback = function()
        saveLanguage(Language)
        notify(T("Language"), T("LanguageReload"))
    end
})

-- WindUI ne sélectionne pas toujours automatiquement le premier onglet.
-- Sélection explicite de la page Menu pour afficher son contenu à l'ouverture.
pcall(function()
    MainTab:Select()
end)

--==================================================
-- AUTO FARM LOOP : vol continu entre les ennemis, sans recréer les movers à chaque cible.
task.spawn(function()
    local farmVelocity = nil
    local farmGyro = nil
    local farmRoot = nil

    local function stopFarmFlight()
        if farmVelocity then pcall(function() farmVelocity:Destroy() end) end
        if farmGyro then pcall(function() farmGyro:Destroy() end) end
        farmVelocity = nil
        farmGyro = nil
        farmRoot = nil
    end

    local function ensureFarmFlight(root)
        if farmRoot ~= root or not farmVelocity or not farmVelocity.Parent then
            stopFarmFlight()
            farmRoot = root
            farmVelocity = Instance.new("BodyVelocity")
            farmVelocity.Name = "BALASHubAutoFarmVelocity"
            farmVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            farmVelocity.P = 42000
            farmVelocity.Velocity = Vector3.zero
            farmVelocity.Parent = root

            farmGyro = Instance.new("BodyGyro")
            farmGyro.Name = "BALASHubAutoFarmGyro"
            farmGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
            farmGyro.P = 26000
            farmGyro.CFrame = root.CFrame
            farmGyro.Parent = root
        end
    end

    while running do
        if not Settings.Farm then
            stopFarmFlight()
            task.wait(0.1)
        else
            local playerRoot = getRoot()
            if not playerRoot then
                stopFarmFlight()
                task.wait(0.1)
            else
                ensureFarmFlight(playerRoot)
                equipWeapon()

                -- Cible réévaluée en continu : dès qu'un mob meurt, le suivant est choisi.
                local enemyRoot = findEnemy()
                if enemyRoot and enemyRoot.Parent then
                    local enemyModel = enemyRoot.Parent
                    local hum = enemyModel:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then
                        local desired = enemyRoot.Position + Vector3.new(0, Settings.CombatFlyHeight, 0)
                        local offset = desired - playerRoot.Position
                        local distance = offset.Magnitude

                        -- À proximité, on conserve le vol stationnaire au lieu de détruire
                        -- le contrôleur et de laisser le personnage retomber au sol.
                        if distance > 4 then
                            local direction = offset.Unit
                            local currentSpeed = Settings.FlySpeed or 85
                            if math.abs(offset.Y) > distance * 0.45 then
                                currentSpeed = currentSpeed * 1.65
                            end
                            local velocity = math.min(currentSpeed, math.max(18, distance * 2.8))
                            farmVelocity.Velocity = direction * velocity
                            farmGyro.CFrame = CFrame.lookAt(playerRoot.Position, desired)
                        else
                            farmVelocity.Velocity = Vector3.zero
                            farmGyro.CFrame = CFrame.lookAt(playerRoot.Position, enemyRoot.Position)
                        end

                        automaticClick()
                    else
                        -- Garder le personnage en l'air pendant le changement de cible.
                        farmVelocity.Velocity = Vector3.zero
                    end
                else
                    -- Aucun ennemi ciblable : rester en vol stationnaire, sans retomber.
                    farmVelocity.Velocity = Vector3.zero
                end
                task.wait(0.025)
            end
        end
    end

    stopFarmFlight()
end)

--==================================================
-- AUTO COLLECT LOOP
--==================================================

task.spawn(function()
    while running do
        if Settings.Collect and not Settings.Farm then
            local prompt = findShell()

            if prompt then
                local position = getPromptPosition(prompt)

                if position then
                    local shellName = identifyShell(prompt)

                    notify(
                        "Shell Found",
                        shellName or "Shell détecté"
                    )

                    local reached = collectFlightRoute(position)

                    if reached and prompt.Parent and prompt.Enabled
                        and Settings.Collect and not Settings.Farm then

                        local collected = collectPrompt(prompt)

                        -- Retour à la base uniquement si le prompt a disparu ou a été désactivé.
                        if collected and BasePosition and Settings.Collect and not Settings.Farm then
                            collectFlightRoute(BasePosition)
                        else
                            task.wait(0.4)
                        end
                    end
                end
            else
                task.wait(0.5)
            end
        else
            task.wait(0.25)
        end
    end
end)

--==================================================
-- INFINITE JUMP
--==================================================

UIS.JumpRequest:Connect(function()
    if Settings.InfiniteJump then
        local hum = getHumanoid()

        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

--==================================================
-- CLICK TP
--==================================================

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if Settings.ClickTP
        and input.UserInputType == Enum.UserInputType.MouseButton1
        and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then

        local root = getRoot()

        if root and Mouse.Hit then
            root.CFrame = CFrame.new(
                Mouse.Hit.Position + Vector3.new(0, 3, 0)
            )
        end
    end
end)

--==================================================
-- ANTI-AFK LOOP
--==================================================

task.spawn(function()
    while running do
        if Settings.AntiAFK then
            task.wait(Settings.AntiAFKInterval)

            if Settings.AntiAFK then
                local hum = getHumanoid()
                local root = getRoot()

                if Settings.AntiAFKMode == "Jump" and hum then
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                elseif Settings.AntiAFKMode == "Walk" and root then
                    root.CFrame = root.CFrame * CFrame.new(0, 0, -2)
                end
            end
        else
            task.wait(1)
        end
    end
end)

--==================================================
-- RESPAWN
--==================================================

Player.CharacterAdded:Connect(function()
    task.wait(1)

    if Settings.ManualFly then
        startManualFly()
    end
end)

print("[BALAS HUB] V16 loaded")
notify("BALAS HUB V16", "Script chargé. Touche P pour le menu.")
