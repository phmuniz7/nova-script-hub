-- PHANTOM UNIVERSAL 11.0
-- Universal: menu, fly, noclip, speed, jump, luz, FOV e teleporte local.

print('[PH11] inicio')
    local Players = game:GetService('Players')
    local RunService = game:GetService('RunService')
    local Input = game:GetService('UserInputService')
    local GuiService = game:GetService('GuiService')
    local Lighting = game:GetService('Lighting')
    local TweenService = game:GetService('TweenService')
    local player = Players.LocalPlayer
    local env = type(getgenv) == 'function' and getgenv() or _G
    if env.PHANTOM_V2 and env.PHANTOM_V2.destroy then
        pcall(env.PHANTOM_V2.destroy)
    end
    if env.PH_UNIVERSAL_LOADED and env.PH_UNIVERSAL_LOADED.destroy then
        pcall(env.PH_UNIVERSAL_LOADED.destroy)
    end

    local state = {
        live = true, fly = false, noclip = false, speed = false,
        jump = false, infiniteJump = false, light = false, fov = false,
        noFog = false, lowGraphics = false, graphicsOriginal = {}, antiAfk = false, clickTp = false,
        esp = false, espTeam = true, espObjects = {}, selectedPlayer = nil,
        espDistance = 1000, espOpacity = 0.75,
        espOutline = true, espFill = true, espBox = false, espHealthBar = false,
        espName = true, espHealth = true, espRange = true, espTracers = false,
        espOutlineColor = 'FFFFFF', espBoxColor = '00CAFF',
        espBoxSizing = 'Adaptive',
        crosshair = false, crosshairSize = 12, crosshairGap = 4, crosshairThickness = 2,
        crosshairStyle = 'Cross',
        flySpeed = 80, walkSpeed = 32, jumpPower = 70, fovValue = 90,
        connections = {}, collisions = {}, uiRefresh = {}, velocity = nil,
        gyro = nil, gui = nil, hum = nil, humOriginal = nil,
        cameraOriginal = nil,
        aim = false, aimFov = 150, aimBind = 'PH11_Aim',
        aimKey = 'M', aimPart = 'Closest', aimVisibleOnly = true, aimActivationMode = 'Toggle',
        aimLockedPlayer = nil, aimLockedPart = nil, aimRingGui = nil
    }
    env.PHANTOM_V2 = state
    env.PH_UNIVERSAL_LOADED = state
    local lightOriginal = {
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Brightness = Lighting.Brightness,
        ClockTime = Lighting.ClockTime,
        FogEnd = Lighting.FogEnd
    }

    local function link(signal, fn)
        local c = signal:Connect(fn)
        table.insert(state.connections, c)
    end
    local function character()
        return player and player.Character
    end
    local function root()
        local c = character()
        return c and c:FindFirstChild('HumanoidRootPart')
    end
    local function humanoid()
        local c = character()
        return c and c:FindFirstChildOfClass('Humanoid')
    end
    local function stopFly()
        if state.velocity then state.velocity:Destroy() state.velocity = nil end
        if state.gyro then state.gyro:Destroy() state.gyro = nil end
        local h = humanoid()
        if h and state.humOriginal and state.hum == h then
            h.AutoRotate = state.humOriginal.AutoRotate
        end
    end
    local function applyHumanoid()
        local h = humanoid()
        if not h then return end
        if state.hum ~= h then
            state.hum = h
            state.humOriginal = {
                WalkSpeed = h.WalkSpeed, JumpPower = h.JumpPower,
                JumpHeight = h.JumpHeight, AutoRotate = h.AutoRotate
            }
        end
        h.WalkSpeed = state.speed and state.walkSpeed or state.humOriginal.WalkSpeed
        if h.UseJumpPower then
            h.JumpPower = state.jump and state.jumpPower or state.humOriginal.JumpPower
        else
            h.JumpHeight = state.jump and state.jumpPower / 7 or state.humOriginal.JumpHeight
        end
    end
    local function applyLight()
        Lighting.Ambient = state.light and Color3.fromRGB(190,190,190) or lightOriginal.Ambient
        Lighting.OutdoorAmbient = state.light and Color3.fromRGB(190,190,190) or lightOriginal.OutdoorAmbient
        Lighting.Brightness = state.light and 3 or lightOriginal.Brightness
        Lighting.ClockTime = state.light and 14 or lightOriginal.ClockTime
        Lighting.FogEnd = state.noFog and 100000 or lightOriginal.FogEnd
    end
    local function applyFov()
        local camera = workspace.CurrentCamera
        if not camera then return end
        if not state.cameraOriginal then state.cameraOriginal = camera.FieldOfView end
        camera.FieldOfView = state.fov and state.fovValue or state.cameraOriginal
    end
    local function applyGraphicInstance(item)
        if not state.lowGraphics or state.graphicsOriginal[item] then return end
        if item:IsA('ParticleEmitter') or item:IsA('Trail') or item:IsA('Beam')
            or item:IsA('Smoke') or item:IsA('Fire') or item:IsA('Sparkles') then
            state.graphicsOriginal[item] = {property = 'Enabled', value = item.Enabled}
            item.Enabled = false
        elseif item:IsA('Decal') or item:IsA('Texture') then
            state.graphicsOriginal[item] = {property = 'Transparency', value = item.Transparency}
            item.Transparency = 1
        elseif item:IsA('BasePart') then
            state.graphicsOriginal[item] = {property = 'CastShadow', value = item.CastShadow}
            item.CastShadow = false
        end
    end
    local function applyLowGraphics()
        if state.lowGraphics then
            for _, item in ipairs(workspace:GetDescendants()) do applyGraphicInstance(item) end
            for _, item in ipairs(Lighting:GetDescendants()) do applyGraphicInstance(item) end
        else
            for item, saved in pairs(state.graphicsOriginal) do
                if item and item.Parent then
                    pcall(function() item[saved.property] = saved.value end)
                end
            end
            state.graphicsOriginal = {}
        end
    end
    link(workspace.DescendantAdded, applyGraphicInstance)
    link(Lighting.DescendantAdded, applyGraphicInstance)
    local function restoreCollision()
        for part, value in pairs(state.collisions) do
            if part and part.Parent then pcall(function() part.CanCollide = value end) end
        end
        state.collisions = {}
    end
    local bindingFields = {'hub','fly','noclip','speed','jump','infiniteJump','light','noFog','lowGraphics','fov',
        'antiAfk','clickTp','esp','espTeam','espOutline','espFill','espBox','espHealthBar',
        'espName','espHealth','espRange','espTracers','crosshair','aim','aimVisibleOnly'}
    local bindingDefaults = {hub = 'Insert',fly = 'F',noclip = 'N',aim = 'M'}
    for _, field in ipairs(bindingFields) do state[field .. 'Key'] = bindingDefaults[field] or '' end
    local aimReservedKeys = {Escape = true, Unknown = true, Backspace = true, Delete = true}
    local mouseBindings = {MouseButton1 = 'Mouse esquerdo',MouseButton2 = 'Mouse direito',MouseButton3 = 'Mouse central'}
    local function bindingNameValid(name)
        if type(name) ~= 'string' or name == '' or aimReservedKeys[name] then return false end
        if mouseBindings[name] then return true end
        local ok,key = pcall(function() return Enum.KeyCode[name] end)
        return ok and key ~= nil
    end
    local function inputBindingName(input)
        if input.UserInputType == Enum.UserInputType.Keyboard then return input.KeyCode.Name end
        for name in pairs(mouseBindings) do if input.UserInputType == Enum.UserInputType[name] then return name end end
    end
    local function validAimKey(name, field)
        if not bindingNameValid(name) then return false end
        for _, other in ipairs(bindingFields) do
            if other ~= (field or 'aim') and state[other .. 'Key'] == name then return false end
        end
        return true
    end
    local function normalizedHex(value, fallback)
        return type(value) == 'string' and value:match('^#?(%x%x%x%x%x%x)$') and value:gsub('^#',''):upper() or fallback
    end
    local function espColor(value, fallback)
        local hex = normalizedHex(value,fallback)
        return Color3.fromRGB(tonumber(hex:sub(1,2),16),tonumber(hex:sub(3,4),16),tonumber(hex:sub(5,6),16))
    end
    local function validateAimSettings()
        local used = {}
        for _, field in ipairs(bindingFields) do
            local name = state[field .. 'Key']
            if (field == 'hub' and name == '') or (name ~= '' and (not bindingNameValid(name) or used[name])) then
                name = bindingDefaults[field] or ''
                if used[name] then name = '' end
            end
            state[field .. 'Key'] = name
            if name ~= '' then used[name] = true end
        end
        if state.aimPart ~= 'Closest' and state.aimPart ~= 'Head' and state.aimPart ~= 'Torso' then
            state.aimPart = 'Closest'
        end
        if state.crosshairStyle ~= 'Cross' and state.crosshairStyle ~= 'Dot'
            and state.crosshairStyle ~= 'Circle' and state.crosshairStyle ~= 'CircleDot' then state.crosshairStyle = 'Cross' end
        if state.aimActivationMode ~= 'Toggle' and state.aimActivationMode ~= 'Hold' then state.aimActivationMode = 'Toggle' end
        state.espOutlineColor = normalizedHex(state.espOutlineColor,'FFFFFF')
        state.espBoxColor = normalizedHex(state.espBoxColor,'00CAFF')
        if state.espBoxSizing ~= 'Adaptive' and state.espBoxSizing ~= 'Fixed' then state.espBoxSizing = 'Adaptive' end
    end
    local configFields = {'flySpeed','walkSpeed','jumpPower','fovValue','espDistance','espOpacity',
        'fly','noclip','speed','jump','infiniteJump','light','noFog','lowGraphics','fov','antiAfk','clickTp','esp','espTeam',
        'espOutline','espFill','espBox','espHealthBar','espName','espHealth','espRange','crosshair','crosshairSize','crosshairGap','crosshairThickness',
        'aim','aimFov','aimKey','aimPart','aimVisibleOnly','aimActivationMode','crosshairStyle',
        'espOutlineColor','espBoxColor','espTracers','espBoxSizing'}
    for _, field in ipairs(bindingFields) do
        if field ~= 'aim' then table.insert(configFields,field .. 'Key') end
    end
    local function saveConfig()
        if type(writefile) ~= 'function' then return false end
        local data = {}
        for _, key in ipairs(configFields) do data[key] = state[key] end
        local success = pcall(function()
            if type(makefolder) == 'function' then pcall(makefolder, 'PH_UNIVERSAL') end
            writefile('PH_UNIVERSAL/config.json', game:GetService('HttpService'):JSONEncode(data))
        end)
        return success
    end
    local function loadConfig(safeStartup)
        if type(readfile) ~= 'function' or type(isfile) ~= 'function' then return false end
        local success, data = pcall(function()
            if not isfile('PH_UNIVERSAL/config.json') then return nil end
            return game:GetService('HttpService'):JSONDecode(readfile('PH_UNIVERSAL/config.json'))
        end)
        if not success or type(data) ~= 'table' then return false end
        for _, key in ipairs(configFields) do
            if type(data[key]) == type(state[key]) then state[key] = data[key] end
        end
        if safeStartup then
            state.crosshair = false
            state.uiGlass = 0
            state.uiBlur = 0
            -- Keep saved preferences, but require an explicit action before movement changes.
            if data.noclip or data.fly or data.speed or data.jump or data.infiniteJump
                or data.clickTp or data.aim then
                warn('[PH11] estados de movimento salvos iniciam desligados; use os controles para ativar')
            end
            state.fly = false
            state.noclip = false
            state.speed = false
            state.jump = false
            state.infiniteJump = false
            state.clickTp = false
            state.aim = false
        end
        if state.aimFov ~= state.aimFov or state.aimFov == math.huge
            or state.aimFov == -math.huge then state.aimFov = 150 end
        state.aimFov = math.clamp(state.aimFov, 30, 450)
        validateAimSettings()
        state.aimLockedPlayer = nil
        state.aimLockedPart = nil
        applyHumanoid()
        applyLight()
        applyFov()
        applyLowGraphics()
        for _, refresh in ipairs(state.uiRefresh) do refresh() end
        return true
    end
    local function destroy()
        if not state.live then return end
        state.live = false
        state.aimLockedPlayer = nil
        state.aimLockedPart = nil
        RunService:UnbindFromRenderStep(state.aimBind)
        if state.aimRingGui then state.aimRingGui:Destroy() state.aimRingGui = nil end
        state.uiRefresh = {}
        pcall(stopFly)
        pcall(restoreCollision)
        if state.hum and state.hum.Parent and state.humOriginal then
            pcall(function()
                state.hum.WalkSpeed = state.humOriginal.WalkSpeed
                state.hum.JumpPower = state.humOriginal.JumpPower
                state.hum.JumpHeight = state.humOriginal.JumpHeight
                state.hum.AutoRotate = state.humOriginal.AutoRotate
            end)
        end
        state.light = false
        state.noFog = false
        state.lowGraphics = false
        state.fov = false
        pcall(applyLight)
        pcall(applyFov)
        pcall(applyLowGraphics)
        for _, c in ipairs(state.connections) do pcall(function() c:Disconnect() end) end
        state.connections = {}
        if state.gui then pcall(function() state.gui:Destroy() end) end
        state.gui = nil
        for _, item in pairs(state.espObjects) do
            if item.highlight then pcall(function() item.highlight:Destroy() end) end
            if item.label then pcall(function() item.label:Destroy() end) end
            if item.box then pcall(function() item.box:Destroy() end) end
            if item.healthBar then pcall(function() item.healthBar:Destroy() end) end
            if item.tracer then pcall(function() item.tracer:Destroy() end) end
        end
        state.espObjects = {}
        if env.PHANTOM_V2 == state then env.PHANTOM_V2 = nil end
        if env.PH_UNIVERSAL_LOADED == state then env.PH_UNIVERSAL_LOADED = nil end
    end
    state.destroy = destroy

    local parent = nil
    if type(gethui) == 'function' then pcall(function() parent = gethui() end) end
    if not parent then pcall(function() parent = game:FindFirstChildOfClass('CoreGui') end) end
    if not parent and player then
        parent = player:FindFirstChild('PlayerGui')
        if not parent then pcall(function() parent = player:WaitForChild('PlayerGui', 5) end) end
    end
    if not parent then
        warn('[PH11] nenhum container de GUI: gethui/CoreGui/PlayerGui')
        return
    end
    print('[PH11] container: ' .. parent.ClassName)
    for _, oldName in ipairs({'PhantomUniversalV2', 'PhantomUniversalV5', 'PhantomUniversalV6', 'PhantomUniversalV7', 'PhantomUniversalV9', 'PhantomUniversalV11'}) do
        local old = parent:FindFirstChild(oldName)
        if old then pcall(function() old:Destroy() end) end
    end
    local gui = Instance.new('ScreenGui')
    gui.Name = 'PhantomUniversalV11'
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent
    state.gui = gui
    -- PHANTOM / Studio UI. NOVA glass theme; gameplay callbacks remain separate.
    local colors = {
        panel = Color3.fromRGB(12, 14, 29), sidebar = Color3.fromRGB(14, 12, 32),
        card = Color3.fromRGB(37, 40, 55), cardHover = Color3.fromRGB(49, 49, 70),
        control = Color3.fromRGB(67, 72, 87), controlHover = Color3.fromRGB(87, 83, 112),
        text = Color3.fromRGB(244, 245, 255), muted = Color3.fromRGB(178, 184, 207),
        green = Color3.fromRGB(0, 202, 255), greenHover = Color3.fromRGB(105, 228, 255),
        violet = Color3.fromRGB(155, 68, 255), selected = Color3.fromRGB(72, 44, 119),
        edge = Color3.fromRGB(115, 119, 157), ink = Color3.fromRGB(250, 251, 255)
    }
    -- Add appearance preferences to the existing save/load path without replacing its fields.
    state.uiGlass, state.uiBlur = 0, 0
    table.insert(configFields, 'uiGlass')
    table.insert(configFields, 'uiBlur')
    local glassSurfaces = {}
    local closePlayerPicker
    local capturingAimKey = false
    local heldAimInput
    local captureField
    local keybindWidgets, toggleActions = {}, {}
    local suppressUiUntil = 0
    local capturedMouseInput
    local function uiAction(callback)
        return function(...)
            if os.clock() < suppressUiUntil then return end
            return callback(...)
        end
    end
    local reducedMotion = false
    local motionSettings
    pcall(function()
        motionSettings = UserSettings():GetService('UserGameSettings')
        reducedMotion = motionSettings.ReducedMotionEnabled == true
    end)
    if motionSettings then
        pcall(function()
            link(motionSettings:GetPropertyChangedSignal('ReducedMotionEnabled'), function()
                reducedMotion = motionSettings.ReducedMotionEnabled == true
            end)
        end)
    end
    local function make(kind, parent, props)
        local object = Instance.new(kind)
        for key, value in pairs(props or {}) do object[key] = value end
        object.Parent = parent
        return object
    end
    local function round(object, radius)
        return make('UICorner', object, {CornerRadius = UDim.new(0, radius)})
    end
    local function gradient(object, rotation)
        return make('UIGradient', object, {Rotation = rotation or 0,
            Color = ColorSequence.new(colors.green, colors.violet)})
    end
    local function stroke(object, color, transparency)
        return make('UIStroke', object, {Color = color or colors.edge,
            Thickness = 1, Transparency = transparency or 0.4,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
    end
    local function label(parent, text, size, color, position, dimensions, bold)
        return make('TextLabel', parent, {Text = text, TextSize = size,
            TextColor3 = color or colors.text, BackgroundTransparency = 1,
            Position = position, Size = dimensions, BorderSizePixel = 0,
            Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
    end
    local function animate(object, duration, goals, elastic)
        if reducedMotion then
            for key, value in pairs(goals) do object[key] = value end
            return
        end
        TweenService:Create(object, TweenInfo.new(duration,
            elastic and Enum.EasingStyle.Back or Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out), goals):Play()
    end
    -- Static UI rows sampled from the original app-icon.png, not an approximate curve.
    -- Integer pixel alignment prevents seams; no file/asset loading or frame updates are needed.
    local function novaMark(parent, position, size)
        local holder = make('Frame',parent,{Name = 'NovaMark',BackgroundTransparency = 1,
            Position = position,Size = UDim2.fromOffset(size,size)})
        local rows = {
            {41,0,{'AD17ED2C'}},
            {40,1,{'B016F87C','B018F22A'}},
            {39,2,{'B115FAA5','B016F87E'}},
            {38,3,{'B418FB9A','B017FBE6'}},
            {37,4,{'AE16F992','C219FFFF','AE18FA3F'}},
            {16,5,{'00CCFF1E'}},
            {36,5,{'AB17F990','C41BFFFF','AB16FAA7'}},
            {14,6,{'00C9F768','00C4FCDB','00B3FAF3','05A0FDD8','128BF554'}},
            {35,6,{'AD18FB93','B919FFFF','AF17FBF1','AF17FF20'}},
            {13,7,{'00CAF783','00D0FFFF','00B4FFFF','069CF9FE','1292FFFF','1F84FFFF','2273F849'}},
            {34,7,{'AC17FB95','B41AFFFF','B419FFFF','A915FB80'}},
            {12,8,{'00CCF45F','00D2FFFF','00B2F9F9','059FF9FB','0F90F9FD','1B7EF9F9','2872FCFE','2E67FAE2'}},
            {33,8,{'AB19FB96','B61AFFFF','AD18FDFB','AC19FBDE'}},
            {11,9,{'00D4F724','00CBFBF4','00BAFBFB','03A4F9FB','0B94F9FD','1684F9FD','2173F9FD','2B66F9F9','3961FFFF','3A54F782'}},
            {32,9,{'A81BFB96','B51CFFFF','A718FAF7','B31AFFFF','AA18FB54'}},
            {11,10,{'00CAF8BF','00C9FFFF','01ACF8FA','069BF9FD','108AF9FD','1B79F9FD','246BF9FD','2D5EF8FC','3852FBFC','4149FAF2','4444FF1A'}},
            {31,10,{'9F1EF996','AC20FFFF','A51CFAF5','B11BFFFF','AA19FABC'}},
            {10,11,{'00D0F769','00D4FFFF','00B5F9F9','02A5F9FD','0994F9FD','1383F9FD','1D73F8FD','2666F8FD','3058F8FD','394AF8F9','4645FFFF','473CF899'}},
            {30,11,{'9620F995','A222FFFF','9C20FBF7','A51DFBFB','AC1CFCFB','AB1BF92E'}},
            {9,12,{'00D1F51C','00D2FAEF','00C3FCFC','01AFF8FC','049FF9FD','0B91F9FD','1581FAFD','1E71F9FD','2864F9FD','2F55F8FD','3948F9FC','413EF9FC','4C37FBF9','4E30FF2A'}},
            {29,12,{'8B23FB96','9826FFFF','9220FAF8','981FFAF8','AD1EFFFF','A41AF993'}},
            {9,13,{'00D3F7A9','00D6FFFF','00BAF9FA','01ACF9FD','039DF9FD','0990F9FD','1282F9FB','1B73F9F9','2464F9FB','2E55F8FD','3849F9FD','403EF8FA','4D36FFFF','512DF9B5'}},
            {28,13,{'8025FA9D','8D28FFFF','8925FAF8','9022FAFA','9A21FCFD','A11DFBE8','AA1CF012'}},
            {8,14,{'00D7F747','00DCFFFF','00C6FAFA','00B9F9FC','00ACF9FD','019FF9FC','0492F9FA','0B8BFFFF','157FFFFF','206CFFFF','2A59F8FB','344CF9FD','3D40F8FD','4538F9FA','5530FFFF','5729FC5D'}},
            {26,14,{'7624FF1C','7727FAB6','8129FFFF','8025FAF9','8624F9FD','8E22FAF9','A123FFFF','9E1FF962'}},
            {8,15,{'00D8F9D9','00D5FDFE','00C4FAFA','00BAF9FD','01AFF8FB','01A6FAFF','01A3FFFF','038DFBD6','0B7FFAA2','1870FAD3','2565FFFF','2F51F9FB','3945F9FD','403BF8FC','4A32FAFC','542BFAF8'}},
            {24,15,{'5928FB8B','6128F985','6B29FAE9','752BFFFF','7428F9FA','7B26F9FD','8425F9FA','9425FFFF','9621FBC5'}},
            {7,16,{'00DAF47D','00E6FFFF','00CDF7FA','00C5F9FD','00BDF9F9','00BDFFFF','00B0FCF4','00A3FC70'}},
            {18,16,{'1E69FAB6','2B5FFFFF','354BF9FA','3D42F9FD','443AF8FD','4D30F8FD','5A2EFFFF','622DFFFF','642AFBFF','6A29F9FA','7229FAFC','7929FAFC','8427FAFB','8F26FCFC','9623FA33'}},
            {6,17,{'00E2F724','00E0F8F5','00D9F9FB','00D0F7FC','00C8F9F9','00CEFFFF','00C2FCCF','00B4F930'}},
            {18,17,{'166EF317','2365FBEC','3157FBFC','3949F8FC','4041F9FD','473BF9FC','4E36F9F9','552FF9F8','5D2EF8FC','642DF8FD','6F2CF9FC','752CF9F9','8A2EFFFF','8628F992'}},
            {6,18,{'00E0F2B2','00EBFFFF','00D8F6F7','00D4F7FA','00DCFFFF','00CCFBA8'}},
            {19,18,{'1C6AF875','2A67FFFF','3452F8FA','3B49F8FD','4243F8FD','493DF9FD','5039F8FD','5936F9FD','6034F9FD','6831F8FB','7632FCFD','7E30FAE3'}},
            {5,19,{'00E3F14B','00EDFDFF','00DEF2F8','00DEF6FD','00E1FEFF','00D6F87E'}},
            {20,19,{'206AF9E1','2D60FCFE','3553F8FB','3D4CF8FD','4345F8FD','4B40F9FD','533CF8FD','5C3AF9FD','6439F9FA','773CFFFF','7737F853'}},
            {5,20,{'00E5F2D8','00E9F7FB','00E6F5FF','00E7F9F5','00DCF359'}},
            {20,20,{'1A75FA68','2471FFFF','2D5CF7FA','3656F8FD','3E4FF8FD','4448F8FD','4D43F8FD','5740F8F9','6845FFFF','6940F9AA'}},
            {4,21,{'00E5F078','00F0FCFF','00EAF8FF','00E9F7E3','00E3F138'}},
            {21,21,{'1878FADA','2670FCFE','2E62F9FA','375CF9FD','3F55F8FD','474FF8FA','534FFCFD','5C4EFBE6','6148FF15'}},
            {3,22,{'00E6F61F','00E8F4EF','00F5FFFF','00E7F3CE','00DEE61F'}},
            {21,22,{'0984F84D','1687FFFF','2372FAFA','2E68F9F8','3762F8F8','4060FAFD','4B63FFFF','505BF746'}},
            {3,23,{'00E3EEA5','00FFFFFF','00E7F2B6'}},
            {22,23,{'0488F67F','0D8DFFFF','1B84FFFF','297EFFFF','3475FDF8','3D6AF760'}},
            {2,24,{'00E2EE3F','00FFFFFF','00EAF3A2'}},
            {23,24,{'0091F741','078EFD8C','1586FD83','1C7FF92C'}},
            {2,25,{'00E5F0E4','00EBF39C'}},
            {1,26,{'00E4EE7E','00E3EE9D'}},
            {0,27,{'00D9E629','00DFED73'}},
            {0,28,{'00D1DE27'}},
        }
        local width,height = 42,29
        local left,top = math.floor((size-width)/2),math.floor((size-height)/2)
        for _,row in ipairs(rows) do
            local pixels = row[3]
            local strip = make('Frame',holder,{Name = 'NovaPixelRow',BorderSizePixel = 0,
                Position = UDim2.fromOffset(left+row[1],top+row[2]),Size = UDim2.fromOffset(#pixels,1),
                BackgroundColor3 = Color3.new(1,1,1)})
            local colorKeys,alphaKeys = {},{}
            for index,pixel in ipairs(pixels) do
                local color = Color3.fromRGB(tonumber(pixel:sub(1,2),16),tonumber(pixel:sub(3,4),16),tonumber(pixel:sub(5,6),16))
                local alpha = 1-tonumber(pixel:sub(7,8),16)/255
                if #pixels == 1 then strip.BackgroundColor3 = color strip.BackgroundTransparency = alpha
                else
                    local time = (index-1)/(#pixels-1)
                    colorKeys[#colorKeys+1] = ColorSequenceKeypoint.new(time,color)
                    alphaKeys[#alphaKeys+1] = NumberSequenceKeypoint.new(time,alpha)
                end
            end
            if #pixels > 1 then make('UIGradient',strip,{Color = ColorSequence.new(colorKeys),Transparency = NumberSequence.new(alphaKeys)}) end
        end
        return holder
    end
    -- Icons use native geometry, never Unicode glyphs or remote image assets.
    local function icon(parent, kind, color, position)
        local holder = make('Frame', parent, {Name = 'Icon_' .. kind,
            BackgroundTransparency = 1, Size = UDim2.fromOffset(24, 24), Position = position})
        local function line(x, y, w, h, rotation)
            local part = make('Frame', holder, {BorderSizePixel = 0, BackgroundColor3 = color,
                Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Rotation = rotation or 0})
            round(part, 2)
            return part
        end
        local function ring(x, y, w, h, radius)
            local part = make('Frame', holder, {BackgroundTransparency = 1,
                Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h)})
            round(part, radius or 20)
            local edge = stroke(part, color, 0)
            edge.Thickness = 1.5
            return part
        end
        if kind == 'Movement' then
            ring(14,1,5,5,3)
            line(10,6,3,10,30) line(4,8,9,2,-30) line(13,9,9,2,30)
            line(6,14,3,9,30) line(11,16,9,3,35)
        elseif kind == 'Visual' then
            ring(2, 5, 20, 14, 8) ring(9, 9, 6, 6)
        elseif kind == 'Aim' then
            ring(5, 5, 14, 14) line(11, 0, 2, 7) line(11, 17, 2, 7)
            line(0, 11, 7, 2) line(17, 11, 7, 2)
        elseif kind == 'Teleport' then
            ring(2, 3, 11, 18, 7) line(10, 11, 13, 2)
            line(17, 7, 2, 7, -45) line(17, 11, 2, 7, 45)
        elseif kind == 'Misc' then
            for i, x in ipairs({5, 11, 17}) do
                line(x, 3, 2, 18)
                local y = i == 2 and 13 or 6
                local dot = line(x - 2, y, 6, 6)
                round(dot, 3)
            end
        elseif kind == 'Close' then
            line(4, 11, 16, 2, 45) line(4, 11, 16, 2, -45)
        elseif kind == 'Minimize' then
            line(5, 15, 14, 2)
        elseif kind == 'Arrow' then
            line(4, 11, 15, 2) line(13, 7, 2, 7, -45) line(13, 11, 2, 7, 45)
        elseif kind == 'Chevron' then
            line(5,10,9,2,45) line(11,10,9,2,-45)
        elseif kind == 'Keyboard' then
            ring(1,5,22,14,3)
            for _, y in ipairs({8,12}) do
                for _, x in ipairs({4,8,12,16}) do line(x,y,2,2) end
            end
            line(7,16,10,1)
        else
            line(5, 4, 4, 17, 22) line(14, 4, 4, 17, 22) line(7, 10, 9, 3)
        end
        return holder
    end
    local function tintIcon(holder, color)
        for _, item in ipairs(holder:GetDescendants()) do
            if item:IsA('Frame') and item.BackgroundTransparency == 0 then item.BackgroundColor3 = color end
            if item:IsA('UIStroke') then item.Color = color end
        end
    end
    local function interactive(control, resting, hover)
        control.AutoButtonColor = false
        local scale = make('UIScale', control, {Scale = 1})
        local focus = stroke(control, colors.green, 1)
        local over, selected, down = false, false, false
        local function redraw()
            local enabled = control.Active
            animate(control, 0.12, {BackgroundColor3 = enabled and ((over or selected) and hover() or resting()) or colors.panel})
            animate(focus, 0.12, {Transparency = enabled and (selected and 0 or (over and 0.35 or 0.8)) or 1,
                Color = selected and colors.green or colors.edge})
            animate(scale, down and 0.07 or 0.24, {Scale = enabled and down and 0.975 or 1}, not down)
        end
        control.Active = true
        link(control.MouseEnter, function() over = true redraw() end)
        link(control.MouseLeave, function() over = false down = false redraw() end)
        link(control.SelectionGained, function() selected = true redraw() end)
        link(control.SelectionLost, function() selected = false down = false redraw() end)
        link(control.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
                or input.KeyCode == Enum.KeyCode.ButtonA then down = true redraw() end
        end)
        link(Input.InputEnded, function(input)
            if down and (input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
                or input.KeyCode == Enum.KeyCode.ButtonA) then down = false redraw() end
        end)
        link(control:GetPropertyChangedSignal('Active'), redraw)
        return redraw
    end

    local frame = make('CanvasGroup', gui, {Name = 'PhantomStudio',
        Size = UDim2.fromOffset(760, 590), Position = UDim2.fromOffset(20, 20),
        BackgroundColor3 = colors.panel, BackgroundTransparency = state.uiGlass,
        BorderSizePixel = 0, ZIndex = 10, Active = true})
    round(frame, 20)
    local rim = stroke(frame, colors.text, 0.08)
    rim.Thickness = 1.5
    gradient(rim, -25)
    local innerGlow = make('Frame',frame,{Name = 'GlassRimGlow',BackgroundTransparency = 1,
        Size = UDim2.new(1,-6,1,-6),Position = UDim2.fromOffset(3,3)})
    round(innerGlow,18)
    local glowStroke = stroke(innerGlow,colors.text,0.91)
    glowStroke.Thickness = 5
    gradient(glowStroke,-25)
    local sheen = make('Frame', frame, {Name = 'GlassSheen', Size = UDim2.fromScale(1,1),
        BackgroundColor3 = colors.text, BackgroundTransparency = 0.96, BorderSizePixel = 0})
    local sheenGradient = gradient(sheen, 35)
    sheenGradient.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,1)})
    local sidebar = make('Frame', frame, {Name = 'Navigation', BackgroundColor3 = colors.sidebar,
        BackgroundTransparency = 0.3, ClipsDescendants = true,
        BorderSizePixel = 0, Size = UDim2.new(0, 180, 1, 0)})
    for i, width in ipairs({80,40,16,3}) do
        local beam = make('Frame', sidebar, {Name = 'NovaLight', AnchorPoint = Vector2.new(0.5,0.5),
            Position = UDim2.fromScale(0.46,0.70), Size = UDim2.new(0,width,1.1,0), Rotation = 24,
            BorderSizePixel = 0, BackgroundColor3 = Color3.new(1,1,1), BackgroundTransparency = i == 4 and 0.25 or 0.97-i*0.01})
        local beamGradient = gradient(beam, -90)
        beamGradient.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,1),
            NumberSequenceKeypoint.new(0.25,0.1),NumberSequenceKeypoint.new(0.75,0.1),NumberSequenceKeypoint.new(1,1)})
    end
    local brand = novaMark(sidebar, UDim2.fromOffset(16, 21), 42)
    label(sidebar, 'NOVA', 23, colors.text, UDim2.fromOffset(66, 22), UDim2.fromOffset(110, 28), true)
    label(sidebar, 'S C R I P T   H U B', 9, colors.muted, UDim2.fromOffset(67, 51), UDim2.fromOffset(108, 14))
    local nav = make('ScrollingFrame', sidebar, {Name = 'Sections', BackgroundTransparency = 1,
        BorderSizePixel = 0, Position = UDim2.fromOffset(10, 96), Size = UDim2.new(1, -20, 1, -196),
        ScrollBarThickness = 0, CanvasSize = UDim2.fromOffset(0, 280), ScrollingDirection = Enum.ScrollingDirection.Y})
    local footer = make('Frame', sidebar, {BackgroundColor3 = colors.card, BorderSizePixel = 0,
        Position = UDim2.new(0, 14, 1, -83), Size = UDim2.new(1, -28, 0, 65)})
    round(footer, 12)
    footer.BackgroundTransparency = 0.2
    stroke(footer, colors.violet, 0.65)
    label(footer, 'NOVA SCRIPT HUB', 11, colors.text, UDim2.fromOffset(12, 10), UDim2.new(1, -24, 0, 18), true)
    local hubHint = label(footer, 'INSERT  /  abrir e ocultar', 9, colors.muted, UDim2.fromOffset(12, 34), UDim2.new(1, -20, 0, 16))

    local top = label(frame, 'NOVA SCRIPT HUB', 16, colors.green,
        UDim2.fromOffset(206, 22), UDim2.new(1, -300, 0, 22), true)
    top.Active = true
    local headerLine = make('Frame', frame, {Name = 'HeaderLight', Position = UDim2.fromOffset(16, 78),
        Size = UDim2.new(1,-32,0,1), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1,1,1)})
    gradient(headerLine, 0)
    local pageTitle = label(frame, 'Movement', 32, colors.text,
        UDim2.fromOffset(252, 97), UDim2.new(1, -278, 0, 34), true)
    pageTitle.TextSize = 26
    local headingIcon = icon(frame, 'Movement', colors.green, UDim2.fromOffset(208, 103))
    local pageSubtitle = label(frame, '', 12, colors.muted,
        UDim2.fromOffset(207, 137), UDim2.new(1, -233, 0, 22))
    pageSubtitle.TextSize = 10
    local divider = make('Frame', frame, {BackgroundColor3 = colors.edge, BackgroundTransparency = 0.65,
        BorderSizePixel = 0, Position = UDim2.fromOffset(206, 165), Size = UDim2.new(1, -232, 0, 1)})
    local page = make('CanvasGroup', frame, {Name = 'PageContent', BackgroundTransparency = 1,
        Position = UDim2.fromOffset(202, 176), Size = UDim2.new(1, -222, 1, -194)})
    local scroll = make('ScrollingFrame', page, {BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.green, ScrollBarImageTransparency = 0.35,
        ScrollingDirection = Enum.ScrollingDirection.Y})
    make('UIPadding', scroll, {PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 8), PaddingRight = UDim.new(0, 10)})
    make('UIListLayout', scroll, {Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder})

    local toast = make('Frame', gui, {Name = 'StatusToast', Visible = false, ZIndex = 30,
        BackgroundColor3 = colors.card, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.new(0, 300, 0, 46)})
    round(toast, 13) stroke(toast, colors.green, 0.6)
    local toastText = label(toast, '', 12, colors.text, UDim2.fromOffset(16, 0), UDim2.new(1, -32, 1, 0))
    local toastGeneration = 0
    local function showToast(message)
        if not state.live then return end
        toastGeneration = toastGeneration + 1
        local generation = toastGeneration
        toastText.Text = message
        toast.Visible = true
        toast.Position = UDim2.new(0.5, 0, 1, reducedMotion and -24 or -14)
        animate(toast, 0.2, {Position = UDim2.new(0.5, 0, 1, -24)})
        task.delay(2.5, function()
            if state.live and toastGeneration == generation then toast.Visible = false end
        end)
    end
    local panelPosition = frame.Position
    local function refreshKeybinds()
        for _, refresh in pairs(keybindWidgets) do refresh() end
        hubHint.Text = (mouseBindings[state.hubKey] or state.hubKey) .. ' / abrir e ocultar'
    end
    local function cancelKeyCapture()
        capturingAimKey,captureField = false,nil
        refreshKeybinds()
    end
    local function releaseHeldAim()
        if not heldAimInput then return end
        heldAimInput = nil
        state.aim = false
        state.aimLockedPlayer,state.aimLockedPart = nil,nil
        for _,refresh in ipairs(state.uiRefresh) do refresh() end
    end
    local function beginKeyCapture(field)
        releaseHeldAim()
        capturingAimKey,captureField = true,field
        refreshKeybinds()
        showToast('Tecla ou mouse; Esc cancela; Backspace limpa')
    end
    local panelOpen, panelGeneration = true, 0
    local menuBlur
    pcall(function()
        menuBlur = make('BlurEffect', workspace.CurrentCamera or Lighting,
            {Name = 'PH11_NovaMenuBlur', Size = 0, Enabled = false})
    end)
    local function validSetting(value, fallback, low, high)
        if type(value) ~= 'number' or value ~= value or value == math.huge or value == -math.huge then return fallback end
        return math.clamp(value,low,high)
    end
    local function applyAppearance()
        state.uiGlass = validSetting(state.uiGlass,0,0,0.6)
        state.uiBlur = validSetting(state.uiBlur,0,0,24)
        frame.BackgroundTransparency = state.uiGlass
        sidebar.BackgroundTransparency = state.uiGlass*0.8
        for _, surface in ipairs(glassSurfaces) do
            surface.BackgroundTransparency = state.uiGlass*0.9
        end
        if menuBlur then
            menuBlur.Enabled = panelOpen and state.uiBlur > 0
            animate(menuBlur,0.2,{Size = panelOpen and state.uiBlur or 0})
        end
    end
    table.insert(state.uiRefresh,applyAppearance)
    local originalDestroy = destroy
    local function cleanupGlass()
        if menuBlur then menuBlur:Destroy() menuBlur = nil end
    end
    destroy = function()
        cleanupGlass()
        originalDestroy()
    end
    state.destroy = destroy
    link(gui.Destroying,cleanupGlass)
    local function setPanelVisible(visible)
        if not visible then
            cancelKeyCapture()
        end
        if not visible and closePlayerPicker then closePlayerPicker() end
        panelOpen = visible
        panelGeneration = panelGeneration + 1
        local generation = panelGeneration
        if visible then
            applyAppearance()
            frame.Visible = true
            frame.GroupTransparency = reducedMotion and 0 or 1
            frame.Position = panelPosition + UDim2.fromOffset(0, reducedMotion and 0 or 12)
            animate(frame, 0.22, {GroupTransparency = 0, Position = panelPosition})
        else
            if menuBlur then animate(menuBlur,0.15,{Size = 0}) end
            animate(frame, 0.15, {GroupTransparency = 1, Position = panelPosition + UDim2.fromOffset(0, 8)})
            task.delay(reducedMotion and 0 or 0.15, function()
                if state.live and generation == panelGeneration then
                    frame.Visible = false
                    if menuBlur then menuBlur.Enabled = false end
                end
            end)
        end
    end
    toggleActions.hub = function() setPanelVisible(not panelOpen) end
    local function topButton(kind, offset, callback)
        local control = make('TextButton', frame, {Name = kind, Text = '', BorderSizePixel = 0,
            Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, offset, 0, 22),
            BackgroundColor3 = colors.card})
        round(control, 10)
        icon(control, kind, colors.muted, UDim2.fromOffset(4, 4))
        interactive(control, function() return colors.card end, function() return colors.controlHover end)
        link(control.Activated, uiAction(callback))
    end
    topButton('Minimize', -90, function() setPanelVisible(false) end)
    topButton('Close', -50, destroy)
    local dragging, dragInput, dragStart, frameStart = false, nil, nil, nil
    local function startDrag(input)
        if capturingAimKey then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragInput, dragStart, frameStart = true, input, input.Position, panelPosition
        end
    end
    link(top.InputBegan, startDrag)
    local function updateLayout(initial)
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(800, 640)
        local width, height = math.min(800, math.max(260, viewport.X - 32)), math.min(650, math.max(280, viewport.Y - 32))
        local compact = width < 610
        local sideWidth = compact and 70 or 180
        frame.Size = UDim2.fromOffset(width, height)
        sidebar.Size = UDim2.new(0, sideWidth, 1, 0)
        brand.Position = UDim2.fromOffset(compact and 13 or 16, 21)
        for _, object in ipairs(sidebar:GetChildren()) do
            if object:IsA('TextLabel') then object.Visible = not compact end
        end
        footer.Visible = not compact
        nav.Size = UDim2.new(1, -20, 1, compact and -110 or -196)
        top.Position = UDim2.fromOffset(sideWidth + 26, 22)
        top.Size = UDim2.new(1, -(sideWidth + 130), 0, 42)
        pageTitle.Position = UDim2.fromOffset(sideWidth + 66, 97)
        pageTitle.Size = UDim2.new(1, -(sideWidth + 90), 0, 34)
        headingIcon.Position = UDim2.fromOffset(sideWidth+28,103)
        pageSubtitle.Position = UDim2.fromOffset(sideWidth + 27, 137)
        pageSubtitle.Size = UDim2.new(1, -(sideWidth + 50), 0, 22)
        divider.Position = UDim2.fromOffset(sideWidth + 26, 165)
        divider.Size = UDim2.new(1, -(sideWidth + 50), 0, 1)
        page.Position = UDim2.fromOffset(sideWidth + 22, 176)
        page.Size = UDim2.new(1, -(sideWidth + 42), 1, -194)
        for _, item in ipairs(nav:GetChildren()) do
            if item:IsA('TextButton') then
                for _, child in ipairs(item:GetChildren()) do
                    if child:IsA('TextLabel') then child.Visible = not compact end
                end
            end
        end
        if initial then
            panelPosition = UDim2.fromOffset(math.floor((viewport.X - width) / 2), math.floor((viewport.Y - height) / 2))
        else
            panelPosition = UDim2.fromOffset(math.clamp(panelPosition.X.Offset, 0, math.max(0, viewport.X - width)),
                math.clamp(panelPosition.Y.Offset, 0, math.max(0, viewport.Y - height)))
        end
        frame.Position = panelPosition
    end
    link(Input.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput) then
            local delta = input.Position - dragStart
            panelPosition = frameStart + UDim2.fromOffset(delta.X, delta.Y)
            updateLayout(false)
        end
    end)
    link(Input.InputEnded, function(input)
        if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    local viewportConnection
    local function watchViewport()
        if viewportConnection then viewportConnection:Disconnect() end
        local camera = workspace.CurrentCamera
        if menuBlur then menuBlur.Parent = camera or Lighting end
        if camera then
            viewportConnection = camera:GetPropertyChangedSignal('ViewportSize'):Connect(function() updateLayout(false) end)
            table.insert(state.connections, viewportConnection)
        end
        updateLayout(false)
    end
    link(workspace:GetPropertyChangedSignal('CurrentCamera'), watchViewport)

    local category, activeCategory = 'Movement', 'Movement'
    local categoryItems, sideButtons, sideIcons, sideLabels, sideRedraw, sideGlass = {}, {}, {}, {}, {}, {}
    local layoutOrder = 0
    local pageInfo = {
        Movement = {'Movement', 'Movimento, velocidade e controle do personagem.'},
        Visual = {'Visual', 'Mundo, camera e informacoes na tela.'},
        Aim = {'Aim', 'Ativacao e campo de visao da mira.'},
        Teleport = {'Teleport', 'Deslocamento e selecao de jogadores.'},
        Misc = {'Misc', 'Utilidades e configuracoes do workspace.'}
    }
    local function register(item)
        layoutOrder = layoutOrder + 1
        item.LayoutOrder = layoutOrder
        categoryItems[category] = categoryItems[category] or {}
        table.insert(categoryItems[category], item)
        return item
    end
    local function selectCategory(name)
        cancelKeyCapture()
        if closePlayerPicker then closePlayerPicker() end
        activeCategory = name
        for group, items in pairs(categoryItems) do
            for _, item in ipairs(items) do item.Visible = group == name end
        end
        for group, control in pairs(sideButtons) do
            sideRedraw[group]()
            sideGlass[group].Visible = group == name
            sideLabels[group].TextColor3 = group == name and colors.ink or colors.muted
            tintIcon(sideIcons[group], group == name and colors.ink or colors.muted)
        end
        pageTitle.Text = pageInfo[name][1]
        pageSubtitle.Text = pageInfo[name][2]
        headingIcon:Destroy()
        headingIcon = icon(frame,name,colors.green,UDim2.fromOffset(sidebar.Size.X.Offset+28,103))
        scroll.CanvasPosition = Vector2.new(0, 0)
        page.GroupTransparency = reducedMotion and 0 or 1
        local destination = UDim2.fromOffset(sidebar.Size.X.Offset + 22, 176)
        page.Position = destination + UDim2.fromOffset(reducedMotion and 0 or 12, 0)
        animate(page, 0.22, {GroupTransparency = 0, Position = destination})
    end
    for index, name in ipairs({'Movement', 'Visual', 'Aim', 'Teleport', 'Misc'}) do
        local control = make('TextButton', nav, {Name = name, Text = '', BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 46), Position = UDim2.fromOffset(0, (index - 1) * 56),
            BackgroundColor3 = colors.sidebar})
        round(control, 12)
        control.BackgroundTransparency = state.uiGlass*0.9
        table.insert(glassSurfaces,control)
        local activeGlass = make('Frame',control,{Name = 'ActiveGlass',Size = UDim2.fromScale(1,1),
            BackgroundColor3 = Color3.new(1,1,1),BackgroundTransparency = 0.3,BorderSizePixel = 0,Visible = false})
        round(activeGlass,12)
        gradient(activeGlass,20)
        sideGlass[name] = activeGlass
        sideButtons[name] = control
        sideIcons[name] = icon(control, name, colors.muted, UDim2.fromOffset(13, 11))
        sideLabels[name] = label(control, name, 14, colors.muted, UDim2.fromOffset(48, 0), UDim2.new(1, -54, 1, 0), true)
        sideRedraw[name] = interactive(control,
            function() return activeCategory == name and colors.selected or colors.card end,
            function() return activeCategory == name and colors.selected or colors.cardHover end)
        link(control.Activated, uiAction(function() selectCategory(name) end))
    end
    updateLayout(true)
    watchViewport()

    local function section(text)
        local row = make('Frame', scroll, {Name = 'Section', BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 29)})
        label(row, string.upper(text), 10, colors.muted, UDim2.fromOffset(2, 3), UDim2.new(1, -4, 1, -3), true)
        register(row)
    end
    local function card(height)
        local row = make('Frame', scroll, {BackgroundColor3 = colors.card, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, height), Active = true})
        round(row, 13)
        row.BackgroundTransparency = state.uiGlass*0.9
        table.insert(glassSurfaces,row)
        local edge = stroke(row, colors.edge, 0.65)
        link(row.MouseEnter, function() animate(row, 0.12, {BackgroundColor3 = colors.cardHover}) animate(edge, 0.12, {Transparency = 0.25}) end)
        link(row.MouseLeave, function() animate(row, 0.12, {BackgroundColor3 = colors.card}) animate(edge, 0.12, {Transparency = 0.65}) end)
        return register(row)
    end
    local function button(text, callback, glyph)
        local control = make('TextButton', scroll, {Name = 'Action', Text = text, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = colors.card,
            TextColor3 = colors.text, Font = Enum.Font.GothamMedium, TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
        make('UIPadding', control, {PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, glyph and 44 or 16)})
        round(control, 13)
        control.BackgroundTransparency = state.uiGlass*0.9
        table.insert(glassSurfaces,control)
        local visual = glyph and icon(control, glyph, colors.green, UDim2.new(1, 10, 0.5, -12)) or nil
        -- UIPadding changes the children's available area; arrow sits in the reserved right gutter.
        interactive(control, function() return colors.card end, function() return colors.controlHover end)
        link(control.MouseButton1Click, uiAction(callback))
        register(control)
        return control,visual
    end
    local function toggle(text, field, apply, trafficColors)
        local row = card(56)
        local caption = label(row, text, 15, colors.text, UDim2.fromOffset(16, 5), UDim2.new(1, -150, 0, 26))
        caption.TextWrapped = true
        local status = label(row, '', 10, colors.muted, UDim2.fromOffset(16, 31), UDim2.new(1, -150, 0, 16))
        local keyButton = make('TextButton',row,{Name = 'Keybind_' .. field,Text = '',BorderSizePixel = 0,
            Size = UDim2.fromOffset(40,40),Position = UDim2.new(1,-116,0.5,-20),BackgroundColor3 = colors.control})
        round(keyButton,9)
        local keyIcon = icon(keyButton,'Keyboard',colors.muted,UDim2.fromOffset(8,-1))
        local keyText = label(keyButton,'',9,colors.text,UDim2.fromOffset(3,24),UDim2.new(1,-6,0,13),true)
        keyText.TextXAlignment = Enum.TextXAlignment.Center
        interactive(keyButton,function() return colors.control end,function() return colors.controlHover end)
        keybindWidgets[field] = function()
            local name = state[field .. 'Key']
            local short = name == 'MouseButton1' and 'M1' or name == 'MouseButton2' and 'M2' or name == 'MouseButton3' and 'M3' or name
            keyText.Text = capturingAimKey and captureField == field and '...' or name ~= '' and short or '--'
            local tint = name ~= '' and Color3.fromRGB(67,211,121) or colors.muted
            tintIcon(keyIcon,tint)
            keyText.TextColor3 = tint
        end
        link(keyButton.Activated,uiAction(function()
            if capturingAimKey and captureField == field then cancelKeyCapture() else beginKeyCapture(field) end
        end))
        local control = make('TextButton', row, {Text = '', Size = UDim2.fromOffset(50, 28),
            Position = UDim2.new(1, -66, 0.5, -14), BackgroundColor3 = colors.control, BorderSizePixel = 0})
        round(control, 14)
        local trackGradient = gradient(control,0)
        local thumb = make('Frame', control, {Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(4, 4),
            BackgroundColor3 = colors.text, BorderSizePixel = 0})
        round(thumb, 10)
        local onColor = trafficColors and Color3.fromRGB(67,211,121) or colors.green
        local offColor = trafficColors and Color3.fromRGB(235,78,96) or colors.control
        local redraw = interactive(control,
            function() return state[field] and onColor or offColor end,
            function() return trafficColors and (state[field] and onColor or offColor)
                or (state[field] and colors.greenHover or colors.controlHover) end)
        local function update()
            keybindWidgets[field]()
            redraw()
            trackGradient.Enabled = state[field] and not trafficColors
            status.Text = state[field] and 'ATIVADO' or 'DESATIVADO'
            status.TextColor3 = state[field] and onColor or (trafficColors and offColor or colors.muted)
            animate(thumb, 0.18, {Position = state[field] and UDim2.fromOffset(26, 4) or UDim2.fromOffset(4, 4),
                BackgroundColor3 = colors.text})
        end
        toggleActions[field] = function()
            state[field] = not state[field]
            if apply then apply() end
            update()
        end
        link(control.Activated,uiAction(toggleActions[field]))
        table.insert(state.uiRefresh, update)
        update()
    end
    local function numeric(text, field, low, high, apply, step)
        step = step or 1
        local row = card(58)
        local caption = label(row, text, 15, colors.text, UDim2.fromOffset(16, 12), UDim2.new(1, -116, 0, 24))
        caption.TextWrapped = true
        local value = make('TextBox', row, {Size = UDim2.fromOffset(72, 30),
            Position = UDim2.new(1, -88, 0, 10), BackgroundColor3 = colors.panel, BorderSizePixel = 0,
            TextColor3 = colors.green, TextSize = 16, Font = Enum.Font.GothamBold, ClearTextOnFocus = false})
        round(value, 9)
        local focus = stroke(value, colors.green, 1)
        link(value.Focused, function() animate(focus, 0.12, {Transparency = 0}) end)
        local hit = make('TextButton', row, {Text = '', AutoButtonColor = false,
            BackgroundTransparency = 1, Size = UDim2.new(1, -40, 0, 30), Position = UDim2.fromOffset(20, 48)})
        local rail = make('Frame', hit, {Size = UDim2.new(1, 0, 0, 4), Position = UDim2.fromOffset(0, 13),
            BorderSizePixel = 0, BackgroundColor3 = colors.control})
        round(rail, 2)
        local fill = make('Frame', rail, {BackgroundColor3 = colors.green, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1)})
        round(fill, 2)
        gradient(fill,0)
        local knob = make('Frame', rail, {Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
            BorderSizePixel = 0, BackgroundColor3 = colors.text})
        round(knob, 7)
        local function layoutNumeric()
            local width = row.AbsoluteSize.X
            if width == 0 then width = frame.Size.X.Offset-sidebar.Size.X.Offset-56 end
            local stacked = width < 480
            row.Size = UDim2.new(1,0,0,stacked and 88 or 58)
            caption.Position = UDim2.fromOffset(16,stacked and 8 or 0)
            caption.Size = stacked and UDim2.new(1,-116,0,30) or UDim2.new(0.38,-24,1,0)
            value.Position = UDim2.new(1,-88,0,stacked and 10 or 14)
            hit.Position = stacked and UDim2.fromOffset(20,48) or UDim2.new(0.38,0,0,14)
            hit.Size = stacked and UDim2.new(1,-40,0,30) or UDim2.new(0.62,-108,0,30)
        end
        link(row:GetPropertyChangedSignal('AbsoluteSize'),layoutNumeric)
        layoutNumeric()
        local knobEdge = stroke(knob, colors.green, 1)
        link(hit.SelectionGained, function() animate(knobEdge, 0.1, {Transparency = 0}) end)
        link(hit.SelectionLost, function() animate(knobEdge, 0.1, {Transparency = 1}) end)
        local draggingSlider, pointer = false, nil
        local function update()
            local ratio = math.clamp((state[field] - low) / (high - low), 0, 1)
            local fillSize, knobPosition = UDim2.fromScale(ratio, 1), UDim2.fromScale(ratio, 0.5)
            if draggingSlider then fill.Size = fillSize knob.Position = knobPosition
            else animate(fill, 0.12, {Size = fillSize}) animate(knob, 0.12, {Position = knobPosition}) end
            local decimals = step < 0.01 and 3 or (step < 1 and 2 or 0)
            value.Text = decimals > 0 and string.format('%.' .. decimals .. 'f', state[field]) or tostring(state[field])
        end
        local function setValue(raw)
            local n = tonumber(raw)
            if n and n == n and n ~= math.huge and n ~= -math.huge then
                state[field] = math.floor(math.clamp(n, low, high) / step + 0.5) * step
                if apply then apply() end
            end
            update()
        end
        local function fromPointer(x)
            if rail.AbsoluteSize.X > 0 then
                setValue(low + math.clamp((x - rail.AbsolutePosition.X) / rail.AbsoluteSize.X, 0, 1) * (high - low))
            end
        end
        link(hit.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                draggingSlider, pointer = true, input
                fromPointer(input.Position.X)
            elseif input.KeyCode == Enum.KeyCode.Left or input.KeyCode == Enum.KeyCode.DPadLeft then setValue(state[field] - step)
            elseif input.KeyCode == Enum.KeyCode.Right or input.KeyCode == Enum.KeyCode.DPadRight then setValue(state[field] + step) end
        end)
        link(Input.InputChanged, function(input)
            if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input == pointer) then fromPointer(input.Position.X) end
        end)
        link(Input.InputEnded, function(input)
            if input == pointer or input.UserInputType == Enum.UserInputType.MouseButton1 then draggingSlider = false end
        end)
        link(value.FocusLost, function() animate(focus, 0.12, {Transparency = 1}) setValue(value.Text) end)
        table.insert(state.uiRefresh, update)
        update()
    end
    local function applyEspColors()
        local outline,box = espColor(state.espOutlineColor,'FFFFFF'),espColor(state.espBoxColor,'00CAFF')
        for _,record in pairs(state.espObjects) do
            if record.highlight then record.highlight.OutlineColor = outline end
            if record.boxStroke then record.boxStroke.Color = box end
            if record.tracer then record.tracer.BackgroundColor3 = box end
        end
    end
    table.insert(state.uiRefresh,applyEspColors)
    local function colorSetting(text,field,fallback)
        local row = card(86)
        label(row,text,15,colors.text,UDim2.fromOffset(16,5),UDim2.new(1,-150,0,30))
        local preview = make('Frame',row,{Name = 'ColorPreview',Size = UDim2.fromOffset(24,24),
            Position = UDim2.new(1,-134,0,9),BorderSizePixel = 0})
        round(preview,7)
        local entry = make('TextBox',row,{Name = 'Hex_' .. field,Size = UDim2.fromOffset(92,28),
            Position = UDim2.new(1,-102,0,7),BorderSizePixel = 0,BackgroundColor3 = colors.panel,
            Font = Enum.Font.GothamBold,TextSize = 14,TextColor3 = colors.text,ClearTextOnFocus = false})
        round(entry,8)
        local function refresh()
            state[field] = normalizedHex(state[field],fallback)
            entry.Text = '#' .. state[field]
            preview.BackgroundColor3 = espColor(state[field],fallback)
        end
        local function setColor(value)
            local normalized = normalizedHex(value,nil)
            if normalized then state[field] = normalized applyEspColors()
            else showToast('Use uma cor hexadecimal: #RRGGBB') end
            refresh()
        end
        link(entry.FocusLost,function() setColor(entry.Text) end)
        for index,hex in ipairs({'FFFFFF','00CAFF','43D379','EB4E60','9B44FF','FDC35B','4A90FF'}) do
            local swatch = make('TextButton',row,{Name = 'Swatch_' .. hex,Text = '',BorderSizePixel = 0,
                BackgroundColor3 = espColor(hex,fallback),Position = UDim2.new((index-1)/7,8,0,47),
                Size = UDim2.new(1/7,-12,0,26),AutoButtonColor = false})
            round(swatch,7)
            stroke(swatch,colors.text,0.75)
            link(swatch.Activated,uiAction(function() setColor(hex) end))
        end
        table.insert(state.uiRefresh,refresh)
        refresh()
    end
    -- Appearance controls share the original config serializer and refresh path.
    category = 'Misc'
    section('Aparencia / NOVA Glass')
    numeric('Transparencia do vidro', 'uiGlass', 0, 0.6, applyAppearance, 0.01)
    numeric('Blur do fundo (px)', 'uiBlur', 0, 24, applyAppearance)
    category = 'Movement'
    applyAppearance()

    local crosshairRoot = Instance.new('Frame')
    crosshairRoot.Name = 'Crosshair'
    crosshairRoot.Size = UDim2.fromOffset(100, 100)
    crosshairRoot.AnchorPoint = Vector2.new(0.5, 0.5)
    crosshairRoot.Position = UDim2.fromScale(0.5, 0.5)
    crosshairRoot.BackgroundTransparency = 1
    crosshairRoot.Visible = false
    crosshairRoot.Parent = gui
    local crosshairLines = {}
    for i = 1, 4 do
        local line = Instance.new('Frame')
        line.Name = 'Line' .. i
        line.BackgroundColor3 = Color3.fromRGB(240, 240, 244)
        line.BorderSizePixel = 0
        line.ZIndex = 2
        line.Parent = crosshairRoot
        crosshairLines[i] = line
    end
    local crosshairCircle = make('Frame',crosshairRoot,{Name = 'Circle',BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5,0.5),Position = UDim2.fromScale(0.5,0.5),ZIndex = 2})
    round(crosshairCircle,100)
    local crosshairCircleStroke = stroke(crosshairCircle,Color3.fromRGB(240,240,244),0)
    local crosshairDot = make('Frame',crosshairRoot,{Name = 'Dot',BorderSizePixel = 0,
        BackgroundColor3 = Color3.fromRGB(240,240,244),AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.fromScale(0.5,0.5),ZIndex = 2})
    round(crosshairDot,100)
    local function updateCrosshair()
        crosshairRoot.Visible = state.crosshair
        local size = math.clamp(state.crosshairSize, 2, 30)
        local gap = math.clamp(state.crosshairGap, 0, 25)
        local thick = math.clamp(state.crosshairThickness, 1, 8)
        for _, line in ipairs(crosshairLines) do line.Visible = state.crosshairStyle == 'Cross' end
        crosshairCircle.Visible = state.crosshairStyle == 'Circle' or state.crosshairStyle == 'CircleDot'
        crosshairCircle.Size = UDim2.fromOffset(size*2,size*2)
        crosshairCircleStroke.Thickness = thick
        crosshairDot.Visible = state.crosshairStyle == 'Dot' or state.crosshairStyle == 'CircleDot'
        local dotSize = state.crosshairStyle == 'Dot' and size or math.max(2,thick)
        crosshairDot.Size = UDim2.fromOffset(dotSize,dotSize)
        crosshairLines[1].Size = UDim2.fromOffset(thick, size)
        crosshairLines[1].Position = UDim2.new(0.5, -thick / 2, 0.5, -gap - size)
        crosshairLines[2].Size = UDim2.fromOffset(thick, size)
        crosshairLines[2].Position = UDim2.new(0.5, -thick / 2, 0.5, gap)
        crosshairLines[3].Size = UDim2.fromOffset(size, thick)
        crosshairLines[3].Position = UDim2.new(0.5, -gap - size, 0.5, -thick / 2)
        crosshairLines[4].Size = UDim2.fromOffset(size, thick)
        crosshairLines[4].Position = UDim2.new(0.5, gap, 0.5, -thick / 2)
    end
    table.insert(state.uiRefresh, updateCrosshair)
    updateCrosshair()
    section('Movimento')
    toggle('Fly', 'fly', stopFly)
    numeric('Velocidade do Fly', 'flySpeed', 10, 300)
    toggle('Noclip', 'noclip', function()
        if not state.noclip then restoreCollision() end
        showToast(state.noclip and 'Noclip ativado' or 'Noclip desativado')
    end)
    toggle('Speed', 'speed', applyHumanoid)
    numeric('WalkSpeed', 'walkSpeed', 16, 300, applyHumanoid)
    toggle('Jump Power', 'jump', applyHumanoid)
    numeric('Forca do salto', 'jumpPower', 10, 200, applyHumanoid)
    toggle('Infinite Jump', 'infiniteJump')
    category = 'Visual'
    section('Mundo e camera')
    toggle('Fullbright', 'light', applyLight)
    toggle('No Fog', 'noFog', applyLight)
    toggle('Low Graphics', 'lowGraphics', applyLowGraphics)
    toggle('FOV personalizado', 'fov', applyFov)
    numeric('Campo de visao', 'fovValue', 40, 120, applyFov)
    button('Reset Camera FOV', function()
        state.fov = false
        applyFov()
        for _, refresh in ipairs(state.uiRefresh) do refresh() end
    end)
    section('Jogadores')
    toggle('ESP de jogadores', 'esp')
    toggle('Ignorar colegas de equipe', 'espTeam')
    numeric('Distancia maxima', 'espDistance', 50, 5000)
    numeric('Transparencia', 'espOpacity', 0, 1, nil, 0.05)
    toggle('Contorno ESP', 'espOutline')
    colorSetting('Cor do contorno','espOutlineColor','FFFFFF')
    toggle('Preenchimento ESP', 'espFill')
    toggle('Box ESP', 'espBox')
    do
        local row = card(90)
        label(row,'Tamanho da box',15,colors.text,UDim2.fromOffset(16,6),UDim2.new(1,-32,0,26))
        local refreshers = {}
        for index,mode in ipairs({{'Adaptive','Perspectiva'},{'Fixed','Fixo em pixels'}}) do
            local option = make('TextButton',row,{Name = 'BoxSizing_' .. mode[1],Text = mode[2],TextSize = 13,
                Font = Enum.Font.GothamBold,TextColor3 = colors.text,BackgroundColor3 = colors.control,BorderSizePixel = 0,
                Position = UDim2.new((index-1)/2,12,0,42),Size = UDim2.new(0.5,-18,0,34)})
            round(option,9)
            local refresh = interactive(option,function() return state.espBoxSizing == mode[1] and colors.selected or colors.control end,
                function() return colors.controlHover end)
            table.insert(refreshers,refresh)
            link(option.Activated,uiAction(function()
                state.espBoxSizing = mode[1]
                for _,update in ipairs(refreshers) do update() end
            end))
        end
        table.insert(state.uiRefresh,function() for _,update in ipairs(refreshers) do update() end end)
        for _,update in ipairs(refreshers) do update() end
    end
    colorSetting('Cor da box e linhas','espBoxColor','00CAFF')
    toggle('Barra de vida ESP', 'espHealthBar')
    toggle('Linhas para jogadores', 'espTracers')
    toggle('Nome no ESP', 'espName')
    toggle('Vida no ESP', 'espHealth')
    toggle('Distancia no ESP', 'espRange')
    section('Crosshair')
    toggle('Mostrar crosshair', 'crosshair', updateCrosshair)
    local crosshairPresetRow = card(130)
    label(crosshairPresetRow,'Predefinicoes de mira',15,colors.text,UDim2.fromOffset(16,6),UDim2.new(1,-32,0,26))
    local crosshairPresets = {
        {'Cross','Cruz',12,4,2},{'Dot','Ponto',3,0,3},
        {'Circle','Circulo',12,0,2},{'CircleDot','Circulo + ponto',12,0,2}
    }
    local presetRefresh = {}
    for index,preset in ipairs(crosshairPresets) do
        local choice = make('TextButton',crosshairPresetRow,{Name = 'CrosshairPreset_' .. preset[1],Text = preset[2],
            TextSize = 13,Font = Enum.Font.GothamBold,TextColor3 = colors.text,BorderSizePixel = 0,
            BackgroundColor3 = colors.control,Position = UDim2.new((index-1)%2/2,12,0,40+math.floor((index-1)/2)*42),
            Size = UDim2.new(0.5,-18,0,34)})
        round(choice,9)
        local redraw = interactive(choice,function() return state.crosshairStyle == preset[1] and colors.selected or colors.control end,
            function() return colors.controlHover end)
        table.insert(presetRefresh,redraw)
        link(choice.Activated,uiAction(function()
            state.crosshairStyle,state.crosshairSize,state.crosshairGap,state.crosshairThickness = preset[1],preset[3],preset[4],preset[5]
            for _,refresh in ipairs(state.uiRefresh) do refresh() end
        end))
    end
    table.insert(state.uiRefresh,function() for _,refresh in ipairs(presetRefresh) do refresh() end end)
    for _,refresh in ipairs(presetRefresh) do refresh() end
    numeric('Tamanho', 'crosshairSize', 2, 30, updateCrosshair)
    numeric('Espacamento', 'crosshairGap', 0, 25, updateCrosshair)
    numeric('Espessura', 'crosshairThickness', 1, 8, updateCrosshair)
    category = 'Aim'
    section('Mira automatica')
    toggle('Ativar mira', 'aim', function()
        if state.aimActivationMode == 'Hold' and not heldAimInput then
            state.aim = false
            showToast('Hold: mantenha o atalho pressionado')
        end
        if not state.aim then
            state.aimLockedPlayer = nil
            state.aimLockedPart = nil
        end
        showToast(state.aim and 'Mira ativada' or 'Mira desativada')
    end)
    table.insert(state.uiRefresh,function()
        validateAimSettings()
        refreshKeybinds()
    end)
    local activationRow = card(90)
    label(activationRow,'Modo de ativacao',15,colors.text,UDim2.fromOffset(16,6),UDim2.new(1,-32,0,26))
    local modeRefresh = {}
    for index,mode in ipairs({'Toggle','Hold'}) do
        local option = make('TextButton',activationRow,{Name = 'AimMode_' .. mode,Text = mode == 'Toggle' and 'Toggle / alternar' or 'Hold / segurar',
            TextSize = 13,Font = Enum.Font.GothamBold,TextColor3 = colors.text,BorderSizePixel = 0,
            BackgroundColor3 = colors.control,Position = UDim2.new((index-1)/2,12,0,42),Size = UDim2.new(0.5,-18,0,34)})
        round(option,9)
        local redraw = interactive(option,function() return state.aimActivationMode == mode and colors.selected or colors.control end,
            function() return colors.controlHover end)
        table.insert(modeRefresh,redraw)
        link(option.Activated,uiAction(function()
            releaseHeldAim()
            state.aimActivationMode = mode
            if mode == 'Hold' then state.aim = false state.aimLockedPlayer,state.aimLockedPart = nil,nil end
            for _,refresh in ipairs(state.uiRefresh) do refresh() end
        end))
    end
    table.insert(state.uiRefresh,function() for _,refresh in ipairs(modeRefresh) do refresh() end end)
    for _,refresh in ipairs(modeRefresh) do refresh() end
    local bodyRow = card(92)
    label(bodyRow,'Parte do corpo',15,colors.text,UDim2.fromOffset(16,6),UDim2.new(1,-32,0,26))
    local bodyChoices = {}
    for index, choice in ipairs({{'Closest','Proxima'},{'Head','Cabeca'},{'Torso','Torso'}}) do
        local option = make('TextButton',bodyRow,{Text = choice[2],TextSize = 13,Font = Enum.Font.GothamBold,
            TextColor3 = colors.text,BorderSizePixel = 0,BackgroundColor3 = colors.control,
            Position = UDim2.new((index-1)/3,12,0,42),Size = UDim2.new(1/3,-16,0,36)})
        round(option,9)
        local refresh = interactive(option,
            function() return state.aimPart == choice[1] and colors.selected or colors.control end,
            function() return colors.controlHover end)
        table.insert(bodyChoices,refresh)
        link(option.Activated,uiAction(function()
            state.aimPart = choice[1]
            state.aimLockedPlayer,state.aimLockedPart = nil,nil
            for _, update in ipairs(bodyChoices) do update() end
        end))
    end
    table.insert(state.uiRefresh,function() for _, update in ipairs(bodyChoices) do update() end end)
    for _, update in ipairs(bodyChoices) do update() end
    toggle('Verificar visibilidade', 'aimVisibleOnly', function()
        state.aimLockedPlayer,state.aimLockedPart = nil,nil
    end,true)
    local visibilityState
    local function setAimVisibility(status)
        visibilityState = status
    end
    table.insert(state.uiRefresh,function() setAimVisibility(state.aimVisibleOnly and 'idle' or 'off') end)
    numeric('FOV da mira (px)', 'aimFov', 30, 450)
    category = 'Misc'
    section('Atalho do hub')
    local hubBindingButton,hubBindingIcon = button('',function()
        if capturingAimKey and captureField == 'hub' then cancelKeyCapture() else beginKeyCapture('hub') end
    end,'Keyboard')
    keybindWidgets.hub = function()
        tintIcon(hubBindingIcon,Color3.fromRGB(67,211,121))
        hubBindingButton.Text = capturingAimKey and captureField == 'hub' and 'Pressione tecla ou botao do mouse / Esc cancela'
            or 'Abrir/fechar hub: ' .. (mouseBindings[state.hubKey] or state.hubKey)
    end
    table.insert(state.uiRefresh,function() keybindWidgets.hub() hubHint.Text = (mouseBindings[state.hubKey] or state.hubKey) .. ' / abrir e ocultar' end)
    keybindWidgets.hub()
    section('Utilidades')
    toggle('Anti-AFK', 'antiAfk')
    toggle('Click TP [Ctrl+Click]', 'clickTp')
    section('Configuracao')
    button('Salvar config', function() saveConfig() end)
    button('Carregar config', function() loadConfig() end)
    category = 'Teleport'
    section('Movimento e jogadores')
    local selectPlayer,selectPlayerArrow = button('Clique para selecionar', function() end,'Chevron')
    local playerPicker = make('CanvasGroup', scroll, {Name = 'ServerPlayerPicker', Visible = false,
        BackgroundColor3 = colors.sidebar, BackgroundTransparency = 0.1, BorderSizePixel = 0,
        Size = UDim2.new(1,0,0,0), GroupTransparency = 1})
    round(playerPicker,12)
    stroke(playerPicker,colors.violet,0.35)
    register(playerPicker)
    local playerList = make('ScrollingFrame',playerPicker,{Name = 'Players',BackgroundTransparency = 1,
        BorderSizePixel = 0,Size = UDim2.new(1,-12,1,-12),Position = UDim2.fromOffset(6,6),
        CanvasSize = UDim2.fromOffset(0,0),AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,ScrollBarImageColor3 = colors.green,
        ScrollingDirection = Enum.ScrollingDirection.Y})
    make('UIListLayout',playerList,{Padding = UDim.new(0,4),SortOrder = Enum.SortOrder.LayoutOrder})
    local pickerOpen, pickerGeneration = false, 0
    local pickerConnections = {}
    closePlayerPicker = function()
        pickerOpen = false
        pickerGeneration = pickerGeneration+1
        local generation = pickerGeneration
        animate(selectPlayerArrow,0.14,{Rotation = 0})
        animate(playerPicker,0.14,{Size = UDim2.new(1,0,0,0),GroupTransparency = 1})
        task.delay(reducedMotion and 0 or 0.14,function()
            if state.live and generation == pickerGeneration then playerPicker.Visible = false end
        end)
    end
    local function refreshSelected()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player then table.insert(list, p) end
        end
        table.sort(list, function(a, b) return a.Name < b.Name end)
        local found = false
        for _, p in ipairs(list) do
            if p == state.selectedPlayer then found = true break end
        end
        if not found then state.selectedPlayer = nil end
        selectPlayer.Text = state.selectedPlayer and 'Alvo: @' .. state.selectedPlayer.Name or 'Clique para selecionar'
        for _, connection in ipairs(pickerConnections) do connection:Disconnect() end
        pickerConnections = {}
        for _, item in ipairs(playerList:GetChildren()) do
            if item:IsA('GuiObject') then item:Destroy() end
        end
        if #list == 0 then
            label(playerList,'Nenhum outro jogador conectado.',14,colors.muted,
                UDim2.fromOffset(10,0),UDim2.new(1,-20,0,42))
        end
        for index, targetPlayer in ipairs(list) do
            local display = targetPlayer.DisplayName or targetPlayer.Name
            local entry = make('TextButton',playerList,{Name = 'Player_' .. targetPlayer.UserId,
                Text = display .. '  (@' .. targetPlayer.Name .. ')',TextSize = 15,
                Font = Enum.Font.GothamMedium,TextColor3 = colors.text,TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,AutoButtonColor = false,BorderSizePixel = 0,
                BackgroundColor3 = targetPlayer == state.selectedPlayer and colors.selected or colors.card,
                Size = UDim2.new(1,-6,0,42),LayoutOrder = index})
            round(entry,9)
            make('UIPadding',entry,{PaddingLeft = UDim.new(0,12),PaddingRight = UDim.new(0,10)})
            table.insert(pickerConnections,entry.Activated:Connect(uiAction(function()
                if targetPlayer.Parent ~= Players then refreshSelected() return end
                state.selectedPlayer = targetPlayer
                refreshSelected()
                closePlayerPicker()
            end)))
        end
        if pickerOpen then
            animate(playerPicker,0.18,{Size = UDim2.new(1,0,0,math.min(220,math.max(54,#list*46+12))),GroupTransparency = 0})
        end
        return list
    end
    link(selectPlayer.MouseButton1Click, uiAction(function()
        if pickerOpen then closePlayerPicker() return end
        pickerOpen = true
        pickerGeneration = pickerGeneration+1
        playerPicker.Visible = true
        animate(selectPlayerArrow,0.18,{Rotation = 180})
        refreshSelected()
    end))
    link(Input.InputBegan,function(input)
        if input.KeyCode == Enum.KeyCode.Escape and pickerOpen then closePlayerPicker() end
    end)
    button('Teleportar para selecionado', function()
        local p = state.selectedPlayer
        if not p then showToast('Clique para selecionar um jogador primeiro') return end
        local target = p and p.Character and p.Character:FindFirstChild('HumanoidRootPart')
        local r = root()
        if target and r then r.CFrame = target.CFrame * CFrame.new(0, 0, 3) end
    end)
    button('Reset Character', function()
        local h = humanoid()
        if h then h.Health = 0 end
    end)
    button('Rejoin Server', function()
        pcall(function()
            game:GetService('TeleportService'):Teleport(game.PlaceId, player)
        end)
    end)
    button('Fechar script', destroy)
    selectCategory('Movement')
    refreshSelected()
    link(Players.PlayerAdded, refreshSelected)
    link(Players.PlayerRemoving, function(p)
        if state.selectedPlayer == p then state.selectedPlayer = nil end
        local record = state.espObjects[p]
        if record then
            record.highlight:Destroy()
            record.label:Destroy()
            if record.box then record.box:Destroy() end
            if record.healthBar then record.healthBar:Destroy() end
            if record.tracer then record.tracer:Destroy() end
            state.espObjects[p] = nil
        end
        task.defer(refreshSelected)
    end)

    local function mouseOverHub()
        if not frame.Visible then return false end
        local point = Input:GetMouseLocation()
        local position,size = frame.AbsolutePosition,frame.AbsoluteSize
        return point.X >= position.X and point.X <= position.X+size.X
            and point.Y >= position.Y and point.Y <= position.Y+size.Y
    end
    link(Input.InputEnded,function(input)
        if heldAimInput and (input == heldAimInput or inputBindingName(input) == inputBindingName(heldAimInput)) then releaseHeldAim() end
        if input == capturedMouseInput then
            capturedMouseInput = nil
            suppressUiUntil = os.clock()+0.1
        end
    end)
    link(Input.WindowFocusReleased,function()
        releaseHeldAim()
        capturedMouseInput = nil
        suppressUiUntil = 0
        cancelKeyCapture()
    end)
    link(Input.InputBegan, function(input, processed)
        if capturingAimKey then
            local name = inputBindingName(input)
            if not name then return end
            if mouseBindings[name] then capturedMouseInput = input suppressUiUntil = math.huge end
            if name == 'Escape' then
                cancelKeyCapture()
            elseif name == 'Backspace' or name == 'Delete' then
                if captureField == 'hub' then showToast('O hub precisa manter um atalho para reabrir')
                else state[captureField .. 'Key'] = '' cancelKeyCapture() end
            elseif validAimKey(name,captureField) then
                state[captureField .. 'Key'] = name
                cancelKeyCapture()
            else
                showToast('Tecla reservada ou ja usada; escolha outra')
            end
            return
        end
        if Input:GetFocusedTextBox() then return end
        local name = inputBindingName(input)
        if not name then return end
        local mouseInput = mouseBindings[name] ~= nil
        if mouseInput and (processed or mouseOverHub() or os.clock() < suppressUiUntil) then return end
        if name == state.hubKey then
            toggleActions.hub()
        elseif not processed then
            for _, field in ipairs(bindingFields) do
                local assigned = state[field .. 'Key']
                if assigned ~= '' and name == assigned and toggleActions[field] then
                    if field == 'aim' and state.aimActivationMode == 'Hold' then
                        heldAimInput = input
                        if not state.aim then toggleActions.aim() end
                    else toggleActions[field]() end
                    break
                end
            end
        end
    end)
    link(Input.JumpRequest, function()
        if state.infiniteJump then
            local h = humanoid()
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end)
    local mouse = player:GetMouse()
    local aimRing = Instance.new('Frame')
    aimRing.Name = 'AimRing'
    aimRing.AnchorPoint = Vector2.new(0.5, 0.5)
    aimRing.BackgroundTransparency = 1
    aimRing.Visible = false
    aimRing.ZIndex = 3
    aimRing.Parent = gui
    local aimRingCorner = Instance.new('UICorner')
    aimRingCorner.CornerRadius = UDim.new(1, 0)
    aimRingCorner.Parent = aimRing
    local aimStroke = Instance.new('UIStroke')
    aimStroke.Color = Color3.fromRGB(245, 245, 248)
    aimStroke.Thickness = 1
    aimStroke.Parent = aimRing
    state.aimRingGui = aimRing
    local function aimPartAllowed(model, part)
        if not part or not part:IsA('BasePart') or not part:IsDescendantOf(model) then return false end
        if state.aimPart == 'Head' then return part == model:FindFirstChild('Head') end
        if state.aimPart == 'Torso' then
            return part == (model:FindFirstChild('UpperTorso') or model:FindFirstChild('Torso') or model:FindFirstChild('LowerTorso'))
        end
        return true
    end
    local function aimLineOfSight(camera, model, part)
        local direction = part.Position-camera.CFrame.Position
        if direction.Magnitude < 0.001 then return true end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local excluded = {camera}
        if character() then table.insert(excluded,character()) end
        params.FilterDescendantsInstances = excluded
        params.IgnoreWater = false
        local ok, hit = pcall(function() return workspace:Raycast(camera.CFrame.Position,direction,params) end)
        return ok and (not hit or hit.Instance:IsDescendantOf(model))
    end
    RunService:BindToRenderStep(state.aimBind, Enum.RenderPriority.Camera.Value + 1, function(deltaTime)
        if not state.live then return end
        if heldAimInput and (state.aimActivationMode ~= 'Hold' or inputBindingName(heldAimInput) ~= state.aimKey) then releaseHeldAim() end
        if state.aimActivationMode == 'Hold' and not heldAimInput and state.aim then
            state.aim = false
            state.aimLockedPlayer,state.aimLockedPart = nil,nil
            for _,refresh in ipairs(state.uiRefresh) do refresh() end
        end
        local camera = workspace.CurrentCamera
        local cameraAim = Input.MouseBehavior == Enum.MouseBehavior.LockCenter
            or player.CameraMode == Enum.CameraMode.LockFirstPerson
            or Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
        local mouseScreen = Input:GetMouseLocation()
        local mx, my = mouseScreen.X, mouseScreen.Y
        if cameraAim and camera then mx,my = camera.ViewportSize.X/2,camera.ViewportSize.Y/2 end
        aimRing.Size = UDim2.fromOffset(state.aimFov * 2, state.aimFov * 2)
        aimRing.Position = UDim2.fromOffset(mx, my)
        aimRing.Visible = state.aim
        local idleStatus = state.aimVisibleOnly and 'idle' or 'off'
        if not state.aim or capturingAimKey or Input:GetFocusedTextBox() then setAimVisibility(idleStatus) return end
        if frame.Visible then
            local pos, size = frame.AbsolutePosition, frame.AbsoluteSize
            if mx >= pos.X and mx <= pos.X + size.X
                and my >= pos.Y and my <= pos.Y + size.Y then setAimVisibility(idleStatus) return end
        end
        if not camera then setAimVisibility(idleStatus) return end
        -- Both APIs use the viewport origin; subtracting the GUI inset creates a vertical error.
        local vx, vy = mx, my
        local function targetValid(p, part)
            local model = p and p.Character
            local hum = model and model:FindFirstChildOfClass('Humanoid')
            local body = model and model:FindFirstChild('HumanoidRootPart')
            if not model or not hum or hum.Health <= 0 or not body
                or not body:IsA('BasePart') or not aimPartAllowed(model,part) then
                return false
            end
            if p == player or (player.Team and p.Team == player.Team) then return false end
            local mine = root()
            local distance = mine and (mine.Position - body.Position).Magnitude
                or (camera.CFrame.Position - body.Position).Magnitude
            return distance <= 1000
        end
        local bestPlayer, bestPart, bestScore
        if targetValid(state.aimLockedPlayer, state.aimLockedPart) then
            local screen, visible = camera:WorldToViewportPoint(state.aimLockedPart.Position)
            local dx,dy = screen.X-vx,screen.Y-vy
            if visible and screen.Z > 0 and dx*dx+dy*dy <= state.aimFov*state.aimFov
                and (not state.aimVisibleOnly or aimLineOfSight(camera,state.aimLockedPlayer.Character,state.aimLockedPart)) then
                bestPlayer, bestPart = state.aimLockedPlayer, state.aimLockedPart
            end
        end
        local blockedCandidate = false
        if not bestPart then
            state.aimLockedPlayer, state.aimLockedPart = nil, nil
            for _, candidate in ipairs(Players:GetPlayers()) do
                local model = candidate.Character
                if model and candidate ~= player then
                    for _, part in ipairs(model:GetChildren()) do
                        if part:IsA('BasePart') and targetValid(candidate, part) then
                            local screen, visible = camera:WorldToViewportPoint(part.Position)
                            if visible and screen.Z > 0 then
                                local dx, dy = screen.X - vx, screen.Y - vy
                                local score = dx * dx + dy * dy
                                if score <= state.aimFov * state.aimFov
                                    and (not bestScore or score < bestScore) then
                                    if not state.aimVisibleOnly or aimLineOfSight(camera,model,part) then
                                        bestPlayer, bestPart, bestScore = candidate, part, score
                                    else
                                        blockedCandidate = true
                                    end
                                end
                            end
                        end
                    end
                end
            end
            state.aimLockedPlayer, state.aimLockedPart = bestPlayer, bestPart
        end
        local visibility = not state.aimVisibleOnly and 'off'
            or bestPart and 'visible' or blockedCandidate and 'blocked' or 'idle'
        setAimVisibility(visibility)
        aimStroke.Color = visibility == 'visible' and Color3.fromRGB(67,211,121)
            or visibility == 'blocked' and Color3.fromRGB(235,78,96) or colors.text
        if not bestPart then return end
        if cameraAim then
            local direction = bestPart.Position-camera.CFrame.Position
            if direction.Magnitude > 0.001 then
                local up = camera.CFrame.UpVector
                if math.abs(direction.Unit:Dot(up)) > 0.999 then
                    up = math.abs(direction.Unit.Y) < 0.999 and Vector3.new(0,1,0) or Vector3.new(0,0,1)
                end
                camera.CFrame = CFrame.lookAt(camera.CFrame.Position,bestPart.Position,up)
            end
            return
        end
        local screen, visible = camera:WorldToViewportPoint(bestPart.Position)
        if not visible then return end
        local dx, dy = screen.X - vx, screen.Y - vy
        local length = math.sqrt(dx * dx + dy * dy)
        if length < 0.75 then return end
        local dt = type(deltaTime) == 'number' and deltaTime == deltaTime and math.clamp(deltaTime,0,0.05) or 1/60
        local scale = math.min(1-math.exp(-24*dt),7200*dt/length)
        local moveX, moveY = math.round(dx * scale), math.round(dy * scale)
        if dt > 0 and moveX == 0 and moveY == 0 then
            if math.abs(dx) > math.abs(dy) then moveX = dx > 0 and 1 or -1
            else moveY = dy > 0 and 1 or -1 end
        end
        local ok, err = pcall(function()
            if type(mousemoverel) ~= 'function' then error('executor sem mousemoverel') end
            mousemoverel(moveX, moveY)
        end)
        if not ok then
            state.aim = false
            state.aimLockedPlayer, state.aimLockedPart = nil, nil
            warn('[PH11] mira: ' .. tostring(err))
            showToast('Mira indisponivel no executor')
            for _, refresh in ipairs(state.uiRefresh) do refresh() end
        end
    end)
    link(mouse.Button1Down, function()
        if capturingAimKey or os.clock() < suppressUiUntil or mouseOverHub() then return end
        if not state.clickTp then return end
        if not Input:IsKeyDown(Enum.KeyCode.LeftControl) and not Input:IsKeyDown(Enum.KeyCode.RightControl) then return end
        local r = root()
        if r and mouse.Hit then r.CFrame = mouse.Hit + Vector3.new(0, 3, 0) end
    end)
    link(player.Idled, function()
        if not state.antiAfk then return end
        pcall(function()
            local vu = game:GetService('VirtualUser')
            vu:CaptureController()
            vu:ClickButton2(Vector2.new(0, 0))
        end)
    end)
    link(RunService.Stepped, function()
        if not state.noclip then return end
        local c = character()
        if not c then return end
        for _, part in ipairs(c:GetDescendants()) do
            if part:IsA('BasePart') then
                if state.collisions[part] == nil then state.collisions[part] = part.CanCollide end
                part.CanCollide = false
            end
        end
    end)
    link(RunService.Heartbeat, function()
        if not state.fly then return end
        local r = root()
        local h = humanoid()
        local camera = workspace.CurrentCamera
        if not r or not h or not camera then return end
        if not state.velocity or state.velocity.Parent ~= r then
            stopFly()
            state.velocity = Instance.new('BodyVelocity')
            state.velocity.MaxForce = Vector3.new(10000000,10000000,10000000)
            state.velocity.Parent = r
            state.gyro = Instance.new('BodyGyro')
            state.gyro.MaxTorque = Vector3.new(10000000,10000000,10000000)
            state.gyro.Parent = r
            h.AutoRotate = false
        end
        local d = Vector3.new(0,0,0)
        if Input:IsKeyDown(Enum.KeyCode.W) then d = d + camera.CFrame.LookVector end
        if Input:IsKeyDown(Enum.KeyCode.S) then d = d - camera.CFrame.LookVector end
        if Input:IsKeyDown(Enum.KeyCode.A) then d = d - camera.CFrame.RightVector end
        if Input:IsKeyDown(Enum.KeyCode.D) then d = d + camera.CFrame.RightVector end
        if Input:IsKeyDown(Enum.KeyCode.Space) then d = d + Vector3.new(0,1,0) end
        if Input:IsKeyDown(Enum.KeyCode.LeftControl) then d = d - Vector3.new(0,1,0) end
        state.velocity.Velocity = d.Magnitude > 0 and d.Unit * state.flySpeed or Vector3.new(0,0,0)
        state.gyro.CFrame = camera.CFrame
    end)
    -- IgnoreGuiInset is enabled: viewport pixels map directly to this ScreenGui.
    local espBoxWidth, espBoxHeight = 56, 92
    local function measureEspBodyBounds(model,body)
        local names = {Head=true,Torso=true,UpperTorso=true,LowerTorso=true,
            ['Left Arm']=true,['Right Arm']=true,['Left Leg']=true,['Right Leg']=true,
            LeftUpperArm=true,LeftLowerArm=true,LeftHand=true,RightUpperArm=true,RightLowerArm=true,RightHand=true,
            LeftUpperLeg=true,LeftLowerLeg=true,LeftFoot=true,RightUpperLeg=true,RightLowerLeg=true,RightFoot=true}
        local minX,minY,minZ,maxX,maxY,maxZ = math.huge,math.huge,math.huge,-math.huge,-math.huge,-math.huge
        for _,part in ipairs(model:GetChildren()) do
            if names[part.Name] and part:IsA('BasePart') and part.Size and part.CFrame then
                for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
                    local world = part.CFrame:PointToWorldSpace(Vector3.new(part.Size.X*x/2,part.Size.Y*y/2,part.Size.Z*z/2))
                    local point = body.CFrame:PointToObjectSpace(world)
                    minX,minY,minZ = math.min(minX,point.X),math.min(minY,point.Y),math.min(minZ,point.Z)
                    maxX,maxY,maxZ = math.max(maxX,point.X),math.max(maxY,point.Y),math.max(maxZ,point.Z)
                end end end
            end
        end
        if minX == math.huge then return {center=Vector3.new(0,0.5,0),half=Vector3.new(2,3,1)} end
        return {center=Vector3.new((minX+maxX)/2,(minY+maxY)/2,(minZ+maxZ)/2),
            half=Vector3.new((maxX-minX)/2,(maxY-minY)/2,(maxZ-minZ)/2)}
    end
    local function projectEspBox(model, camera, bounds)
        local body = model:FindFirstChild('HumanoidRootPart')
        if not body or not body:IsA('BasePart') then return nil end
        if state.espBoxSizing == 'Adaptive' then
            bounds = bounds or measureEspBodyBounds(model,body)
            local center,half = bounds.center,bounds.half
            local vertices = {}
            for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
                local world = body.CFrame:PointToWorldSpace(Vector3.new(center.X+x*half.X,center.Y+y*half.Y,center.Z+z*half.Z))
                vertices[#vertices+1] = {world=world,screen=camera:WorldToViewportPoint(world)}
            end end end
            local minX,minY,maxX,maxY = math.huge,math.huge,-math.huge,-math.huge
            local near = 0.05
            local function include(point)
                if point.Z >= near*0.999 and point.X == point.X and point.Y == point.Y
                    and math.abs(point.X)<math.huge and math.abs(point.Y)<math.huge then
                    minX,minY,maxX,maxY = math.min(minX,point.X),math.min(minY,point.Y),math.max(maxX,point.X),math.max(maxY,point.Y)
                end
            end
            for _,v in ipairs(vertices) do include(v.screen) end
            for index,v in ipairs(vertices) do
                for _,edge in ipairs({1,2,4}) do
                    if math.floor((index-1)/edge)%2 == 0 then
                        local other = vertices[index+edge]
                        local az,bz = v.screen.Z,other.screen.Z
                        if (az<near) ~= (bz<near) then
                            local clipped = v.world:Lerp(other.world,(near-az)/(bz-az))
                            include(camera:WorldToViewportPoint(clipped))
                        end
                    end
                end
            end
            local viewport = camera.ViewportSize
            if minX == math.huge or maxX<0 or maxY<0 or minX>viewport.X or minY>viewport.Y then return nil end
            minX,minY = math.clamp(minX-1,0,viewport.X),math.clamp(minY-1,0,viewport.Y)
            maxX,maxY = math.clamp(maxX+1,0,viewport.X),math.clamp(maxY+1,0,viewport.Y)
            if maxX-minX<1 or maxY-minY<1 then return nil end
            return minX,minY,maxX-minX,maxY-minY
        end
        local point = camera:WorldToViewportPoint(body.Position)
        if point.Z <= 0.05 or point.X ~= point.X or point.Y ~= point.Y or point.Z ~= point.Z
            or math.abs(point.X) == math.huge or math.abs(point.Y) == math.huge
            or math.abs(point.Z) == math.huge then return nil end
        local minX, minY = point.X-espBoxWidth/2, point.Y-espBoxHeight/2-6
        local viewport = camera.ViewportSize
        if minX+espBoxWidth < 0 or minY+espBoxHeight < 0 or minX > viewport.X or minY > viewport.Y then return nil end
        return minX,minY,espBoxWidth,espBoxHeight
    end
    local function projectEspTracer(camera, mine, target)
        if not mine or not target then return nil end
        local a = camera:WorldToViewportPoint(mine.Position)
        local b = camera:WorldToViewportPoint(target.Position)
        local viewport = camera.ViewportSize
        if viewport.X <= 0 or viewport.Y <= 0 then return nil end
        local function finite(value) return value == value and math.abs(value) < math.huge end
        local margin = math.min(6,viewport.X/4,viewport.Y/4)
        local cx,cy = viewport.X/2,viewport.Y/2
        -- In first person the local root may be behind the camera; use the lower screen edge.
        local ax,ay = cx,viewport.Y-margin
        if finite(a.Z) and a.Z > 0.05 and finite(a.X) and finite(a.Y) then
            ax,ay = math.clamp(a.X,margin,viewport.X-margin),math.clamp(a.Y,margin,viewport.Y-margin)
        end
        if not finite(b.Z) then return nil end
        local bx,by = b.X,b.Y
        local offscreen = b.Z <= 0.05 or not finite(bx) or not finite(by)
            or bx < margin or bx > viewport.X-margin or by < margin or by > viewport.Y-margin
        if offscreen then
            local dx,dy
            if b.Z > 0.05 and finite(bx) and finite(by) then dx,dy = bx-cx,by-cy
            else
                -- A point behind the camera has an inverted perspective projection.
                -- Camera-space direction avoids mirroring the left/right edge indication.
                local localPoint = camera.CFrame:PointToObjectSpace(target.Position)
                dx,dy = localPoint.X,-localPoint.Y
            end
            if not finite(dx) or not finite(dy) then return nil end
            if math.abs(dx)+math.abs(dy) < 0.000001 then dx,dy = 0,1 end
            local tx = math.abs(dx) > 0.000001 and (cx-margin)/math.abs(dx) or math.huge
            local ty = math.abs(dy) > 0.000001 and (cy-margin)/math.abs(dy) or math.huge
            local factor = math.min(tx,ty)
            bx,by = cx+dx*factor,cy+dy*factor
            if (bx-ax)^2+(by-ay)^2 < 64 then
                local length = math.sqrt((cx-bx)^2+(cy-by)^2)
                local inset = math.min(1,12/math.max(length,0.001))
                ax,ay = bx+(cx-bx)*inset,by+(cy-by)*inset
            end
        end
        return ax,ay,bx,by
    end
    link(RunService.RenderStepped,function()
        local camera = workspace.CurrentCamera
        local mine = root()
        for _, record in pairs(state.espObjects) do
            if record.tracer then
                record.tracer.Visible = false
                if state.esp and state.espTracers and camera and record.character.Parent then
                    local target = record.character:FindFirstChild('HumanoidRootPart')
                    local ax,ay,bx,by = projectEspTracer(camera,mine,target)
                    if ax then
                        local dx,dy = bx-ax,by-ay
                        local length = math.sqrt(dx*dx+dy*dy)
                        record.tracer.Visible = length > 0.5
                        -- GuiObject.Rotation pivots around its center, so place the center at the segment midpoint.
                        record.tracer.Position = UDim2.fromOffset((ax+bx)/2,(ay+by)/2)
                        record.tracer.Size = UDim2.fromOffset(length,2)
                        record.tracer.Rotation = math.deg(math.atan2(dy,dx))
                    end
                end
            end
            if record.box then
                local x,y,width,height
                if state.esp and (state.espBox or state.espHealthBar) and camera and record.character.Parent then
                    x,y,width,height = projectEspBox(record.character,camera,record.espBounds)
                end
                record.box.Visible = x ~= nil and state.espBox
                if record.healthBar then record.healthBar.Visible = x ~= nil and state.espHealthBar end
                if x then
                    record.box.Position = UDim2.fromOffset(x,y)
                    record.box.Size = UDim2.fromOffset(width,height)
                    if record.healthBar then
                        record.healthBar.Position = UDim2.fromOffset(x-8,y)
                        record.healthBar.Size = UDim2.fromOffset(4,height)
                        local hum = record.character:FindFirstChildOfClass('Humanoid')
                        local health, maximum = hum and hum.Health or 0, hum and hum.MaxHealth or 0
                        local ratio = maximum > 0 and math.clamp(health/maximum,0,1) or 0
                        if ratio ~= ratio then ratio = 0 end
                        record.healthFill.Size = UDim2.fromScale(1,ratio)
                        record.healthFill.BackgroundColor3 = Color3.fromRGB(235,78,96):Lerp(Color3.fromRGB(67,211,121),ratio)
                    end
                end
            end
        end
    end)
    local espClock = 0
    link(RunService.Heartbeat, function(dt)
        espClock = espClock + dt
        if espClock < 0.2 then return end
        espClock = 0
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player then
                local record = state.espObjects[p]
                local c = p.Character
                local h = c and c:FindFirstChildOfClass('Humanoid')
                local r = c and c:FindFirstChild('HumanoidRootPart')
                local mine = root()
                local distance = mine and r and (mine.Position - r.Position).Magnitude or 0
                local visible = state.esp and c and h and r and h.Health > 0 and distance <= state.espDistance
                if visible and state.espTeam and p.Team == player.Team and p.Team ~= nil then visible = false end
                if visible then
                    if not record or record.character ~= c then
                        if record then
                            if record.highlight then record.highlight:Destroy() end
                            if record.label then record.label:Destroy() end
                            if record.box then record.box:Destroy() end
                            if record.healthBar then record.healthBar:Destroy() end
                            if record.tracer then record.tracer:Destroy() end
                        end
                        local highlight = Instance.new('Highlight')
                        highlight.FillColor = Color3.fromRGB(205, 205, 215)
                        highlight.OutlineColor = espColor(state.espOutlineColor,'FFFFFF')
                        highlight.FillTransparency = state.espOpacity
                        highlight.Adornee = c
                        highlight.Parent = c
                        local label = Instance.new('BillboardGui')
                        label.Size = UDim2.new(0, 180, 0, 30)
                        label.StudsOffset = Vector3.new(0, 3, 0)
                        label.AlwaysOnTop = true
                        label.Adornee = r
                        label.Parent = gui
                        local text = Instance.new('TextLabel')
                        text.Size = UDim2.new(1, 0, 1, 0)
                        text.BackgroundTransparency = 1
                        text.TextColor3 = Color3.new(1, 1, 1)
                        text.TextStrokeTransparency = 0.2
                        text.Font = Enum.Font.GothamBold
                        text.TextSize = 12
                        text.Parent = label
                        local box = make('Frame',gui,{Name = 'EspBox_' .. p.UserId,
                            BackgroundTransparency = 1,BorderSizePixel = 0,Visible = false,ZIndex = 2})
                        local boxStroke = stroke(box,espColor(state.espBoxColor,'00CAFF'),0)
                        boxStroke.Thickness = 1.5
                        local healthBar = make('Frame',gui,{Name = 'EspHealth_' .. p.UserId,Visible = false,
                            BackgroundColor3 = Color3.fromRGB(25,27,32),BorderSizePixel = 0,ZIndex = 2})
                        stroke(healthBar,Color3.fromRGB(10,12,16),0)
                        local healthFill = make('Frame',healthBar,{AnchorPoint = Vector2.new(0,1),
                            Position = UDim2.fromScale(0,1),Size = UDim2.fromScale(1,1),BorderSizePixel = 0,
                            BackgroundColor3 = Color3.fromRGB(67,211,121),ZIndex = 2})
                        local tracer = make('Frame',gui,{Name = 'EspTracer_' .. p.UserId,Visible = false,
                            AnchorPoint = Vector2.new(0.5,0.5),BorderSizePixel = 0,ZIndex = 1,
                            BackgroundColor3 = espColor(state.espBoxColor,'00CAFF')})
                        record = {character = c, highlight = highlight, label = label, text = text, box = box,boxStroke = boxStroke,
                            healthBar = healthBar, healthFill = healthFill,tracer = tracer}
                        state.espObjects[p] = record
                    end
                    record.espBounds = measureEspBodyBounds(c,r)
                    record.highlight.OutlineTransparency = state.espOutline and 0 or 1
                    record.highlight.FillTransparency = state.espFill and state.espOpacity or 1
                    local parts = {}
                    if state.espName then table.insert(parts, p.Name) end
                    if state.espHealth then table.insert(parts, math.floor(h.Health) .. ' HP') end
                    if state.espRange then table.insert(parts, math.floor(distance) .. ' studs') end
                    record.label.Enabled = #parts > 0
                    record.text.Text = table.concat(parts, ' | ')
                elseif record then
                    record.highlight:Destroy()
                    record.label:Destroy()
                    if record.box then record.box:Destroy() end
                    if record.healthBar then record.healthBar:Destroy() end
                    if record.tracer then record.tracer:Destroy() end
                    state.espObjects[p] = nil
                end
            end
        end
    end)
    link(player.CharacterAdded, function()
        stopFly()
        state.hum = nil
        restoreCollision()
        task.defer(applyHumanoid)
    end)
    applyHumanoid()
    loadConfig(true)
    setPanelVisible(true)
    print('[PH11] interface pronta')
