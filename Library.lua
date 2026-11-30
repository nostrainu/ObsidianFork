local cloneref = (cloneref or clonereference or function(instance: any) 
    return instance
end)
local CoreGui: CoreGui = cloneref(game:GetService("CoreGui"))
local Players: Players = cloneref(game:GetService("Players"))
local RunService: RunService = cloneref(game:GetService("RunService"))
local SoundService: SoundService = cloneref(game:GetService("SoundService"))
local UserInputService: UserInputService = cloneref(game:GetService("UserInputService"))
local TextService: TextService = cloneref(game:GetService("TextService"))
local Teams: Teams = cloneref(game:GetService("Teams"))
local TweenService: TweenService = cloneref(game:GetService("TweenService"))

local getgenv = getgenv or function()
    return shared
end
local setclipboard = setclipboard or nil
local protectgui = protectgui or (syn and syn.protect_gui) or function() end
local gethui = gethui or function()
    return CoreGui
end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Mouse = cloneref(LocalPlayer:GetMouse())

local Labels = {}
local Buttons = {}
local Toggles = {}
local Options = {}
local Tooltips = {}

local BaseURL = "https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/"
local CustomImageManager = {}
local CustomImageManagerAssets = {
    TransparencyTexture = {
        RobloxId = 139785960036434,
        Path = "BobCat/Assets/TransparencyTexture.png",
        URL = BaseURL .. "assets/TransparencyTexture.png",

        Id = nil,
    },

    SaturationMap = {
        RobloxId = 4155801252,
        Path = "BobCat/Assets/SaturationMap.png",
        URL = BaseURL .. "assets/SaturationMap.png",

        Id = nil,
    },

    LoadingIcon = {
        RobloxId = 97544096941083,
        Path = "BobCat/Assets/LoadingIcon.png",
        URL = BaseURL .. "assets/LoadingIcon.png",

        Id = nil,
    },

    CheckIcon = {
        RobloxId = 97682394690683,
        Path = "BobCat/Assets/CheckIcon.png",
        URL = BaseURL .. "assets/CheckIcon.png",

        Id = nil,
    },

    PopCatIdleClosed = {
        RobloxId = 0,
        Path = "BobCat/Assets/pop_cat_idle_closed.png",
        URL = "https://raw.githubusercontent.com/nostrainu/Dump/main/Assets/pop_cat_idle_closed.png",

        Id = nil,
    },

    PopCatOpen = {
        RobloxId = 0,
        Path = "BobCat/Assets/pop_cat_open.png",
        URL = "https://raw.githubusercontent.com/nostrainu/Dump/main/Assets/pop_cat_open.png",

        Id = nil,
    },

    PopCatSmirkClosed = {
        RobloxId = 0,
        Path = "BobCat/Assets/pop_cat_smirk_closed.png",
        URL = "https://raw.githubusercontent.com/nostrainu/Dump/main/Assets/pop_cat_smirk_closed.png",

        Id = nil,
    },

    PopCatDonut = {
        RobloxId = 0,
        Path = "BobCat/Assets/pop_cat_donut.png",
        URL = "https://raw.githubusercontent.com/nostrainu/Dump/main/Assets/pop_cat_donut.png",

        Id = nil,
    },
}
do
    local function RecursiveCreatePath(Path: string, IsFile: boolean?)
        if not isfolder or not makefolder then
            return
        end

        local Segments = Path:split("/")
        local TraversedPath = ""

        if IsFile then
            table.remove(Segments, #Segments)
        end

        for _, Segment in ipairs(Segments) do
            if not isfolder(TraversedPath .. Segment) then
                makefolder(TraversedPath .. Segment)
            end

            TraversedPath = TraversedPath .. Segment .. "/"
        end

        return TraversedPath
    end

    function CustomImageManager.AddAsset(
        AssetName: string,
        RobloxAssetId: number,
        URL: string,
        ForceRedownload: boolean?
    )
        if CustomImageManagerAssets[AssetName] ~= nil then
            error(string.format("Asset %q already exists", AssetName))
        end

        assert(typeof(RobloxAssetId) == "number", "RobloxAssetId must be a number")

        CustomImageManagerAssets[AssetName] = {
            RobloxId = RobloxAssetId,
            Path = string.format("BobCat/Assets/%s", AssetName),
            URL = URL,

            Id = nil,
        }

        CustomImageManager.DownloadAsset(AssetName, ForceRedownload)
    end

    function CustomImageManager.GetAsset(AssetName: string)
        if not CustomImageManagerAssets[AssetName] then
            return nil
        end

        local AssetData = CustomImageManagerAssets[AssetName]
        if AssetData.Id then
            return AssetData.Id
        end

        local AssetID = string.format("rbxassetid://%s", AssetData.RobloxId)

        if getcustomasset then
            local Success, NewID = pcall(getcustomasset, AssetData.Path)

            if Success and NewID then
                AssetID = NewID
            end
        end

        AssetData.Id = AssetID
        return AssetID
    end

    function CustomImageManager.DownloadAsset(AssetName: string, ForceRedownload: boolean?)
        if not getcustomasset or not writefile or not isfile then
            return false, "missing functions"
        end

        local AssetData = CustomImageManagerAssets[AssetName]

        RecursiveCreatePath(AssetData.Path, true)

        local isPNG = false
        if isfile(AssetData.Path) and readfile then
            local success, content = pcall(readfile, AssetData.Path)
            if success and content and content:sub(1, 4) == "\137PNG" then
                isPNG = true
            end
        end

        if ForceRedownload ~= true and isPNG then
            return true, nil
        end

        local success, errorMessage = pcall(function()
            local url = AssetData.URL
            if url:match("raw.githubusercontent") then
                url = url .. "?t=" .. tostring(os.time())
            end
            writefile(AssetData.Path, game:HttpGet(url))
        end)

        return success, errorMessage
    end

    for AssetName, _ in CustomImageManagerAssets do
        CustomImageManager.DownloadAsset(AssetName)
    end

    task.spawn(function()
        local ContentProvider = game:GetService("ContentProvider")
        local assetsToPreload = {}
        for name, _ in pairs(CustomImageManagerAssets) do
            local id = CustomImageManager.GetAsset(name)
            if id then
                table.insert(assetsToPreload, id)
            end
        end
        pcall(function()
            ContentProvider:PreloadAsync(assetsToPreload)
        end)
    end)
end

local Library = {
    LocalPlayer = LocalPlayer,
    DevicePlatform = nil,
    IsMobile = false,
    IsRobloxFocused = true,

    ScreenGui = nil,

    SearchText = "",
    Searching = false,
    GlobalSearch = false,
    LastSearchTab = nil,

    ActiveTab = nil,
    Tabs = {},
    TabButtons = {},
    DependencyBoxes = {},
    ReparentedContainers = {},
    PreSearchTab = nil,

    KeybindFrame = nil,
    KeybindContainer = nil,
    KeybindToggles = {},

    Notifications = {},
    Dialogues = {},
    ActiveLoading = nil,
    ActiveDialog = nil,

    Corners = {},

    ToggleKeybind = Enum.KeyCode.RightControl,
    TweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    NotifyTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    Toggled = false,
    Unloaded = false,

    Labels = Labels,
    Buttons = Buttons,
    Toggles = Toggles,
    Options = Options,

    NotifySide = "Right",
    ForceCheckbox = false,
    ScrollLongText = true,
    ShowToggleFrameInKeybinds = true,
    NotifyOnError = false,

    CantDragForced = false,

    Signals = {},
    UnloadSignals = {},

    OriginalMinSize = Vector2.new(480, 360),
    MinSize = Vector2.new(480, 360),
    DPIScale = 1,
    CornerRadius = 10,
    CornerRadiusDropdown = true,

    IsLightTheme = false,
    Scheme = {
        BackgroundColor = Color3.fromRGB(9, 9, 11),
        MainColor = Color3.fromRGB(19, 19, 23),
        HeaderColor = Color3.fromRGB(24, 24, 29),
        SurfaceColor = Color3.fromRGB(28, 28, 34),
        AccentColor = Color3.fromRGB(228, 228, 236),
        AccentTextColor = Color3.fromRGB(244, 244, 250),
        OutlineColor = Color3.fromRGB(42, 42, 50),
        RimLightColor = Color3.fromRGB(66, 66, 78),
        RimShadowColor = Color3.fromRGB(26, 26, 32),
        FontColor = Color3.fromRGB(242, 242, 247),
        MutedColor = Color3.fromRGB(150, 150, 162),
        Font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium),

        RedColor = Color3.fromRGB(248, 113, 113),
        DestructiveColor = Color3.fromRGB(220, 38, 38),
        DarkColor = Color3.new(0, 0, 0),
        WhiteColor = Color3.new(1, 1, 1),
    },

    Registry = {},
	Scales = {},
	ScalesOffset = {},

    ImageManager = CustomImageManager,
}

if RunService:IsStudio() then
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        Library.IsMobile = true
        Library.OriginalMinSize = Vector2.new(480, 240)
    else
        Library.IsMobile = false
        Library.OriginalMinSize = Vector2.new(480, 360)
    end
else
    pcall(function()
        Library.DevicePlatform = UserInputService:GetPlatform()
    end)
    Library.IsMobile = (Library.DevicePlatform == Enum.Platform.Android or Library.DevicePlatform == Enum.Platform.IOS)
    Library.OriginalMinSize = Library.IsMobile and Vector2.new(480, 240) or Vector2.new(480, 360)
end

local Templates = {
    --// UI \\-
    Frame = {
        BorderSizePixel = 0,
    },
    ImageLabel = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    },
    ImageButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
    },
    ScrollingFrame = {
        BorderSizePixel = 0,
    },
    TextLabel = {
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextBox = {
        BorderSizePixel = 0,
        FontFace = "Font",
        PlaceholderColor3 = function()
            return Color3.fromRGB(132, 132, 146)
        end,
        Text = "",
        TextColor3 = "FontColor",
    },
    UIListLayout = {
        SortOrder = Enum.SortOrder.LayoutOrder,
    },
    UIStroke = {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    },

    --// Library \\--
    Window = {
        Title = "No Title",
        Version = nil,
        Footer = "No Footer",
        FooterLink = nil,
        FooterLinkUrl = nil,
        ShowFooterBar = true,
        ShowTabHeader = true,
        ShowHeaderSearch = true,
        ShowMinimizeButton = true,
        Theme = "Default",
        FloatingButton = false,
        ShowFloatingButton = false,
        FloatingIcon = nil,
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(660, 520),
        IconSize = UDim2.fromOffset(22, 22),
        AutoShow = true,
        Center = true,
        Resizable = true,
        GlobalSearch = true,
        ScrollLongText = true,
        CornerRadius = 10,
        NotifySide = "Right",
        Font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium),
        ToggleKeybind = Enum.KeyCode.RightControl,
        
        ShowMobileButtons = true,
        MobileButtonsSide = "Left",
        DisableFloatingMenu = false,

        PopCatDimensions = Vector2.new(418, 418),

        UnlockMouseWhileOpen = true,

        EnableSidebarResize = false,
        EnableCompacting = true,
        DisableCompactingSnap = false,
        SidebarCompacted = false,
        SideBarText = false,
        MinContainerWidth = 256,

        --// Snapping \\--
        MinSidebarWidth = 128,
        SidebarCompactWidth = 48,
        SidebarCollapseThreshold = 0.5,

        --// Dragging \\--
        CompactWidthActivation = 128,
    },
    Dialog = {
        Title = "Dialog",
        Description = "Description",
        AutoDismiss = true,
        OutsideClickDismiss = true,
        FooterButtons = {}
    },
    Loading = {
        Title = "mspaint",
        Icon = 95816097006870,
        IconSize = UDim2.fromOffset(30, 30),

        LoadingIcon = CustomImageManager.GetAsset("LoadingIcon"),
        LoadingIconColor = nil,
        LoadingIconTweenTime = 1,

        CurrentStep = 0,
        TotalSteps = 10,

        ShowSidebar = false,
        AutoResizeHeight = false,

        WindowWidth = 450,
        WindowHeight = 275,

        ContentWidth = 450,
        SidebarWidth = 250,

        AutoInitialize = true,
    },
    Toggle = {
        Text = "Toggle",
        Default = false,

        Callback = function() end,
        Changed = function() end,

        Risky = false,
        Disabled = false,
        Visible = true,
    },
    Input = {
        Text = "Input",
        Default = "",
        Finished = false,
        Numeric = false,
        ClearTextOnFocus = true,
        ClearTextOnBlur = false,
        Placeholder = "",
        AllowEmpty = true,
        EmptyReset = "---",

        Callback = function() end,
        Changed = function() end,
        VerifyValue = nil,

        Disabled = false,
        Visible = true,
    },
    Slider = {
        Text = "Slider",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,

        Prefix = "",
        Suffix = "",

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Dropdown = {
        Values = {},
        DisabledValues = {},
        ValueImages = {},

        Multi = false,
        MaxVisibleDropdownItems = 8,

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Viewport = {
        Object = nil,
        Camera = nil,
        Clone = true,
        AutoFocus = true,
        Interactive = false,
        Height = 200,
        Visible = true,
    },
    Image = {
        Image = "",
        Transparency = 0,
        BackgroundTransparency = 0,
        Color = Color3.new(1, 1, 1),
        RectOffset = Vector2.zero,
        RectSize = Vector2.zero,
        ScaleType = Enum.ScaleType.Fit,
        Height = 200,
        Visible = true,
    },
    Video = {
        Video = "",
        Looped = false,
        Playing = false,
        Volume = 1,
        Height = 200,
        Visible = true,
    },
    UIPassthrough = {
        Instance = nil,
        Height = 24,
        Visible = true,
    },

    --// Addons \\-
    KeyPicker = {
        Text = "KeyPicker",

        Default = "None",
        DefaultModifiers = {},

        Blacklisted = {},
        BlacklistedModifiers = {},
        Whitelisted = {},
        WhitelistedModifiers = {},

        Mode = "Toggle",
        Modes = { "Always", "Toggle", "Hold" },
        SyncToggleState = false,

        Callback = function() end,
        ChangedCallback = function() end,
        Changed = function() end,
        Clicked = function() end,
    },
    ColorPicker = {
        Default = Color3.new(1, 1, 1),

        Callback = function() end,
        Changed = function() end,
    },
    MacroStatus = {
        Visible = true,
    },
    ProfileCard = {
        Visible = true,
        Role = "User",
        KeyType = "Free",
        Key = "Free",
        Client = "None",
        Executor = "None",
        Avatar = "",
        DisplayName = "",
        Username = "",
        AccountName = "Account",
        AccountIcon = "user",
        Expiry = nil,
    },
    GameInfo = {
        Visible = true,
        PlaceId = nil,
        UniverseId = nil,
        PlaceVersion = nil,
        JobId = nil,
        GameName = nil,
        Creator = nil,
        ShowIcon = true,
        ShowPlaceVersion = true,
        ShowJobId = true,
        ShowPlayTime = true,
        ShowActions = true,
        PlayTimePrefix = "Play Time: ",
        OnRejoin = nil,
        OnServerHop = nil,
    },
    WelcomeCard = {
        Visible = true,
        Greeting = "WELCOME BACK",
        DisplayName = "",
        Username = "",
        Avatar = "",
        HideNameDefault = false,
        HideAvatarDefault = false,
        ShowPrivacyToggles = true,
        OnPrivacyChanged = function() end,
    },
    TelemetryCard = {
        Visible = true,
        SampleInterval = 0.5,
        BarCount = 26,
        ExecCount = 1,
        ShowFooterStats = true,
    },
    LinksCard = {
        Visible = true,
        Title = "LINKS",
        Links = {},
    },
    PriorityList = {
        Visible = true,
        Text = "Feature Order",
        Items = {},
        AllowDrag = true,
        Disabled = false,
        Tooltip = nil,
        Callback = function() end,
        Changed = function() end,
    },
    HomeBento = {
        Visible = true,
        DisplayName = "",
        Username = "",
        Role = "Premium",
        KeyType = "Lifetime",
        Client = "Roblox Studio",
        Avatar = "",
        DiscordText = "discord.gg/bobcat",
        DiscordUrl = "https://discord.gg/Gw4nr35pCb",
        GameName = nil,
        PlaceId = nil,
        UniverseId = nil,
        PlaceVersion = nil,
        JobId = nil,
        BarCount = 14,
        SampleInterval = 1.0,
        HideNameDefault = false,
        HideAvatarDefault = false,
        OnAltsClick = nil,
        OnRejoin = nil,
        OnServerHop = nil,
    },
}

local Places = {
    Bottom = { 0, 1 },
    Right = { 1, 0 },
}
local Sizes = {
    Left = { 0.5, 1 },
    Right = { 0.5, 1 },
}

--// Scheme Functions \\--
local SchemeReplaceAlias = {
    RedColor = "Red",
    WhiteColor = "White",
    DarkColor = "Dark"
}

local SchemeAlias = {
    Red = "RedColor",
    White = "WhiteColor",
    Dark = "DarkColor"
}

local function GetSchemeValue(Index)
    if not Index then
        return nil
    end

    local ReplaceAliasIndex = SchemeReplaceAlias[Index]
    if ReplaceAliasIndex and Library.Scheme[ReplaceAliasIndex] ~= nil then
        Library.Scheme[Index] = Library.Scheme[ReplaceAliasIndex]
        Library.Scheme[ReplaceAliasIndex] = nil

        return Library.Scheme[Index]
    end

    local AliasIndex = SchemeAlias[Index]
    if AliasIndex and Library.Scheme[AliasIndex] ~= nil then
        warn(string.format("Scheme Value %q is deprecated, please use %q instead.", Index, AliasIndex))
        return Library.Scheme[AliasIndex]
    end

    return Library.Scheme[Index]
end

--// Basic Functions \\--
local function WaitForEvent(Event, Timeout, Condition)
    local Bindable = Instance.new("BindableEvent")
    local Connection = Event:Once(function(...)
        if not Condition or typeof(Condition) == "function" and Condition(...) then
            Bindable:Fire(true)
        else
            Bindable:Fire(false)
        end
    end)
    task.delay(Timeout, function()
        Connection:Disconnect()
        Bindable:Fire(false)
    end)

    local Result = Bindable.Event:Wait()
    Bindable:Destroy()

    return Result
end

local function IsMouseInput(Input: InputObject, IncludeM2: boolean?)
    return Input.UserInputType == Enum.UserInputType.MouseButton1
        or (IncludeM2 == true and Input.UserInputType == Enum.UserInputType.MouseButton2)
        or Input.UserInputType == Enum.UserInputType.Touch
end
local function IsClickInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and Input.UserInputState == Enum.UserInputState.Begin
        and Library.IsRobloxFocused
end
local function IsHoverInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Input.UserInputState == Enum.UserInputState.Change
end
local function IsDragInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and (Input.UserInputState == Enum.UserInputState.Begin or Input.UserInputState == Enum.UserInputState.Change)
        and Library.IsRobloxFocused
end

local function GetTableSize(Table: { [any]: any })
    local Size = 0

    for _, _ in Table do
        Size += 1
    end

    return Size
end
local function StopTween(Tween: TweenBase)
    if not (Tween and Tween.PlaybackState == Enum.PlaybackState.Playing) then
        return
    end

    Tween:Cancel()
end
local function Trim(Text: string)
    return Text:match("^%s*(.-)%s*$")
end
local function Round(Value, Rounding)
    assert(Rounding >= 0, "Invalid rounding number.")

    if Rounding == 0 then
        return math.floor(Value)
    end

    return tonumber(string.format("%." .. Rounding .. "f", Value))
end

local function GetPlayers(ExcludeLocalPlayer: boolean?)
    local PlayerList
    pcall(function()
        PlayerList = game:GetService("Players"):GetPlayers()
    end)
    if not PlayerList then
        pcall(function()
            PlayerList = Players:GetPlayers()
        end)
    end
    PlayerList = PlayerList or {}

    if ExcludeLocalPlayer then
        local Idx = table.find(PlayerList, LocalPlayer)
        if Idx then
            table.remove(PlayerList, Idx)
        end
    end

    table.sort(PlayerList, function(Player1, Player2)
        local name1 = Player1 and Player1.Name or ""
        local name2 = Player2 and Player2.Name or ""
        return name1:lower() < name2:lower()
    end)

    return PlayerList
end
local function GetTeams()
    local TeamList
    pcall(function()
        TeamList = game:GetService("Teams"):GetTeams()
    end)
    if not TeamList then
        pcall(function()
            TeamList = Teams:GetTeams()
        end)
    end
    TeamList = TeamList or {}

    table.sort(TeamList, function(Team1, Team2)
        local name1 = Team1 and Team1.Name or ""
        local name2 = Team2 and Team2.Name or ""
        return name1:lower() < name2:lower()
    end)

    return TeamList
end

function Library:UpdateDependencyBoxes()
    for _, Depbox in Library.DependencyBoxes do
        Depbox:Update(true)
    end

    if Library.Searching then
        Library:UpdateSearch(Library.SearchText)
    end
end

local function CheckDepbox(Box, Search)
    local VisibleElements = 0

    for _, ElementInfo in Box.Elements do
        if ElementInfo.Type == "Divider" then
            ElementInfo.Holder.Visible = false
            continue
        elseif ElementInfo.SubButton then
            local Visible = false

            if ElementInfo.Text:lower():find(Search, 1, true) and ElementInfo.Visible then
                Visible = true
            else
                ElementInfo.Base.Visible = false
            end
            if ElementInfo.SubButton.Text:lower():find(Search, 1, true) and ElementInfo.SubButton.Visible then
                Visible = true
            else
                ElementInfo.SubButton.Base.Visible = false
            end
            ElementInfo.Holder.Visible = Visible
            if Visible then
                VisibleElements += 1
            end

            continue
        end

        if ElementInfo.Text and ElementInfo.Text:lower():find(Search, 1, true) and ElementInfo.Visible then
            ElementInfo.Holder.Visible = true
            VisibleElements += 1
        else
            ElementInfo.Holder.Visible = false
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        VisibleElements += CheckDepbox(Depbox, Search)
    end

    Box.Holder.Visible = VisibleElements > 0
    return VisibleElements
end
local function RestoreDepbox(Box)
    for _, ElementInfo in Box.Elements do
        ElementInfo.Holder.Visible = typeof(ElementInfo.Visible) == "boolean" and ElementInfo.Visible or true

        if ElementInfo.SubButton then
            ElementInfo.Base.Visible = ElementInfo.Visible
            ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
        end
    end

    Box:Resize()
    Box.Holder.Visible = true

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        RestoreDepbox(Depbox)
    end
end

local function ApplySearchToTab(Tab, Search)
    if not Tab then
        return
    end

    if Tab.Name:lower():find(Search, 1, true) then
        ResetTab(Tab)
        return true
    end

    local HasVisible = false

    for _, Groupbox in Tab.Groupboxes do
        local VisibleElements = 0

        for _, ElementInfo in Groupbox.Elements do
            if ElementInfo.Type == "Divider" then
                ElementInfo.Holder.Visible = false
                continue
            elseif ElementInfo.SubButton then
                local Visible = false

                if ElementInfo.Text:lower():find(Search, 1, true) and ElementInfo.Visible then
                    Visible = true
                else
                    ElementInfo.Base.Visible = false
                end
                if ElementInfo.SubButton.Text:lower():find(Search, 1, true) and ElementInfo.SubButton.Visible then
                    Visible = true
                else
                    ElementInfo.SubButton.Base.Visible = false
                end
                ElementInfo.Holder.Visible = Visible
                if Visible then
                    VisibleElements += 1
                end

                continue
            end

            if not ElementInfo.Holder then
                continue
            end
            local matched = false
            if typeof(ElementInfo.Text) == "string" and ElementInfo.Text:lower():find(Search, 1, true) then
                matched = true
            elseif ElementInfo.Type == "PriorityList" and typeof(ElementInfo.Value) == "table" then
                for _, itemName in ipairs(ElementInfo.Value) do
                    if tostring(itemName):lower():find(Search, 1, true) then
                        matched = true
                        break
                    end
                end
            end
            if matched and ElementInfo.Visible ~= false then
                ElementInfo.Holder.Visible = true
                VisibleElements += 1
            else
                ElementInfo.Holder.Visible = false
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            VisibleElements += CheckDepbox(Depbox, Search)
        end

        if VisibleElements > 0 then
            if Groupbox.Collapsible then
                Groupbox.Container.Visible = true
                if Groupbox.Divider then
                    Groupbox.Divider.Visible = true
                end
                if Groupbox.CollapseButton then
                    Groupbox.CollapseButton.Rotation = 0
                end
            end
            Groupbox:Resize()
            HasVisible = true
        end
        Groupbox.BoxHolder.Visible = VisibleElements > 0
    end

    for _, Tabbox in Tab.Tabboxes do
        local VisibleTabs = 0
        local VisibleElements = {}

        for _, SubTab in Tabbox.Tabs do
            VisibleElements[SubTab] = 0

            for _, ElementInfo in SubTab.Elements do
                if ElementInfo.Type == "Divider" then
                    ElementInfo.Holder.Visible = false
                    continue
                elseif ElementInfo.SubButton then
                    local Visible = false

                    if ElementInfo.Text:lower():find(Search, 1, true) and ElementInfo.Visible then
                        Visible = true
                    else
                        ElementInfo.Base.Visible = false
                    end
                    if ElementInfo.SubButton.Text:lower():find(Search, 1, true) and ElementInfo.SubButton.Visible then
                        Visible = true
                    else
                        ElementInfo.SubButton.Base.Visible = false
                    end
                    ElementInfo.Holder.Visible = Visible
                    if Visible then
                        VisibleElements[SubTab] += 1
                    end

                    continue
                end

                if not ElementInfo.Holder then
                    continue
                end
                local subMatched = false
                if typeof(ElementInfo.Text) == "string" and ElementInfo.Text:lower():find(Search, 1, true) then
                    subMatched = true
                elseif ElementInfo.Type == "PriorityList" and typeof(ElementInfo.Value) == "table" then
                    for _, itemName in ipairs(ElementInfo.Value) do
                        if tostring(itemName):lower():find(Search, 1, true) then
                            subMatched = true
                            break
                        end
                    end
                end
                if subMatched and ElementInfo.Visible ~= false then
                    ElementInfo.Holder.Visible = true
                    VisibleElements[SubTab] += 1
                else
                    ElementInfo.Holder.Visible = false
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                VisibleElements[SubTab] += CheckDepbox(Depbox, Search)
            end
        end

        for SubTab, Visible in VisibleElements do
            SubTab.ButtonHolder.Visible = Visible > 0
            if Visible > 0 then
                VisibleTabs += 1
                HasVisible = true

                if Tabbox.ActiveTab == SubTab then
                    if Tabbox.Collapsible then
                        SubTab.Container.Visible = true
                        Tabbox.ButtonsFrame.Visible = true
                        if Tabbox.CollapseButton then
                            Tabbox.CollapseButton.Rotation = 0
                        end
                    end
                    SubTab:Resize()
                elseif Tabbox.ActiveTab and VisibleElements[Tabbox.ActiveTab] == 0 then
                    SubTab:Show()
                end
            end
        end

        Tabbox.BoxHolder.Visible = VisibleTabs > 0
    end

    return HasVisible
end
local function ResetTab(Tab)
    if not Tab then
        return
    end

    for _, Groupbox in Tab.Groupboxes do
        for _, ElementInfo in Groupbox.Elements do
            if ElementInfo.Holder then
                ElementInfo.Holder.Visible = typeof(ElementInfo.Visible) == "boolean" and ElementInfo.Visible or true
            end

            if ElementInfo.SubButton then
                ElementInfo.Base.Visible = ElementInfo.Visible
                ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            RestoreDepbox(Depbox)
        end

        if Groupbox.Collapsible then
            Groupbox.Container.Visible = not Groupbox.Collapsed
            if Groupbox.Divider then
                Groupbox.Divider.Visible = not Groupbox.Collapsed
            end
            if Groupbox.CollapseButton then
                Groupbox.CollapseButton.Rotation = Groupbox.Collapsed and -90 or 0
            end
        end

        Groupbox:Resize()
        Groupbox.BoxHolder.Visible = true
    end

    for _, Tabbox in Tab.Tabboxes do
        for _, SubTab in Tabbox.Tabs do
            for _, ElementInfo in SubTab.Elements do
                if ElementInfo.Holder then
                    ElementInfo.Holder.Visible = typeof(ElementInfo.Visible) == "boolean" and ElementInfo.Visible or true
                end

                if ElementInfo.SubButton then
                    ElementInfo.Base.Visible = ElementInfo.Visible
                    ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                RestoreDepbox(Depbox)
            end

            SubTab.ButtonHolder.Visible = true
        end

        if Tabbox.Collapsible then
            Tabbox.ButtonsFrame.Visible = not Tabbox.Collapsed
            if Tabbox.ActiveTab then
                Tabbox.ActiveTab.Container.Visible = not Tabbox.Collapsed
            end
            if Tabbox.CollapseButton then
                Tabbox.CollapseButton.Rotation = Tabbox.Collapsed and -90 or 0
            end
        end

        if Tabbox.ActiveTab then
            Tabbox.ActiveTab:Resize()
        end
        Tabbox.BoxHolder.Visible = true
    end
end

function Library:UpdateSearch(SearchText)
    if Library.ActiveTab and Library.ActiveTab.IsSearchResultsTab then
        return
    end
    Library.SearchText = SearchText

    local Search = SearchText:lower()
    local IsEmpty = Trim(Search) == ""
    if IsEmpty then
        Library.Searching = false
    end

    local TabsToReset = {}

    if Library.GlobalSearch then
        for _, Tab in Library.Tabs do
            if typeof(Tab) == "table" and not Tab.IsKeyTab then
                table.insert(TabsToReset, Tab)
            end
        end
    elseif Library.LastSearchTab and typeof(Library.LastSearchTab) == "table" then
        table.insert(TabsToReset, Library.LastSearchTab)
    end

    for _, Tab in ipairs(TabsToReset) do
        ResetTab(Tab)
    end

    if IsEmpty then
        Library.LastSearchTab = nil
        return
    end
    if Library.ActiveTab and Library.ActiveTab.IsKeyTab then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end

    Library.Searching = true

    local TabsToSearch = {}

    if Library.GlobalSearch then
        TabsToSearch = TabsToReset
        if #TabsToSearch == 0 then
            for _, Tab in Library.Tabs do
                if typeof(Tab) == "table" and not Tab.IsKeyTab then
                    table.insert(TabsToSearch, Tab)
                end
            end
        end
    elseif Library.ActiveTab then
        table.insert(TabsToSearch, Library.ActiveTab)
    end

    local FirstVisibleTab = nil
    local ActiveHasVisible = false

    for _, Tab in ipairs(TabsToSearch) do
        local HasVisible = ApplySearchToTab(Tab, Search)
        if HasVisible then
            if not FirstVisibleTab then
                FirstVisibleTab = Tab
            end
            if Tab == Library.ActiveTab then
                ActiveHasVisible = true
            end
        end
    end

    if Library.GlobalSearch then
        if ActiveHasVisible and Library.ActiveTab then
            Library.ActiveTab:RefreshSides()
        elseif FirstVisibleTab then
            local SearchMarker = SearchText
            task.defer(function()
                if Library.SearchText ~= SearchMarker then
                    return
                end

                if Library.ActiveTab ~= FirstVisibleTab then
                    FirstVisibleTab:Show()
                end
            end)
        end
        Library.LastSearchTab = nil
    else
        Library.LastSearchTab = Library.ActiveTab
    end
end

function Library:AddToRegistry(Instance, Properties)
    Library.Registry[Instance] = Properties
end

function Library:RemoveFromRegistry(Instance)
    Library.Registry[Instance] = nil
end

function Library:UpdateColorsUsingRegistry()
    for Instance, Properties in Library.Registry do
        for Property, Index in Properties do
            local SchemeValue = GetSchemeValue(Index)

            if SchemeValue or typeof(Index) == "function" then
                Instance[Property] = SchemeValue or Index()
            end
        end
    end
end

function Library:SetDPIScale(DPIScale: number)
    Library.DPIScale = DPIScale / 100
    Library.MinSize = Library.OriginalMinSize * Library.DPIScale

	for _, UIScale in Library.Scales do
        UIScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[UIScale]) or 0)
    end

    for _, Option in Options do
        if Option.Type == "Dropdown" then
            Option:RecalculateListSize()
        end
    end

    for _, Notification in Library.Notifications do
        Notification:Resize()
    end
end

function Library:GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
    local ConnectionType = typeof(Connection)
    if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
        table.insert(Library.Signals, Connection)
    end

    return Connection
end

function IsValidCustomIcon(Icon: string)
    return typeof(Icon) == "string" and (Icon:match("rbxasset") or Icon:match("roblox%.com/asset/%?id=") or Icon:match("rbxthumb://type="))
end

type Icon = {
    Url: string,
    Id: number,
    IconName: string,
    ImageRectOffset: Vector2,
    ImageRectSize: Vector2,
}

type IconModule = {
    Icons: { string },
    GetAsset: (Name: string) -> Icon?,
}

local FetchIcons, Icons = pcall(function()
    return (loadstring(
        game:HttpGet("https://raw.githubusercontent.com/deividcomsono/lucide-roblox-direct/refs/heads/main/source.lua")
    ) :: () -> IconModule)()
end)

function Library:GetIcon(IconName: string)
    if not FetchIcons or not Icons or type(Icons) ~= "table" or type(Icons.GetAsset) ~= "function" then
        return
    end

    local Success, Icon = pcall(Icons.GetAsset, IconName)
    if not Success or typeof(Icon) ~= "table" then
        return
    end
    
    if typeof(Icon.ImageRectOffset) ~= "Vector2" or typeof(Icon.ImageRectSize) ~= "Vector2" then
        return
    end
    
    return Icon
end

function Library:ApplyRimStroke(target, topCol, botCol, thickness, trans)
    local st = Instance.new("UIStroke")
    st.Color = Color3.new(1, 1, 1)
    st.Thickness = thickness or 1
    st.Transparency = trans or 0
    st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    st.Parent = target

    local grad = Instance.new("UIGradient")
    grad.Rotation = 90
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, topCol or Color3.fromRGB(64, 64, 76)),
        ColorSequenceKeypoint.new(1, botCol or Color3.fromRGB(26, 26, 32)),
    })
    grad.Parent = st
    return st
end

function Library:ApplyCardSheen(target, topCol, botCol)
    target.BackgroundColor3 = Color3.new(1, 1, 1)
    local grad = Instance.new("UIGradient")
    grad.Rotation = 90
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, topCol or Color3.fromRGB(22, 22, 27)),
        ColorSequenceKeypoint.new(1, botCol or Color3.fromRGB(15, 15, 19)),
    })
    grad.Parent = target
    return grad
end

function Library:ApplyControlSheen(target)
    if target:IsA("TextButton") or target:IsA("TextBox") or target:IsA("TextLabel") then
        target.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
        return nil
    end
    target.BackgroundColor3 = Color3.new(1, 1, 1)
    local grad = Instance.new("UIGradient")
    grad.Rotation = 90
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(31, 31, 38)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 22, 28)),
    })
    grad.Parent = target
    return grad
end

function Library:ApplyAccentSheen(target)
    local grad = target:FindFirstChild("AccentSheen")
    if not grad then
        grad = Instance.new("UIGradient")
        grad.Name = "AccentSheen"
        grad.Rotation = 90
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(246, 246, 252)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(196, 196, 208)),
        })
        grad.Parent = target
    end
    return grad
end

function Library:GetCustomIcon(IconName: string): any
    if not IconName then
        return nil
    end

    if tonumber(IconName) then
        IconName = string.format("rbxassetid://%s", tostring(IconName))
    end

    local CustomIcon = IsValidCustomIcon(IconName)
    if CustomIcon then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
            Custom = true,
        }
    end

    local LucideIcon = Library:GetIcon(IconName)
    if LucideIcon then
        return LucideIcon
    end

    -- Fallback to prevent index nil crashes on invalid icons
    return {
        Url = "rbxassetid://0",
        ImageRectOffset = Vector2.zero,
        ImageRectSize = Vector2.zero,
        Custom = true,
    }
end

function Library:Validate(Table: { [string]: any }, Template: { [string]: any }): { [string]: any }
    if typeof(Table) ~= "table" then
        return Template
    end

    for k, v in Template do
        if typeof(k) == "number" then
            continue
        end

        if typeof(v) == "table" then
            Table[k] = Library:Validate(Table[k], v)
        elseif Table[k] == nil then
            Table[k] = v
        end
    end

    return Table
end

--// Creator Functions \\--
local function FillInstance(Table: { [string]: any }, Instance: GuiObject)
    local ThemeProperties = Library.Registry[Instance] or {}

    for key, value in Table do
        if key ~= "Text" then
            local SchemeValue = GetSchemeValue(value)

            if SchemeValue or typeof(value) == "function" then
                ThemeProperties[key] = value
                value = SchemeValue or value()
            else
                ThemeProperties[key] = nil
            end
        end

        Instance[key] = value
    end

    if GetTableSize(ThemeProperties) > 0 then
        Library.Registry[Instance] = ThemeProperties
    end
end

local function New(ClassName: string, Properties: { [string]: any }): any
    local Instance = Instance.new(ClassName)

    if Templates[ClassName] then
        FillInstance(Templates[ClassName], Instance)
    end
    FillInstance(Properties, Instance)

    if Properties["Parent"] and not Properties["ZIndex"] then
        pcall(function()
            Instance.ZIndex = Properties.Parent.ZIndex
        end)
    end

    return Instance
end

--// Main Instances \\-
local function SafeParentUI(Instance: Instance, Parent: Instance | () -> Instance)
    local success, _error = pcall(function()
        if not Parent then
            Parent = CoreGui
        end

        local DestinationParent
        if typeof(Parent) == "function" then
            DestinationParent = Parent()
        else
            DestinationParent = Parent
        end

        Instance.Parent = DestinationParent
    end)

    if not (success and Instance.Parent) then
        Instance.Parent = Library.LocalPlayer:WaitForChild("PlayerGui", math.huge)
    end
end

local function ParentUI(UI: Instance, SkipHiddenUI: boolean?)
    if SkipHiddenUI then
        SafeParentUI(UI, CoreGui)
        return
    end

    pcall(protectgui, UI)
    SafeParentUI(UI, gethui)
end

local ScreenGui = New("ScreenGui", {
    Name = "Obsidian",
    DisplayOrder = 998,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
ParentUI(ScreenGui)
Library.ScreenGui = ScreenGui

ScreenGui.DescendantRemoving:Connect(function(Instance)
    Library:RemoveFromRegistry(Instance)
end)

local ModalElement = New("TextButton", {
    BackgroundTransparency = 1,
    Modal = false,
    Size = UDim2.fromScale(0, 0),
    AnchorPoint = Vector2.zero,
    Text = "",
    ZIndex = -999,
    Parent = ScreenGui,
})



--// Notification
local NotificationArea
local NotificationList
do
    NotificationArea = New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -6, 0, 6),
        Size = UDim2.new(0, 300, 1, -6),
        Parent = ScreenGui,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = NotificationArea,
        })
    )

    NotificationList = New("UIListLayout", {
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 8),
        Parent = NotificationArea,
    })
end

--// Lib Functions \\--

function Library:GetBetterColor(Color: Color3, Add: number): Color3
    Add = Add * (Library.IsLightTheme and -4 or 2)
    return Color3.fromRGB(
        math.clamp(Color.R * 255 + Add, 0, 255),
        math.clamp(Color.G * 255 + Add, 0, 255),
        math.clamp(Color.B * 255 + Add, 0, 255)
    )
end

function Library:GetLighterColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, math.max(0, S - 0.1), math.min(1, V + 0.1))
end

function Library:GetDarkerColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, S, V / 2)
end

function Library:GetKeyString(KeyCode: Enum.KeyCode)
    if KeyCode.EnumType == Enum.KeyCode and KeyCode.Value > 33 and KeyCode.Value < 127 then
        return string.char(KeyCode.Value)
    end

    return KeyCode.Name
end

function Library:GetTextBounds(Text: string, Font: Font, Size: number, Width: number?): (number, number)
    local Params = Instance.new("GetTextBoundsParams")
    Params.Text = Text
    Params.RichText = true
    Params.Font = Font
    Params.Size = Size
    Params.Width = Width or workspace.CurrentCamera.ViewportSize.X - 32

    local Bounds = TextService:GetTextBoundsAsync(Params)
    return Bounds.X, Bounds.Y
end

function Library:SetUpMarquee(Label: TextLabel, HoverFrame: GuiObject, Container: GuiObject)
	local TweenConnection
	local IsHovered = false
	local ActiveTween = nil
	local InitPos = Container.Position
	local InitSize = Container.Size
	local InitPad = Container:FindFirstChildOfClass("UIPadding")
	local InitPadLeft = InitPad and InitPad.PaddingLeft or UDim.new(0, 0)
	local InitPadRight = InitPad and InitPad.PaddingRight or UDim.new(0, 0)

	local function StopScroll()
		IsHovered = false
		if TweenConnection then
			TweenConnection:Disconnect()
			TweenConnection = nil
		end
		if ActiveTween then
			ActiveTween:Cancel()
			ActiveTween = nil
		end

		TweenService:Create(Label, Library.TweenInfo, {
			Position = UDim2.new(0, 0, 0, 0)
		}):Play()

		Label.TextTruncate = Enum.TextTruncate.AtEnd
		Label.Size = UDim2.fromScale(1, 1)
		if Label:GetAttribute("OriginalAlignment") then
			Label.TextXAlignment = Label:GetAttribute("OriginalAlignment")
		end

		Container.Position = InitPos
		Container.Size = InitSize

		local UIPadding = Container:FindFirstChildOfClass("UIPadding")
		if UIPadding then
			UIPadding.PaddingLeft = InitPadLeft
			UIPadding.PaddingRight = InitPadRight
		end
	end

	local function StartScroll()
		if not Library.ScrollLongText then
			Label.TextTruncate = Enum.TextTruncate.AtEnd
			Label.Size = UDim2.fromScale(1, 1)
			Label.Position = UDim2.fromScale(0, 0)
			return
		end

		if not Label:GetAttribute("OriginalAlignment") then
			Label:SetAttribute("OriginalAlignment", Label.TextXAlignment)
		end

		local cleanText = Label.Text:gsub("<[^>]+>", "")
		local TextWidth = TextService:GetTextSize(cleanText, Label.TextSize, Label.Font, Vector2.new(10000, 10000)).X

		local StaticContainerWidth = Container.AbsoluteSize.X
		local StaticUsableWidth = StaticContainerWidth
		local UIPadding = Container:FindFirstChildOfClass("UIPadding")
		if UIPadding then
			local left = UIPadding.PaddingLeft.Offset + (UIPadding.PaddingLeft.Scale * StaticContainerWidth)
			local right = UIPadding.PaddingRight.Offset + (UIPadding.PaddingRight.Scale * StaticContainerWidth)
			StaticUsableWidth = StaticUsableWidth - (left + right)
		end

		if TextWidth > StaticUsableWidth and StaticUsableWidth > 8 then
			Label.TextTruncate = Enum.TextTruncate.None
			Label.TextXAlignment = Enum.TextXAlignment.Left
			Label.Size = UDim2.new(0, TextWidth, 1, 0)

			local ScrollDistance = StaticUsableWidth - TextWidth - 4
			local Speed = 30
			local Duration = math.max(0.4, math.abs(ScrollDistance) / Speed)

			local function RunTweenLoop()
				if not IsHovered or not Library.ScrollLongText then return end

				ActiveTween = TweenService:Create(Label, TweenInfo.new(Duration, Enum.EasingStyle.Linear), {
					Position = UDim2.new(0, ScrollDistance, 0, 0)
				})
				ActiveTween:Play()

				TweenConnection = ActiveTween.Completed:Connect(function()
					task.wait(1.5)
					if not IsHovered or not Library.ScrollLongText then return end

					ActiveTween = TweenService:Create(Label, TweenInfo.new(Duration, Enum.EasingStyle.Linear), {
						Position = UDim2.new(0, 0, 0, 0)
					})
					ActiveTween:Play()

					TweenConnection = ActiveTween.Completed:Connect(function()
						task.wait(1.5)
						RunTweenLoop()
					end)
				end)
			end

			RunTweenLoop()
		else
			StopScroll()
		end
	end

	HoverFrame.MouseEnter:Connect(function()
		IsHovered = true
		task.wait(0.5)
		if IsHovered then
			StartScroll()
		end
	end)

	HoverFrame.MouseLeave:Connect(StopScroll)

	HoverFrame.InputBegan:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseButton1 then
			if Library.IsMobile or UserInputService.TouchEnabled then
				IsHovered = true
				StartScroll()
				task.delay(4, function()
					if IsHovered then
						StopScroll()
					end
				end)
			end
		end
	end)

	table.insert(Library.UnloadSignals, {
		Disconnect = function()
			StopScroll()
		end
	})
end

function Library:MouseIsOverFrame(Frame: GuiObject, Mouse: Vector2): boolean
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AbsPos.X
        and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y
        and Mouse.Y <= AbsPos.Y + AbsSize.Y
end

function Library:SafeCallback(Func: (...any) -> ...any, ...: any)
    if not (Func and typeof(Func) == "function") then
        return
    end

    local Result = table.pack(xpcall(Func, function(Error)
        task.defer(error, debug.traceback(Error, 2))
        if Library.NotifyOnError then
            Library:Notify(Error)
        end

        return Error
    end, ...))

    if not Result[1] then
        return nil
    end

    return table.unpack(Result, 2, Result.n)
end

function Library:MakeDraggable(UI: GuiObject, DragFrame: GuiObject, IgnoreToggled: boolean?, IsMainWindow: boolean?)
    local StartPos
    local FramePos
    local Dragging = false
    local Changed
    DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) or IsMainWindow and Library.CantDragForced then
            return
        end

        StartPos = Input.Position
        FramePos = UI.Position
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)
    Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
        if
            (not IgnoreToggled and not Library.Toggled)
            or (IsMainWindow and Library.CantDragForced)
            or not (ScreenGui and ScreenGui.Parent)
        then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            UI.Position =
                UDim2.new(FramePos.X.Scale, FramePos.X.Offset + Delta.X, FramePos.Y.Scale, FramePos.Y.Offset + Delta.Y)
        end
    end))
end

function Library:MakeResizable(UI: GuiObject, DragFrame: GuiObject, Callback: () -> ()?)
    local StartPos
    local FrameSize
    local Dragging = false
    local Changed

    DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        StartPos = Input.Position
        FrameSize = UI.Size
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not UI.Visible or not (ScreenGui and ScreenGui.Parent) then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            UI.Size = UDim2.new(
                FrameSize.X.Scale,
                math.clamp(FrameSize.X.Offset + Delta.X, Library.MinSize.X, math.huge),
                FrameSize.Y.Scale,
                math.clamp(FrameSize.Y.Offset + Delta.Y, Library.MinSize.Y, math.huge)
            )
            if Callback then
                Library:SafeCallback(Callback)
            end
        end
    end))
end

function Library:MakeCover(Holder: GuiObject, Place: string)
    local Pos = Places[Place] or { 0, 0 }
    local Size = Sizes[Place] or { 1, 0.5 }

    local Cover = New("Frame", {
        AnchorPoint = Vector2.new(Pos[1], Pos[2]),
        BackgroundColor3 = Holder.BackgroundColor3,
        Position = UDim2.fromScale(Pos[1], Pos[2]),
        Size = UDim2.fromScale(Size[1], Size[2]),
        Parent = Holder,
    })

    return Cover
end

function Library:MakeLine(Frame: GuiObject, Info)
    local Line = New("Frame", {
        AnchorPoint = Info.AnchorPoint or Vector2.zero,
        BackgroundColor3 = "OutlineColor",
        Position = Info.Position,
        Size = Info.Size,
        ZIndex = Info.ZIndex or Frame.ZIndex,
        Parent = Frame,
    })

    return Line
end

function Library:AddOutline(Frame: GuiObject)
    local OutlineStroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        ZIndex = 2,
        Parent = Frame,
    })
    local ShadowStroke = New("UIStroke", {
        Color = "DarkColor",
        Thickness = 1.5,
        ZIndex = 1,
        Parent = Frame,
    })
    return OutlineStroke, ShadowStroke
end

function Library:AddBlank(Frame: GuiObject, Size: UDim2)
    return New("Frame", {
        BackgroundTransparency = 1,
        Size = Size or UDim2.fromScale(0, 0),
        Parent = Frame,
    })
end

--// Deprecated \\--
function Library:MakeOutline(Frame: GuiObject, Corner: number?, ZIndex: number?)
    warn("Obsidian:MakeOutline is deprecated, please use Obsidian:AddOutline instead.")
    local Holder = New("Frame", {
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromOffset(-2, -2),
        Size = UDim2.new(1, 4, 1, 4),
        ZIndex = ZIndex,
        Parent = Frame,
    })

    local Outline = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = ZIndex,
        Parent = Holder,
    })

    if Corner and Corner > 0 then
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner + 1),
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner),
            Parent = Outline,
        })
    end

    return Holder, Outline
end

function Library:AddDraggableLabel(Text: string)
    local Table = {}

    local Label = New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Size = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(6, 6),
        Text = Text,
        TextSize = 15,
        ZIndex = 10,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Corners, 
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Label,
        })
    )
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 6),
        Parent = Label,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Label,
        })
    )
    Library:AddOutline(Label)

    Library:MakeDraggable(Label, Label, true)

    Table.Label = Label

    function Table:SetText(Text: string)
        Label.Text = Text
    end

    function Table:SetVisible(Visible: boolean)
        Label.Visible = Visible
    end

    return Table
end

function Library:AddDraggableButton(Text: string, Func, ExcludeScaling: boolean?, ExcludeDragging: boolean?)
    local Table = {}

    local Button: TextButton = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        TextSize = 16,
        ZIndex = 10,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Corners, 
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local DragThreshold = if ExcludeDragging then 0.25 else math.huge
    Button.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end
        
        local Start = tick()

        local Changed
        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            local IsLikelyDragging = tick() - Start > DragThreshold
            if IsLikelyDragging then
                return
            end

            Library:SafeCallback(Func, Table)

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    Library:MakeDraggable(Button, Button, true)

    Table.Button = Button

    function Table:SetText(Text: string)
        local X, Y = Library:GetTextBounds(Text, Library.Scheme.Font, 16)

        Button.Text = Text
        Button.Size = UDim2.fromOffset(X * 2, Y * 2)
    end
    Table:SetText(Text)

    return Table
end

function Library:AddDraggableMenu(Name: string)
    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(0, 0),
        ZIndex = 10,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    Library:MakeLine(Holder, {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 1),
    })

    local Label = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Text = Name,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Holder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        Parent = Label,
    })

    local Container = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 35),
        Size = UDim2.new(1, 0, 1, -35),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 7),
        Parent = Container,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingTop = UDim.new(0, 7),
        Parent = Container,
    })

    Library:MakeDraggable(Holder, Label, true)
    return Holder, Container
end

--// Watermark \\--
do
    local WatermarkLabel = Library:AddDraggableLabel("")
    WatermarkLabel:SetVisible(false)

    function Library:SetWatermark(Text: string)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetText(Text)
    end

    function Library:SetWatermarkVisibility(Visible: boolean)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetVisible(Visible)
    end
end

--// Context Menu \\--
local CurrentMenu
local function IsClipped(Obj)
    local Parent = Obj.Parent
    while Parent do
        if Parent:IsA("ScrollingFrame") then
            local pPos = Parent.AbsolutePosition
            local pSize = Parent.AbsoluteSize
            local oPos = Obj.AbsolutePosition
            local oSize = Obj.AbsoluteSize
            if oPos.Y < pPos.Y or (oPos.Y + oSize.Y) > (pPos.Y + pSize.Y) then
                return true
            end
        end
        Parent = Parent.Parent
    end
    return false
end

function Library:AddContextMenu(
    Holder: GuiObject,
    Size: UDim2 | () -> (),
    Offset: { [number]: number } | () -> {},
    List: number?,
    ActiveCallback: (Active: boolean) -> ()?,
    IgnoreCornerRadius: boolean?
)
    local Menu
    local ParentGui = Holder:FindFirstAncestorOfClass("ScreenGui")
    if ParentGui ~= ScreenGui and (Library.ActiveLoading and ParentGui ~= Library.ActiveLoading.ScreenGui) then
        ParentGui = ScreenGui
    end

    if List then
        Menu = New("ScrollingFrame", {
            AutomaticCanvasSize = List == 2 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            AutomaticSize = List == 1 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundColor3 = Color3.fromRGB(22, 22, 28),
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = List == 2 and 2 or 0,
            Size = typeof(Size) == "function" and Size() or Size,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Visible = false,
            ZIndex = 20,
            Parent = ParentGui,
        })
    else
        Menu = New("Frame", {
            BackgroundColor3 = Color3.fromRGB(22, 22, 28),
            Size = typeof(Size) == "function" and Size() or Size,
            Visible = false,
            ZIndex = 20,
            Parent = ParentGui,
        })
    end
    table.insert(Library.Scales, New("UIScale", { Parent = Menu }))
    Library:ApplyRimStroke(Menu, Color3.fromRGB(78, 78, 92), Color3.fromRGB(32, 32, 40), 1, 0)
    New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = Menu })

    local Table = {
        Active = false,
        Holder = Holder,
        Menu = Menu,
        List = nil,
        Signal = nil,

        Size = Size,
    }

    if List then
        Table.List = New("UIListLayout", {
            Parent = Menu,
        })
    end

    local function ComputeMenuPosition()
        local offX, offY
        if typeof(Offset) == "function" then
            local o = Offset()
            offX, offY = o[1], o[2]
        else
            offX, offY = Offset[1], Offset[2]
        end

        local scale = math.max(Library.DPIScale or 1, 0.01)
        local targetSize = typeof(Table.Size) == "function" and Table.Size() or Table.Size
        local menuW = targetSize.X.Offset * scale
        local menuH = targetSize.Y.Offset * scale

        local cam = workspace.CurrentCamera
        local vp = (cam and cam.ViewportSize.X > 0) and cam.ViewportSize or Vector2.new(1280, 720)

        local posX = math.floor(Holder.AbsolutePosition.X + offX)
        local posY = math.floor(Holder.AbsolutePosition.Y + offY)

        if posY + menuH > vp.Y - 8 then
            local aboveY = math.floor(Holder.AbsolutePosition.Y - menuH - 5)
            if aboveY >= 8 then
                posY = aboveY
                Table.IsFlipped = true
            else
                posY = math.max(8, math.floor(vp.Y - menuH - 8))
                Table.IsFlipped = false
            end
        else
            Table.IsFlipped = false
        end

        posX = math.clamp(posX, 6, math.max(6, math.floor(vp.X - menuW - 6)))
        return UDim2.fromOffset(posX, posY), targetSize
    end

    function Table:Open()
        if CurrentMenu == Table then
            return
        elseif CurrentMenu then
            CurrentMenu:Close()
        end

        CurrentMenu = Table
        Table.Active = true

        local pos, targetSize = ComputeMenuPosition()
        Menu.Size = targetSize
        Menu.Position = pos
        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, true)
        end

        Menu.Visible = true

        Table.Signal = Holder:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            if IsClipped(Holder) then
                Table:Close()
                return
            end
            local updatedPos = ComputeMenuPosition()
            Menu.Position = updatedPos
        end)
    end

    function Table:Close()
        if CurrentMenu ~= Table then
            return
        end
        Menu.Visible = false

        if Table.Signal then
            Table.Signal:Disconnect()
            Table.Signal = nil
        end
        Table.Active = false
        CurrentMenu = nil
        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, false)
        end
    end

    function Table:Toggle()
        if Table.Active then
            Table:Close()
        else
            Table:Open()
        end
    end

    function Table:SetSize(Size)
        Table.Size = Size
        Menu.Size = typeof(Size) == "function" and Size() or Size
    end

    return Table
end

Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
    if Library.Unloaded then
        return
    end

    if IsClickInput(Input, true) then
        local Location = Input.Position

        if
            CurrentMenu
            and not (
                Library:MouseIsOverFrame(CurrentMenu.Menu, Location)
                or Library:MouseIsOverFrame(CurrentMenu.Holder, Location)
            )
        then
            CurrentMenu:Close()
        end
    end
end))

--// Tooltip \\--
local TooltipLabel = New("TextLabel", {
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = "BackgroundColor",
    TextSize = 14,
    TextWrapped = true,
    Visible = false,
    ZIndex = 20,
    Parent = ScreenGui,
})
New("UIPadding", {
    PaddingBottom = UDim.new(0, 2),
    PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 4),
    PaddingTop = UDim.new(0, 2),
    Parent = TooltipLabel,
})
table.insert(
    Library.Scales,
    New("UIScale", {
        Parent = TooltipLabel,
    })
)
New("UIStroke", {
    Color = "OutlineColor",
    Parent = TooltipLabel,
})
table.insert(
    Library.Corners,
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
        Parent = TooltipLabel,
    })
)
TooltipLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
    if Library.Unloaded then
        return
    end

    local X, _ = Library:GetTextBounds(
        TooltipLabel.Text,
        TooltipLabel.FontFace,
        TooltipLabel.TextSize,
        (workspace.CurrentCamera.ViewportSize.X - TooltipLabel.AbsolutePosition.X - 8) / Library.DPIScale
    )

    TooltipLabel.Size = UDim2.fromOffset(X + 8)
end)

local CurrentHoverInstance
function Library:AddTooltip(InfoStr: string, DisabledInfoStr: string, HoverInstance: GuiObject)
    local TooltipTable = {
        Disabled = false,
        Hovering = false,
        Signals = {},
    }

    local function DoHover()
        if
            CurrentHoverInstance == HoverInstance
            or Library.ActiveDialog
            or (CurrentMenu and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
            or (TooltipTable.Disabled and typeof(DisabledInfoStr) ~= "string")
            or (not TooltipTable.Disabled and typeof(InfoStr) ~= "string")
        then
            return
        end
        CurrentHoverInstance = HoverInstance

        local ParentGui = HoverInstance:FindFirstAncestorOfClass("ScreenGui")
        if ParentGui ~= ScreenGui and (Library.ActiveLoading and ParentGui ~= Library.ActiveLoading.ScreenGui) then
            ParentGui = ScreenGui
        end
        TooltipLabel.Parent = ParentGui

        TooltipLabel.Text = TooltipTable.Disabled and DisabledInfoStr or InfoStr
        TooltipLabel.Visible = true

        while
            (Library.Toggled or Library.ActiveLoading)
            and not Library.ActiveDialog
            and Library:MouseIsOverFrame(HoverInstance, Mouse)
            and not (CurrentMenu and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
        do
            TooltipLabel.Position = UDim2.fromOffset(
                Mouse.X + 14,
                Mouse.Y + 12
            )

            RunService.RenderStepped:Wait()
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end

    local function GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
        local ConnectionType = typeof(Connection)
        if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
            table.insert(TooltipTable.Signals, Connection)
        end

        return Connection
    end

    GiveSignal(HoverInstance.MouseEnter:Connect(DoHover))
    GiveSignal(HoverInstance.MouseMoved:Connect(DoHover))
    GiveSignal(HoverInstance.MouseLeave:Connect(function()
        if CurrentHoverInstance ~= HoverInstance then
            return
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end))

    function TooltipTable:Destroy()
        for Index = #TooltipTable.Signals, 1, -1 do
            local Connection = table.remove(TooltipTable.Signals, Index)
            if Connection and Connection.Connected then
                Connection:Disconnect()
            end
        end

        if CurrentHoverInstance == HoverInstance then
            if TooltipLabel then
                TooltipLabel.Visible = false
            end

            CurrentHoverInstance = nil
        end
    end

    table.insert(Tooltips, TooltipLabel)
    return TooltipTable
end

function Library:OnUnload(Callback)
    table.insert(Library.UnloadSignals, Callback)
end

function Library:Unload()
    for Index = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Index)
        if Connection and Connection.Connected then
            Connection:Disconnect()
        end
    end

    for _, Callback in Library.UnloadSignals do
        Library:SafeCallback(Callback)
    end

    for _, Tooltip in Tooltips do
        Library:SafeCallback(Tooltip.Destroy, Tooltip)
    end

    Library.Unloaded = true

    if Library.ActiveLoading then
        Library.ActiveLoading:Destroy()
    end

    if ScreenGui then
        ScreenGui:Destroy()
    end

    getgenv().Library = nil
end

function Library:CreateKeySystem(KeyInfo)
    KeyInfo = KeyInfo or {}
    local TitleText = KeyInfo.Title or "Key System"
    local CorrectKey = KeyInfo.Key
    local SavePath = KeyInfo.SavePath
    local DiscordUrl = KeyInfo.Discord or ""
    local LogoAsset = KeyInfo.Logo or "rbxassetid://0"
    local SuccessCallback = KeyInfo.Callback

    local VerifyText = KeyInfo.VerifyText or "Verify Key"
    local GetKeyText = KeyInfo.GetKeyText or "Get Key (Discord)"
    local PlaceholderText = KeyInfo.Placeholder or "Enter access key..."
    local LabelText = KeyInfo.Label or "Key"

    assert(CorrectKey, "CreateKeySystem requires a Key parameter.")
    assert(SavePath, "CreateKeySystem requires a SavePath parameter.")

    local function ensureFolders(filePath)
        if not makefolder then return end
        local parts = filePath:split("/")
        if #parts > 1 then
            local current = ""
            for i = 1, #parts - 1 do
                current = current .. (i == 1 and "" or "/") .. parts[i]
                if not isfolder(current) then
                    pcall(makefolder, current)
                end
            end
        end
    end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = TitleText:gsub("%s+", "") .. "UI"
    ScreenGui.ResetOnSpawn = false
    
    if syn and syn.protect_gui then
        syn.protect_gui(ScreenGui)
        ScreenGui.Parent = game:GetService("CoreGui")
    elseif gethui then
        ScreenGui.Parent = gethui()
    else
        ScreenGui.Parent = game:GetService("CoreGui")
    end

    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.fromOffset(360, 180)
    MainFrame.Position = UDim2.new(0.5, -180, 0.5, -90)
    MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    MainFrame.BorderSizePixel = 0
    MainFrame.Parent = ScreenGui

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 4)
    Corner.Parent = MainFrame

    local Border = Instance.new("UIStroke")
    Border.Color = Color3.fromRGB(40, 40, 40)
    Border.Thickness = 1
    Border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    Border.Parent = MainFrame

    local UserInputService = game:GetService("UserInputService")
    local dragging, dragInput, dragStart, startPos
    local function update(input)
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
    MainFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    MainFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            update(input)
        end
    end)

    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Size = UDim2.new(1, 0, 0, 30)
    Title.BackgroundTransparency = 1
    Title.Text = TitleText
    Title.TextColor3 = Color3.fromRGB(240, 240, 240)
    Title.TextSize = 14
    Title.Font = Enum.Font.GothamMedium
    Title.Parent = MainFrame

    local Separator = Instance.new("Frame")
    Separator.Name = "Separator"
    Separator.Size = UDim2.new(1, 0, 0, 1)
    Separator.Position = UDim2.fromOffset(0, 30)
    Separator.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    Separator.BorderSizePixel = 0
    Separator.Parent = MainFrame

    local Content = Instance.new("Frame")
    Content.Name = "Content"
    Content.Size = UDim2.new(1, -20, 1, -35)
    Content.Position = UDim2.fromOffset(10, 35)
    Content.BackgroundTransparency = 1
    Content.Parent = MainFrame

    local Layout = Instance.new("UIListLayout")
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Padding = UDim.new(0, 6)
    Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    Layout.Parent = Content

    local ImageBox = Instance.new("Frame")
    ImageBox.Name = "ImageBox"
    ImageBox.Size = UDim2.new(1, 0, 0, 50)
    ImageBox.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    ImageBox.BorderSizePixel = 0
    ImageBox.Parent = Content
    ImageBox.LayoutOrder = 1

    local ImageBoxCorner = Instance.new("UICorner")
    ImageBoxCorner.CornerRadius = UDim.new(0, 4)
    ImageBoxCorner.Parent = ImageBox

    local ImageBoxBorder = Instance.new("UIStroke")
    ImageBoxBorder.Color = Color3.fromRGB(30, 30, 30)
    ImageBoxBorder.Thickness = 1
    ImageBoxBorder.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    ImageBoxBorder.Parent = ImageBox

    local Logo = Instance.new("ImageLabel")
    Logo.Name = "Logo"
    Logo.Size = UDim2.fromOffset(40, 40)
    Logo.Position = UDim2.new(0.5, -20, 0.5, -20)
    Logo.BackgroundTransparency = 1
    Logo.Image = LogoAsset
    Logo.ScaleType = Enum.ScaleType.Fit
    Logo.Parent = ImageBox

    local InputContainer = Instance.new("Frame")
    InputContainer.Name = "InputContainer"
    InputContainer.Size = UDim2.new(1, 0, 0, 40)
    InputContainer.BackgroundTransparency = 1
    InputContainer.Parent = Content
    InputContainer.LayoutOrder = 2

    local InputLabel = Instance.new("TextLabel")
    InputLabel.Name = "Label"
    InputLabel.Size = UDim2.new(1, 0, 0, 15)
    InputLabel.BackgroundTransparency = 1
    InputLabel.Text = LabelText
    InputLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    InputLabel.TextSize = 12
    InputLabel.TextXAlignment = Enum.TextXAlignment.Left
    InputLabel.Font = Enum.Font.GothamMedium
    InputLabel.Parent = InputContainer

    local TextBox = Instance.new("TextBox")
    TextBox.Name = "TextBox"
    TextBox.Size = UDim2.new(1, 0, 0, 26)
    TextBox.Position = UDim2.fromOffset(0, 14)
    TextBox.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    TextBox.BorderSizePixel = 0
    TextBox.Text = ""
    TextBox.PlaceholderText = PlaceholderText
    TextBox.PlaceholderColor3 = Color3.fromRGB(80, 80, 80)
    TextBox.TextColor3 = Color3.fromRGB(240, 240, 240)
    TextBox.TextSize = 12
    TextBox.Font = Enum.Font.GothamMedium
    TextBox.ClipsDescendants = true
    TextBox.Parent = InputContainer

    local TextBoxCorner = Instance.new("UICorner")
    TextBoxCorner.CornerRadius = UDim.new(0, 4)
    TextBoxCorner.Parent = TextBox

    local TextBoxBorder = Instance.new("UIStroke")
    TextBoxBorder.Color = Color3.fromRGB(30, 30, 30)
    TextBoxBorder.Thickness = 1
    TextBoxBorder.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    TextBoxBorder.Parent = TextBox

    TextBox.Focused:Connect(function()
        TweenService:Create(TextBoxBorder, TweenInfo.new(0.2), {Color = Color3.fromRGB(70, 70, 70)}):Play()
    end)
    TextBox.FocusLost:Connect(function()
        TweenService:Create(TextBoxBorder, TweenInfo.new(0.2), {Color = Color3.fromRGB(30, 30, 30)}):Play()
    end)

    local ButtonContainer = Instance.new("Frame")
    ButtonContainer.Name = "ButtonContainer"
    ButtonContainer.Size = UDim2.new(1, 0, 0, 26)
    ButtonContainer.BackgroundTransparency = 1
    ButtonContainer.Parent = Content
    ButtonContainer.LayoutOrder = 3

    local ButtonLayout = Instance.new("UIListLayout")
    ButtonLayout.FillDirection = Enum.FillDirection.Horizontal
    ButtonLayout.SortOrder = Enum.SortOrder.LayoutOrder
    ButtonLayout.Padding = UDim.new(0, 10)
    ButtonLayout.Parent = ButtonContainer

    local function setupButton(btn, text, layoutOrder)
        btn.Size = UDim2.new(0.5, -5, 1, 0)
        btn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
        btn.BorderSizePixel = 0
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(240, 240, 240)
        btn.TextSize = 12
        btn.Font = Enum.Font.GothamMedium
        btn.Parent = ButtonContainer
        btn.LayoutOrder = layoutOrder

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 4)
        btnCorner.Parent = btn

        local btnBorder = Instance.new("UIStroke")
        btnBorder.Color = Color3.fromRGB(30, 30, 30)
        btnBorder.Thickness = 1
        btnBorder.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        btnBorder.Parent = btn

        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(30, 30, 30)}):Play()
            TweenService:Create(btnBorder, TweenInfo.new(0.2), {Color = Color3.fromRGB(50, 50, 50)}):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(25, 25, 25)}):Play()
            TweenService:Create(btnBorder, TweenInfo.new(0.2), {Color = Color3.fromRGB(30, 30, 30)}):Play()
        end)

        return btnBorder
    end

    local VerifyBtn = Instance.new("TextButton")
    local VerifyBtnBorder = setupButton(VerifyBtn, VerifyText, 1)

    local GetKeyBtn = Instance.new("TextButton")
    local GetKeyBtnBorder = setupButton(GetKeyBtn, GetKeyText, 2)

    VerifyBtn.MouseButton1Click:Connect(function()
        local enteredKey = TextBox.Text
        if enteredKey == CorrectKey then
            if writefile then
                ensureFolders(SavePath)
                pcall(writefile, SavePath, CorrectKey)
            end
            
            ScreenGui:Destroy()
            
            if SuccessCallback then
                SuccessCallback()
            end
        else
            TweenService:Create(TextBoxBorder, TweenInfo.new(0.1), {Color = Color3.fromRGB(200, 50, 50)}):Play()
            task.delay(1, function()
                TweenService:Create(TextBoxBorder, TweenInfo.new(0.2), {Color = Color3.fromRGB(30, 30, 30)}):Play()
            end)
        end
    end)

    GetKeyBtn.MouseButton1Click:Connect(function()
        if setclipboard then
            setclipboard(DiscordUrl)
            GetKeyBtn.Text = "Link Copied!"
            task.delay(2, function()
                GetKeyBtn.Text = GetKeyText
            end)
        else
            GetKeyBtn.Text = DiscordUrl:gsub("https://", "")
            task.delay(5, function()
                GetKeyBtn.Text = GetKeyText
            end)
        end
    end)
end

local CheckIcon = Library:GetIcon("check")
local ArrowIcon = Library:GetIcon("chevron-up")
local ResizeIcon = Library:GetIcon("move-diagonal-2")
local KeyIcon = Library:GetIcon("key")
local MoveIcon = Library:GetIcon("move")

function Library:SetIconModule(module: IconModule)
    FetchIcons = true
    Icons = module

    CheckIcon = Library:GetIcon("check")
    ArrowIcon = Library:GetIcon("chevron-up")
    ResizeIcon = Library:GetIcon("move-diagonal-2")
    KeyIcon = Library:GetIcon("key")
    MoveIcon = Library:GetIcon("move")
end

local BaseAddons = {}
do
    local Funcs = {}

    function Funcs:AddKeyPicker(Idx, Info)
        Info = Library:Validate(Info, Templates.KeyPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local KeyPicker = {
            Text = Info.Text,
            Value = Info.Default,
            Modifiers = Info.DefaultModifiers, 
            DisplayValue = Info.Default,

            Blacklisted = Info.Blacklisted,
            BlacklistedModifiers = Info.BlacklistedModifiers,
            Whitelisted = Info.Whitelisted,
            WhitelistedModifiers = Info.WhitelistedModifiers,

            Toggled = false,
            Mode = Info.Mode,
            SyncToggleState = Info.SyncToggleState,

            Callback = Info.Callback,
            ChangedCallback = Info.ChangedCallback,
            Changed = Info.Changed,
            Clicked = Info.Clicked,

            Type = "KeyPicker",
        }

        if KeyPicker.Mode == "Press" then
            assert(ParentObj.Type == "Label", "KeyPicker with the mode 'Press' can be only applied on Labels.")

            KeyPicker.SyncToggleState = false
            Info.Modes = { "Press" }
            Info.Mode = "Press"
        end

        if KeyPicker.SyncToggleState then
            Info.Modes = { "Toggle", "Hold" }

            if not table.find(Info.Modes, Info.Mode) then
                Info.Mode = "Toggle"
            end
        end

        local Picking = false

        local SpecialKeys = {
            ["MB1"] = Enum.UserInputType.MouseButton1,
            ["MB2"] = Enum.UserInputType.MouseButton2,
            ["MB3"] = Enum.UserInputType.MouseButton3,
        }

        local SpecialKeysInput = {
            [Enum.UserInputType.MouseButton1] = "MB1",
            [Enum.UserInputType.MouseButton2] = "MB2",
            [Enum.UserInputType.MouseButton3] = "MB3",
        }

        local Modifiers = {
            ["LAlt"] = Enum.KeyCode.LeftAlt,
            ["RAlt"] = Enum.KeyCode.RightAlt,

            ["LCtrl"] = Enum.KeyCode.LeftControl,
            ["RCtrl"] = Enum.KeyCode.RightControl,

            ["LShift"] = Enum.KeyCode.LeftShift,
            ["RShift"] = Enum.KeyCode.RightShift,

            ["Tab"] = Enum.KeyCode.Tab,
            ["CapsLock"] = Enum.KeyCode.CapsLock,
        }

        local ModifiersInput = {
            [Enum.KeyCode.LeftAlt] = "LAlt",
            [Enum.KeyCode.RightAlt] = "RAlt",

            [Enum.KeyCode.LeftControl] = "LCtrl",
            [Enum.KeyCode.RightControl] = "RCtrl",

            [Enum.KeyCode.LeftShift] = "LShift",
            [Enum.KeyCode.RightShift] = "RShift",

            [Enum.KeyCode.Tab] = "Tab",
            [Enum.KeyCode.CapsLock] = "CapsLock",
        }

        local IsModifierInput = function(Input)
            return Input.UserInputType == Enum.UserInputType.Keyboard and ModifiersInput[Input.KeyCode] ~= nil
        end

        local GetActiveModifiers = function()
            local ActiveModifiers = {}

            for Name, Input in Modifiers do
                if table.find(ActiveModifiers, Name) then
                    continue
                end
                if not UserInputService:IsKeyDown(Input) then
                    continue
                end

                table.insert(ActiveModifiers, Name)
            end

            return ActiveModifiers
        end

        local AreModifiersHeld = function(Required)
            if not (typeof(Required) == "table" and GetTableSize(Required) > 0) then
                return true
            end

            local ActiveModifiers = GetActiveModifiers()
            local Holding = true

            for _, Name in Required do
                if table.find(ActiveModifiers, Name) then
                    continue
                end

                Holding = false
                break
            end

            return Holding
        end

        local IsInputDown = function(Input)
            if not Input then
                return false
            end

            if SpecialKeysInput[Input.UserInputType] ~= nil then
                return UserInputService:IsMouseButtonPressed(Input.UserInputType)
                    and not UserInputService:GetFocusedTextBox()
            elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                return UserInputService:IsKeyDown(Input.KeyCode) and not UserInputService:GetFocusedTextBox()
            else
                return false
            end
        end

        local ConvertToInputModifiers = function(CurrentModifiers)
            local InputModifiers = {}

            for _, name in CurrentModifiers do
                table.insert(InputModifiers, Modifiers[name])
            end

            return InputModifiers
        end

        local VerifyModifiers = function(CurrentModifiers)
            if typeof(CurrentModifiers) ~= "table" then
                return {}
            end

            local ValidModifiers = {}

            for _, name in CurrentModifiers do
                if not Modifiers[name] then
                    continue
                end

                table.insert(ValidModifiers, name)
            end

            return ValidModifiers
        end

        KeyPicker.Modifiers = VerifyModifiers(KeyPicker.Modifiers)

        local Picker = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(18, 18),
            Text = KeyPicker.Value,
            TextSize = 14,
            Parent = ToggleLabel,
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Picker,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Picker,
            })
        )

        local KeybindsToggle = { Normal = KeyPicker.Mode ~= "Toggle" }
        do
            local Holder = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 16),
                Text = "",
                Visible = not Info.NoUI,
                Parent = Library.KeybindContainer,
            })

            local Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = Holder,
            })

            local Checkbox = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(14, 14),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = Holder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Checkbox,
                })
            )
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Checkbox,
            })

            local CheckImage = New("ImageLabel", {
                Image = CheckIcon and CheckIcon.Url or "",
                ImageColor3 = "FontColor",
                ImageRectOffset = CheckIcon and CheckIcon.ImageRectOffset or Vector2.zero,
                ImageRectSize = CheckIcon and CheckIcon.ImageRectSize or Vector2.zero,
                ImageTransparency = 1,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = Checkbox,
            })

            function KeybindsToggle:Display(State)
                Label.TextTransparency = State and 0 or 0.5
                CheckImage.ImageTransparency = State and 0 or 1
            end

            function KeybindsToggle:SetText(Text)
                Label.Text = Text
            end

            function KeybindsToggle:SetVisibility(Visibility)
                Holder.Visible = Visibility
            end

            function KeybindsToggle:SetNormal(Normal)
                KeybindsToggle.Normal = Normal

                Holder.Active = not Normal
                Label.Position = Normal and UDim2.fromOffset(0, 0) or UDim2.fromOffset(22, 0)
                Checkbox.Visible = not Normal
            end

            KeyPicker.DoClick = function(...) end --// make luau lsp shut up
            Holder.MouseButton1Click:Connect(function()
                if KeybindsToggle.Normal then
                    return
                end

                KeyPicker.Toggled = not KeyPicker.Toggled
                KeyPicker:DoClick()
            end)

            KeybindsToggle.Holder = Holder
            KeybindsToggle.Label = Label
            KeybindsToggle.Checkbox = Checkbox
            KeybindsToggle.Loaded = true
            table.insert(Library.KeybindToggles, KeybindsToggle)
        end

        local MenuTable = Library:AddContextMenu(Picker, UDim2.fromOffset(62, 0), function()
            return { Picker.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, nil, true)
        KeyPicker.Menu = MenuTable

        local ModeButtons = {}
        for _, Mode in Info.Modes do
            local ModeButton = {}

            local Button = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 21),
                Text = Mode,
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            function ModeButton:Select()
                for _, Button in ModeButtons do
                    Button:Deselect()
                end

                KeyPicker.Mode = Mode

                Button.BackgroundTransparency = 0
                Button.TextTransparency = 0

                MenuTable:Close()
            end

            function ModeButton:Deselect()
                KeyPicker.Mode = nil

                Button.BackgroundTransparency = 1
                Button.TextTransparency = 0.5
            end

            Button.MouseButton1Click:Connect(function()
                ModeButton:Select()
            end)

            if KeyPicker.Mode == Mode then
                ModeButton:Select()
            end

            ModeButtons[Mode] = ModeButton
        end

        function KeyPicker:Display(PickerText)
            if Library.Unloaded then
                return
            end

            local X, Y = Library:GetTextBounds(
                PickerText or KeyPicker.DisplayValue,
                Picker.FontFace,
                Picker.TextSize,
                ToggleLabel.AbsoluteSize.X
            )
            Picker.Text = PickerText or KeyPicker.DisplayValue
            Picker.Size = UDim2.fromOffset((X + 9), (Y + 4))
        end

        function KeyPicker:Update()
            KeyPicker:Display()

            if Info.NoUI then
                return
            end

            if KeyPicker.Mode == "Toggle" and ParentObj.Type == "Toggle" and ParentObj.Disabled then
                KeybindsToggle:SetVisibility(false)
                return
            end

            local State = KeyPicker:GetState()
            local ShowToggle = Library.ShowToggleFrameInKeybinds and KeyPicker.Mode == "Toggle"

            if KeyPicker.SyncToggleState and ParentObj.Value ~= State then
                ParentObj:SetValue(State)
            end

            if KeybindsToggle.Loaded then
                if ShowToggle then
                    KeybindsToggle:SetNormal(false)
                else
                    KeybindsToggle:SetNormal(true)
                end

                KeybindsToggle:SetText(("[%s] %s (%s)"):format(KeyPicker.DisplayValue, KeyPicker.Text, KeyPicker.Mode))
                KeybindsToggle:SetVisibility(true)
                KeybindsToggle:Display(State)
            end
        end

        function KeyPicker:GetState()
            if KeyPicker.Mode == "Always" then
                return true
            elseif KeyPicker.Mode == "Hold" then
                local Key = KeyPicker.Value
                if Key == "None" then
                    return false
                end

                if not AreModifiersHeld(KeyPicker.Modifiers) then
                    return false
                end

                if SpecialKeys[Key] ~= nil then
                    return UserInputService:IsMouseButtonPressed(SpecialKeys[Key])
                        and not UserInputService:GetFocusedTextBox()
                else
                    return UserInputService:IsKeyDown(Enum.KeyCode[Key]) and not UserInputService:GetFocusedTextBox()
                end
            else
                return KeyPicker.Toggled
            end
        end

        function KeyPicker:OnChanged(Func)
            KeyPicker.Changed = Func
        end

        function KeyPicker:OnClick(Func)
            KeyPicker.Clicked = Func
        end

        function KeyPicker:DoClick()
            if KeyPicker.Mode == "Press" then
                if KeyPicker.Toggled and Info.WaitForCallback == true then
                    return
                end

                KeyPicker.Toggled = true
            end

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled)

            if KeyPicker.Mode == "Press" then
                KeyPicker.Toggled = false
            end
        end

        function KeyPicker:SetValue(Data)
            local Key, Mode, Modifiers = Data[1], Data[2], Data[3]

            local IsKeyValid, KeyCode = pcall(function()
                if Key == "None" then
                    Key = nil
                    return nil
                end

                if SpecialKeys[Key] == nil then
                    return Enum.KeyCode[Key]
                end

                return SpecialKeys[Key]
            end)

            if Key == nil then
                KeyPicker.Value = "None"
            elseif IsKeyValid then
                KeyPicker.Value = Key
            else
                KeyPicker.Value = "Unknown"
            end

            KeyPicker.Modifiers =
                VerifyModifiers(if typeof(Modifiers) == "table" then Modifiers else KeyPicker.Modifiers)
            KeyPicker.DisplayValue = if GetTableSize(KeyPicker.Modifiers) > 0
                then (table.concat(KeyPicker.Modifiers, " + ") .. " + " .. KeyPicker.Value)
                else KeyPicker.Value

            if ModeButtons[Mode] then
                ModeButtons[Mode]:Select()
            end

            local NewModifiers = ConvertToInputModifiers(KeyPicker.Modifiers)
            Library:SafeCallback(KeyPicker.ChangedCallback, KeyCode, NewModifiers)
            Library:SafeCallback(KeyPicker.Changed, KeyCode, NewModifiers)

            KeyPicker:Update()
        end

        function KeyPicker:SetText(Text)
            KeybindsToggle:SetText(Text)
            KeyPicker:Update()
        end

        Picker.MouseButton1Click:Connect(function()
            if Picking then
                return
            end

            Picking = true

            Picker.Text = "..."
            Picker.Size = UDim2.fromOffset(29, 18)

            local Input
            local ActiveModifiers = {}

            local GetInput = nil; GetInput = function()
                Input = UserInputService.InputBegan:Wait()
                if UserInputService:GetFocusedTextBox() ~= nil then
                    return true
                end

                if Input.KeyCode == Enum.KeyCode.Escape then
                    return false
                end

                local IsMod = IsModifierInput(Input)
                local KeyName
                if SpecialKeysInput[Input.UserInputType] ~= nil then
                    KeyName = SpecialKeysInput[Input.UserInputType]
                elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                    if IsMod then
                        KeyName = ModifiersInput[Input.KeyCode]
                    else
                        KeyName = Input.KeyCode.Name
                    end
                end

                if KeyName then
                    if IsMod then
                        if KeyPicker.WhitelistedModifiers and #KeyPicker.WhitelistedModifiers > 0 and not table.find(KeyPicker.WhitelistedModifiers, KeyName) then
                            return GetInput()
                        end

                        if KeyPicker.BlacklistedModifiers and table.find(KeyPicker.BlacklistedModifiers, KeyName) then
                            return GetInput()
                        end
                    else
                        if KeyPicker.Whitelisted and #KeyPicker.Whitelisted > 0 and not table.find(KeyPicker.Whitelisted, KeyName) then
                            return GetInput()
                        end

                        if KeyPicker.Blacklisted and table.find(KeyPicker.Blacklisted, KeyName) then
                            return GetInput()
                        end
                    end
                end

                return false
            end

            repeat
                task.wait()

                Picker.Text = "..."
                Picker.Size = UDim2.fromOffset(29, 18)

                if GetInput() then
                    Picking = false
                    KeyPicker:Update()
                    return
                end

                if Input.KeyCode == Enum.KeyCode.Escape then
                    break
                end

                if IsModifierInput(Input) then
                    local StopLoop = false

                    repeat
                        task.wait()
                        if UserInputService:IsKeyDown(Input.KeyCode) then
                            task.wait(0.075)

                            if UserInputService:IsKeyDown(Input.KeyCode) then
                                if not table.find(ActiveModifiers, ModifiersInput[Input.KeyCode]) then
                                    ActiveModifiers[#ActiveModifiers + 1] = ModifiersInput[Input.KeyCode]
                                    KeyPicker:Display(table.concat(ActiveModifiers, " + ") .. " + ...")
                                end

                                if GetInput() then
                                    StopLoop = true
                                    break 
                                end

                                if Input.KeyCode == Enum.KeyCode.Escape then
                                    break
                                end

                                if not IsModifierInput(Input) then
                                    break
                                end
                            else
                                if not table.find(ActiveModifiers, ModifiersInput[Input.KeyCode]) then
                                    break 
                                end
                            end
                        end
                    until false

                    if StopLoop then
                        Picking = false
                        KeyPicker:Update()
                        return
                    end
                end

                break 
            until false

            local Key = "Unknown"
            if SpecialKeysInput[Input.UserInputType] ~= nil then
                Key = SpecialKeysInput[Input.UserInputType]
            elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                Key = Input.KeyCode == Enum.KeyCode.Escape and "None" or Input.KeyCode.Name
            end

            ActiveModifiers = if Input.KeyCode == Enum.KeyCode.Escape or Key == "Unknown" then {} else ActiveModifiers

            KeyPicker.Toggled = false
            KeyPicker:SetValue({ Key, KeyPicker.Mode, ActiveModifiers })

            repeat
                task.wait()
            until not IsInputDown(Input) or UserInputService:GetFocusedTextBox()
            Picking = false
        end)
        Picker.MouseButton2Click:Connect(MenuTable.Toggle)

        Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
            if Library.Unloaded then
                return
            end

            if
                KeyPicker.Mode == "Always"
                or KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or UserInputService:GetFocusedTextBox()
            then
                return
            end

            local Key = KeyPicker.Value
            local HoldingModifiers = AreModifiersHeld(KeyPicker.Modifiers)
            local HoldingKey = false

            if
                Key
                and HoldingModifiers == true
                and (
                    SpecialKeysInput[Input.UserInputType] == Key
                    or (Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode.Name == Key)
                )
            then
                HoldingKey = true
            end

            if KeyPicker.Mode == "Toggle" then
                if HoldingKey then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                end
            elseif KeyPicker.Mode == "Press" then
                if HoldingKey then
                    KeyPicker:DoClick()
                end
            end

            KeyPicker:Update()
        end))

        Library:GiveSignal(UserInputService.InputEnded:Connect(function()
            if Library.Unloaded then
                return
            end

            if
                KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or UserInputService:GetFocusedTextBox()
            then
                return
            end

            KeyPicker:Update()
        end))

        KeyPicker:Update()

        if ParentObj.Addons then
            table.insert(ParentObj.Addons, KeyPicker)
        end

        KeyPicker.Default = KeyPicker.Value
        KeyPicker.DefaultModifiers = table.clone(KeyPicker.Modifiers or {})

        Options[Idx] = KeyPicker

        return self
    end

    local HueSequenceTable = {}
    for Hue = 0, 1, 0.1 do
        table.insert(HueSequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)))
    end
    function Funcs:AddColorPicker(Idx, Info)
        Info = Library:Validate(Info, Templates.ColorPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local ColorPicker = {
            Value = Info.Default,

            Transparency = Info.Transparency or 0,
            Title = Info.Title,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Type = "ColorPicker",
        }
        ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = ColorPicker.Value:ToHSV()

        local Holder = New("TextButton", {
            BackgroundColor3 = ColorPicker.Value,
            Size = UDim2.fromOffset(18, 18),
            Text = "",
            Parent = ToggleLabel,
        })

        local HolderStroke = New("UIStroke", {
            Color = Library:GetDarkerColor(ColorPicker.Value),
            Parent = Holder,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Holder,
            })
        )

        local HolderTransparency = New("ImageLabel", {
            Image = CustomImageManager.GetAsset("TransparencyTexture"),
            ImageTransparency = (1 - ColorPicker.Transparency),
            ScaleType = Enum.ScaleType.Tile,
            Position = UDim2.new(0, -1, 0, -1),
            Size = UDim2.new(1, 2, 1, 2),
            TileSize = UDim2.fromOffset(9, 9),
            Parent = Holder,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HolderTransparency,
            })
        )

        --// Color Menu \\--
        local ColorMenu = Library:AddContextMenu(
            Holder,
            UDim2.fromOffset(Info.Transparency and 256 or 234, 0),
            function()
                return { 0.5, Holder.AbsoluteSize.Y + 1.5 }
            end,
            1
        )
        ColorMenu.List.Padding = UDim.new(0, 8)
        ColorPicker.ColorMenu = ColorMenu

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 6),
            Parent = ColorMenu.Menu,
        })

        if typeof(ColorPicker.Title) == "string" then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 8),
                Text = ColorPicker.Title,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ColorMenu.Menu,
            })
        end

        local ColorHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 200),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            Parent = ColorHolder,
        })

        --// Sat Map
        local SatVipMap = New("ImageButton", {
            BackgroundColor3 = ColorPicker.Value,
            Image = CustomImageManager.GetAsset("SaturationMap"),
            Size = UDim2.fromOffset(200, 200),
            Parent = ColorHolder,
        })

        local SatVibCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            Size = UDim2.fromOffset(6, 6),
            Parent = SatVipMap,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = SatVibCursor,
        })
        New("UIStroke", {
            Color = "DarkColor",
            Parent = SatVibCursor,
        })

        --// Hue
        local HueSelector = New("TextButton", {
            Size = UDim2.fromOffset(16, 200),
            Text = "",
            Parent = ColorHolder,
        })
        New("UIGradient", {
            Color = ColorSequence.new(HueSequenceTable),
            Rotation = 90,
            Parent = HueSelector,
        })

        local HueCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            BorderColor3 = "DarkColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0.5, ColorPicker.Hue),
            Size = UDim2.new(1, 2, 0, 1),
            Parent = HueSelector,
        })

        --// Alpha
        local TransparencySelector, TransparencyColor, TransparencyCursor
        if Info.Transparency then
            TransparencySelector = New("ImageButton", {
                Image = CustomImageManager.GetAsset("TransparencyTexture"),
                ScaleType = Enum.ScaleType.Tile,
                Size = UDim2.fromOffset(16, 200),
                TileSize = UDim2.fromOffset(8, 8),
                Parent = ColorHolder,
            })

            TransparencyColor = New("Frame", {
                BackgroundColor3 = ColorPicker.Value,
                Size = UDim2.fromScale(1, 1),
                Parent = TransparencySelector,
            })
            New("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = TransparencyColor,
            })

            TransparencyCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "WhiteColor",
                BorderColor3 = "DarkColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0.5, ColorPicker.Transparency),
                Size = UDim2.new(1, 2, 0, 1),
                Parent = TransparencySelector,
            })
        end

        local InfoHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = InfoHolder,
        })

        local HueBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "#??????",
            TextSize = 14,
            Parent = InfoHolder,
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = HueBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HueBox,
            })
        )

        local RgbBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "?, ?, ?",
            TextSize = 14,
            Parent = InfoHolder,
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = RgbBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = RgbBox,
            })
        )

        --// Context Menu \\--
        local ContextMenu = Library:AddContextMenu(Holder, UDim2.fromOffset(93, 0), function()
            return { Holder.AbsoluteSize.X + 1.5, 0.5 }
        end, 1)
        ColorPicker.ContextMenu = ContextMenu
        ContextMenu.List.Padding = UDim.new(0, 6)
        do
            local function CreateButton(Text, Func)
                local Button = New("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 21),
                    Text = Text,
                    TextSize = 14,
                    Parent = ContextMenu.Menu,
                })

                Button.MouseButton1Click:Connect(function()
                    Library:SafeCallback(Func)
                    ContextMenu:Close()
                end)
            end

            CreateButton("Copy color", function()
                Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }
            end)

            ColorPicker.SetValueRGB = function(...) end --// make luau lsp shut up
            CreateButton("Paste color", function()
                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
            end)

            if setclipboard then
                CreateButton("Copy Hex", function()
                    setclipboard(tostring(ColorPicker.Value:ToHex()))
                end)

                CreateButton("Copy RGB", function()
                    setclipboard(table.concat({
                        math.floor(ColorPicker.Value.R * 255),
                        math.floor(ColorPicker.Value.G * 255),
                        math.floor(ColorPicker.Value.B * 255),
                    }, ", "))
                end)
            end
        end

        --// End \\--
        function ColorPicker:SetHSVFromRGB(Color)
            ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
        end

        function ColorPicker:Display()
            if Library.Unloaded then
                return
            end

            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib)

            Holder.BackgroundColor3 = ColorPicker.Value
            HolderStroke.Color = Library:GetDarkerColor(ColorPicker.Value)
            HolderTransparency.ImageTransparency = (1 - ColorPicker.Transparency)

            SatVipMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1)
            if TransparencyColor then
                TransparencyColor.BackgroundColor3 = ColorPicker.Value
            end

            SatVibCursor.Position = UDim2.fromScale(ColorPicker.Sat, 1 - ColorPicker.Vib)
            HueCursor.Position = UDim2.fromScale(0.5, ColorPicker.Hue)
            if TransparencyCursor then
                TransparencyCursor.Position = UDim2.fromScale(0.5, ColorPicker.Transparency)
            end

            HueBox.Text = "#" .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255),
            }, ", ")
        end

        function ColorPicker:Update()
            ColorPicker:Display()

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value)
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value)
        end

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func
        end

        function ColorPicker:SetValue(HSV, Transparency)
            if typeof(HSV) == "Color3" then
                ColorPicker:SetValueRGB(HSV, Transparency)
                return
            end

            local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3])
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        function ColorPicker:SetValueRGB(Color, Transparency)
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        Holder.MouseButton1Click:Connect(ColorMenu.Toggle)
        Holder.MouseButton2Click:Connect(ContextMenu.Toggle)

        SatVipMap.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) do
                local MinX = SatVipMap.AbsolutePosition.X
                local MaxX = MinX + SatVipMap.AbsoluteSize.X
                local LocationX = math.clamp(Mouse.X, MinX, MaxX)

                local MinY = SatVipMap.AbsolutePosition.Y
                local MaxY = MinY + SatVipMap.AbsoluteSize.Y
                local LocationY = math.clamp(Mouse.Y, MinY, MaxY)

                local OldSat = ColorPicker.Sat
                local OldVib = ColorPicker.Vib
                ColorPicker.Sat = (LocationX - MinX) / (MaxX - MinX)
                ColorPicker.Vib = 1 - ((LocationY - MinY) / (MaxY - MinY))

                if ColorPicker.Sat ~= OldSat or ColorPicker.Vib ~= OldVib then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end)
        HueSelector.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) do
                local Min = HueSelector.AbsolutePosition.Y
                local Max = Min + HueSelector.AbsoluteSize.Y
                local Location = math.clamp(Mouse.Y, Min, Max)

                local OldHue = ColorPicker.Hue
                ColorPicker.Hue = (Location - Min) / (Max - Min)

                if ColorPicker.Hue ~= OldHue then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end)
        if TransparencySelector then
            TransparencySelector.InputBegan:Connect(function(Input: InputObject)
                while IsDragInput(Input) do
                    local Min = TransparencySelector.AbsolutePosition.Y
                    local Max = TransparencySelector.AbsolutePosition.Y + TransparencySelector.AbsoluteSize.Y
                    local Location = math.clamp(Mouse.Y, Min, Max)

                    local OldTransparency = ColorPicker.Transparency
                    ColorPicker.Transparency = (Location - Min) / (Max - Min)

                    if ColorPicker.Transparency ~= OldTransparency then
                        ColorPicker:Update()
                    end

                    RunService.RenderStepped:Wait()
                end
            end)
        end

        HueBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local Success, Color = pcall(Color3.fromHex, HueBox.Text)
            if Success and typeof(Color) == "Color3" then
                ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
            end

            ColorPicker:Update()
        end)
        RgbBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local R, G, B = RgbBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
            if R and G and B then
                ColorPicker:SetHSVFromRGB(Color3.fromRGB(R, G, B))
            end

            ColorPicker:Update()
        end)

        ColorPicker:Display()

        if ParentObj.Addons then
            table.insert(ParentObj.Addons, ColorPicker)
        end

        ColorPicker.Default = ColorPicker.Value

        Options[Idx] = ColorPicker

        return self
    end

    BaseAddons.__index = Funcs
    BaseAddons.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

local BaseGroupbox = {}
do
    local Funcs = {}

    function Funcs:AddDivider(...)
        local Params = select(1, ...)
        local Text
        local MarginTop = 0
        local MarginBottom = 0

        if typeof(Params) == "table" then
            Text = Params.Text
            MarginTop = Params.MarginTop or Params.Margin or 0
            MarginBottom = Params.MarginBottom or Params.Margin or 0
        elseif typeof(Params) == "string" and Params ~= "" then
            Text = Params
        elseif typeof(Params) == "number" then
            MarginTop = Params
            MarginBottom = select(2, ...) or Params
        end

        local Groupbox = self
        local Container = Groupbox.Container
        local BaseHeight = Text and 16 or 8

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, BaseHeight + MarginTop + MarginBottom),
            Parent = Container,
        })

        local InnerHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingTop = UDim.new(0, MarginTop),
            PaddingBottom = UDim.new(0, MarginBottom),
            Parent = Holder,
        })

        if Text then
            local DisplayText = string.upper(tostring(Text))
            local TextLabel = New("TextLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(0, 14),
                Text = DisplayText,
                TextColor3 = "MutedColor",
                FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
                TextSize = 10,
                TextTransparency = 0.2,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = InnerHolder,
            })

            local TextW = math.ceil(TextService:GetTextSize(DisplayText, 10, Enum.Font.GothamBold, Vector2.new(260, 16)).X)
            local HalfGap = math.ceil(TextW * 0.5) + 10

            local LeftLine = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = Color3.fromRGB(76, 76, 92),
                BorderSizePixel = 0,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0.5, -HalfGap, 0, 1),
                Parent = InnerHolder,
            })
            New("UIGradient", {
                Rotation = 0,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.94),
                    NumberSequenceKeypoint.new(0.35, 0.42),
                    NumberSequenceKeypoint.new(1, 0.34),
                }),
                Parent = LeftLine,
            })

            local RightLine = New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = Color3.fromRGB(76, 76, 92),
                BorderSizePixel = 0,
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.new(0.5, -HalfGap, 0, 1),
                Parent = InnerHolder,
            })
            New("UIGradient", {
                Rotation = 0,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.34),
                    NumberSequenceKeypoint.new(0.65, 0.42),
                    NumberSequenceKeypoint.new(1, 0.94),
                }),
                Parent = RightLine,
            })
        else
            local Line = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = Color3.fromRGB(76, 76, 92),
                BorderSizePixel = 0,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(1, 0, 0, 1),
                Parent = InnerHolder,
            })
            New("UIGradient", {
                Rotation = 0,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.94),
                    NumberSequenceKeypoint.new(0.14, 0.42),
                    NumberSequenceKeypoint.new(0.5, 0.32),
                    NumberSequenceKeypoint.new(0.86, 0.42),
                    NumberSequenceKeypoint.new(1, 0.94),
                }),
                Parent = Line,
            })
        end

        Groupbox:Resize()

        local Divider = {
            Holder = Holder,
            Text = Text,
            MarginTop = MarginTop,
            MarginBottom = MarginBottom,
            Type = "Divider",
        }

        table.insert(Groupbox.Elements, Divider)
        return Divider
    end

    function Funcs:AddLabel(...)
        local Data = {}
        local Addons = {}

        local First = select(1, ...)
        local Second = select(2, ...)

        if typeof(First) == "table" or typeof(Second) == "table" then
            local Params = typeof(First) == "table" and First or Second

            Data.Text = Params.Text or ""
            Data.DoesWrap = Params.DoesWrap or false
            Data.Size = Params.Size or 14
            Data.Visible = Params.Visible or true
            Data.Style = Params.Style
            Data.Type = Params.Type
            Data.Color = Params.Color
            Data.Badge = Params.Badge
            Data.BadgeColor = Params.BadgeColor
            Data.BadgeTextColor = Params.BadgeTextColor
            Data.BadgeSize = Params.BadgeSize or 11
            Data.BadgeFont = Params.BadgeFont or Enum.Font.GothamBold
            local defaultFont = Library.Scheme.Font or Font.fromEnum(Enum.Font.GothamMedium)
            Data.Font = Params.Font or defaultFont
            Data.DescFont = Params.DescFont or Params.Font or defaultFont
            Data.DescSize = Params.DescSize or (Data.Size - 1)
            Data.Idx = typeof(Second) == "table" and First or nil
        else
            Data.Text = First or ""
            Data.DoesWrap = Second or false
            Data.Size = 14
            Data.Visible = true
            Data.Idx = select(3, ...) or nil
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Label = {
            Text = Data.Text,
            DoesWrap = Data.DoesWrap,

            Addons = Addons,

            Visible = Data.Visible,
            Type = "Label",
        }

        local CardFrame
        local CardColorBar
        local BadgeLabel, TitleLabel, DescLabel, renderDescription

        if Data.Style == "Card" then
            local cardColorMap = {
                Info = Color3.fromRGB(140, 175, 245),
                Success = Color3.fromRGB(110, 215, 160),
                Warning = Color3.fromRGB(245, 195, 85),
                Error = Color3.fromRGB(240, 115, 120),
                Default = Color3.fromRGB(200, 200, 214),
            }
            local rawAccent = Data.BadgeColor or Data.Color or cardColorMap[Data.Type] or cardColorMap.Default
            local h, s, v = rawAccent:ToHSV()
            local softAccent = Color3.fromHSV(h, math.min(s, 0.52), math.max(v, 0.88))

            CardFrame = New("Frame", {
                BackgroundColor3 = Color3.new(1, 1, 1),
                ClipsDescendants = false,
                Size = Data.Badge and UDim2.new(1, 0, 0, 0) or UDim2.new(1, 0, 0, 32),
                AutomaticSize = Data.Badge and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
                Parent = Container,
            })
            Library:ApplyCardSheen(CardFrame, Color3.fromRGB(28, 28, 35), Color3.fromRGB(19, 19, 24))
            New("UICorner", { CornerRadius = UDim.new(0, 7), Parent = CardFrame })
            Library:ApplyRimStroke(CardFrame, Color3.fromRGB(68, 68, 82), Color3.fromRGB(30, 30, 38), 1, 0)

            if Data.Badge then
                local titleText, descText
                local firstNewline = Label.Text:find("\n")
                if firstNewline then
                    titleText = Label.Text:sub(1, firstNewline - 1)
                    descText = Label.Text:sub(firstNewline + 1)
                else
                    titleText = Label.Text
                    descText = ""
                end

                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 11),
                    PaddingRight = UDim.new(0, 11),
                    PaddingTop = UDim.new(0, 10),
                    PaddingBottom = UDim.new(0, 10),
                    Parent = CardFrame,
                })

                local CardContent = New("Frame", {
                    Name = "CardContent",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    Parent = CardFrame,
                })
                New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = CardContent })

                local HeaderFrame = New("Frame", {
                    Name = "HeaderFrame",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 20),
                    LayoutOrder = 1,
                    Parent = CardContent,
                })

                CardColorBar = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    Size = UDim2.fromOffset(6, 6),
                    BackgroundColor3 = softAccent,
                    Parent = HeaderFrame,
                })
                New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = CardColorBar })

                local BadgeFrame = New("Frame", {
                    Name = "BadgeFrame",
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.fromScale(1, 0.5),
                    AutomaticSize = Enum.AutomaticSize.X,
                    Size = UDim2.fromOffset(0, 18),
                    BackgroundColor3 = softAccent,
                    BackgroundTransparency = 0.88,
                    Parent = HeaderFrame,
                })
                New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = BadgeFrame })
                New("UIStroke", { Color = softAccent, Thickness = 1, Transparency = 0.48, Parent = BadgeFrame })
                New("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7), Parent = BadgeFrame })
                BadgeLabel = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.X,
                    Size = UDim2.fromScale(0, 1),
                    BackgroundTransparency = 1,
                    Text = tostring(Data.Badge),
                    TextColor3 = softAccent,
                    TextSize = 10,
                    FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
                    Parent = BadgeFrame,
                })

                TitleLabel = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(13, 0),
                    Size = UDim2.new(1, -86, 1, 0),
                    Text = titleText,
                    TextColor3 = Color3.fromRGB(242, 242, 248),
                    TextSize = 12,
                    FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = HeaderFrame,
                })

                renderDescription = function(dText)
                    for _, child in CardContent:GetChildren() do
                        if child:IsA("Frame") and child.Name == "RowFrame" then child:Destroy() end
                    end
                    local idx = 0
                    for line in dText:gmatch("[^\r\n]+") do
                        local cleaned = line:gsub("^%s*•%s*", ""):match("^%s*(.-)%s*$")
                        if cleaned and cleaned ~= "" then
                            idx += 1
                            local RowFrame = New("Frame", {
                                Name = "RowFrame",
                                BackgroundTransparency = 1,
                                Size = UDim2.new(1, 0, 0, 15),
                                LayoutOrder = idx + 1,
                                Parent = CardContent,
                            })
                            local subDot = New("Frame", {
                                AnchorPoint = Vector2.new(0, 0.5),
                                Position = UDim2.new(0, 2, 0.5, 0),
                                Size = UDim2.fromOffset(3, 3),
                                BackgroundColor3 = Color3.fromRGB(115, 115, 128),
                                Parent = RowFrame,
                            })
                            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = subDot })
                            New("TextLabel", {
                                BackgroundTransparency = 1,
                                Position = UDim2.fromOffset(12, 0),
                                Size = UDim2.new(1, -12, 1, 0),
                                Text = cleaned,
                                TextColor3 = Color3.fromRGB(168, 168, 182),
                                TextSize = 11,
                                RichText = true,
                                TextXAlignment = Enum.TextXAlignment.Left,
                                TextTruncate = Enum.TextTruncate.AtEnd,
                                Parent = RowFrame,
                            })
                        end
                    end
                end
                renderDescription(descText)
            end
        end

        local TextLabel
        if not Data.Badge then
            TextLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = Data.Style == "Card" and UDim2.new(0, 12, 0, 6) or UDim2.fromScale(0, 0),
                Size = Data.Style == "Card" and UDim2.new(1, -24, 1, -12) or UDim2.new(1, 0, 0, 18),
                Text = Label.Text,
                TextSize = Data.Size,
                TextWrapped = Label.DoesWrap,
                TextXAlignment = Groupbox.IsKeyTab and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
                Parent = CardFrame or Container,
            })
        end

        function Label:SetVisible(Visible: boolean)
            Label.Visible = Visible
            if TextLabel then TextLabel.Visible = Label.Visible end
            if CardFrame then CardFrame.Visible = Label.Visible end
            Groupbox:Resize()
        end

        function Label:SetColor(Color: Color3)
            if CardColorBar then CardColorBar.BackgroundColor3 = Color end
        end

        function Label:SetText(Text: string)
            Label.Text = Text
            if BadgeLabel then
                local titleText, descText
                local firstNewline = Text:find("\n")
                if firstNewline then
                    titleText = Text:sub(1, firstNewline - 1)
                    descText = Text:sub(firstNewline + 1)
                else
                    titleText = Text
                    descText = ""
                end
                TitleLabel.Text = titleText
                renderDescription(descText)
            else
                TextLabel.Text = Text
                if Label.DoesWrap then
                    local _, Y = Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
                    TextLabel.Size = Data.Style == "Card" and UDim2.new(1, -24, 0, Y) or UDim2.new(1, 0, 0, Y + 4)
                    if CardFrame then CardFrame.Size = UDim2.new(1, 0, 0, Y + 12) end
                end
            end
            Groupbox:Resize()
        end

        if not Data.Badge then
            if Label.DoesWrap then
                local _, Y = Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
                TextLabel.Size = Data.Style == "Card" and UDim2.new(1, -24, 0, Y) or UDim2.new(1, 0, 0, Y + 4)
                if CardFrame then CardFrame.Size = UDim2.new(1, 0, 0, Y + 12) end
                local Last = TextLabel.AbsoluteSize
                TextLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                    if TextLabel.AbsoluteSize == Last then return end
                    local _, Y = Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
                    TextLabel.Size = Data.Style == "Card" and UDim2.new(1, -24, 0, Y) or UDim2.new(1, 0, 0, Y + 4)
                    if CardFrame then CardFrame.Size = UDim2.new(1, 0, 0, Y + 12) end
                    Last = TextLabel.AbsoluteSize
                    Groupbox:Resize()
                end)
            else
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    Padding = UDim.new(0, 6),
                    Parent = TextLabel,
                })
            end
        end

        Groupbox:Resize()

        Label.TextLabel = TitleLabel or TextLabel
        Label.Container = Container
        if not Data.DoesWrap then
            setmetatable(Label, BaseAddons)
        end

        Label.Holder = CardFrame or TextLabel
        table.insert(Groupbox.Elements, Label)

        if Data.Idx then
            Labels[Data.Idx] = Label
        else
            table.insert(Labels, Label)
        end

        return Label
    end

    function Funcs:AddButton(...)
        local function GetInfo(...)
            local Info = {}

            local First = select(1, ...)
            local Second = select(2, ...)

            if typeof(First) == "table" or typeof(Second) == "table" then
                local Params = typeof(First) == "table" and First or Second

                Info.Text = Params.Text or ""
                Info.Func = Params.Func or Params.Callback or function() end
                Info.DoubleClick = Params.DoubleClick

                Info.Tooltip = Params.Tooltip
                Info.DisabledTooltip = Params.DisabledTooltip

                Info.Risky = Params.Risky or false
                Info.Disabled = Params.Disabled or false
                Info.Visible = Params.Visible or true
                Info.Idx = typeof(Second) == "table" and First or nil
            else
                Info.Text = First or ""
                Info.Func = Second or function() end
                Info.DoubleClick = false

                Info.Tooltip = nil
                Info.DisabledTooltip = nil

                Info.Risky = false
                Info.Disabled = false
                Info.Visible = true
                Info.Idx = select(3, ...) or nil
            end

            return Info
        end
        local Info = GetInfo(...)

        local Groupbox = self
        local Container = Groupbox.Container

        local Button = {
            Text = Info.Text,
            Func = Info.Func,
            DoubleClick = Info.DoubleClick,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Tween = nil,
            Type = "Button",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 28),
            Parent = Container,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = Holder,
        })

        local function GetDefaultBtnBg()
            return Library.Scheme.MainColor
        end
        local HOVER_BTN_BG = Color3.fromRGB(32, 32, 40)
        local PRESS_BTN_BG = Color3.fromRGB(44, 44, 56)
        local DEFAULT_TEXT_TRANS = 0.4

        local function CreateButton(Button)
            local Base = New("TextButton", {
                Active = not Button.Disabled,
                AutoButtonColor = false,
                BackgroundColor3 = Button.Disabled and Library.Scheme.BackgroundColor or GetDefaultBtnBg(),
                Size = UDim2.fromScale(1, 1),
                Text = "<b>" .. tostring(Button.Text) .. "</b>",
                TextColor3 = Color3.fromRGB(242, 242, 248),
                TextSize = 12,
                TextTransparency = Button.Disabled and 0.8 or DEFAULT_TEXT_TRANS,
                Visible = Button.Visible,
                Parent = Holder,
            })
            local Stroke = Library:ApplyRimStroke(Base, Color3.fromRGB(78, 78, 92), Color3.fromRGB(36, 36, 44), 1, Button.Disabled and 0.5 or 0)
            New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = Base })
            return Base, Stroke
        end

        local function InitEvents(Button)
            local isPressed = false
            local bgTween = nil

            local function setVisual(bgColor, textTrans, duration)
                if bgTween then bgTween:Cancel() end
                bgTween = TweenService:Create(Button.Base, TweenInfo.new(duration or 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    BackgroundColor3 = bgColor,
                    TextTransparency = textTrans,
                })
                bgTween:Play()
            end

            Button.Base.MouseEnter:Connect(function()
                if Button.Disabled then return end
                if not isPressed then
                    setVisual(HOVER_BTN_BG, 0, 0.14)
                end
            end)
            Button.Base.MouseLeave:Connect(function()
                if Button.Disabled then return end
                isPressed = false
                setVisual(GetDefaultBtnBg(), DEFAULT_TEXT_TRANS, 0.14)
            end)
            Button.Base.InputBegan:Connect(function(input)
                if Button.Disabled then return end
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    isPressed = true
                    setVisual(PRESS_BTN_BG, 0, 0.07)
                    input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End and isPressed then
                            isPressed = false
                            setVisual(GetDefaultBtnBg(), DEFAULT_TEXT_TRANS, 0.16)
                        end
                    end)
                end
            end)

            Button.Base.MouseButton1Click:Connect(function()
                if Button.Disabled or Button.Locked then
                    return
                end

                if Button.DoubleClick then
                    Button.Locked = true

                    Button.Base.Text = "Are you sure?"
                    Button.Base.TextColor3 = Library.Scheme.AccentColor
                    Library.Registry[Button.Base].TextColor3 = "AccentColor"

                    local Clicked = WaitForEvent(Button.Base.MouseButton1Click, 0.5)

                    Button.Base.Text = Button.Text
                    Button.Base.TextColor3 = Button.Risky and Library.Scheme.RedColor or Library.Scheme.FontColor
                    Library.Registry[Button.Base].TextColor3 = Button.Risky and "RedColor" or "FontColor"

                    if Clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    RunService.RenderStepped:Wait()
                    Button.Locked = false
                    return
                end

                Library:SafeCallback(Button.Func)
            end)
        end

        Button.Base, Button.Stroke = CreateButton(Button)
        InitEvents(Button)

        function Button:AddButton(...)
            local Info = GetInfo(...)

            local SubButton = {
                Text = Info.Text,
                Func = Info.Func,
                DoubleClick = Info.DoubleClick,

                Tooltip = Info.Tooltip,
                DisabledTooltip = Info.DisabledTooltip,
                TooltipTable = nil,

                Risky = Info.Risky,
                Disabled = Info.Disabled,
                Visible = Info.Visible,

                Tween = nil,
                Type = "SubButton",
            }

            Button.SubButton = SubButton
            SubButton.Base, SubButton.Stroke = CreateButton(SubButton)
            InitEvents(SubButton)

            function SubButton:UpdateColors()
                if Library.Unloaded then
                    return
                end

                StopTween(SubButton.Tween)

                SubButton.Base.BackgroundColor3 = SubButton.Disabled and Library.Scheme.BackgroundColor
                    or Library.Scheme.MainColor
                SubButton.Base.TextTransparency = SubButton.Disabled and 0.8 or 0.4
                SubButton.Stroke.Transparency = SubButton.Disabled and 0.5 or 0

                Library.Registry[SubButton.Base].BackgroundColor3 = SubButton.Disabled and "BackgroundColor"
                    or "MainColor"
            end

            function SubButton:SetDisabled(Disabled: boolean)
                SubButton.Disabled = Disabled

                if SubButton.TooltipTable then
                    SubButton.TooltipTable.Disabled = SubButton.Disabled
                end

                SubButton.Base.Active = not SubButton.Disabled
                SubButton:UpdateColors()
            end

            function SubButton:SetVisible(Visible: boolean)
                SubButton.Visible = Visible

                SubButton.Base.Visible = SubButton.Visible
                Groupbox:Resize()
            end

            function SubButton:SetText(Text: string)
                SubButton.Text = Text
                SubButton.Base.Text = Text
            end

            if typeof(SubButton.Tooltip) == "string" or typeof(SubButton.DisabledTooltip) == "string" then
                SubButton.TooltipTable =
                    Library:AddTooltip(SubButton.Tooltip, SubButton.DisabledTooltip, SubButton.Base)
                SubButton.TooltipTable.Disabled = SubButton.Disabled
            end

            if SubButton.Risky then
                SubButton.Base.TextColor3 = Library.Scheme.RedColor
                Library.Registry[SubButton.Base].TextColor3 = "RedColor"
            end

            SubButton:UpdateColors()

            if Info.Idx then
                Buttons[Info.Idx] = SubButton
            else
                table.insert(Buttons, SubButton)
            end

            return SubButton
        end

        function Button:UpdateColors()
            if Library.Unloaded then
                return
            end

            StopTween(Button.Tween)

            Button.Base.BackgroundColor3 = Button.Disabled and Library.Scheme.BackgroundColor
                or Library.Scheme.MainColor
            Button.Base.TextTransparency = Button.Disabled and 0.8 or 0.4
            Button.Stroke.Transparency = Button.Disabled and 0.5 or 0

            Library.Registry[Button.Base].BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor"
        end

        function Button:SetDisabled(Disabled: boolean)
            Button.Disabled = Disabled

            if Button.TooltipTable then
                Button.TooltipTable.Disabled = Button.Disabled
            end

            Button.Base.Active = not Button.Disabled
            Button:UpdateColors()
        end

        function Button:SetVisible(Visible: boolean)
            Button.Visible = Visible

            Holder.Visible = Button.Visible
            Groupbox:Resize()
        end

        function Button:SetText(Text: string)
            Button.Text = Text
            Button.Base.Text = Text
        end

        if typeof(Button.Tooltip) == "string" or typeof(Button.DisabledTooltip) == "string" then
            Button.TooltipTable = Library:AddTooltip(Button.Tooltip, Button.DisabledTooltip, Button.Base)
            Button.TooltipTable.Disabled = Button.Disabled
        end

        if Button.Risky then
            Button.Base.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Button.Base].TextColor3 = "RedColor"
        end

        Button:UpdateColors()
        Groupbox:Resize()

        Button.Holder = Holder
        table.insert(Groupbox.Elements, Button)

        if Info.Idx then
            Buttons[Info.Idx] = Button
        else
            table.insert(Buttons, Button)
        end

        return Button
    end

    function Funcs:AddProfileCard(Idx, Info)
        if typeof(Idx) == "table" then
            Info = Idx
            Idx = nil
        end
        Info = Library:Validate(Info, Templates.ProfileCard)

        local Groupbox = self
        local Container = Groupbox.Container
        local LocalPlayer = game.Players.LocalPlayer
        
        local Card = {
            Visible = Info.Visible,
            Type = "ProfileCard",
        }

        if Info.DisplayName == "" then
            Info.DisplayName = LocalPlayer.DisplayName
        end
        if Info.Username == "" then
            Info.Username = "@" .. LocalPlayer.Name
        end

        local detectClient = "None"
        if Info.Client ~= "None" then
            detectClient = Info.Client
        elseif Info.Executor ~= "None" then
            detectClient = Info.Executor
        elseif identifyexecutor then
            detectClient = identifyexecutor()
        end

        local keyTypeVal = "Free"
        if Info.KeyType ~= "Free" then
            keyTypeVal = Info.KeyType
        elseif Info.Key ~= "Free" then
            keyTypeVal = Info.Key
        end

        local defaultAvatar = "rbxassetid://10433222384"
        local hasCustomAvatar = (Info.Avatar ~= "")
        local avatarImageId = hasCustomAvatar and Info.Avatar or defaultAvatar

        local BaseY = Info.Expiry and 126 or 112

        local CardFrame = New("Frame", {
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 0.3,
            Size = UDim2.new(1, 0, 0, BaseY),
            Visible = Card.Visible,
            Parent = Container,
        })
        table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, 4), Parent = CardFrame }))
        Library:AddOutline(CardFrame)

        local AccountView = New("Frame", {
            Name = "AccountView",
            Size = UDim2.new(1, 0, 0, BaseY),
            BackgroundTransparency = 1,
            Parent = CardFrame,
        })

        local AvatarHolder = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 0.5,
            Position = UDim2.fromOffset(10, 10),
            Size = UDim2.fromOffset(56, 56),
            Parent = AccountView,
        })
        table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = AvatarHolder }))
        New("UIStroke", {
            Color = "AccentColor",
            Thickness = 1.5,
            Transparency = 0.3,
            Parent = AvatarHolder,
        })

        local AvatarImage = New("ImageLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.05, 0.05),
            Size = UDim2.fromScale(0.9, 0.9),
            Image = avatarImageId,
            Parent = AvatarHolder,
        })
        table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = AvatarImage }))

        if not hasCustomAvatar then
            task.spawn(function()
                local success, content, isReady = pcall(function()
                    return game.Players:GetUserThumbnailAsync(
                        LocalPlayer.UserId,
                        Enum.ThumbnailType.HeadShot,
                        Enum.ThumbnailSize.Size100x100
                    )
                end)
                if success and isReady then
                    AvatarImage.Image = content
                end
            end)
        end

        local InfoStack = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(76, 12),
            Size = UDim2.new(1, -86, 0, 50),
            Parent = AccountView,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 2),
            Parent = InfoStack,
        })

        local DisplayNameLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Info.DisplayName,
            TextSize = 14,
            Font = Enum.Font.GothamMedium,
            TextColor3 = "FontColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = InfoStack,
        })

        local UsernameLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 11),
            Text = Info.Username,
            TextSize = 11,
            Font = Enum.Font.GothamMedium,
            TextColor3 = "FontColor",
            TextTransparency = 0.5,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = InfoStack,
        })

        local RoleText = Info.Role
        local RoleBadge = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.XY,
            BackgroundColor3 = "AccentColor",
            BackgroundTransparency = 0.85,
            Visible = Info.Role ~= "",
            Parent = InfoStack,
        })
        table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = RoleBadge }))
        New("UIStroke", {
            Color = "AccentColor",
            Thickness = 1,
            Transparency = 0.5,
            Parent = RoleBadge,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 2),
            PaddingBottom = UDim.new(0, 2),
            Parent = RoleBadge,
        })
        local BadgeLabel = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.XY,
            BackgroundTransparency = 1,
            Text = RoleText,
            TextSize = 10,
            Font = Enum.Font.GothamMedium,
            TextColor3 = "AccentColor",
            Parent = RoleBadge,
        })

        local Divider = Library:MakeLine(AccountView, {
            Position = UDim2.fromOffset(10, 76),
            Size = UDim2.new(1, -20, 0, 1),
        })

        local StatsGrid = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 84),
            Size = UDim2.new(1, -24, 0, Info.Expiry and 38 or 24),
            Parent = AccountView,
        })
        
        local StatKey = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0.5, 0, 0, 12),
            Text = "Key: " .. tostring(keyTypeVal),
            TextSize = 11,
            Font = Enum.Font.GothamMedium,
            TextColor3 = "FontColor",
            TextTransparency = 0.35,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = StatsGrid,
        })

        local StatClient = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.new(0.5, 0, 0, 12),
            Text = "Client: " .. tostring(detectClient),
            TextSize = 11,
            Font = Enum.Font.GothamMedium,
            TextColor3 = "FontColor",
            TextTransparency = 0.35,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = StatsGrid,
        })

        local StatExpiry
        if Info.Expiry then
            StatExpiry = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 16),
                Size = UDim2.new(1, 0, 0, 12),
                Text = "Expires: " .. tostring(Info.Expiry),
                TextSize = 11,
                Font = Enum.Font.GothamMedium,
                TextColor3 = "FontColor",
                TextTransparency = 0.35,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = StatsGrid,
            })
        end

        local BottomDivider = Library:MakeLine(CardFrame, {
            Position = UDim2.fromOffset(10, BaseY),
            Size = UDim2.new(1, -20, 0, 1),
            Visible = false,
        })

        local ButtonRowHeight = 54

        local ButtonsHolder = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, BaseY + 1),
            Size = UDim2.new(1, 0, 0, ButtonRowHeight),
            Visible = false,
            Parent = CardFrame,
        })

        local GridLayout = New("UIGridLayout", {
            CellSize = UDim2.new(1/3, 0, 0, ButtonRowHeight),
            CellPadding = UDim2.new(0, 0, 0, 0),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ButtonsHolder,
        })

        Card.Tabs = {}

        function Card:UpdateHeight()
            local activeHeight = BaseY
            
            if not AccountView.Visible then
                for _, t in ipairs(Card.Tabs) do
                    if t.Container.Visible then
                        local listLayout = t.Container:FindFirstChildOfClass("UIListLayout")
                        if listLayout then
                            activeHeight = math.max(BaseY, listLayout.AbsoluteContentSize.Y + 20)
                        end
                        t.Container.Size = UDim2.new(1, 0, 0, activeHeight)
                        break
                    end
                end
            end
            
            BottomDivider.Position = UDim2.fromOffset(10, activeHeight)
            
            local btnCount = #Card.Buttons
            local rows = (btnCount <= 5) and 1 or math.ceil(btnCount / 3)
            if btnCount <= 5 and btnCount > 0 then
                GridLayout.CellSize = UDim2.new(1 / btnCount, 0, 0, ButtonRowHeight)
            else
                GridLayout.CellSize = UDim2.new(1 / 3, 0, 0, ButtonRowHeight)
            end
            
            local holderHeight = rows * ButtonRowHeight
            ButtonsHolder.Position = UDim2.fromOffset(0, activeHeight + 1)
            ButtonsHolder.Size = UDim2.new(1, 0, 0, holderHeight)
            CardFrame.Size = UDim2.new(1, 0, 0, activeHeight + holderHeight + 1)
            Groupbox:Resize()
        end

        function Card:AddTab(TabInfo)
            TabInfo = Library:Validate(TabInfo, {
                Name = "",
                Icon = ""
            })

            local TabContent = New("Frame", {
                Name = TabInfo.Name .. "View",
                Size = UDim2.new(1, 0, 0, BaseY),
                BackgroundTransparency = 1,
                Visible = false,
                Parent = CardFrame,
            })
            
            local TabList = New("UIListLayout", {
                Padding = UDim.new(0, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = TabContent,
            })
            
            local TabPadding = New("UIPadding", {
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 10),
                PaddingTop = UDim.new(0, 10),
                PaddingBottom = UDim.new(0, 10),
                Parent = TabContent,
            })

            local TabSubGroup = {
                Container = TabContent,
                Elements = {},
                Resize = function()
                    Card:UpdateHeight()
                    Groupbox:Resize()
                end,
            }
            
            TabList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                Card:UpdateHeight()
                Groupbox:Resize()
            end)

            for k, v in pairs(Funcs) do
                if typeof(v) == "function" then
                    TabSubGroup[k] = function(self, ...)
                        return v(TabSubGroup, ...)
                    end
                end
            end
            Card:AddButton({
                Name = TabInfo.Name,
                Icon = TabInfo.Icon,
                Callback = function()
                    AccountView.Visible = false
                    for _, t in ipairs(Card.Tabs) do
                        t.Container.Visible = false
                    end
                    TabContent.Visible = true
                    task.defer(function()
                        Card:UpdateHeight()
                    end)
                end
            })

            table.insert(Card.Tabs, TabSubGroup)

            return TabSubGroup
        end

        Card.Buttons = {}

        function Card:AddButton(BtnInfo)
            BtnInfo = Library:Validate(BtnInfo, {
                Name = "",
                Icon = "",
                Callback = function() end
            })

            if #Card.Buttons == 0 then
                BottomDivider.Visible = true
                ButtonsHolder.Visible = true
            end

            local btn = New("TextButton", {
                Name = BtnInfo.Name,
                BackgroundTransparency = 1,
                Size = UDim2.new(1/3, 0, 0, ButtonRowHeight),
                Text = "",
                Parent = ButtonsHolder,
            })
            
            table.insert(Card.Buttons, btn)

            local btnCount = #Card.Buttons
            local rows = (btnCount <= 5) and 1 or math.ceil(btnCount / 3)
            local holderHeight = rows * ButtonRowHeight
            ButtonsHolder.Size = UDim2.new(1, 0, 0, holderHeight)
            Card:UpdateHeight()
            Groupbox:Resize()

            local icon = New("ImageLabel", {
                Name = "Icon",
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.new(0.5, 0, 0, 8),
                Size = UDim2.fromOffset(16, 16),
                BackgroundTransparency = 1,
                ImageColor3 = "FontColor",
                ImageTransparency = 0.35,
                Parent = btn,
            })
            
            local iconData = Library:GetCustomIcon(BtnInfo.Icon)
            if iconData then
                icon.Image = iconData.Url
                icon.ImageRectOffset = iconData.ImageRectOffset
                icon.ImageRectSize = iconData.ImageRectSize
            end
            
            local lbl = New("TextLabel", {
                Name = "Label",
                Size = UDim2.new(1, 0, 0, 12),
                Position = UDim2.new(0, 0, 0, 28),
                BackgroundTransparency = 1,
                Text = BtnInfo.Name,
                TextSize = 10,
                Font = Enum.Font.GothamMedium,
                TextColor3 = "FontColor",
                TextTransparency = 0.35,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = btn,
            })
            
            local isDefault = (#Card.Buttons == 1)
            btn:SetAttribute("Active", isDefault)

            if isDefault then
                icon.ImageColor3 = Library.Scheme.AccentColor
                icon.ImageTransparency = 0
                lbl.TextColor3 = Library.Scheme.AccentColor
                lbl.TextTransparency = 0
            end

            btn.MouseEnter:Connect(function()
                if not btn:GetAttribute("Active") then
                    TweenService:Create(icon, TweenInfo.new(0.15), { ImageColor3 = Library.Scheme.AccentColor, ImageTransparency = 0 }):Play()
                    TweenService:Create(lbl, TweenInfo.new(0.15), { TextColor3 = Library.Scheme.AccentColor, TextTransparency = 0 }):Play()
                end
            end)
            btn.MouseLeave:Connect(function()
                if not btn:GetAttribute("Active") then
                    TweenService:Create(icon, TweenInfo.new(0.15), { ImageColor3 = Library.Scheme.FontColor, ImageTransparency = 0.35 }):Play()
                    TweenService:Create(lbl, TweenInfo.new(0.15), { TextColor3 = Library.Scheme.FontColor, TextTransparency = 0.35 }):Play()
                end
            end)
            
            btn.MouseButton1Click:Connect(function()
                for _, b in ipairs(Card.Buttons) do
                    b:SetAttribute("Active", false)
                    local bIcon = b:FindFirstChild("Icon")
                    local bLbl = b:FindFirstChild("Label")
                    if bIcon and bLbl then
                        TweenService:Create(bIcon, TweenInfo.new(0.15), { ImageColor3 = Library.Scheme.FontColor, ImageTransparency = 0.35 }):Play()
                        TweenService:Create(bLbl, TweenInfo.new(0.15), { TextColor3 = Library.Scheme.FontColor, TextTransparency = 0.35 }):Play()
                    end
                end

                btn:SetAttribute("Active", true)
                TweenService:Create(icon, TweenInfo.new(0.15), { ImageColor3 = Library.Scheme.AccentColor, ImageTransparency = 0 }):Play()
                TweenService:Create(lbl, TweenInfo.new(0.15), { TextColor3 = Library.Scheme.AccentColor, TextTransparency = 0 }):Play()

                pcall(BtnInfo.Callback)
            end)
        end

        Card:AddButton({
            Name = Info.AccountName,
            Icon = Info.AccountIcon,
            Callback = function()
                AccountView.Visible = true
                for _, t in ipairs(Card.Tabs) do
                    t.Container.Visible = false
                end
                task.defer(function()
                    Card:UpdateHeight()
                end)
            end
        })

        function Card:SetVisible(Visible)
            Card.Visible = Visible
            CardFrame.Visible = Visible
            Groupbox:Resize()
        end

        function Card:SetRole(NewRole)
            BadgeLabel.Text = NewRole
        end

        function Card:UpdateClient(NewClient)
            StatClient.Text = "Client: " .. NewClient
        end

        function Card:SetExpiry(NewExpiry)
            if not StatExpiry then
                CardFrame.Size = UDim2.new(1, 0, 0, 130)
                StatsGrid.Size = UDim2.new(1, -24, 0, 38)
                StatExpiry = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, 16),
                    Size = UDim2.new(1, 0, 0, 12),
                    Text = "Expires: " .. tostring(NewExpiry),
                    TextSize = 11,
                    Font = Enum.Font.GothamMedium,
                    TextColor3 = "FontColor",
                    TextTransparency = 0.35,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = StatsGrid,
                })
                Groupbox:Resize()
            else
                StatExpiry.Text = "Expires: " .. tostring(NewExpiry)
            end
        end

        table.insert(Groupbox.Elements, Card)
        Groupbox:Resize()

        if Idx then
            Library.Options[Idx] = Card
        end

        return Card
    end

    function Funcs:AddGameInfo(Idx, Info)
        if typeof(Idx) == "table" then
            Info = Idx
            Idx = nil
        end
        Info = Library:Validate(Info, Templates.GameInfo)

        local Groupbox = self
        local Container = Groupbox.Container

        local GameInfo = {
            Visible = Info.Visible,
            Type = "GameInfo",
        }

        local PlaceId = Info.PlaceId or game.PlaceId
        local UniverseId = Info.UniverseId or game.GameId
        local PlaceVersion = Info.PlaceVersion or game.PlaceVersion
        local JobId = Info.JobId or game.JobId

        local CardHeight = Info.ShowActions and 126 or 84
        local Holder = New("Frame", {
            Name = "GameInfoCard",
            BackgroundColor3 = "BackgroundColor",
            Size = UDim2.new(1, 0, 0, CardHeight),
            Visible = GameInfo.Visible,
            Parent = Container,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Holder })
        New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = Holder })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 12),
            PaddingRight = UDim.new(0, 12),
            PaddingTop = UDim.new(0, 12),
            PaddingBottom = UDim.new(0, 12),
            Parent = Holder,
        })

        local TopRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 56),
            Parent = Holder,
        })

        local IconSize = 52
        local IconOffset = 0
        if Info.ShowIcon then
            local IconImage = New("ImageLabel", {
                Name = "GameIcon",
                Size = UDim2.fromOffset(IconSize, IconSize),
                Position = UDim2.fromOffset(0, 2),
                BackgroundTransparency = 0,
                BackgroundColor3 = "SurfaceColor",
                Image = "rbxthumb://type=GameIcon&id=" .. tostring(UniverseId) .. "&w=150&h=150",
                ScaleType = Enum.ScaleType.Crop,
                Parent = TopRow,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = IconImage })
            New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = IconImage })
            Library:AddToRegistry(IconImage, { BackgroundColor3 = "SurfaceColor" })
            IconOffset = IconSize + 12
        end

        local GameNameLabel = New("TextLabel", {
            Name = "GameName",
            Position = UDim2.fromOffset(IconOffset, 2),
            Size = UDim2.new(1, -IconOffset, 0, 18),
            BackgroundTransparency = 1,
            Text = "<b>" .. tostring(Info.GameName or "Loading...") .. "</b>",
            TextSize = 13,
            TextColor3 = "FontColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = TopRow,
        })
        Library:AddToRegistry(GameNameLabel, { TextColor3 = "FontColor" })

        local SubtitleText = Info.Creator and ("by " .. tostring(Info.Creator)) or ("v" .. tostring(PlaceVersion))
        local SubtitleLabel = New("TextLabel", {
            Name = "GameSubtitle",
            Position = UDim2.fromOffset(IconOffset, 22),
            Size = UDim2.new(1, -IconOffset, 0, 14),
            BackgroundTransparency = 1,
            Text = SubtitleText,
            TextSize = 11,
            TextColor3 = "MutedColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = TopRow,
        })
        Library:AddToRegistry(SubtitleLabel, { TextColor3 = "MutedColor" })

        local MetaLabel = New("TextLabel", {
            Name = "GameMeta",
            Position = UDim2.fromOffset(IconOffset, 38),
            Size = UDim2.new(1, -IconOffset, 0, 14),
            BackgroundTransparency = 1,
            Text = Info.ShowPlaceVersion and ("Place " .. tostring(PlaceId) .. " • v" .. tostring(PlaceVersion)) or ("Place " .. tostring(PlaceId)),
            TextSize = 10,
            TextColor3 = "MutedColor",
            TextTransparency = 0.25,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = TopRow,
        })
        Library:AddToRegistry(MetaLabel, { TextColor3 = "MutedColor" })

        if not Info.GameName and PlaceId and PlaceId > 0 then
            task.spawn(function()
                pcall(function()
                    local productInfo = game:GetService("MarketplaceService"):GetProductInfo(PlaceId)
                    if productInfo then
                        if productInfo.Name then
                            GameNameLabel.Text = "<b>" .. tostring(productInfo.Name) .. "</b>"
                        end
                        if productInfo.Creator and productInfo.Creator.Name and not Info.Creator then
                            SubtitleLabel.Text = "by " .. tostring(productInfo.Creator.Name)
                        end
                    end
                end)
            end)
        end

        if Info.ShowActions then
            local ActionsRow = New("Frame", {
                Name = "ActionsRow",
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.fromScale(0, 1),
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundTransparency = 1,
                Parent = Holder,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalFlex = Enum.UIFlexAlignment.Fill,
                Padding = UDim.new(0, 6),
                Parent = ActionsRow,
            })

            local function AddActionBtn(iconName, tip, callback)
                local btn = New("TextButton", {
                    BackgroundColor3 = "SurfaceColor",
                    Size = UDim2.new(0.25, -4, 1, 0),
                    Text = "",
                    Parent = ActionsRow,
                })
                New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = btn })
                local st = New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = btn })
                local icon = Library:GetCustomIcon(iconName)
                if icon then
                    local img = New("ImageLabel", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                        Size = UDim2.fromOffset(15, 15),
                        BackgroundTransparency = 1,
                        Image = icon.Url,
                        ImageColor3 = "FontColor",
                        ImageRectOffset = icon.ImageRectOffset,
                        ImageRectSize = icon.ImageRectSize,
                        ImageTransparency = 0.2,
                        Parent = btn,
                    })
                    Library:AddToRegistry(img, { ImageColor3 = "FontColor" })
                end
                btn.MouseEnter:Connect(function()
                    TweenService:Create(st, Library.TweenInfo, { Color = Library.Scheme.AccentColor }):Play()
                end)
                btn.MouseLeave:Connect(function()
                    TweenService:Create(st, Library.TweenInfo, { Color = Library.Scheme.OutlineColor }):Play()
                end)
                btn.MouseButton1Click:Connect(function()
                    if callback then callback() end
                end)
                if tip then
                    Library:AddTooltip(tip, nil, btn)
                end
            end

            AddActionBtn("refresh-cw", "Rejoin Server", function()
                if Info.OnRejoin then
                    Info.OnRejoin()
                else
                    pcall(function()
                        game:GetService("TeleportService"):TeleportToPlaceInstance(PlaceId, JobId, Players.LocalPlayer)
                    end)
                end
            end)
            AddActionBtn("shuffle", "Server Hop", function()
                if Info.OnServerHop then
                    Info.OnServerHop()
                else
                    pcall(function()
                        Library:Notify({ Title = "Server Hop", Description = "Searching for another server...", Time = 2.5 })
                    end)
                end
            end)
            AddActionBtn("users", "Copy Place ID", function()
                if setclipboard then pcall(setclipboard, tostring(PlaceId)) end
                pcall(function()
                    Library:Notify({ Title = "Copied Place ID", Description = tostring(PlaceId), Time = 2 })
                end)
            end)
            AddActionBtn("copy", "Copy Job ID", function()
                local jid = (JobId and JobId ~= "") and tostring(JobId) or tostring(PlaceId)
                if setclipboard then pcall(setclipboard, jid) end
                pcall(function()
                    Library:Notify({ Title = "Copied Job ID", Description = jid, Time = 2 })
                end)
            end)
        end

        GameInfo.Holder = Holder
        table.insert(Groupbox.Elements, GameInfo)
        Groupbox:Resize()

        if Idx then
            Library.Options[Idx] = GameInfo
        end

        function GameInfo:SetVisible(State)
            Holder.Visible = State
            Groupbox:Resize()
        end

        return GameInfo
    end

    function Funcs:AddWelcomeCard(Idx, Info)
        if typeof(Idx) == "table" then
            Info = Idx
            Idx = nil
        end
        Info = Library:Validate(Info, Templates.WelcomeCard)

        local Groupbox = self
        local Container = Groupbox.Container
        local lp = Players.LocalPlayer

        local realDisplayName = (Info.DisplayName and Info.DisplayName ~= "") and Info.DisplayName or (lp and lp.DisplayName or "Player")
        local realUsername = (Info.Username and Info.Username ~= "") and Info.Username or (lp and ("@" .. lp.Name) or "@Player")

        local Card = {
            Visible = Info.Visible,
            HideName = not not Info.HideNameDefault,
            HideAvatar = not not Info.HideAvatarDefault,
            Type = "WelcomeCard",
        }

        local Holder = New("Frame", {
            Name = "WelcomeCard",
            BackgroundColor3 = "BackgroundColor",
            Size = UDim2.new(1, 0, 0, 102),
            ClipsDescendants = true,
            Visible = Card.Visible,
            Parent = Container,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Holder })
        New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = Holder })

        local LeftCol = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(14, 12),
            Size = UDim2.new(1, -138, 1, -24),
            ZIndex = 3,
            Parent = Holder,
        })

        local GreetingLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.new(1, 0, 0, 14),
            Text = tostring(Info.Greeting or "WELCOME BACK"),
            TextColor3 = "MutedColor",
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 3,
            Parent = LeftCol,
        })
        Library:AddToRegistry(GreetingLabel, { TextColor3 = "MutedColor" })

        local DisplayLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 18),
            Size = UDim2.new(1, 0, 0, 20),
            Text = "<b>" .. realDisplayName .. "</b>",
            TextColor3 = "FontColor",
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 3,
            Parent = LeftCol,
        })
        Library:AddToRegistry(DisplayLabel, { TextColor3 = "FontColor" })

        local UserLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 39),
            Size = UDim2.new(1, 0, 0, 14),
            Text = realUsername,
            TextColor3 = "MutedColor",
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 3,
            Parent = LeftCol,
        })
        Library:AddToRegistry(UserLabel, { TextColor3 = "MutedColor" })

        local AvatarContainer = New("Frame", {
            Name = "AvatarPortrait",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 4),
            Size = UDim2.fromOffset(102, 102),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            ZIndex = 2,
            Parent = Holder,
        })
        local AvatarImg = New("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Image = (Info.Avatar and Info.Avatar ~= "") and Info.Avatar or "rbxassetid://104430511950805",
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 2,
            Parent = AvatarContainer,
        })
        local AvatarHiddenOverlay = New("Frame", {
            BackgroundColor3 = "SurfaceColor",
            Size = UDim2.fromOffset(72, 72),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.46),
            Visible = false,
            ZIndex = 3,
            Parent = AvatarContainer,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = AvatarHiddenOverlay })
        New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = AvatarHiddenOverlay })
        local hiddenUserIcon = Library:GetCustomIcon("user-x") or Library:GetCustomIcon("user")
        if hiddenUserIcon then
            New("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(28, 28),
                BackgroundTransparency = 1,
                Image = hiddenUserIcon.Url,
                ImageColor3 = "MutedColor",
                ImageRectOffset = hiddenUserIcon.ImageRectOffset,
                ImageRectSize = hiddenUserIcon.ImageRectSize,
                ZIndex = 4,
                Parent = AvatarHiddenOverlay,
            })
        end

        if (not Info.Avatar or Info.Avatar == "") and lp and lp.UserId and lp.UserId > 0 then
            task.spawn(function()
                local ok, content, ready = pcall(function()
                    return Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size150x150)
                end)
                if ok and ready and content and AvatarImg.Parent then
                    AvatarImg.Image = content
                end
            end)
        end

        local namePillBtn, namePillStroke, namePillLabel, namePillIcon
        local avatarPillBtn, avatarPillStroke, avatarPillLabel, avatarPillIcon

        local function CreatePrivacyPill(parent, iconName, text)
            local btn = New("TextButton", {
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 24),
                BackgroundColor3 = "SurfaceColor",
                Text = "",
                ZIndex = 4,
                Parent = parent,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = btn })
            local stroke = New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = btn })
            New("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 10), Parent = btn })
            New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 5), Parent = btn })
            local iconData = Library:GetCustomIcon(iconName)
            local iconImg
            if iconData then
                iconImg = New("ImageLabel", {
                    Size = UDim2.fromOffset(12, 12),
                    BackgroundTransparency = 1,
                    Image = iconData.Url,
                    ImageColor3 = "MutedColor",
                    ImageRectOffset = iconData.ImageRectOffset,
                    ImageRectSize = iconData.ImageRectSize,
                    ZIndex = 5,
                    Parent = btn,
                })
            end
            local lbl = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 14),
                BackgroundTransparency = 1,
                Text = text,
                TextColor3 = "MutedColor",
                TextSize = 11,
                ZIndex = 5,
                Parent = btn,
            })
            return btn, stroke, lbl, iconImg
        end

        if Info.ShowPrivacyToggles then
            local PillRow = New("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.fromScale(0, 1),
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundTransparency = 1,
                ZIndex = 4,
                Parent = LeftCol,
            })
            New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), Parent = PillRow })
            namePillBtn, namePillStroke, namePillLabel, namePillIcon = CreatePrivacyPill(PillRow, "eye-off", "Name")
            avatarPillBtn, avatarPillStroke, avatarPillLabel, avatarPillIcon = CreatePrivacyPill(PillRow, "user", "Avatar")
        end

        local function RefreshPrivacyVisuals()
            if Card.HideName then
                DisplayLabel.Text = "<b>••••</b>"
                UserLabel.Text = "••••••••"
            else
                DisplayLabel.Text = "<b>" .. realDisplayName .. "</b>"
                UserLabel.Text = realUsername
            end

            AvatarImg.Visible = not Card.HideAvatar
            AvatarHiddenOverlay.Visible = Card.HideAvatar

            if namePillBtn then
                namePillBtn.BackgroundColor3 = Card.HideName and Library.Scheme.AccentColor or Library.Scheme.SurfaceColor
                namePillStroke.Color = Card.HideName and Library.Scheme.AccentColor or Library.Scheme.OutlineColor
                namePillLabel.TextColor3 = Card.HideName and Color3.fromRGB(16, 16, 20) or Library.Scheme.MutedColor
                if namePillIcon then
                    namePillIcon.ImageColor3 = Card.HideName and Color3.fromRGB(16, 16, 20) or Library.Scheme.MutedColor
                end
            end
            if avatarPillBtn then
                avatarPillBtn.BackgroundColor3 = Card.HideAvatar and Library.Scheme.AccentColor or Library.Scheme.SurfaceColor
                avatarPillStroke.Color = Card.HideAvatar and Library.Scheme.AccentColor or Library.Scheme.OutlineColor
                avatarPillLabel.TextColor3 = Card.HideAvatar and Color3.fromRGB(16, 16, 20) or Library.Scheme.MutedColor
                if avatarPillIcon then
                    avatarPillIcon.ImageColor3 = Card.HideAvatar and Color3.fromRGB(16, 16, 20) or Library.Scheme.MutedColor
                end
            end
        end

        function Card:SetHideName(state)
            Card.HideName = not not state
            RefreshPrivacyVisuals()
            Library:SafeCallback(Info.OnPrivacyChanged, Card.HideName, Card.HideAvatar)
        end

        function Card:SetHideAvatar(state)
            Card.HideAvatar = not not state
            RefreshPrivacyVisuals()
            Library:SafeCallback(Info.OnPrivacyChanged, Card.HideName, Card.HideAvatar)
        end

        if namePillBtn then
            namePillBtn.MouseButton1Click:Connect(function() Card:SetHideName(not Card.HideName) end)
        end
        if avatarPillBtn then
            avatarPillBtn.MouseButton1Click:Connect(function() Card:SetHideAvatar(not Card.HideAvatar) end)
        end

        RefreshPrivacyVisuals()

        Card.Holder = Holder
        table.insert(Groupbox.Elements, Card)
        Groupbox:Resize()

        if Idx then
            Library.Options[Idx] = Card
        end

        function Card:SetVisible(State)
            Holder.Visible = State
            Groupbox:Resize()
        end

        return Card
    end

    function Funcs:AddTelemetryCard(Idx, Info)
        if typeof(Idx) == "table" then
            Info = Idx
            Idx = nil
        end
        Info = Library:Validate(Info, Templates.TelemetryCard)

        local Groupbox = self
        local Container = Groupbox.Container

        local Telemetry = {
            Visible = Info.Visible,
            Type = "TelemetryCard",
        }

        local BarCount = math.clamp(tonumber(Info.BarCount) or 26, 8, 48)
        local SampleInterval = math.max(tonumber(Info.SampleInterval) or 0.5, 0.2)
        local CardHeight = Info.ShowFooterStats and 136 or 92

        local Holder = New("Frame", {
            Name = "TelemetryCard",
            BackgroundColor3 = "BackgroundColor",
            Size = UDim2.new(1, 0, 0, CardHeight),
            Visible = Telemetry.Visible,
            Parent = Container,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Holder })
        New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = Holder })
        New("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), Parent = Holder })

        local GraphsRow = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 74), Parent = Holder })

        local COLOR_GOOD = Color3.fromRGB(110, 215, 160)
        local COLOR_WARN = Color3.fromRGB(245, 195, 85)
        local COLOR_BAD = Color3.fromRGB(240, 110, 120)
        local COLOR_EMPTY = Color3.fromRGB(46, 46, 58)

        local function BuildSparklineColumn(title, unit, xScale, xOffset)
            local col = New("Frame", { BackgroundTransparency = 1, Position = UDim2.new(xScale, xOffset, 0, 0), Size = UDim2.new(0.5, -8, 1, 0), Parent = GraphsRow })
            New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(0.35, 0, 0, 14), Text = title, TextColor3 = "MutedColor", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = col })
            local statsLbl = New("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.68, 0, 0, 14), Text = "min --  avg --  max --", TextColor3 = "MutedColor", TextTransparency = 0.15, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right, Parent = col })
            local valueLbl = New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 22), Text = "<b>--</b> <font size='11' color='#9898A6'>" .. unit .. "</font>", TextColor3 = "FontColor", TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, Parent = col })
            local barTrack = New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Parent = col })
            New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Left, VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalFlex = Enum.UIFlexAlignment.Fill, Padding = UDim.new(0, 2), Parent = barTrack })
            local bars = {}
            for i = 1, BarCount do
                local b = New("Frame", { BackgroundColor3 = COLOR_EMPTY, Size = UDim2.new(1 / BarCount, -2, 0.12, 0), LayoutOrder = i, Parent = barTrack })
                New("UICorner", { CornerRadius = UDim.new(0, 2), Parent = b })
                bars[i] = b
            end
            return valueLbl, statsLbl, bars
        end

        local fpsValueLbl, fpsStatsLbl, fpsBars = BuildSparklineColumn("FPS", "fps", 0, 0)
        local pingValueLbl, pingStatsLbl, pingBars = BuildSparklineColumn("Ping", "ms", 0.5, 8)

        local playersValLbl, execsValLbl, sessionValLbl
        if Info.ShowFooterStats then
            New("Frame", { BackgroundColor3 = "OutlineColor", BackgroundTransparency = 0.35, Position = UDim2.fromOffset(0, 82), Size = UDim2.new(1, 0, 0, 1), Parent = Holder })
            local FooterRow = New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Parent = Holder })
            local function BuildStatCell(labelText, defaultVal, xScale)
                local cell = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromScale(xScale, 0), Size = UDim2.new(0.333, 0, 1, 0), Parent = FooterRow })
                local val = New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 18), Text = "<b>" .. defaultVal .. "</b>", TextColor3 = "FontColor", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = cell })
                New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 14), Text = labelText, TextColor3 = "MutedColor", TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Parent = cell })
                return val
            end
            local pCount = #Players:GetPlayers()
            local pMax = Players.MaxPlayers > 0 and Players.MaxPlayers or 16
            playersValLbl = BuildStatCell("Players", string.format("%d/%d", pCount, pMax), 0)
            execsValLbl = BuildStatCell("Execs", tostring(Info.ExecCount or 1), 0.35)
            sessionValLbl = BuildStatCell("Session", "0m 00s", 0.7)
        end

        local fpsHistory = {}
        local pingHistory = {}
        local function RenderSeries(history, bars, valueLbl, statsLbl, unit, isFps)
            local count = #history
            if count == 0 then return end
            local minV, maxV, sumV = math.huge, -math.huge, 0
            for i = 1, count do
                local v = history[i]
                if v < minV then minV = v end
                if v > maxV then maxV = v end
                sumV += v
            end
            local avgV = math.floor((sumV / count) + 0.5)
            local latest = history[count]
            valueLbl.Text = string.format("<b>%d</b> <font size='11' color='#9898A6'>%s</font>", latest, unit)
            statsLbl.Text = string.format("min %d  avg %d  max %d", minV, avgV, maxV)
            local scaleMax = isFps and math.max(maxV, 60) or math.max(maxV, 150)
            local offset = BarCount - count
            for i = 1, BarCount do
                local bar = bars[i]
                local sampleIdx = i - offset
                if sampleIdx >= 1 then
                    local v = history[sampleIdx]
                    local frac = math.clamp(v / scaleMax, 0.16, 1)
                    bar.Size = UDim2.new(1 / BarCount, -2, frac, 0)
                    if isFps then
                        bar.BackgroundColor3 = (v >= 50 and COLOR_GOOD) or (v >= 30 and COLOR_WARN) or COLOR_BAD
                    else
                        bar.BackgroundColor3 = (v <= 120 and COLOR_GOOD) or (v <= 220 and COLOR_WARN) or COLOR_BAD
                    end
                else
                    bar.Size = UDim2.new(1 / BarCount, -2, 0.12, 0)
                    bar.BackgroundColor3 = COLOR_EMPTY
                end
            end
        end

        if not RunService:IsRunning() then
            fpsHistory = { 58, 60, 62, 65, 64, 67, 69, 68 }
            pingHistory = { 96, 102, 99, 104, 108, 103, 105, 101 }
            RenderSeries(fpsHistory, fpsBars, fpsValueLbl, fpsStatsLbl, "fps", true)
            RenderSeries(pingHistory, pingBars, pingValueLbl, pingStatsLbl, "ms", false)
        else
            local startTime = os.clock()
            local accum = 0
            local frames = 0
            local StatsService = game:GetService("Stats")
            local conn = RunService.Heartbeat:Connect(function(dt)
                if not Holder.Parent or Library.Unloaded then return end
                frames += 1
                accum += dt
                if accum >= SampleInterval then
                    local fps = math.clamp(math.floor((frames / accum) + 0.5), 1, 999)
                    frames = 0
                    accum = 0
                    local ping = 0
                    pcall(function()
                        local net = StatsService.Network
                        local item = net and net.ServerStatsItem and net.ServerStatsItem["Data Ping"]
                        if item then ping = math.floor(item:GetValue() + 0.5) end
                    end)
                    table.insert(fpsHistory, fps)
                    if #fpsHistory > BarCount then table.remove(fpsHistory, 1) end
                    table.insert(pingHistory, ping)
                    if #pingHistory > BarCount then table.remove(pingHistory, 1) end
                    RenderSeries(fpsHistory, fpsBars, fpsValueLbl, fpsStatsLbl, "fps", true)
                    RenderSeries(pingHistory, pingBars, pingValueLbl, pingStatsLbl, "ms", false)
                    if playersValLbl then
                        local pMax = Players.MaxPlayers > 0 and Players.MaxPlayers or 16
                        playersValLbl.Text = string.format("<b>%d/%d</b>", #Players:GetPlayers(), pMax)
                    end
                    if sessionValLbl then
                        local elapsed = math.floor(os.clock() - startTime)
                        local h = math.floor(elapsed / 3600)
                        local m = math.floor((elapsed % 3600) / 60)
                        local s = elapsed % 60
                        sessionValLbl.Text = h > 0 and string.format("<b>%dh %02dm</b>", h, m) or string.format("<b>%dm %02ds</b>", m, s)
                    end
                end
            end)
            Library:GiveSignal(conn)
        end

        Telemetry.Holder = Holder
        table.insert(Groupbox.Elements, Telemetry)
        Groupbox:Resize()
        if Idx then Library.Options[Idx] = Telemetry end
        function Telemetry:SetVisible(State)
            Holder.Visible = State
            Groupbox:Resize()
        end
        return Telemetry
    end

    function Funcs:AddLinksCard(Idx, Info)
        if typeof(Idx) == "table" then Info = Idx Idx = nil end
        Info = Library:Validate(Info, Templates.LinksCard)
        local Groupbox = self
        local Container = Groupbox.Container
        local LinksCard = { Visible = Info.Visible, Type = "LinksCard" }
        local links = Info.Links or {}
        local rowCount = math.max(#links, 1)
        local cardHeight = 36 + rowCount * 48 + math.max(rowCount - 1, 0) * 6

        local Holder = New("Frame", {
            Name = "LinksCard",
            BackgroundColor3 = "BackgroundColor",
            Size = UDim2.new(1, 0, 0, cardHeight),
            Visible = LinksCard.Visible,
            Parent = Container,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Holder })
        New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = Holder })
        New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), Parent = Holder })
        New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Text = tostring(Info.Title or "LINKS"), TextColor3 = "MutedColor", TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Parent = Holder })

        local ListFrame = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 1, -20), Parent = Holder })
        New("UIListLayout", { Padding = UDim.new(0, 6), Parent = ListFrame })

        for _, linkInfo in ipairs(links) do
            local row = New("Frame", { BackgroundColor3 = "SurfaceColor", Size = UDim2.new(1, 0, 0, 44), Parent = ListFrame })
            New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = row })
            local rowStroke = New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = row })
            local iconData = Library:GetCustomIcon(linkInfo.Icon or "message-square")
            if iconData then
                New("ImageLabel", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, Image = iconData.Url, ImageColor3 = "MutedColor", ImageRectOffset = iconData.ImageRectOffset, ImageRectSize = iconData.ImageRectSize, Parent = row })
            end
            New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(34, 7), Size = UDim2.new(1, -74, 0, 15), Text = "<b>" .. tostring(linkInfo.Title or "Link") .. "</b>", TextColor3 = "FontColor", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
            New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(34, 22), Size = UDim2.new(1, -74, 0, 14), Text = tostring(linkInfo.Subtitle or linkInfo.Url or ""), TextColor3 = "MutedColor", TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
            local copyBtn = New("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = "BackgroundColor", Text = "", Parent = row })
            New("UICorner", { CornerRadius = UDim.new(0, 5), Parent = copyBtn })
            local cStroke = New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = copyBtn })
            local copyIcon = Library:GetCustomIcon("copy")
            if copyIcon then
                New("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = copyIcon.Url, ImageColor3 = "FontColor", ImageRectOffset = copyIcon.ImageRectOffset, ImageRectSize = copyIcon.ImageRectSize, ImageTransparency = 0.2, Parent = copyBtn })
            end
            copyBtn.MouseEnter:Connect(function()
                TweenService:Create(cStroke, Library.TweenInfo, { Color = Library.Scheme.AccentColor }):Play()
                TweenService:Create(rowStroke, Library.TweenInfo, { Color = Library.Scheme.AccentColor }):Play()
            end)
            copyBtn.MouseLeave:Connect(function()
                TweenService:Create(cStroke, Library.TweenInfo, { Color = Library.Scheme.OutlineColor }):Play()
                TweenService:Create(rowStroke, Library.TweenInfo, { Color = Library.Scheme.OutlineColor }):Play()
            end)
            copyBtn.MouseButton1Click:Connect(function()
                local target = linkInfo.Url or linkInfo.Subtitle or ""
                if setclipboard and target ~= "" then pcall(setclipboard, tostring(target)) end
                if linkInfo.Callback then
                    Library:SafeCallback(linkInfo.Callback, target)
                else
                    pcall(function() Library:Notify({ Title = "Copied " .. tostring(linkInfo.Title or "Link"), Description = tostring(target), Time = 2.5 }) end)
                end
            end)
        end

        LinksCard.Holder = Holder
        table.insert(Groupbox.Elements, LinksCard)
        Groupbox:Resize()
        if Idx then Library.Options[Idx] = LinksCard end
        function LinksCard:SetVisible(State) Holder.Visible = State Groupbox:Resize() end
        return LinksCard
    end

    function Funcs:AddPriorityList(Idx, Info)
        if typeof(Idx) == "table" then Info = Idx Idx = nil end
        Info = Library:Validate(Info, Templates.PriorityList)
        local Groupbox = self
        local Container = Groupbox.Container

        local initialItems = {}
        for _, item in ipairs(Info.Items or {}) do table.insert(initialItems, tostring(item)) end

        local PriorityList = {
            Text = Info.Text,
            Value = initialItems,
            AllowDrag = Info.AllowDrag ~= false,
            Disabled = not not Info.Disabled,
            Visible = Info.Visible ~= false,
            Callback = Info.Callback,
            Changed = Info.Changed,
            Type = "PriorityList",
        }

        local HasTitle = typeof(PriorityList.Text) == "string" and PriorityList.Text ~= ""
        local TitleOffset = HasTitle and 22 or 0
        local RowHeight, RowPadding, BoxPad = 32, 5, 6
        local function CalcListHeight(count)
            local n = math.max(count, 1)
            return TitleOffset + (BoxPad * 2) + (n * RowHeight) + (math.max(n - 1, 0) * RowPadding)
        end

        local Holder = New("Frame", {
            Name = "PriorityList_" .. tostring(Idx or "Order"),
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, CalcListHeight(#PriorityList.Value)),
            Visible = PriorityList.Visible,
            Parent = Container,
        })

        if HasTitle then
            local TitleLabel = New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 16), Text = "<b>" .. PriorityList.Text .. "</b>", TextColor3 = "FontColor", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = Holder })
            Library:AddToRegistry(TitleLabel, { TextColor3 = "FontColor" })
        end

        local ListBox = New("Frame", { Name = "OrderContainer", BackgroundColor3 = Color3.fromRGB(13, 13, 18), Position = UDim2.fromOffset(0, TitleOffset), Size = UDim2.new(1, 0, 1, -TitleOffset), Parent = Holder })
        New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = ListBox })
        Library:ApplyRimStroke(ListBox, Color3.fromRGB(52, 52, 70), Color3.fromRGB(26, 26, 36), 1, 0)
        New("UIPadding", { PaddingTop = UDim.new(0, BoxPad), PaddingBottom = UDim.new(0, BoxPad), PaddingLeft = UDim.new(0, BoxPad), PaddingRight = UDim.new(0, BoxPad), Parent = ListBox })
        New("UIListLayout", { Padding = UDim.new(0, RowPadding), SortOrder = Enum.SortOrder.LayoutOrder, Parent = ListBox })

        local rows = {}
        local draggingRowIdx = nil
        local dragMoved = false
        local upIcon = Library:GetCustomIcon("chevron-up")
        local downIcon = Library:GetCustomIcon("chevron-down")

        local function FireChanged()
            local snapshot = {}
            for i, v in ipairs(PriorityList.Value) do snapshot[i] = v end
            Library:SafeCallback(PriorityList.Callback, snapshot)
            Library:SafeCallback(PriorityList.Changed, snapshot)
        end

        local function RefreshRowBounds()
            local total = #rows
            for i, entry in ipairs(rows) do
                entry.Frame.LayoutOrder = i
                entry.RankLabel.Text = tostring(i)
                local canUp = (not PriorityList.Disabled) and (i > 1)
                local canDown = (not PriorityList.Disabled) and (i < total)
                entry.UpBtn.Active = canUp
                entry.DownBtn.Active = canDown
                if entry.UpVisual:IsA("ImageLabel") then entry.UpVisual.ImageTransparency = canUp and 0.15 or 0.78 else entry.UpVisual.TextTransparency = canUp and 0.15 or 0.78 end
                if entry.DownVisual:IsA("ImageLabel") then entry.DownVisual.ImageTransparency = canDown and 0.15 or 0.78 else entry.DownVisual.TextTransparency = canDown and 0.15 or 0.78 end
            end
        end

        local function SwapIndices(idxA, idxB, silent)
            local total = #PriorityList.Value
            if idxA < 1 or idxA > total or idxB < 1 or idxB > total or idxA == idxB then return false end
            PriorityList.Value[idxA], PriorityList.Value[idxB] = PriorityList.Value[idxB], PriorityList.Value[idxA]
            rows[idxA], rows[idxB] = rows[idxB], rows[idxA]
            RefreshRowBounds()
            if not silent then FireChanged() end
            return true
        end

        local function FindRowIndex(entry)
            for i, r in ipairs(rows) do if r == entry then return i end end
            return nil
        end

        local function BuildGripDots(parent)
            local grip = New("Frame", { Name = "DragGrip", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(8, 12), BackgroundTransparency = 1, Parent = parent })
            for row = 0, 2 do
                for col = 0, 1 do
                    local dot = New("Frame", { BackgroundColor3 = "MutedColor", BackgroundTransparency = 0.35, Position = UDim2.fromOffset(col * 4, row * 4 + 1), Size = UDim2.fromOffset(2, 2), Parent = grip })
                    New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
                end
            end
            return grip
        end

        local function RebuildRows()
            for _, r in ipairs(rows) do if r.Frame and r.Frame.Parent then r.Frame:Destroy() end end
            table.clear(rows)
            for idx, itemName in ipairs(PriorityList.Value) do
                local ROW_IDLE_BG = Color3.fromRGB(27, 27, 34)
                local ROW_HOVER_BG = Color3.fromRGB(33, 33, 41)
                local ROW_DRAG_BG = Color3.fromRGB(48, 48, 60)
                local rowFrame = New("Frame", { Name = "PriorityRow_" .. tostring(idx), BackgroundColor3 = ROW_IDLE_BG, Size = UDim2.new(1, 0, 0, RowHeight), LayoutOrder = idx, Parent = ListBox })
                New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = rowFrame })
                local rowStroke = New("UIStroke", { Color = Color3.fromRGB(50, 50, 62), Thickness = 1, Parent = rowFrame })
                BuildGripDots(rowFrame)
                local rankLbl = New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 0), Size = UDim2.fromOffset(18, RowHeight), Text = tostring(idx), TextColor3 = "MutedColor", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center, Parent = rowFrame })
                local nameLbl = New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(46, 0), Size = UDim2.new(1, -104, 1, 0), Text = tostring(itemName), TextColor3 = Color3.fromRGB(242, 242, 248), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = rowFrame })
                local dragHit = New("TextButton", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -54, 1, 0), Text = "", ZIndex = 3, Parent = rowFrame })

                local function CreateArrowBtn(xOffset, iconData, fallbackGlyph)
                    local btn = New("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOffset, 0.5, 0), Size = UDim2.fromOffset(22, 22), BackgroundColor3 = Color3.fromRGB(42, 42, 52), BackgroundTransparency = 1, Text = "", ZIndex = 4, Parent = rowFrame })
                    New("UICorner", { CornerRadius = UDim.new(0, 4), Parent = btn })
                    local visual
                    if iconData then
                        visual = New("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = iconData.Url, ImageColor3 = Color3.fromRGB(238, 238, 246), ImageRectOffset = iconData.ImageRectOffset, ImageRectSize = iconData.ImageRectSize, ImageTransparency = 0.2, ZIndex = 5, Parent = btn })
                    else
                        visual = New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = fallbackGlyph, TextColor3 = Color3.fromRGB(238, 238, 246), TextSize = 10, ZIndex = 5, Parent = btn })
                    end
                    btn.MouseEnter:Connect(function() if btn.Active then TweenService:Create(btn, Library.TweenInfo, { BackgroundTransparency = 0.15 }):Play() end end)
                    btn.MouseLeave:Connect(function() TweenService:Create(btn, Library.TweenInfo, { BackgroundTransparency = 1 }):Play() end)
                    return btn, visual
                end

                local upBtn, upVis = CreateArrowBtn(-28, upIcon, "▲")
                local downBtn, downVis = CreateArrowBtn(-6, downIcon, "▼")
                local entry = { Name = itemName, Frame = rowFrame, Stroke = rowStroke, RankLabel = rankLbl, NameLabel = nameLbl, UpBtn = upBtn, DownBtn = downBtn, UpVisual = upVis, DownVisual = downVis }
                rows[idx] = entry

                rowFrame.MouseEnter:Connect(function()
                    if draggingRowIdx == nil then
                        rowFrame.BackgroundColor3 = ROW_HOVER_BG
                        rowStroke.Color = Color3.fromRGB(74, 74, 90)
                    end
                end)
                rowFrame.MouseLeave:Connect(function()
                    if draggingRowIdx == nil then
                        rowFrame.BackgroundColor3 = ROW_IDLE_BG
                        rowStroke.Color = Color3.fromRGB(50, 50, 62)
                    end
                end)
                upBtn.MouseButton1Click:Connect(function() if PriorityList.Disabled then return end local cur = FindRowIndex(entry) if cur and cur > 1 then SwapIndices(cur, cur - 1, false) end end)
                downBtn.MouseButton1Click:Connect(function() if PriorityList.Disabled then return end local cur = FindRowIndex(entry) if cur and cur < #rows then SwapIndices(cur, cur + 1, false) end end)
                dragHit.InputBegan:Connect(function(input)
                    if PriorityList.Disabled or not PriorityList.AllowDrag then return end
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        local cur = FindRowIndex(entry)
                        if cur then
                            draggingRowIdx = cur
                            dragMoved = false
                            rowFrame.BackgroundColor3 = ROW_DRAG_BG
                            rowStroke.Color = Color3.fromRGB(232, 232, 242)
                            rowStroke.Thickness = 1.25
                        end
                    end
                end)
            end
            Holder.Size = UDim2.new(1, 0, 0, CalcListHeight(#PriorityList.Value))
            RefreshRowBounds()
            Groupbox:Resize()
        end

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(input)
            if not draggingRowIdx then return end
            if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
            local pointerY = input.Position.Y
            if draggingRowIdx > 1 then
                local prevRow = rows[draggingRowIdx - 1]
                if prevRow and prevRow.Frame and pointerY < (prevRow.Frame.AbsolutePosition.Y + prevRow.Frame.AbsoluteSize.Y * 0.5) then
                    SwapIndices(draggingRowIdx, draggingRowIdx - 1, true)
                    draggingRowIdx = draggingRowIdx - 1
                    dragMoved = true
                    return
                end
            end
            if draggingRowIdx < #rows then
                local nextRow = rows[draggingRowIdx + 1]
                if nextRow and nextRow.Frame and pointerY > (nextRow.Frame.AbsolutePosition.Y + nextRow.Frame.AbsoluteSize.Y * 0.5) then
                    SwapIndices(draggingRowIdx, draggingRowIdx + 1, true)
                    draggingRowIdx = draggingRowIdx + 1
                    dragMoved = true
                    return
                end
            end
        end))

        Library:GiveSignal(UserInputService.InputEnded:Connect(function(input)
            if not draggingRowIdx then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                local activeEntry = rows[draggingRowIdx]
                if activeEntry then
                    activeEntry.Frame.BackgroundColor3 = Color3.fromRGB(27, 27, 34)
                    activeEntry.Stroke.Color = Color3.fromRGB(50, 50, 62)
                    activeEntry.Stroke.Thickness = 1
                end
                draggingRowIdx = nil
                if dragMoved then dragMoved = false FireChanged() end
            end
        end))

        function PriorityList:GetValue()
            local copy = {}
            for i, v in ipairs(PriorityList.Value) do copy[i] = v end
            return copy
        end
        PriorityList.GetOrder = PriorityList.GetValue

        function PriorityList:MoveItem(fromIdx, toIdx)
            local total = #PriorityList.Value
            if fromIdx < 1 or fromIdx > total or toIdx < 1 or toIdx > total or fromIdx == toIdx then return end
            local item = table.remove(PriorityList.Value, fromIdx)
            table.insert(PriorityList.Value, toIdx, item)
            RebuildRows()
            FireChanged()
        end

        function PriorityList:SetValue(newOrder)
            if typeof(newOrder) ~= "table" then return end
            local seen, merged, existingSet = {}, {}, {}
            for _, v in ipairs(PriorityList.Value) do existingSet[v] = true end
            for _, v in ipairs(newOrder) do
                local key = tostring(v)
                if existingSet[key] and not seen[key] then seen[key] = true table.insert(merged, key) end
            end
            for _, v in ipairs(PriorityList.Value) do
                if not seen[v] then seen[v] = true table.insert(merged, v) end
            end
            PriorityList.Value = merged
            RebuildRows()
            FireChanged()
        end

        function PriorityList:SetItems(newItems)
            if typeof(newItems) ~= "table" then return end
            local nextList = {}
            for _, v in ipairs(newItems) do table.insert(nextList, tostring(v)) end
            PriorityList.Value = nextList
            RebuildRows()
            FireChanged()
        end

        function PriorityList:OnChanged(fn) PriorityList.Changed = fn end
        function PriorityList:SetVisible(State) PriorityList.Visible = State Holder.Visible = State Groupbox:Resize() end

        RebuildRows()
        PriorityList.Holder = Holder
        table.insert(Groupbox.Elements, PriorityList)
        if Idx then Library.Options[Idx] = PriorityList end
        return PriorityList
    end

    function Funcs:AddHomeBento(Idx, Info)
        if typeof(Idx) == "table" then
            Info = Idx
            Idx = nil
        end
        Info = Library:Validate(Info, Templates.HomeBento)

        local Groupbox = self
        local Container = Groupbox.Container
        local lp = Players.LocalPlayer

        local realDisplayName = (Info.DisplayName and Info.DisplayName ~= "") and Info.DisplayName or (lp and lp.DisplayName or "Player")
        local realUsername = (Info.Username and Info.Username ~= "") and Info.Username or (lp and ("@" .. lp.Name) or "@Player")
        local PlaceId = Info.PlaceId or game.PlaceId
        local UniverseId = Info.UniverseId or game.GameId
        local PlaceVersion = Info.PlaceVersion or game.PlaceVersion
        local JobId = Info.JobId or game.JobId
        local BarCount = math.clamp(tonumber(Info.BarCount) or 14, 8, 24)
        local SampleInterval = math.max(tonumber(Info.SampleInterval) or 1.0, 0.5)

        local Bento = {
            Visible = Info.Visible,
            HideName = not not Info.HideNameDefault,
            HideAvatar = not not Info.HideAvatarDefault,
            Type = "HomeBento",
        }

        local TotalHeight = 356
        local Holder = New("Frame", {
            Name = "HomeBento",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, TotalHeight),
            Visible = Bento.Visible,
            Parent = Container,
        })

        local LeftCard = New("Frame", {
            Name = "IdentityCard",
            BackgroundColor3 = Color3.new(1, 1, 1),
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.new(0.38, -5, 1, 0),
            ClipsDescendants = false,
            Parent = Holder,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = LeftCard })
        New("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 37)),
                ColorSequenceKeypoint.new(0.3, Color3.fromRGB(20, 20, 25)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 15, 19)),
            }),
            Parent = LeftCard,
        })
        Library:ApplyRimStroke(LeftCard, Color3.fromRGB(72, 72, 86), Color3.fromRGB(26, 26, 32), 1, 0)

        local AvatarRing = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 18),
            Size = UDim2.fromOffset(66, 66),
            BackgroundColor3 = "SurfaceColor",
            ZIndex = 2,
            Parent = LeftCard,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = AvatarRing })
        New("UIStroke", { Color = "AccentColor", Thickness = 1.6, Parent = AvatarRing })

        local AvatarImg = New("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(60, 60),
            BackgroundTransparency = 1,
            Image = (Info.Avatar and Info.Avatar ~= "") and Info.Avatar or "rbxassetid://104430511950805",
            ZIndex = 3,
            Parent = AvatarRing,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = AvatarImg })

        local AvatarHiddenIcon = New("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(26, 26),
            BackgroundTransparency = 1,
            ImageColor3 = "MutedColor",
            Visible = false,
            ZIndex = 3,
            Parent = AvatarRing,
        })
        local hiddenIconData = Library:GetCustomIcon("user-x") or Library:GetCustomIcon("user")
        if hiddenIconData then
            AvatarHiddenIcon.Image = hiddenIconData.Url
            AvatarHiddenIcon.ImageRectOffset = hiddenIconData.ImageRectOffset
            AvatarHiddenIcon.ImageRectSize = hiddenIconData.ImageRectSize
        end

        local OnlineDot = New("Frame", {
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -2, 1, -2),
            Size = UDim2.fromOffset(12, 12),
            BackgroundColor3 = Color3.fromRGB(110, 215, 160),
            ZIndex = 4,
            Parent = AvatarRing,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = OnlineDot })
        New("UIStroke", { Color = "BackgroundColor", Thickness = 2, Parent = OnlineDot })

        if (not Info.Avatar or Info.Avatar == "") and lp and lp.UserId and lp.UserId > 0 then
            task.spawn(function()
                local ok, content, ready = pcall(function()
                    return Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
                end)
                if ok and ready and content and AvatarImg.Parent then
                    AvatarImg.Image = content
                end
            end)
        end

        local DisplayLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 12, 0, 92),
            Size = UDim2.new(1, -24, 0, 18),
            Text = realDisplayName,
            TextColor3 = "FontColor",
            TextSize = 14,
            FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 2,
            Parent = LeftCard,
        })

        local UserLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 12, 0, 111),
            Size = UDim2.new(1, -24, 0, 14),
            Text = realUsername,
            TextColor3 = "MutedColor",
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 2,
            Parent = LeftCard,
        })

        local RoleBadge = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Position = UDim2.new(0.5, 0, 0, 130),
            Size = UDim2.fromOffset(0, 18),
            BackgroundColor3 = Color3.fromRGB(32, 32, 40),
            BackgroundTransparency = 0,
            ZIndex = 2,
            Parent = LeftCard,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = RoleBadge })
        New("UIStroke", { Color = Color3.fromRGB(64, 64, 78), Thickness = 1, Transparency = 0, Parent = RoleBadge })
        New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = RoleBadge })
        New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromScale(0, 1),
            BackgroundTransparency = 1,
            Text = tostring(Info.Role or "Premium"),
            TextColor3 = "AccentTextColor",
            TextSize = 10,
            ZIndex = 3,
            Parent = RoleBadge,
        })

        local PrivacyRow = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 156),
            Size = UDim2.new(1, -24, 0, 24),
            BackgroundTransparency = 1,
            ZIndex = 2,
            Parent = LeftCard,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = PrivacyRow,
        })

        local function MakePrivacyPill(iconName, labelText)
            local btn = New("TextButton", {
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 22),
                BackgroundColor3 = "SurfaceColor",
                Text = "",
                ZIndex = 3,
                Parent = PrivacyRow,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = btn })
            local stroke = New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = btn })
            New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 9), Parent = btn })
            New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 4), Parent = btn })
            local ic = Library:GetCustomIcon(iconName)
            local img
            if ic then
                img = New("ImageLabel", {
                    Size = UDim2.fromOffset(11, 11),
                    BackgroundTransparency = 1,
                    Image = ic.Url,
                    ImageColor3 = "MutedColor",
                    ImageRectOffset = ic.ImageRectOffset,
                    ImageRectSize = ic.ImageRectSize,
                    ZIndex = 4,
                    Parent = btn,
                })
            end
            local lbl = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 13),
                BackgroundTransparency = 1,
                Text = labelText,
                TextColor3 = "MutedColor",
                TextSize = 10,
                ZIndex = 4,
                Parent = btn,
            })
            return btn, stroke, lbl, img
        end

        local namePill, nameStroke, nameLbl, nameIc = MakePrivacyPill("eye-off", "Name")
        local avatarPill, avatarStroke, avatarLbl, avatarIc = MakePrivacyPill("user", "Avatar")

        New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0.25,
            Position = UDim2.new(0, 12, 0, 190),
            Size = UDim2.new(1, -24, 0, 1),
            ZIndex = 2,
            Parent = LeftCard,
        })

        local MetaContainer = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 14, 0, 200),
            Size = UDim2.new(1, -28, 0, 92),
            ZIndex = 2,
            Parent = LeftCard,
        })
        New("UIListLayout", { Padding = UDim.new(0, 8), Parent = MetaContainer })

        local function AddMetaRow(k, v)
            local row = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Parent = MetaContainer })
            New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(0.45, 0, 1, 0), Text = k, TextColor3 = "MutedColor", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = row })
            local valLbl = New("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.55, 0, 1, 0), Text = v, TextColor3 = "FontColor", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
            return valLbl
        end

        AddMetaRow("Key", tostring(Info.KeyType or "Lifetime"))
        AddMetaRow("Client", tostring(Info.Client or "Roblox Studio"))
        local sessionValLbl = AddMetaRow("Session", "0m 00s")

        local DiscordBtn = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -12),
            Size = UDim2.new(1, -24, 0, 30),
            BackgroundColor3 = Color3.new(1, 1, 1),
            Text = "",
            ZIndex = 2,
            Parent = LeftCard,
        })
        Library:ApplyControlSheen(DiscordBtn)
        New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = DiscordBtn })
        local DiscordStroke = Library:ApplyRimStroke(DiscordBtn, Color3.fromRGB(68, 68, 90), Color3.fromRGB(30, 30, 42), 1, 0)
        local dcIcon = Library:GetCustomIcon("message-square")
        if dcIcon then
            New("ImageLabel", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = dcIcon.Url, ImageColor3 = "AccentTextColor", ImageRectOffset = dcIcon.ImageRectOffset, ImageRectSize = dcIcon.ImageRectSize, ZIndex = 3, Parent = DiscordBtn })
        end
        New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -54, 1, 0), Text = tostring(Info.DiscordText or "discord.gg/bobcat"), TextColor3 = "FontColor", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3, Parent = DiscordBtn })
        local cpIcon = Library:GetCustomIcon("copy")
        if cpIcon then
            New("ImageLabel", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -9, 0.5, 0), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, Image = cpIcon.Url, ImageColor3 = "MutedColor", ImageRectOffset = cpIcon.ImageRectOffset, ImageRectSize = cpIcon.ImageRectSize, ZIndex = 3, Parent = DiscordBtn })
        end
        DiscordBtn.AutoButtonColor = false
        local discordGrad = DiscordStroke:FindFirstChildOfClass("UIGradient")
        local function setDiscordRim(topC, botC)
            DiscordStroke.Color = Color3.new(1, 1, 1)
            if discordGrad then
                discordGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, topC),
                    ColorSequenceKeypoint.new(1, botC),
                })
            end
        end
        DiscordBtn.MouseEnter:Connect(function() setDiscordRim(Color3.fromRGB(130, 130, 152), Color3.fromRGB(54, 54, 68)) end)
        DiscordBtn.MouseLeave:Connect(function() setDiscordRim(Color3.fromRGB(68, 68, 90), Color3.fromRGB(30, 30, 42)) end)
        DiscordBtn.MouseButton1Click:Connect(function()
            setDiscordRim(Color3.fromRGB(68, 68, 90), Color3.fromRGB(30, 30, 42))
            local url = Info.DiscordUrl or Info.DiscordText
            if setclipboard then pcall(setclipboard, tostring(url)) end
            pcall(function() Library:Notify({ Title = "Copied Invite", Description = tostring(url), Time = 2 }) end)
        end)

        local function RefreshPrivacy()
            DisplayLabel.Text = Bento.HideName and "••••" or realDisplayName
            UserLabel.Text = Bento.HideName and "••••••••" or realUsername
            AvatarImg.Visible = not Bento.HideAvatar
            AvatarHiddenIcon.Visible = Bento.HideAvatar

            namePill.BackgroundColor3 = Bento.HideName and Library.Scheme.AccentColor or Library.Scheme.SurfaceColor
            nameStroke.Color = Bento.HideName and Library.Scheme.AccentColor or Library.Scheme.OutlineColor
            nameLbl.TextColor3 = Bento.HideName and Color3.fromRGB(16, 16, 20) or Library.Scheme.MutedColor
            if nameIc then nameIc.ImageColor3 = Bento.HideName and Color3.fromRGB(16, 16, 20) or Library.Scheme.MutedColor end

            avatarPill.BackgroundColor3 = Bento.HideAvatar and Library.Scheme.AccentColor or Library.Scheme.SurfaceColor
            avatarStroke.Color = Bento.HideAvatar and Library.Scheme.AccentColor or Library.Scheme.OutlineColor
            avatarLbl.TextColor3 = Bento.HideAvatar and Color3.fromRGB(16, 16, 20) or Library.Scheme.MutedColor
            if avatarIc then avatarIc.ImageColor3 = Bento.HideAvatar and Color3.fromRGB(16, 16, 20) or Library.Scheme.MutedColor end
        end
        namePill.MouseButton1Click:Connect(function() Bento.HideName = not Bento.HideName RefreshPrivacy() end)
        avatarPill.MouseButton1Click:Connect(function() Bento.HideAvatar = not Bento.HideAvatar RefreshPrivacy() end)
        RefreshPrivacy()

        local RightCol = New("Frame", {
            Name = "BentoStack",
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.new(0.62, -5, 1, 0),
            Parent = Holder,
        })
        New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = RightCol })

        local StatusCard = New("Frame", {
            Name = "ScriptStatusCard",
            BackgroundColor3 = Color3.new(1, 1, 1),
            Size = UDim2.new(1, 0, 0, 178),
            LayoutOrder = 1,
            Parent = RightCol,
        })
        Library:ApplyCardSheen(StatusCard)
        New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = StatusCard })
        Library:ApplyRimStroke(StatusCard, Color3.fromRGB(64, 64, 84), Color3.fromRGB(28, 28, 38), 1, 0)
        New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), Parent = StatusCard })

        local StatusTop = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), Parent = StatusCard })
        local StatusDot = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = Color3.fromRGB(110, 215, 160), Parent = StatusTop })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = StatusDot })
        New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(13, 0), Size = UDim2.new(0.6, 0, 1, 0), Text = "Script Status", TextColor3 = "FontColor", TextSize = 12, FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold), TextXAlignment = Enum.TextXAlignment.Left, Parent = StatusTop })

        local StatePill = New("Frame", { AnchorPoint = Vector2.new(1, 0.5), AutomaticSize = Enum.AutomaticSize.X, Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(0, 18), BackgroundColor3 = Color3.fromRGB(110, 215, 160), BackgroundTransparency = 0.86, Parent = StatusTop })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = StatePill })
        local StatePillStroke = New("UIStroke", { Color = Color3.fromRGB(110, 215, 160), Thickness = 1, Transparency = 0.45, Parent = StatePill })
        New("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7), Parent = StatePill })
        local StatePillText = New("TextLabel", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), BackgroundTransparency = 1, Text = "ACTIVE", TextColor3 = Color3.fromRGB(110, 215, 160), TextSize = 9, Parent = StatePill })

        local GridFrame = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 1, -30), Parent = StatusCard })

        local function MakeStatusTile(xScale, yScale, xOff, yOff, titleText, badgeText, subText, defaultTabName, customClick)
            local tile = New("TextButton", {
                BackgroundColor3 = Color3.new(1, 1, 1),
                Position = UDim2.new(xScale, xOff, yScale, yOff),
                Size = UDim2.new(0.5, -4, 0.5, -4),
                Text = "",
                AutoButtonColor = false,
                Parent = GridFrame,
            })
            Library:ApplyControlSheen(tile)
            New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = tile })
            local stroke = Library:ApplyRimStroke(tile, Color3.fromRGB(68, 68, 90), Color3.fromRGB(30, 30, 42), 1, 0)
            New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), Parent = tile })

            local tLbl = New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(0.65, 0, 0, 14), Text = titleText, TextColor3 = "MutedColor", TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Parent = tile })
            local bLbl = New("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.4, 0, 0, 14), Text = badgeText, TextColor3 = "AccentTextColor", TextSize = 10, FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold), TextXAlignment = Enum.TextXAlignment.Right, Parent = tile })
            local sLbl = New("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, -14, 0, 18), Text = subText, TextColor3 = "FontColor", TextSize = 12, FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = tile })

            local arrowIcon = Library:GetCustomIcon("chevron-right")
            local arrowImg = arrowIcon and New("ImageLabel", {
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.new(1, 2, 1, -3),
                Size = UDim2.fromOffset(12, 12),
                BackgroundTransparency = 1,
                Image = arrowIcon.Url,
                ImageRectOffset = arrowIcon.ImageRectOffset,
                ImageRectSize = arrowIcon.ImageRectSize,
                ImageColor3 = "MutedColor",
                ImageTransparency = 0.65,
                Parent = tile,
            })

            local strokeGrad = stroke:FindFirstChildOfClass("UIGradient")
            local tileEntry = {
                Tile = tile,
                Title = tLbl,
                Badge = bLbl,
                Value = sLbl,
                Stroke = stroke,
                OnClick = customClick,
                TargetTab = defaultTabName,
            }

            tile.MouseEnter:Connect(function()
                if strokeGrad then
                    strokeGrad.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(132, 132, 152)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(52, 52, 66)),
                    })
                end
                if arrowImg then
                    TweenService:Create(arrowImg, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        ImageTransparency = 0.05,
                        ImageColor3 = Library.Scheme.FontColor,
                    }):Play()
                end
            end)
            tile.MouseLeave:Connect(function()
                if strokeGrad then
                    strokeGrad.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(68, 68, 90)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 30, 42)),
                    })
                end
                if arrowImg then
                    TweenService:Create(arrowImg, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        ImageTransparency = 0.65,
                        ImageColor3 = Library.Scheme.MutedColor,
                    }):Play()
                end
            end)
            tile.MouseButton1Click:Connect(function()
                if typeof(tileEntry.OnClick) == "function" then
                    Library:SafeCallback(tileEntry.OnClick)
                elseif tileEntry.TargetTab and Library.Tabs[tileEntry.TargetTab] then
                    Library.Tabs[tileEntry.TargetTab]:Show()
                end
            end)

            return tileEntry
        end

        local tileAutoJoin = MakeStatusTile(0, 0, 0, 0, "Auto Join", "ON", "GT City · Story", Info.AutoJoinTab or "Main", Info.OnAutoJoinClick)
        local tilePriority = MakeStatusTile(0.5, 0, 4, 0, "Priority #1", "ORDER", "Place Packs", Info.PriorityTab or "Main", Info.OnPriorityClick)
        local tileMacro = MakeStatusTile(0, 0.5, 0, 4, "Macro", "IDLE", "Ready for actions", Info.MacroTab or "Macro", Info.OnMacroClick)
        local tileWebhook = MakeStatusTile(0.5, 0.5, 4, 4, "Webhook", "ON", "Match notifications", Info.WebhookTab or "Webhook", Info.OnWebhookClick)

        Bento.Tiles = {
            AutoJoin = tileAutoJoin,
            Priority = tilePriority,
            Macro = tileMacro,
            Webhook = tileWebhook,
        }
        function Bento:SetTileAction(TileKey, TargetOrCallback)
            local t = Bento.Tiles[TileKey]
            if not t then return end
            if typeof(TargetOrCallback) == "function" then
                t.OnClick = TargetOrCallback
            elseif typeof(TargetOrCallback) == "string" then
                t.TargetTab = TargetOrCallback
                t.OnClick = nil
            end
        end

        local PerfCard = New("Frame", {
            Name = "CompactPerfCard",
            BackgroundColor3 = Color3.new(1, 1, 1),
            Size = UDim2.new(1, 0, 0, 102),
            LayoutOrder = 2,
            Parent = RightCol,
        })
        Library:ApplyCardSheen(PerfCard)
        New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = PerfCard })
        Library:ApplyRimStroke(PerfCard, Color3.fromRGB(64, 64, 84), Color3.fromRGB(28, 28, 38), 1, 0)
        New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), Parent = PerfCard })

        local PerfHeader = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Parent = PerfCard })
        New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(0.5, 0, 1, 0), Text = "Performance", TextColor3 = "FontColor", TextSize = 11, FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold), TextXAlignment = Enum.TextXAlignment.Left, Parent = PerfHeader })
        local pCount = #Players:GetPlayers()
        local pMax = Players.MaxPlayers > 0 and Players.MaxPlayers or 16
        local PlayersPill = New("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.5, 0, 1, 0), Text = string.format("Players %d/%d", pCount, pMax), TextColor3 = "MutedColor", TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right, Parent = PerfHeader })

        local COLOR_GOOD = Color3.fromRGB(110, 215, 160)
        local COLOR_WARN = Color3.fromRGB(245, 195, 85)
        local COLOR_BAD = Color3.fromRGB(240, 110, 120)
        local COLOR_EMPTY = Color3.fromRGB(40, 40, 52)

        local function BuildMiniMetric(xScale, xOff, titleText, unitText)
            local col = New("Frame", { BackgroundTransparency = 1, Position = UDim2.new(xScale, xOff, 0, 22), Size = UDim2.new(0.5, -6, 1, -22), Parent = PerfCard })
            local valRow = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 0), Size = UDim2.new(0.6, 0, 0, 20), Parent = col })
            New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 4), Parent = valRow })
            local numLbl = New("TextLabel", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 20), Text = "--", TextColor3 = "FontColor", TextSize = 16, FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold), TextXAlignment = Enum.TextXAlignment.Left, Parent = valRow })
            New("TextLabel", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 15), Text = unitText, TextColor3 = "MutedColor", TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Parent = valRow })
            local avgLbl = New("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 4), Size = UDim2.new(0.5, 0, 0, 14), Text = titleText, TextColor3 = "MutedColor", TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right, Parent = col })

            local track = New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = col })
            New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalFlex = Enum.UIFlexAlignment.Fill, Padding = UDim.new(0, 3), Parent = track })
            local bars = {}
            for i = 1, BarCount do
                local b = New("Frame", { BackgroundColor3 = COLOR_EMPTY, Size = UDim2.new(1 / BarCount, -3, 0.14, 0), LayoutOrder = i, Parent = track })
                New("UICorner", { CornerRadius = UDim.new(0, 2), Parent = b })
                bars[i] = b
            end
            return numLbl, avgLbl, bars
        end

        local fpsNum, fpsAvg, fpsBars = BuildMiniMetric(0, 0, "avg --", "fps")
        local pingNum, pingAvg, pingBars = BuildMiniMetric(0.5, 6, "avg --", "ms")

        local GameStrip = New("Frame", {
            Name = "GameQuickStrip",
            BackgroundColor3 = Color3.new(1, 1, 1),
            Size = UDim2.new(1, 0, 0, 60),
            LayoutOrder = 3,
            Parent = RightCol,
        })
        Library:ApplyCardSheen(GameStrip)
        New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = GameStrip })
        Library:ApplyRimStroke(GameStrip, Color3.fromRGB(64, 64, 84), Color3.fromRGB(28, 28, 38), 1, 0)
        New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = GameStrip })

        local gIcon = New("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(38, 38),
            BackgroundColor3 = "SurfaceColor",
            Image = "rbxthumb://type=GameIcon&id=" .. tostring(UniverseId) .. "&w=150&h=150",
            ScaleType = Enum.ScaleType.Crop,
            Parent = GameStrip,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 7), Parent = gIcon })
        New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = gIcon })

        local gName = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(48, 12),
            Size = UDim2.new(1, -182, 0, 16),
            Text = tostring(Info.GameName or "Loading..."),
            TextColor3 = "FontColor",
            TextSize = 12,
            FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = GameStrip,
        })
        New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(48, 30),
            Size = UDim2.new(1, -182, 0, 14),
            Text = "Place " .. tostring(PlaceId) .. " · v" .. tostring(PlaceVersion),
            TextColor3 = "MutedColor",
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = GameStrip,
        })

        if not Info.GameName and PlaceId and PlaceId > 0 then
            task.spawn(function()
                pcall(function()
                    local pi = game:GetService("MarketplaceService"):GetProductInfo(PlaceId)
                    if pi and pi.Name and gName.Parent then gName.Text = tostring(pi.Name) end
                end)
            end)
        end

        local ActionsHolder = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(126, 28),
            BackgroundTransparency = 1,
            Parent = GameStrip,
        })
        New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 5), Parent = ActionsHolder })

        local function AddStripAction(iconName, tip, cb)
            local btn = New("TextButton", { Size = UDim2.fromOffset(27, 27), BackgroundColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, Text = "", Parent = ActionsHolder })
            Library:ApplyControlSheen(btn)
            New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = btn })
            local st = Library:ApplyRimStroke(btn, Color3.fromRGB(68, 68, 90), Color3.fromRGB(30, 30, 42), 1, 0)
            local stGrad = st:FindFirstChildOfClass("UIGradient")
            local function setRim(topC, botC)
                st.Color = Color3.new(1, 1, 1)
                if stGrad then
                    stGrad.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, topC),
                        ColorSequenceKeypoint.new(1, botC),
                    })
                end
            end
            local ic = Library:GetCustomIcon(iconName)
            local icImg = ic and New("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = ic.Url, ImageColor3 = "FontColor", ImageRectOffset = ic.ImageRectOffset, ImageRectSize = ic.ImageRectSize, ImageTransparency = 0.15, Parent = btn })
            btn.MouseEnter:Connect(function()
                setRim(Color3.fromRGB(130, 130, 152), Color3.fromRGB(54, 54, 68))
                if icImg then icImg.ImageTransparency = 0 end
            end)
            btn.MouseLeave:Connect(function()
                setRim(Color3.fromRGB(68, 68, 90), Color3.fromRGB(30, 30, 42))
                if icImg then icImg.ImageTransparency = 0.15 end
            end)
            btn.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    setRim(Color3.fromRGB(228, 228, 238), Color3.fromRGB(108, 108, 126))
                    input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then
                            setRim(Color3.fromRGB(68, 68, 90), Color3.fromRGB(30, 30, 42))
                            if icImg then icImg.ImageTransparency = 0.15 end
                        end
                    end)
                end
            end)
            btn.MouseButton1Click:Connect(function() if cb then cb() end end)
            if tip then Library:AddTooltip(tip, nil, btn) end
        end

        AddStripAction("refresh-cw", "Rejoin", function()
            if Info.OnRejoin then Info.OnRejoin() else pcall(function() game:GetService("TeleportService"):TeleportToPlaceInstance(PlaceId, JobId, Players.LocalPlayer) end) end
        end)
        AddStripAction("shuffle", "Server Hop", function()
            if Info.OnServerHop then Info.OnServerHop() else pcall(function() Library:Notify({ Title = "Server Hop", Description = "Searching...", Time = 2 }) end) end
        end)
        AddStripAction("users", "Copy Place ID", function()
            if setclipboard then pcall(setclipboard, tostring(PlaceId)) end
            pcall(function() Library:Notify({ Title = "Copied Place ID", Description = tostring(PlaceId), Time = 2 }) end)
        end)
        AddStripAction("copy", "Copy Job ID", function()
            local jid = (JobId and JobId ~= "") and tostring(JobId) or tostring(PlaceId)
            if setclipboard then pcall(setclipboard, jid) end
            pcall(function() Library:Notify({ Title = "Copied Job ID", Description = jid, Time = 2 }) end)
        end)

        local fpsRing = table.create(BarCount, 0)
        local pingRing = table.create(BarCount, 0)
        local ringCount = 0
        local ringHead = 0

        local function RenderRing(ring, bars, numLbl, avgLbl, isFps)
            if ringCount == 0 then return end
            local sum, maxV, latest = 0, 1, 0
            for i = 1, ringCount do
                local idx = ((ringHead - ringCount + i - 1) % BarCount) + 1
                local v = ring[idx]
                sum += v
                if v > maxV then maxV = v end
                if i == ringCount then latest = v end
            end
            numLbl.Text = tostring(latest)
            avgLbl.Text = "avg " .. tostring(math.floor((sum / ringCount) + 0.5))
            local scaleMax = isFps and math.max(maxV, 60) or math.max(maxV, 150)
            local offset = BarCount - ringCount
            for i = 1, BarCount do
                local b = bars[i]
                local samplePos = i - offset
                if samplePos >= 1 then
                    local idx = ((ringHead - ringCount + samplePos - 1) % BarCount) + 1
                    local v = ring[idx]
                    b.Size = UDim2.new(1 / BarCount, -3, math.clamp(v / scaleMax, 0.16, 1), 0)
                    if isFps then
                        b.BackgroundColor3 = (v >= 50 and COLOR_GOOD) or (v >= 30 and COLOR_WARN) or COLOR_BAD
                    else
                        b.BackgroundColor3 = (v <= 120 and COLOR_GOOD) or (v <= 220 and COLOR_WARN) or COLOR_BAD
                    end
                else
                    b.Size = UDim2.new(1 / BarCount, -3, 0.14, 0)
                    b.BackgroundColor3 = COLOR_EMPTY
                end
            end
        end

        if not RunService:IsRunning() then
            local seedFps = { 60, 62, 65, 64, 67, 68, 69, 68 }
            local seedPing = { 98, 102, 100, 104, 105, 102, 101, 100 }
            for i = 1, #seedFps do
                ringHead = (ringHead % BarCount) + 1
                fpsRing[ringHead] = seedFps[i]
                pingRing[ringHead] = seedPing[i]
                ringCount = math.min(ringCount + 1, BarCount)
            end
            RenderRing(fpsRing, fpsBars, fpsNum, fpsAvg, true)
            RenderRing(pingRing, pingBars, pingNum, pingAvg, false)
        else
            local startTime = os.clock()
            local accum = 0
            local frames = 0
            local StatsService = game:GetService("Stats")
            local tabPage = Holder:FindFirstAncestor("Page_Home") or (Groupbox.Tab and Groupbox.Tab.Holder) or nil

            local conn = RunService.Heartbeat:Connect(function(dt)
                if Library.Unloaded or not Holder.Parent then return end
                if Library.MainFrame and not Library.MainFrame.Visible then return end
                if tabPage and not tabPage.Visible then return end

                frames += 1
                accum += dt
                if accum >= SampleInterval then
                    local fps = math.clamp(math.floor((frames / accum) + 0.5), 1, 999)
                    frames = 0
                    accum = 0
                    local ping = 0
                    pcall(function()
                        local net = StatsService.Network
                        local item = net and net.ServerStatsItem and net.ServerStatsItem["Data Ping"]
                        if item then ping = math.floor(item:GetValue() + 0.5) end
                    end)
                    ringHead = (ringHead % BarCount) + 1
                    fpsRing[ringHead] = fps
                    pingRing[ringHead] = ping
                    ringCount = math.min(ringCount + 1, BarCount)
                    RenderRing(fpsRing, fpsBars, fpsNum, fpsAvg, true)
                    RenderRing(pingRing, pingBars, pingNum, pingAvg, false)

                    local curMax = Players.MaxPlayers > 0 and Players.MaxPlayers or 16
                    PlayersPill.Text = string.format("Players %d/%d", #Players:GetPlayers(), curMax)
                    local elapsed = math.floor(os.clock() - startTime)
                    local h = math.floor(elapsed / 3600)
                    local m = math.floor((elapsed % 3600) / 60)
                    local s = elapsed % 60
                    sessionValLbl.Text = h > 0 and string.format("%dh %02dm", h, m) or string.format("%dm %02ds", m, s)
                end
            end)
            Library:GiveSignal(conn)
        end

        function Bento:SetAutoJoin(enabled, detailText)
            tileAutoJoin.Badge.Text = enabled and "ON" or "OFF"
            tileAutoJoin.Badge.TextColor3 = enabled and Color3.fromRGB(110, 215, 160) or Library.Scheme.MutedColor
            if detailText then tileAutoJoin.Value.Text = tostring(detailText) end
            StatePillText.Text = enabled and "ACTIVE" or "IDLE"
            local c = enabled and Color3.fromRGB(110, 215, 160) or Library.Scheme.AccentColor
            StatusDot.BackgroundColor3 = c
            StatePill.BackgroundColor3 = c
            StatePillStroke.Color = c
            StatePillText.TextColor3 = c
        end

        function Bento:SetPriorityTop(itemName)
            tilePriority.Value.Text = tostring(itemName or "None")
        end

        function Bento:SetMacroState(stateText, detailText)
            tileMacro.Badge.Text = string.upper(tostring(stateText or "IDLE"))
            if detailText then tileMacro.Value.Text = tostring(detailText) end
        end

        function Bento:SetWebhookState(enabled, subText)
            tileWebhook.Badge.Text = enabled and "ON" or "OFF"
            tileWebhook.Badge.TextColor3 = enabled and Color3.fromRGB(110, 215, 160) or Library.Scheme.MutedColor
            if subText then tileWebhook.Value.Text = tostring(subText) end
        end

        function Bento:SetVisible(State)
            Bento.Visible = State
            Holder.Visible = State
            Groupbox:Resize()
        end

        Bento.Holder = Holder
        table.insert(Groupbox.Elements, Bento)
        Groupbox:Resize()
        if Idx then Library.Options[Idx] = Bento end
        return Bento
    end

    function Funcs:AddAltList(Idx, Info)
        if typeof(Idx) == "table" then
            Info = Idx
            Idx = nil
        end
        Info = Library:Validate(Info, {
            Accounts = {},
            SelectedAlts = {},
            Searchable = false,
            AllowDelete = true,
            AllowCopyID = true,
            AllowPause = true,
            OnToggle = function() end,
            OnCopyID = function() end,
            OnDelete = function() end,
            OnPause = function() end,
            OnOpenStats = function() end,
            OnOfflineAlert = function() end,
            GetFarmingStatus = function(alt, isOnline) return false end,
            GetAccountDetails = function(alt, isMain) return "" end,
            StatusColors = {},
            StatusOrder = {},
            MaxVisible = 5,
            CardHeight = 40,
            Visible = true,
        })

        local AltList = nil
        local Groupbox = self
        local Container = Groupbox.Container
        local bulkSelectCtrl = nil
        local bulkPauseCtrl = nil
        local selectAllState = false
        local bulkPauseState = false

        local function runInQueue(callback)
            if getgenv().GaG2_Queue then
                table.insert(getgenv().GaG2_Queue, callback)
            else
                task.spawn(callback)
            end
        end

        local function registerPressColor(btn, onClickCallback, useQueue)
            local isHovered = false
            local isActive = false

            local function updateVisual()
                local targetBg = Library.Scheme.MainColor
                local targetStroke = Library.Scheme.OutlineColor
                local targetIconColor = Library.Scheme.FontColor

                if isActive then
                    targetBg = Library.Scheme.AccentColor
                    targetStroke = Library.Scheme.AccentColor
                    targetIconColor = Library.Scheme.BackgroundColor
                elseif isHovered then
                    targetBg = Library:GetLighterColor(Library.Scheme.MainColor) or Color3.fromRGB(45, 45, 50)
                    targetStroke = Library.Scheme.AccentColor
                    targetIconColor = Library.Scheme.AccentColor
                end

                TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = targetBg }):Play()
                local stroke = btn:FindFirstChildOfClass("UIStroke")
                if stroke then
                    TweenService:Create(stroke, TweenInfo.new(0.12), { Color = targetStroke }):Play()
                end
                local icon = btn:FindFirstChild("Icon")
                if icon then
                    TweenService:Create(icon, TweenInfo.new(0.12), { ImageColor3 = targetIconColor }):Play()
                end
            end

            btn.MouseEnter:Connect(function()
                isHovered = true
                updateVisual()
            end)

            btn.MouseLeave:Connect(function()
                isHovered = false
                updateVisual()
            end)

            if onClickCallback then
                btn.MouseButton1Click:Connect(function()
                    if useQueue then
                        runInQueue(function()
                            local dialog = onClickCallback()
                            if dialog and typeof(dialog) == "table" and dialog.Container then
                                isActive = true
                                updateVisual()
                                dialog.Container.Destroying:Connect(function()
                                    isActive = false
                                    updateVisual()
                                end)
                            end
                        end)
                    else
                        local result = onClickCallback()
                        if result and typeof(result) == "table" and result.Container then
                            isActive = true
                            updateVisual()
                            result.Container.Destroying:Connect(function()
                                isActive = false
                                updateVisual()
                            end)
                        end
                    end
                end)
            end

            updateVisual()

            return {
                SetActive = function(state)
                    isActive = state
                    updateVisual()
                end,
                Refresh = updateVisual
            }
        end

        local function checkBulkSelectState()
            if not bulkSelectCtrl then return end
            local allSelected = true
            local selectableCount = 0
            for name, card in pairs(AltList.Cards) do
                if not card.CustomSettings.IsMain then
                    local playerInGame = Players:FindFirstChild(name)
                    local isOnline = playerInGame ~= nil
                    local status = "Offline"
                    if isOnline then
                        status = "Online"
                    end
                    if Info.GetFarmingStatus then
                        local success, res = pcall(Info.GetFarmingStatus, card.AltInfo, isOnline)
                        if success then
                            if type(res) == "string" then
                                status = res
                            elseif type(res) == "boolean" and res then
                                status = "Farming"
                            end
                        end
                    end
                    
                    if status ~= "Offline" and status ~= "No Script" then
                        selectableCount = selectableCount + 1
                        if not AltList.SelectedAlts[name] then
                            allSelected = false
                        end
                    end
                end
            end
            if selectableCount > 0 then
                selectAllState = allSelected
                bulkSelectCtrl.SetActive(selectAllState)
            else
                selectAllState = false
                bulkSelectCtrl.SetActive(false)
            end
        end

        local ListContainer = New("Frame", {
            Name = "AltListContainer",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = Container,
        })
        local ListLayout = New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ListContainer,
        })

        local AltsScrollingFrame = New("ScrollingFrame", {
            Name = "AltsScrollingFrame",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            ScrollBarThickness = 0,
            CanvasSize = UDim2.fromScale(0, 0),
            LayoutOrder = 0,
            Parent = ListContainer,
        })
        Library:AddToRegistry(AltsScrollingFrame, { ScrollBarImageColor3 = "OutlineColor" })

        local AltsPadding = New("UIPadding", {
            PaddingRight = UDim.new(0, 0),
            Parent = AltsScrollingFrame,
        })

        local AltsLayout = New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = AltsScrollingFrame,
        })

        AltsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            local contentHeight = AltsLayout.AbsoluteContentSize.Y
            local cardHeight = Info.CardHeight
            local padding = AltsLayout.Padding.Offset
            local maxVisible = Info.MaxVisible
            
            local maxHeight = (cardHeight * maxVisible) + (padding * math.max(0, maxVisible - 1))
            local finalHeight = math.min(contentHeight, maxHeight)
            AltsScrollingFrame.Size = UDim2.new(1, 0, 0, finalHeight)
            AltsScrollingFrame.CanvasSize = UDim2.fromOffset(0, contentHeight)
            AltsScrollingFrame.ScrollingEnabled = contentHeight > maxHeight
            if contentHeight > maxHeight then
                AltsPadding.PaddingRight = UDim.new(0, 6)
                AltsScrollingFrame.ScrollBarThickness = 3
            else
                AltsPadding.PaddingRight = UDim.new(0, 0)
                AltsScrollingFrame.ScrollBarThickness = 0
            end
        end)

        local StatsContainer = nil
        local statusLabels = {}
        if Info.StatusOrder and #Info.StatusOrder > 0 then
            StatsContainer = New("Frame", {
                Name = "StatsContainer",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 24),
                LayoutOrder = -15,
                Parent = ListContainer,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 8),
                Parent = StatsContainer,
            })
            
            local function createBadge(name, color, labelText)
                local badge = New("Frame", {
                    Name = name .. "Badge",
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 0.7,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    Parent = StatsContainer,
                })
                table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = badge }))
                local stroke = New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = badge })
                Library:AddToRegistry(badge, { BackgroundColor3 = "MainColor" })
                Library:AddToRegistry(stroke, { Color = "OutlineColor" })
                
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 8),
                    PaddingTop = UDim.new(0, 4),
                    PaddingBottom = UDim.new(0, 4),
                    Parent = badge,
                })
                
                local dot = New("Frame", {
                    Name = "Dot",
                    Size = UDim2.fromOffset(6, 6),
                    BackgroundColor3 = color,
                    Parent = badge,
                })
                table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot }))
                
                local label = New("TextLabel", {
                    Name = "Label",
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(12, 0),
                    AutomaticSize = Enum.AutomaticSize.XY,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 10,
                    Text = labelText,
                    TextColor3 = "FontColor",
                    Parent = badge,
                })
                Library:AddToRegistry(label, { TextColor3 = "FontColor" })
                
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 6),
                    Parent = badge,
                })
                
                return label
            end
            
            for _, statusName in ipairs(Info.StatusOrder) do
                local color = Info.StatusColors[statusName] or Color3.fromRGB(150, 150, 150)
                statusLabels[statusName] = createBadge(statusName, color, statusName .. ": 0")
            end
        end

        local SearchBox = nil
        local SearchBoxFrame = nil
        if Info.Searchable then
            SearchBoxFrame = New("Frame", {
                Name = "SearchBoxFrame",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 42),
                LayoutOrder = -5,
                Parent = ListContainer,
            })
            
            local SearchBoxInner = New("Frame", {
                Name = "SearchBoxInner",
                BackgroundColor3 = "MainColor",
                Size = UDim2.new(1, -74, 0, 32),
                Position = UDim2.fromOffset(0, 5),
                Parent = SearchBoxFrame,
            })
            table.insert(Library.Corners, New("UICorner", {
                CornerRadius = UDim.new(0, 4),
                Parent = SearchBoxInner,
            }))
            local searchStroke = New("UIStroke", {
                Color = "OutlineColor",
                Thickness = 1,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Parent = SearchBoxInner,
            })
            Library:AddToRegistry(SearchBoxInner, { BackgroundColor3 = "MainColor" })
            Library:AddToRegistry(searchStroke, { Color = "OutlineColor" })
            
            SearchBox = New("TextBox", {
                Name = "SearchBox",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -28, 1, 0),
                Position = UDim2.fromOffset(8, 0),
                PlaceholderText = "Search accounts...",
                Text = "",
                TextSize = 12,
                Font = Enum.Font.GothamMedium,
                TextColor3 = "FontColor",
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = SearchBoxInner,
            })
            
            local searchIcon = New("ImageLabel", {
                Name = "SearchIcon",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -6, 0.5, 0),
                Size = UDim2.fromOffset(14, 14),
                BackgroundTransparency = 1,
                ImageColor3 = Library.Scheme.FontColor,
                ImageTransparency = 0.5,
                Parent = SearchBoxInner,
            })
            Library:AddToRegistry(searchIcon, { ImageColor3 = "FontColor" })
            local searchIconData = Library:GetCustomIcon("search")
            if searchIconData then
                searchIcon.Image = searchIconData.Url
                searchIcon.ImageRectOffset = searchIconData.ImageRectOffset
                searchIcon.ImageRectSize = searchIconData.ImageRectSize
            end

            local BulkContainer = New("Frame", {
                Name = "BulkContainer",
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -68, 0, 5),
                Size = UDim2.fromOffset(68, 32),
                Parent = SearchBoxFrame,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 4),
                Parent = BulkContainer,
            })

            local function createBulkBtn(iconName, tooltipText, callback)
                local btn = New("ImageButton", {
                    Name = iconName .. "BulkBtn",
                    BackgroundColor3 = "MainColor",
                    Size = UDim2.fromOffset(32, 32),
                    Parent = BulkContainer,
                })
                table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, 4), Parent = btn }))
                local stroke = New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = btn })
                Library:AddToRegistry(btn, { BackgroundColor3 = "MainColor" })
                Library:AddToRegistry(stroke, { Color = "OutlineColor" })
                
                local iconLabel = New("ImageLabel", {
                    Name = "Icon",
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(14, 14),
                    Parent = btn,
                })
                
                local iconData = Library:GetCustomIcon(iconName) or (iconName == "check" and Library:GetIcon("check"))
                if iconData then
                    iconLabel.Image = iconData.Url
                    iconLabel.ImageRectOffset = iconData.ImageRectOffset
                    iconLabel.ImageRectSize = iconData.ImageRectSize
                    iconLabel.ImageColor3 = Library.Scheme.FontColor
                    Library:AddToRegistry(iconLabel, { ImageColor3 = "FontColor" })
                end
                pcall(function()
                    btn.MouseCursor = Enum.MouseCursor.PointingHand
                end)
                
                local ctrl = registerPressColor(btn, callback, false)
                return btn, ctrl
            end

            local selectAllBtn
            selectAllBtn, bulkSelectCtrl = createBulkBtn("check", "Toggle Select All", function()
                if not AltList then return end
                selectAllState = not selectAllState
                bulkSelectCtrl.SetActive(selectAllState)
                getgenv().GaG2_BulkSelectActive = true
                local lastSelectedAlt = nil
                for altName, card in pairs(AltList.Cards) do
                    if not card.CustomSettings.IsMain then
                        local playerInGame = Players:FindFirstChild(altName)
                        local isOnline = playerInGame ~= nil
                        local status = "Offline"
                        if isOnline then
                            status = "Online"
                        end
                        if Info.GetFarmingStatus then
                            local success, res = pcall(Info.GetFarmingStatus, card.AltInfo, isOnline)
                            if success then
                                if type(res) == "string" then
                                    status = res
                                elseif type(res) == "boolean" and res then
                                    status = "Farming"
                                end
                            end
                        end
                        if selectAllState and (status == "Offline" or status == "No Script") then
                            AltList.SelectedAlts[altName] = nil
                        else
                            AltList.SelectedAlts[altName] = selectAllState and true or nil
                            if selectAllState then
                                lastSelectedAlt = card.AltInfo
                            end
                        end
                        pcall(updateCardVisual, altName)
                        pcall(Info.OnToggle, card.AltInfo, AltList.SelectedAlts[altName] or false)
                    end
                end
                getgenv().GaG2_BulkSelectActive = false
                pcall(updateStatsSummary)
                pcall(checkBulkSelectState)
                if selectAllState then
                    if lastSelectedAlt and getgenv().GaG2_LoadProfile then
                        pcall(getgenv().GaG2_LoadProfile, lastSelectedAlt.Name)
                    end
                else
                    if getgenv().GaG2_LoadProfile then
                        pcall(getgenv().GaG2_LoadProfile, "Main")
                    end
                end
            end)

            local bulkPauseBtn
            bulkPauseBtn, bulkPauseCtrl = createBulkBtn("pause", "Toggle Pause/Resume Selected", function()
                if not AltList then return end
                bulkPauseState = not bulkPauseState
                bulkPauseCtrl.SetActive(bulkPauseState)
                getgenv().GaG2_BulkPauseActive = true
                local count = 0
                for altName, card in pairs(AltList.Cards) do
                    if not card.CustomSettings.IsMain and AltList.SelectedAlts[altName] then
                        pcall(Info.OnPause, card.AltInfo, bulkPauseState)
                        count = count + 1
                    end
                end
                getgenv().GaG2_BulkPauseActive = false
                pcall(updateStatsSummary)
                pcall(checkBulkSelectState)
                for altName, card in pairs(AltList.Cards) do
                    if not card.CustomSettings.IsMain and AltList.SelectedAlts[altName] then
                        pcall(updateCardVisual, altName)
                    end
                end
                local nextIcon = bulkPauseState and "play" or "pause"
                local iconData = Library:GetCustomIcon(nextIcon)
                if iconData and bulkPauseBtn then
                    local iconLabel = bulkPauseBtn:FindFirstChild("Icon")
                    if iconLabel then
                        iconLabel.Image = iconData.Url
                        iconLabel.ImageRectOffset = iconData.ImageRectOffset
                        iconLabel.ImageRectSize = iconData.ImageRectSize
                    end
                end
                if count > 0 then
                    local actionStr = bulkPauseState and "Paused" or "Resumed"
                    Library:Notify(actionStr .. " " .. count .. " selected accounts")
                end
            end)
        end

        AltList = {
            Accounts = Info.Accounts,
            SelectedAlts = Info.SelectedAlts,
            Cards = {},
            Type = "AltList",
            HideIdentity = false,
        }

        local function updateStatsSummary()
            if not Info.StatusOrder or #Info.StatusOrder == 0 then return end
            
            local counts = {}
            for _, statusName in ipairs(Info.StatusOrder) do
                counts[statusName] = 0
            end
            
            for altName, card in pairs(AltList.Cards) do
                if card.CustomSettings.IsMain then
                    if counts["Online"] then
                        counts["Online"] = counts["Online"] + 1
                    end
                else
                    local playerInGame = Players:FindFirstChild(card.AltInfo.Name)
                    local isOnline = playerInGame ~= nil
                    
                    local status = "Offline"
                    if isOnline then
                        status = "Online"
                    end
                    if Info.GetFarmingStatus then
                        local success, res = pcall(Info.GetFarmingStatus, card.AltInfo, isOnline)
                        if success then
                            if type(res) == "string" then
                                status = res
                            elseif type(res) == "boolean" and res then
                                status = "Farming"
                            end
                        end
                    end
                    
                    if counts[status] then
                        counts[status] = counts[status] + 1
                    end
                    if status ~= "Offline" and counts["Online"] then
                        counts["Online"] = counts["Online"] + 1
                    end
                end
            end
            
            for statusName, label in pairs(statusLabels) do
                label.Text = statusName .. ": " .. (counts[statusName] or 0)
            end
        end

        local function updateCardVisual(altName)
            local card = AltList.Cards[altName]
            if not card then return end
            
            local customSettings = card.CustomSettings or {}
            local isMain = not not customSettings.IsMain
            
            local isSelected = AltList.SelectedAlts[altName]
            local playerInGame = Players:FindFirstChild(card.AltInfo.Name)
            local isOnline = playerInGame ~= nil
            
            local status = "Offline"
            if isOnline then
                status = "Online"
            end
            if Info.GetFarmingStatus then
                local success, res = pcall(Info.GetFarmingStatus, card.AltInfo, isOnline)
                if success then
                    if type(res) == "string" then
                        status = res
                    elseif type(res) == "boolean" and res then
                        status = "Farming"
                    end
                end
            end
            
            local displayName = card.AltInfo.Name
            if AltList.HideIdentity then
                displayName = "Hidden"
            end
            
            if isSelected and not isMain then
                card.Frame.BackgroundTransparency = 0.95
                card.Frame.BackgroundColor3 = Library.Scheme.AccentColor
                card.TextLabel.TextColor3 = Library.Scheme.AccentColor
                card.TextLabel.Text = displayName .. " (Controlling)"
            else
                card.Frame.BackgroundColor3 = Library.Scheme.MainColor
                card.Frame.BackgroundTransparency = 0.75
                
                if isMain then
                    card.TextLabel.Text = displayName .. " (Host)"
                    card.TextLabel.TextColor3 = Library.Scheme.AccentColor
                else
                    card.TextLabel.Text = displayName .. " (" .. status .. ")"
                    local statusColor = Info.StatusColors and Info.StatusColors[status] or Color3.fromRGB(150, 150, 150)
                    card.TextLabel.TextColor3 = statusColor
                end
            end

            if isMain then
                card.Frame.LayoutOrder = -10
            else
                local order = 0
                if status == "Offline" then
                    order = 20
                elseif status == "No Script" then
                    order = 10
                end
                card.Frame.LayoutOrder = order
            end

            local details = ""
            if Info.GetAccountDetails then
                local success, res = pcall(Info.GetAccountDetails, card.AltInfo, isMain)
                if success and type(res) == "string" then
                    details = res
                end
            end
            
            if card.SubLabel then
                card.SubLabel.Text = details
                card.SubLabel.Visible = details ~= ""
            end
            
            if details == "" then
                card.TextLabel.Size = UDim2.new(1, 0, 1, 0)
                card.TextLabel.Position = UDim2.fromOffset(0, 0)
            else
                card.TextLabel.Size = UDim2.new(1, 0, 0, 16)
                card.TextLabel.Position = UDim2.fromOffset(0, 4)
            end
            
            if card.PauseBtn and card.PauseIconLabel then
                local isPaused = (status == "Paused" or status == "Idle")
                local pauseIconName = isPaused and "play" or "pause"
                local iconData = Library:GetCustomIcon(pauseIconName)
                if iconData then
                    card.PauseIconLabel.Image = iconData.Url
                    card.PauseIconLabel.ImageRectOffset = iconData.ImageRectOffset
                    card.PauseIconLabel.ImageRectSize = iconData.ImageRectSize
                    card.PauseIconLabel.ImageColor3 = Library.Scheme.FontColor
                end
            end

            if not getgenv().GaG2_BulkSelectActive and not getgenv().GaG2_BulkPauseActive then
                pcall(updateStatsSummary)
                pcall(checkBulkSelectState)
            end
        end

        if SearchBox then
            SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
                local query = SearchBox.Text:lower()
                for altName, card in pairs(AltList.Cards) do
                    local txt = card.TextLabel.Text:lower()
                    local matches = altName:lower():find(query, 1, true) ~= nil or txt:find(query, 1, true) ~= nil
                    card.Frame.Visible = matches
                end
                task.defer(function()
                    Groupbox:Resize()
                end)
            end)
        end

        function AltList:AddAccount(alt, customSettings)
            customSettings = customSettings or {}
            
            local cardFrame = New("Frame", {
                Name = alt.Name .. "Card",
                Size = UDim2.new(1, 0, 0, 40),
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 0.75,
                LayoutOrder = customSettings.IsMain and -10 or 0,
                Parent = customSettings.IsMain and ListContainer or AltsScrollingFrame,
            })
            
            local cardCorner = New("UICorner", {
                CornerRadius = UDim.new(0, 6),
                Parent = cardFrame,
            })
            
            local cardStroke = New("UIStroke", {
                Color = "OutlineColor",
                Thickness = 1,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Parent = cardFrame,
            })
            
            Library:AddToRegistry(cardFrame, { BackgroundColor3 = "MainColor" })
            Library:AddToRegistry(cardStroke, { Color = "OutlineColor" })
            
            -- Avatar Headshot image centered vertically
            local avatarImage = New("ImageLabel", {
                Name = "Avatar",
                Size = UDim2.fromOffset(26, 26),
                Position = UDim2.fromOffset(6, 7),
                BackgroundTransparency = 1,
                Image = "rbxassetid://0",
                Parent = cardFrame,
            })
            
            local avatarCorner = New("UICorner", {
                CornerRadius = UDim.new(1, 0),
                Parent = avatarImage,
            })
            
            if AltList.HideIdentity then
                avatarImage.Image = CustomImageManager.GetAsset("PopCatSmirkClosed")
            elseif alt.Id and tonumber(alt.Id) and tonumber(alt.Id) > 0 then
                avatarImage.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(alt.Id) .. "&w=48&h=48"
            else
                local userIcon = Library:GetCustomIcon("user")
                if userIcon then
                    avatarImage.Image = userIcon.Url
                    avatarImage.ImageRectOffset = userIcon.ImageRectOffset
                    avatarImage.ImageRectSize = userIcon.ImageRectSize
                    avatarImage.ImageColor3 = Library.Scheme.FontColor
                    Library:AddToRegistry(avatarImage, { ImageColor3 = "FontColor" })
                end
            end
            
            -- Dynamically size based on allowed buttons
            local showDelete = customSettings.AllowDelete
            if showDelete == nil then showDelete = Info.AllowDelete end
            
            local showPause = customSettings.AllowPause
            if showPause == nil then showPause = Info.AllowPause end
            
            local showCopy = customSettings.AllowCopyID
            if showCopy == nil then showCopy = Info.AllowCopyID end
            
            local showStats = customSettings.AllowStats
            if showStats == nil then showStats = not customSettings.IsMain end
            
            local rightOffset = -6
            if showCopy then rightOffset = rightOffset - 30 end
            if showDelete then rightOffset = rightOffset - 30 end
            if showPause then rightOffset = rightOffset - 30 end
            if showStats then rightOffset = rightOffset - 30 end
            
            local textContainer = New("Frame", {
                Name = "TextContainer",
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(38, 0),
                Size = UDim2.new(1, rightOffset - 38, 1, 0),
                Parent = cardFrame,
            })
            
            local textLabel = New("TextLabel", {
                Name = "Label",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Font = Enum.Font.GothamMedium,
                TextSize = 14,
                TextColor3 = "FontColor",
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                Parent = textContainer,
            })
            Library:AddToRegistry(textLabel, { TextColor3 = "FontColor" })

            local subLabel = New("TextLabel", {
                Name = "SubLabel",
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 20),
                Size = UDim2.new(1, 0, 0, 12),
                Font = Enum.Font.Gotham,
                TextSize = 10,
                TextColor3 = "FontColor",
                TextTransparency = 0.4,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                Parent = textContainer,
            })
            Library:AddToRegistry(subLabel, { TextColor3 = "FontColor" })
            
            local toggleBtn = New("TextButton", {
                Name = "ToggleBtn",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, rightOffset, 1, 0),
                Text = "",
                Parent = cardFrame,
            })
            pcall(function()
                toggleBtn.MouseCursor = Enum.MouseCursor.PointingHand
            end)
            
            local deleteBtn = nil
            local copyBtn = nil
            local pauseBtn = nil
            local pauseIconLabel = nil
            local statsBtn = nil
            
            local btnXPos = -6
            
            if showCopy then
                copyBtn = New("ImageButton", {
                    Name = "CopyBtn",
                    BackgroundColor3 = "MainColor",
                    Position = UDim2.new(1, btnXPos - 26, 0.5, -13),
                    Size = UDim2.fromOffset(26, 26),
                    Parent = cardFrame,
                })
                
                local copyCorner = New("UICorner", { CornerRadius = UDim.new(0, 4), Parent = copyBtn })
                local copyStroke = New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = copyBtn })
                
                local iconLabel = New("ImageLabel", {
                    Name = "Icon",
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(14, 14),
                    Parent = copyBtn,
                })
                
                local copyIconData = Library:GetCustomIcon("copy")
                if copyIconData then
                    iconLabel.Image = copyIconData.Url
                    iconLabel.ImageRectOffset = copyIconData.ImageRectOffset
                    iconLabel.ImageRectSize = copyIconData.ImageRectSize
                    iconLabel.ImageColor3 = Library.Scheme.FontColor
                    Library:AddToRegistry(iconLabel, { ImageColor3 = "FontColor" })
                end
                
                table.insert(Library.Corners, copyCorner)
                Library:AddToRegistry(copyBtn, { BackgroundColor3 = "MainColor" })
                Library:AddToRegistry(copyStroke, { Color = "OutlineColor" })
                pcall(function() copyBtn.MouseCursor = Enum.MouseCursor.PointingHand end)
                registerPressColor(copyBtn, function()
                    pcall(Info.OnCopyID, alt)
                end)
                
                btnXPos = btnXPos - 30
            end
            
            if showDelete then
                deleteBtn = New("ImageButton", {
                    Name = "DeleteBtn",
                    BackgroundColor3 = "MainColor",
                    Position = UDim2.new(1, btnXPos - 26, 0.5, -13),
                    Size = UDim2.fromOffset(26, 26),
                    Parent = cardFrame,
                })
                
                local deleteCorner = New("UICorner", { CornerRadius = UDim.new(0, 4), Parent = deleteBtn })
                local deleteStroke = New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = deleteBtn })
                
                local iconLabel = New("ImageLabel", {
                    Name = "Icon",
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(14, 14),
                    Parent = deleteBtn,
                })
                
                local deleteIconData = Library:GetCustomIcon("trash-2") or Library:GetCustomIcon("trash") or Library:GetCustomIcon("x")
                if deleteIconData then
                    iconLabel.Image = deleteIconData.Url
                    iconLabel.ImageRectOffset = deleteIconData.ImageRectOffset
                    iconLabel.ImageRectSize = deleteIconData.ImageRectSize
                    iconLabel.ImageColor3 = Library.Scheme.RedColor or Color3.fromRGB(240, 70, 70)
                end
                
                table.insert(Library.Corners, deleteCorner)
                Library:AddToRegistry(deleteBtn, { BackgroundColor3 = "MainColor" })
                Library:AddToRegistry(deleteStroke, { Color = "OutlineColor" })
                pcall(function() deleteBtn.MouseCursor = Enum.MouseCursor.PointingHand end)
                registerPressColor(deleteBtn, function()
                    local function doDelete()
                        if cardFrame and cardFrame.Parent then
                            cardFrame:Destroy()
                        end
                        AltList.Cards[alt.Name] = nil
                        AltList.SelectedAlts[alt.Name] = nil
                        task.defer(function()
                            Groupbox:Resize()
                        end)
                    end
                    if Info.OnDelete then
                        local success, dialog = pcall(Info.OnDelete, alt, doDelete)
                        if not success then
                            warn("OnDelete failed: " .. tostring(dialog))
                        end
                        return dialog
                    else
                        doDelete()
                    end
                end, true)
                
                btnXPos = btnXPos - 30
            end
            
            if showPause then
                pauseBtn = New("ImageButton", {
                    Name = "PauseBtn",
                    BackgroundColor3 = "MainColor",
                    Position = UDim2.new(1, btnXPos - 26, 0.5, -13),
                    Size = UDim2.fromOffset(26, 26),
                    Parent = cardFrame,
                })
                
                local pauseCorner = New("UICorner", { CornerRadius = UDim.new(0, 4), Parent = pauseBtn })
                local pauseStroke = New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = pauseBtn })
                
                pauseIconLabel = New("ImageLabel", {
                    Name = "Icon",
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(14, 14),
                    Parent = pauseBtn,
                })
                
                table.insert(Library.Corners, pauseCorner)
                Library:AddToRegistry(pauseBtn, { BackgroundColor3 = "MainColor" })
                Library:AddToRegistry(pauseStroke, { Color = "OutlineColor" })
                pcall(function() pauseBtn.MouseCursor = Enum.MouseCursor.PointingHand end)
                registerPressColor(pauseBtn, function()
                    pcall(Info.OnPause, alt)
                    task.delay(0.1, function()
                        pcall(updateCardVisual, alt.Name)
                    end)
                end)
                
                btnXPos = btnXPos - 30
            end

            if showStats then
                statsBtn = New("ImageButton", {
                    Name = "StatsBtn",
                    BackgroundColor3 = "MainColor",
                    Position = UDim2.new(1, btnXPos - 26, 0.5, -13),
                    Size = UDim2.fromOffset(26, 26),
                    Parent = cardFrame,
                })
                
                local configCorner = New("UICorner", { CornerRadius = UDim.new(0, 4), Parent = statsBtn })
                local configStroke = New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = statsBtn })
                
                local iconLabel = New("ImageLabel", {
                    Name = "Icon",
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(14, 14),
                    Parent = statsBtn,
                })
                
                local configIconData = Library:GetCustomIcon("chart-spline")
                if configIconData then
                    iconLabel.Image = configIconData.Url
                    iconLabel.ImageRectOffset = configIconData.ImageRectOffset
                    iconLabel.ImageRectSize = configIconData.ImageRectSize
                    iconLabel.ImageColor3 = Library.Scheme.FontColor
                    Library:AddToRegistry(iconLabel, { ImageColor3 = "FontColor" })
                end
                
                table.insert(Library.Corners, configCorner)
                Library:AddToRegistry(statsBtn, { BackgroundColor3 = "MainColor" })
                Library:AddToRegistry(configStroke, { Color = "OutlineColor" })
                pcall(function() statsBtn.MouseCursor = Enum.MouseCursor.PointingHand end)
                registerPressColor(statsBtn, function()
                    local success, dialog = pcall(Info.OnOpenStats, alt)
                    if not success then
                        warn("OnOpenStats failed: " .. tostring(dialog))
                    end
                    return dialog
                end, true)
                
                btnXPos = btnXPos - 30
            end
            
            table.insert(Library.Corners, cardCorner)
            table.insert(Library.Corners, avatarCorner)
            
            AltList.Cards[alt.Name] = {
                Frame = cardFrame,
                TextLabel = textLabel,
                SubLabel = subLabel,
                AvatarImage = avatarImage,
                PauseBtn = pauseBtn,
                PauseIconLabel = pauseIconLabel,
                StatsBtn = statsBtn,
                AltInfo = alt,
                CustomSettings = customSettings,
            }
            
            -- Hover animation
            cardFrame.MouseEnter:Connect(function()
                if not AltList.SelectedAlts[alt.Name] then
                    TweenService:Create(cardFrame, TweenInfo.new(0.15), { BackgroundTransparency = 0.45 }):Play()
                end
            end)
            cardFrame.MouseLeave:Connect(function()
                if not AltList.SelectedAlts[alt.Name] then
                    TweenService:Create(cardFrame, TweenInfo.new(0.15), { BackgroundTransparency = 0.75 }):Play()
                else
                    TweenService:Create(cardFrame, TweenInfo.new(0.15), { BackgroundTransparency = 0.95 }):Play()
                end
            end)
            
            toggleBtn.MouseButton1Click:Connect(function()
                local isOfflineAlert = false
                if not customSettings.IsMain then
                    local playerInGame = Players:FindFirstChild(alt.Name)
                    local isOnline = playerInGame ~= nil
                    local status = "Offline"
                    if isOnline then
                        status = "Online"
                    end
                    if Info.GetFarmingStatus then
                        local success, res = pcall(Info.GetFarmingStatus, alt, isOnline)
                        if success then
                            if type(res) == "string" then
                                status = res
                            elseif type(res) == "boolean" and res then
                                status = "Farming"
                            end
                        end
                    end
                    if status == "Offline" or status == "No Script" then
                        isOfflineAlert = true
                        runInQueue(function()
                            if Info.OnOfflineAlert then
                                pcall(Info.OnOfflineAlert, alt, status)
                            else
                                Library:Notify("User is currently offline or No Script")
                            end
                        end)
                    end
                end
                
                if not isOfflineAlert then
                    AltList.SelectedAlts[alt.Name] = not AltList.SelectedAlts[alt.Name]
                    updateCardVisual(alt.Name)
                    pcall(Info.OnToggle, alt, AltList.SelectedAlts[alt.Name])
                end
            end)
            

            
            -- Apply search filter if active
            if SearchBox and SearchBox.Text ~= "" then
                cardFrame.Visible = alt.Name:lower():find(SearchBox.Text:lower(), 1, true) ~= nil
            end
            
            updateCardVisual(alt.Name)
            task.defer(function()
                Groupbox:Resize()
            end)
        end

        for _, alt in ipairs(AltList.Accounts) do
            AltList:AddAccount(alt)
        end

        task.spawn(function()
            while task.wait(3) do
                local hasActiveCards = false
                for altName, card in pairs(AltList.Cards) do
                    if card.Frame and card.Frame.Parent then
                        hasActiveCards = true
                        pcall(updateCardVisual, altName)
                    end
                end
                if not hasActiveCards then
                    break
                end
            end
        end)

        function AltList:SetHideIdentity(state)
            AltList.HideIdentity = state
            for altName, card in pairs(AltList.Cards) do
                if card.AvatarImage then
                    if state then
                        card.AvatarImage.Image = CustomImageManager.GetAsset("PopCatSmirkClosed")
                        card.AvatarImage.ImageRectOffset = Vector2.zero
                        card.AvatarImage.ImageRectSize = Vector2.zero
                    else
                        if card.AltInfo.Id and tonumber(card.AltInfo.Id) and tonumber(card.AltInfo.Id) > 0 then
                            card.AvatarImage.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(card.AltInfo.Id) .. "&w=48&h=48"
                            card.AvatarImage.ImageRectOffset = Vector2.zero
                            card.AvatarImage.ImageRectSize = Vector2.zero
                        else
                            local userIcon = Library:GetCustomIcon("user")
                            if userIcon then
                                card.AvatarImage.Image = userIcon.Url
                                card.AvatarImage.ImageRectOffset = userIcon.ImageRectOffset
                                card.AvatarImage.ImageRectSize = userIcon.ImageRectSize
                            end
                        end
                    end
                end
                pcall(updateCardVisual, altName)
            end
        end

        if Idx then
            Library.Options[Idx] = AltList
        end

        return AltList
    end

    function Funcs:AddMacroStatus(Idx, Info)
        Info = Library:Validate(Info, Templates.MacroStatus)

        local Groupbox = self
        local Container = Groupbox.Container

        local MacroStatus = {
            Visible = Info.Visible,
            Type = "MacroStatus",
        }

        local IDLE_HEIGHT = 94
        local ACTIVE_HEIGHT = 104

        local Holder = New("Frame", {
            Name = "MacroStatusCard",
            BackgroundColor3 = Color3.new(1, 1, 1),
            ClipsDescendants = false,
            Size = UDim2.new(1, 0, 0, IDLE_HEIGHT),
            Visible = MacroStatus.Visible,
            Parent = Container,
        })
        MacroStatus.Holder = Holder
        New("UICorner", { CornerRadius = UDim.new(0, 7), Parent = Holder })
        New("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 25, 32)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 16, 21)),
            }),
            Parent = Holder,
        })
        Library:ApplyRimStroke(Holder, Color3.fromRGB(66, 66, 82), Color3.fromRGB(28, 28, 36), 1, 0)
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10),
            PaddingTop = UDim.new(0, 8),
            PaddingBottom = UDim.new(0, 8),
            Parent = Holder,
        })

        local HeaderRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Parent = Holder,
        })

        local StateDot = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(6, 6),
            BackgroundColor3 = Color3.fromRGB(140, 140, 156),
            Parent = HeaderRow,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = StateDot })

        local StatusLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(0.65, -12, 1, 0),
            Text = tostring(Info.Title or "Macro Status"),
            TextSize = 12,
            FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
            TextColor3 = "FontColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = HeaderRow,
        })

        local StatePill = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(0, 17),
            BackgroundColor3 = Color3.fromRGB(140, 140, 156),
            BackgroundTransparency = 0.88,
            Parent = HeaderRow,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = StatePill })
        local StatePillStroke = New("UIStroke", {
            Color = Color3.fromRGB(140, 140, 156),
            Thickness = 1,
            Transparency = 0.55,
            Parent = StatePill,
        })
        New("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7), Parent = StatePill })
        local StepLabel = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 1),
            Text = "IDLE",
            TextSize = 9,
            FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
            TextColor3 = Color3.fromRGB(178, 178, 194),
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = StatePill,
        })

        local RowsStack = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 24),
            Size = UDim2.new(1, 0, 0, 54),
            Parent = Holder,
        })
        New("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = RowsStack })

        local function MakeActionStrip(order, tagText, defaultVal, valColor)
            local strip = New("Frame", {
                Size = UDim2.new(1, 0, 0, 25),
                BackgroundColor3 = Color3.fromRGB(15, 15, 20),
                LayoutOrder = order,
                Parent = RowsStack,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 5), Parent = strip })
            Library:ApplyRimStroke(strip, Color3.fromRGB(48, 48, 60), Color3.fromRGB(28, 28, 36), 1, 0)

            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(8, 0),
                Size = UDim2.new(0, 48, 1, 0),
                Text = tagText,
                TextSize = 9,
                FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
                TextColor3 = Color3.fromRGB(132, 132, 148),
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = strip,
            })

            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 58, 0.5, 0),
                Size = UDim2.fromOffset(1, 11),
                BackgroundColor3 = Color3.fromRGB(46, 46, 58),
                BorderSizePixel = 0,
                Parent = strip,
            })

            local valWrap = New("Frame", {
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                Position = UDim2.fromOffset(66, 0),
                Size = UDim2.new(1, -74, 1, 0),
                Parent = strip,
            })

            local valLbl = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = defaultVal,
                TextSize = 11,
                FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium),
                TextColor3 = valColor,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = valWrap,
            })
            Library:SetUpMarquee(valLbl, strip, valWrap)

            return valLbl
        end

        local CurrentLabel = MakeActionStrip(1, "CURRENT", "None", Color3.fromRGB(238, 238, 248))
        local NextLabel = MakeActionStrip(2, "NEXT", "None", Color3.fromRGB(174, 174, 190))

        local ProgressBarBackground = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = Color3.fromRGB(32, 32, 42),
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 3),
            ClipsDescendants = true,
            Visible = false,
            Parent = Holder,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ProgressBarBackground })

        local ProgressBarFill = New("Frame", {
            BackgroundColor3 = Color3.fromRGB(110, 215, 160),
            BorderSizePixel = 0,
            Size = UDim2.fromScale(0, 1),
            Parent = ProgressBarBackground,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ProgressBarFill })

        local COLOR_PLAY = Color3.fromRGB(110, 215, 160)
        local COLOR_REC = Color3.fromRGB(240, 110, 120)
        local COLOR_WARN = Color3.fromRGB(245, 195, 85)
        local COLOR_IDLE = Color3.fromRGB(154, 154, 170)

        function MacroStatus:Update(stateInfo)
            stateInfo = stateInfo or {}

            if stateInfo.State then
                local rawState = tostring(stateInfo.State)
                local stateLower = rawState:lower()
                local step, total = rawState:match("%((%d+)/(%d+)%)")
                local progressScale = typeof(stateInfo.Progress) == "number" and math.clamp(stateInfo.Progress, 0, 1) or 0
                local pillText = "IDLE"
                local accentCol = COLOR_IDLE

                if stateLower:find("playing") or stateLower:find("running") or stateLower:find("active") then
                    accentCol = COLOR_PLAY
                    pillText = (step and total) and (step .. " / " .. total) or "PLAYING"
                    if step and total and tonumber(total) and tonumber(total) > 0 then
                        progressScale = math.clamp(tonumber(step) / tonumber(total), 0, 1)
                    end
                elseif stateLower:find("recording") or stateLower:find("rec") then
                    accentCol = COLOR_REC
                    pillText = (step and total) and ("REC " .. step .. "/" .. total) or "REC"
                    if progressScale == 0 then progressScale = 1 end
                elseif stateLower:find("pause") or stateLower:find("wait") then
                    accentCol = COLOR_WARN
                    pillText = (step and total) and (step .. " / " .. total) or "PAUSED"
                elseif step and total then
                    pillText = step .. " / " .. total
                    if tonumber(total) and tonumber(total) > 0 then
                        progressScale = math.clamp(tonumber(step) / tonumber(total), 0, 1)
                    end
                else
                    local cleaned = rawState:gsub("^Status:%s*", ""):gsub("%s*%b()", "")
                    if cleaned ~= "" then
                        pillText = string.upper(cleaned)
                    end
                end

                StateDot.BackgroundColor3 = accentCol
                StatePill.BackgroundColor3 = accentCol
                StatePillStroke.Color = accentCol
                StepLabel.TextColor3 = accentCol
                StepLabel.Text = pillText

                local showProgress = progressScale > 0
                ProgressBarBackground.Visible = showProgress
                Holder.Size = UDim2.new(1, 0, 0, showProgress and ACTIVE_HEIGHT or IDLE_HEIGHT)
                Groupbox:Resize()

                ProgressBarFill.BackgroundColor3 = accentCol
                TweenService:Create(ProgressBarFill, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                    Size = UDim2.fromScale(progressScale, 1),
                }):Play()
            end

            if stateInfo.Current ~= nil then
                local curStr = tostring(stateInfo.Current):gsub("^Current:%s*", "")
                CurrentLabel.Text = curStr ~= "" and curStr or "None"
            end

            if stateInfo.Next ~= nil then
                local nextStr = tostring(stateInfo.Next):gsub("^Next:%s*", "")
                NextLabel.Text = nextStr ~= "" and nextStr or "None"
            end
        end

        function MacroStatus:SetVisible(Visible)
            MacroStatus.Visible = Visible
            Holder.Visible = Visible
            Groupbox:Resize()
        end

        function MacroStatus:SetText(Text)
            local cleanText = tostring(Text or "Idle"):gsub("^Status:%s*", "")
            MacroStatus:Update({ State = cleanText })
        end

        table.insert(Groupbox.Elements, MacroStatus)
        Groupbox:Resize()

        if Idx then
            Library.Options[Idx] = MacroStatus
        end

        return MacroStatus
    end

    function Funcs:AddCheckbox(Idx, Info)
        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,
            Addons = {},

            Variant = "Checkbox",
            Type = "Toggle",
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(26, 0),
            Size = UDim2.new(1, -26, 1, 0),
            Text = Toggle.Text,
            TextSize = 14,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Checkbox = New("Frame", {
            BackgroundColor3 = Color3.fromRGB(19, 19, 25),
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Button,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, 5),
            Parent = Checkbox,
        })

        local CheckboxStroke = New("UIStroke", {
            Color = Color3.fromRGB(58, 58, 72),
            Thickness = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Parent = Checkbox,
        })

        local LazyCheckIcon = Library:GetCustomIcon("check")
        local CheckImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Image = LazyCheckIcon and LazyCheckIcon.Url or "",
            ImageColor3 = Color3.fromRGB(15, 15, 20),
            ImageRectOffset = LazyCheckIcon and LazyCheckIcon.ImageRectOffset or Vector2.zero,
            ImageRectSize = LazyCheckIcon and LazyCheckIcon.ImageRectSize or Vector2.zero,
            ImageTransparency = 1,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(12, 12),
            ZIndex = 2,
            Parent = Checkbox,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            CheckboxStroke.Transparency = Toggle.Disabled and 0.5 or 0

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                CheckImage.ImageTransparency = Toggle.Value and 0.6 or 1
                Checkbox.BackgroundColor3 = Library.Scheme.BackgroundColor
                CheckboxStroke.Color = Color3.fromRGB(46, 46, 56)
                return
            end

            local isOn = not not Toggle.Value
            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = isOn and 0 or 0.35,
            }):Play()
            TweenService:Create(CheckImage, Library.TweenInfo, {
                ImageTransparency = isOn and 0 or 1,
            }):Play()
            TweenService:Create(Checkbox, Library.TweenInfo, {
                BackgroundColor3 = isOn and (Library.Scheme.AccentColor or Color3.fromRGB(228, 228, 236)) or Color3.fromRGB(19, 19, 25),
            }):Play()
            TweenService:Create(CheckboxStroke, Library.TweenInfo, {
                Color = isOn and (Library.Scheme.AccentColor or Color3.fromRGB(228, 228, 236)) or Color3.fromRGB(58, 58, 72),
            }):Play()
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:SetValue(Value)
            if Toggle.Disabled then
                return
            end

            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            Library:UpdateDependencyBoxes()
            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon:Update()
                end
            end

            Button.Active = not Toggle.Disabled
            Toggle:Display()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            Groupbox:Resize()
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end)

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        Groupbox:Resize()

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        return Toggle
    end

    function Funcs:AddToggle(Idx, Info)
        if Library.ForceCheckbox then
            return Funcs.AddCheckbox(self, Idx, Info)
        end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,
            Addons = {},

            Variant = "Switch",
            Type = "Toggle",
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -40, 1, 0),
            Text = "",
            TextSize = 13,
            TextTransparency = 0.35,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        local LabelContainer = New("Frame", {
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 1, 0),
            Parent = Button,
        })

        local RealTextLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Text = Toggle.Text,
            TextSize = 13,
            TextColor3 = "FontColor",
            TextTransparency = 0.35,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = LabelContainer,
        })

        local LabelList = New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local function UpdateTextContainerSize()
            local AddonsWidth = LabelList.AbsoluteContentSize.X
            LabelContainer.Size = UDim2.new(1, -40 - (AddonsWidth > 0 and (AddonsWidth + 6) or 0), 1, 0)
        end
        LabelList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateTextContainerSize)
        task.defer(UpdateTextContainerSize)

        Library:SetUpMarquee(RealTextLabel, Button, LabelContainer)

        local Switch = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromOffset(32, 18),
            Parent = Button,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Switch,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 2),
            PaddingLeft = UDim.new(0, 2),
            PaddingRight = UDim.new(0, 2),
            PaddingTop = UDim.new(0, 2),
            Parent = Switch,
        })
        local SwitchStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Switch,
        })

        local Ball = New("Frame", {
            BackgroundColor3 = "FontColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Switch,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Ball,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            local Offset = Toggle.Value and 1 or 0

            Switch.BackgroundTransparency = Toggle.Disabled and 0.75 or 0
            SwitchStroke.Transparency = Toggle.Disabled and 0.75 or 0

            local sheen = Switch:FindFirstChild("AccentSheen") or Library:ApplyAccentSheen(Switch)
            sheen.Enabled = not not Toggle.Value
            Switch.BackgroundColor3 = Toggle.Value and Color3.new(1, 1, 1) or Library.Scheme.SurfaceColor
            SwitchStroke.Color = Toggle.Value and Library.Scheme.AccentColor or Color3.fromRGB(62, 62, 82)
            Library.Registry[Switch].BackgroundColor3 = Toggle.Value and "WhiteColor" or "SurfaceColor"
            Library.Registry[SwitchStroke].Color = Toggle.Value and "AccentColor" or "RimLightColor"

            if Toggle.Disabled then
                RealTextLabel.TextTransparency = 0.8
                Ball.AnchorPoint = Vector2.new(Offset, 0)
                Ball.Position = UDim2.fromScale(Offset, 0)

                Ball.BackgroundColor3 = Library:GetDarkerColor(Library.Scheme.FontColor)
                Library.Registry[Ball].BackgroundColor3 = function()
                    return Library:GetDarkerColor(Library.Scheme.FontColor)
                end

                return
            end

            TweenService:Create(RealTextLabel, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.32,
            }):Play()
            TweenService:Create(Ball, Library.TweenInfo, {
                AnchorPoint = Vector2.new(Offset, 0),
                Position = UDim2.fromScale(Offset, 0),
                BackgroundColor3 = Toggle.Value and Color3.fromRGB(14, 14, 18) or Color3.fromRGB(190, 190, 202),
            }):Play()
            Library.Registry[Ball].BackgroundColor3 = function()
                return Toggle.Value and Color3.fromRGB(14, 14, 18) or Color3.fromRGB(190, 190, 202)
            end
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:SetValue(Value)
            if Toggle.Disabled then
                return
            end

            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            Library:UpdateDependencyBoxes()
            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon:Update()
                end
            end

            Button.Active = not Toggle.Disabled
            Toggle:Display()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            Groupbox:Resize()
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            RealTextLabel.Text = Text
        end

        Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end)

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            RealTextLabel.TextColor3 = Library.Scheme.RedColor
            Library.Registry[RealTextLabel].TextColor3 = "RedColor"
        end

        Toggle:Display()
        Groupbox:Resize()

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        return Toggle
    end

    function Funcs:AddInput(Idx, Info)
        if typeof(Info) == "table" and (typeof(Info.VerifyValue) == "function" and Info.Finished ~= true) then
            Info.Finished = true
        end

        Info = Library:Validate(Info, Templates.Input)

        local Groupbox = self
        local Container = Groupbox.Container

        local Input = {
            Text = Info.Text,
            Value = Info.Default,

            Finished = Info.Finished,
            Numeric = Info.Numeric,
            ClearTextOnFocus = Info.ClearTextOnFocus,
            ClearTextOnBlur = Info.ClearTextOnBlur,
            Placeholder = Info.Placeholder,
            AllowEmpty = Info.AllowEmpty,
            EmptyReset = Info.EmptyReset,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            VerifyValue = Info.VerifyValue,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Input",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 44),
            Visible = Input.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Input.Text,
            TextSize = 12,
            TextColor3 = "MutedColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        local Box = New("TextBox", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = Color3.fromRGB(22, 22, 28),
            ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus,
            PlaceholderText = Input.Placeholder,
            PlaceholderColor3 = Color3.fromRGB(134, 134, 148),
            TextColor3 = Color3.fromRGB(242, 242, 248),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 28),
            Text = Input.Value,
            TextEditable = not Input.Disabled,
            TextScaled = false,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClipsDescendants = true,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 9),
            PaddingRight = UDim.new(0, 9),
            PaddingTop = UDim.new(0, 3),
            Parent = Box,
        })

        Library:ApplyRimStroke(Box, Color3.fromRGB(64, 64, 76), Color3.fromRGB(30, 30, 38), 1, 0)

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )

        function Input:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Input.Disabled and 0.8 or 0
            Box.TextTransparency = Input.Disabled and 0.8 or 0
        end

        function Input:OnChanged(Func)
            Input.Changed = Func
        end

        function Input:SetValue(Text)
            if not Input.AllowEmpty and Trim(Text) == "" then
                Text = Input.EmptyReset
            end

            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength)
            end

            if Input.Numeric then
                if #tostring(Text) > 0 and not tonumber(Text) then
                    Text = Input.Value
                end
            end

            if typeof(Info.VerifyValue) == "function" and (Text ~= Input.EmptyReset and Info.VerifyValue(Text) ~= true) then
                Text = Input.EmptyReset
            end

            Input.Value = Text
            Box.Text = Text

            if not Input.Disabled then
                Library:SafeCallback(Input.Callback, Input.Value)
                Library:SafeCallback(Input.Changed, Input.Value)
            end
        end

        function Input:SetDisabled(Disabled: boolean)
            Input.Disabled = Disabled

            if Input.TooltipTable then
                Input.TooltipTable.Disabled = Input.Disabled
            end

            Box.ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus
            Box.TextEditable = not Input.Disabled
            Input:UpdateColors()
        end

        function Input:SetVisible(Visible: boolean)
            Input.Visible = Visible

            Holder.Visible = Input.Visible
            Groupbox:Resize()
        end

        function Input:SetText(Text: string)
            Input.Text = Text
            Label.Text = Text
        end

        if Input.Finished then
            Box.FocusLost:Connect(function(Enter)
                if not Enter then
                    if Input.ClearTextOnBlur then
                        Box.Text = Input.Value
                    end

                    return
                end

                Input:SetValue(Box.Text)
            end)
        else
            Box:GetPropertyChangedSignal("Text"):Connect(function()
                if Box.Text == Input.Value then return end
                
                Input:SetValue(Box.Text)
            end)
        end

        if typeof(Input.Tooltip) == "string" or typeof(Input.DisabledTooltip) == "string" then
            Input.TooltipTable = Library:AddTooltip(Input.Tooltip, Input.DisabledTooltip, Box)
            Input.TooltipTable.Disabled = Input.Disabled
        end

        Groupbox:Resize()

        Input.Holder = Holder
        table.insert(Groupbox.Elements, Input)

        Input.Default = Input.Value
        if typeof(Info.VerifyValue) == "function" and (Input.Default ~= Input.EmptyReset and Info.VerifyValue(Input.Default) ~= true) then
            Input:SetValue(Input.EmptyReset)
            Input.Default = Input.EmptyReset
        end
        
        Options[Idx] = Input

        return Input
    end

    function Funcs:AddSlider(Idx, Info)
        Info = Library:Validate(Info, Templates.Slider)

        local Groupbox = self
        local Container = Groupbox.Container

        local Slider = {
            Text = Info.Text,
            Value = Info.Default,

            Min = Info.Min,
            Max = Info.Max,

            Prefix = Info.Prefix,
            Suffix = Info.Suffix,
            Compact = Info.Compact,
            Rounding = Info.Rounding,
            HideMax = Info.HideMax,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Slider",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Compact and 20 or 34),
            Visible = Slider.Visible,
            Parent = Container,
        })

        local SliderLabel
        if not Info.Compact then
            SliderLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.58, 0, 0, 14),
                Text = Slider.Text,
                TextSize = 12,
                TextColor3 = "MutedColor",
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = Holder,
            })
        end

        local Bar = New("TextButton", {
            Active = not Slider.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = Color3.fromRGB(22, 22, 28),
            Position = UDim2.new(0, 0, 1, -3),
            Size = UDim2.new(1, 0, 0, Info.Compact and 14 or 9),
            Text = "",
            Parent = Holder,
        })
        Library:ApplyRimStroke(Bar, Color3.fromRGB(58, 58, 70), Color3.fromRGB(28, 28, 36), 1, 0)
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Bar })

        local DisplayLabel
        if Info.Compact then
            DisplayLabel = New("TextLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 14),
                BackgroundColor3 = Color3.fromRGB(16, 16, 20),
                BackgroundTransparency = 0.15,
                Text = "",
                TextColor3 = Color3.fromRGB(242, 242, 248),
                TextSize = 10,
                ZIndex = 4,
                Parent = Bar,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = DisplayLabel })
            New("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), Parent = DisplayLabel })
        else
            DisplayLabel = New("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.fromScale(1, 0),
                BackgroundTransparency = 1,
                Size = UDim2.new(0.42, 0, 0, 14),
                Text = "",
                TextColor3 = Color3.fromRGB(236, 236, 244),
                FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = Holder,
            })
        end

        local Fill = New("Frame", {
            BackgroundColor3 = Color3.new(1, 1, 1),
            Size = UDim2.fromScale(0.5, 1),
            ZIndex = 2,
            Parent = Bar,
        })
        Library:ApplyAccentSheen(Fill)
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Fill })

        local Thumb = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(13, 13),
            BackgroundColor3 = Color3.fromRGB(248, 248, 252),
            Visible = not Info.Compact,
            ZIndex = 3,
            Parent = Fill,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Thumb })
        New("UIStroke", { Color = Color3.fromRGB(14, 14, 18), Thickness = 1.5, Parent = Thumb })

        function Slider:UpdateColors()
            if Library.Unloaded then
                return
            end

            if SliderLabel then
                SliderLabel.TextTransparency = Slider.Disabled and 0.8 or 0
            end
            DisplayLabel.TextTransparency = Slider.Disabled and 0.8 or 0

            Fill.BackgroundColor3 = Slider.Disabled and Library.Scheme.OutlineColor or Color3.new(1, 1, 1)
        end

        function Slider:Display()
            if Library.Unloaded then
                return
            end

            local CustomDisplayText = nil
            if Info.FormatDisplayValue then
                CustomDisplayText = Info.FormatDisplayValue(Slider, Slider.Value)
            end

            if CustomDisplayText then
                DisplayLabel.Text = tostring(CustomDisplayText)
            else
                if Info.Compact then
                    DisplayLabel.Text =
                        string.format("%s: %s%s%s", Slider.Text, Slider.Prefix, Slider.Value, Slider.Suffix)
                elseif Info.HideMax then
                    DisplayLabel.Text = string.format("%s%s%s", Slider.Prefix, Slider.Value, Slider.Suffix)
                else
                    DisplayLabel.Text = string.format(
                        "%s%s%s/%s%s%s",
                        Slider.Prefix,
                        Slider.Value,
                        Slider.Suffix,
                        Slider.Prefix,
                        Slider.Max,
                        Slider.Suffix
                    )
                end
            end

            local X = (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min)
            Fill.Size = UDim2.fromScale(X, 1)
        end

        function Slider:OnChanged(Func)
            Slider.Changed = Func
        end

        function Slider:SetMax(Value)
            assert(Value > Slider.Min, "Max value cannot be less than the current min value.")

            Slider:SetValue(math.clamp(Slider.Value, Slider.Min, Value))
            Slider.Max = Value
            Slider:Display()
        end

        function Slider:SetMin(Value)
            assert(Value < Slider.Max, "Min value cannot be greater than the current max value.")

            Slider:SetValue(math.clamp(Slider.Value, Value, Slider.Max))
            Slider.Min = Value
            Slider:Display()
        end

        function Slider:SetValue(Str)
            if Slider.Disabled then
                return
            end

            local Num = tonumber(Str)
            if not Num or Num == Slider.Value then
                return
            end

            Num = math.clamp(Num, Slider.Min, Slider.Max)

            Slider.Value = Num
            Slider:Display()

            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:SafeCallback(Slider.Changed, Slider.Value)
        end

        function Slider:SetDisabled(Disabled: boolean)
            Slider.Disabled = Disabled

            if Slider.TooltipTable then
                Slider.TooltipTable.Disabled = Slider.Disabled
            end

            Bar.Active = not Slider.Disabled
            Slider:UpdateColors()
        end

        function Slider:SetVisible(Visible: boolean)
            Slider.Visible = Visible

            Holder.Visible = Slider.Visible
            Groupbox:Resize()
        end

        function Slider:SetText(Text: string)
            Slider.Text = Text
            if SliderLabel then
                SliderLabel.Text = Text
                return
            end
            Slider:Display()
        end

        function Slider:SetPrefix(Prefix: string)
            Slider.Prefix = Prefix
            Slider:Display()
        end

        function Slider:SetSuffix(Suffix: string)
            Slider.Suffix = Suffix
            Slider:Display()
        end

        Bar.InputBegan:Connect(function(Input: InputObject)
            if not IsClickInput(Input) or Slider.Disabled then
                return
            end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = false
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = false
            end

            while IsDragInput(Input) do
                local Location = Mouse.X
                local Scale = math.clamp((Location - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)

                local OldValue = Slider.Value
                Slider.Value = Round(Slider.Min + ((Slider.Max - Slider.Min) * Scale), Slider.Rounding)

                Slider:Display()
                if Slider.Value ~= OldValue then
                    Library:SafeCallback(Slider.Callback, Slider.Value)
                    Library:SafeCallback(Slider.Changed, Slider.Value)
                end

                RunService.RenderStepped:Wait()
            end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = true
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = true
            end
        end)

        if typeof(Slider.Tooltip) == "string" or typeof(Slider.DisabledTooltip) == "string" then
            Slider.TooltipTable = Library:AddTooltip(Slider.Tooltip, Slider.DisabledTooltip, Bar)
            Slider.TooltipTable.Disabled = Slider.Disabled
        end

        Slider:UpdateColors()
        Slider:Display()
        Groupbox:Resize()

        Slider.Holder = Holder
        table.insert(Groupbox.Elements, Slider)

        Slider.Default = Slider.Value

        Options[Idx] = Slider

        return Slider
    end

    function Funcs:AddDropdown(Idx, Info)
        Info = Library:Validate(Info, Templates.Dropdown)

        local Groupbox = self
        local Container = Groupbox.Container

        if Info.SpecialType == "Player" then
            Info.Values = GetPlayers(Info.ExcludeLocalPlayer)
            Info.AllowNull = true
        elseif Info.SpecialType == "Team" then
            Info.Values = GetTeams()
            Info.AllowNull = true
        end

        local Dropdown = {
            Text = typeof(Info.Text) == "string" and Info.Text or nil,

            Value = Info.Multi and {} or nil,
            Values = Info.Values,
            DisabledValues = Info.DisabledValues,
            ValueImages = Info.ValueImages,

            Multi = Info.Multi,

            SpecialType = Info.SpecialType,
            ExcludeLocalPlayer = Info.ExcludeLocalPlayer,
            EnablePlayerImages = Info.EnablePlayerImages,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Dropdown",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Dropdown.Text and 44 or 26),
            Visible = Dropdown.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Dropdown.Text,
            TextSize = 12,
            TextColor3 = "MutedColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not not Info.Text,
            ZIndex = 3,
            Parent = Holder,
        })

        local DisplayContainer = New("TextButton", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "SurfaceColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 26),
            Text = "",
            TextTransparency = 1,
            ZIndex = 2,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 9),
            PaddingRight = UDim.new(0, 8),
            Parent = DisplayContainer,
        })

        DisplayContainer.BackgroundColor3 = Color3.fromRGB(25, 25, 31)
        Library:ApplyRimStroke(DisplayContainer, Color3.fromRGB(66, 66, 78), Color3.fromRGB(30, 30, 38), 1, 0)
        New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = DisplayContainer })

        local DisplayImage = New("ImageLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(15, 15),
            Image = "",
            ImageTransparency = 1,
            ZIndex = 3,
            Parent = DisplayContainer,
        })

        local DisplayButton = New("TextButton", {
            Active = not Dropdown.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -20, 1, 0),
            Text = "---",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 3,
            Parent = DisplayContainer,
        })

        local ChevronIcon = Library:GetCustomIcon("chevron-down")
        local ArrowImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Image = ChevronIcon and ChevronIcon.Url or "",
            ImageColor3 = "MutedColor",
            ImageRectOffset = ChevronIcon and ChevronIcon.ImageRectOffset or Vector2.zero,
            ImageRectSize = ChevronIcon and ChevronIcon.ImageRectSize or Vector2.zero,
            ImageTransparency = 0.1,
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            ZIndex = 4,
            Parent = DisplayContainer,
        })

        local SearchBox
        if Info.Searchable then
            SearchBox = New("TextBox", {
                BackgroundTransparency = 1,
                PlaceholderText = "Search...",
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.new(1, -20, 1, 0),
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                ZIndex = 4,
                Parent = DisplayButton,
            })
        end

        local GetValueImage = function(Value)
            if not Value then return nil end
            local ValueImage = nil
            if Dropdown.SpecialType == "Player" and Dropdown.EnablePlayerImages == true then
                if typeof(Value) == "Instance" and Value:IsA("Player") then
                    ValueImage = { Url = string.format("rbxthumb://type=AvatarHeadShot&id=%s&w=48&h=48", tostring(Value.UserId)) }
                end
            elseif Info.ValueImages and Info.ValueImages[Value] then
                ValueImage = Library:GetCustomIcon(Info.ValueImages[Value])
            end
            return ValueImage
        end

        local MenuTable = Library:AddContextMenu(
            DisplayContainer,
            function()
                return UDim2.fromOffset((DisplayContainer.AbsoluteSize.X / Library.DPIScale), 0)
            end,
            function()
                return { 0, DisplayContainer.AbsoluteSize.Y + 5 }
            end,
            2,
            function(Active: boolean)
                DisplayButton.TextTransparency = (Active and SearchBox) and 1 or 0
                TweenService:Create(ArrowImage, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Rotation = Active and 180 or 0,
                    ImageTransparency = Active and 0 or 0.1,
                    ImageColor3 = Active and Library.Scheme.FontColor or Library.Scheme.MutedColor,
                }):Play()
                if SearchBox then
                    SearchBox.Text = ""
                    SearchBox.Visible = Active
                end
            end,
            false
        )
        Dropdown.Menu = MenuTable

        MenuTable.Menu.BackgroundColor3 = Color3.fromRGB(17, 17, 22)
        MenuTable.Menu.AutomaticCanvasSize = Enum.AutomaticSize.None
        if MenuTable.List then
            MenuTable.List.Padding = UDim.new(0, 4)
        end
        New("UIPadding", {
            PaddingTop = UDim.new(0, 6),
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            Parent = MenuTable.Menu,
        })

        local ROW_H = 25
        local ROW_GAP = 4
        local MENU_PAD_Y = 12

        function Dropdown:RecalculateListSize(Count)
            local TotalCount = Count or GetTableSize(Dropdown.Values)
            local VisibleCount = math.clamp(TotalCount, 0, Info.MaxVisibleDropdownItems)
            local Y = VisibleCount > 0 and (VisibleCount * ROW_H + math.max(0, VisibleCount - 1) * ROW_GAP + MENU_PAD_Y) or 0
            local CanvasY = TotalCount > 0 and (TotalCount * ROW_H + math.max(0, TotalCount - 1) * ROW_GAP + MENU_PAD_Y) or 0

            MenuTable.Menu.CanvasSize = UDim2.fromOffset(0, CanvasY)
            MenuTable:SetSize(function()
                return UDim2.fromOffset((DisplayContainer.AbsoluteSize.X / Library.DPIScale), Y)
            end)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Dropdown.Disabled and 0.8 or 0
            DisplayButton.TextTransparency = Dropdown.Disabled and 0.8 or 0
            DisplayImage.ImageTransparency = Dropdown.Disabled and 0.8 or 0
            ArrowImage.ImageTransparency = Dropdown.Disabled and 0.8 or MenuTable.Active and 0 or 0.1
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Str = ""
            local ValueImage = nil

            if Info.Multi then
                for _, Value in Dropdown.Values do
                    if Dropdown.Value[Value] then
                        if not ValueImage then
                            ValueImage = GetValueImage(Value)
                        end

                        Str = Str
                            .. (Info.FormatDisplayValue and tostring(Info.FormatDisplayValue(Value)) or tostring(Value))
                            .. ", "
                    end
                end

                Str = Str:sub(1, #Str - 2)
            else
                ValueImage = GetValueImage(Dropdown.Value)
                Str = Dropdown.Value and tostring(Dropdown.Value) or ""

                if Str ~= "" and Info.FormatDisplayValue then
                    Str = tostring(Info.FormatDisplayValue(Str))
                end
            end

            if #Str > 25 then
                Str = Str:sub(1, 22) .. "..."
            end

            DisplayButton.Text = (Str == "" and "---" or Str)

            if ValueImage then
                DisplayImage.Image = ValueImage.Url
                DisplayImage.ImageRectOffset = ValueImage.ImageRectOffset or Vector2.zero
                DisplayImage.ImageRectSize = ValueImage.ImageRectSize or Vector2.zero
                DisplayImage.ImageTransparency = 0
            else
                DisplayImage.Image = ""
                DisplayImage.ImageTransparency = 1
            end

            DisplayButton.Size = ValueImage and UDim2.new(1, -36, 1, 0) or UDim2.new(1, -20, 1, 0)
            DisplayButton.Position = ValueImage and UDim2.fromOffset(20, 0) or UDim2.fromOffset(0, 0)
        end

        function Dropdown:GetActiveValues()
            if Info.Multi then
                local Table = {}

                for Value, Bool in Dropdown.Value do
                    table.insert(Table, Value)
                end

                return Table
            end

            return Dropdown.Value and 1 or 0
        end

        local CheckIcon = Library:GetCustomIcon("check")
        local Buttons = {}
        function Dropdown:BuildDropdownList()
            local Values = Dropdown.Values
            local DisabledValues = Dropdown.DisabledValues

            for Button, _ in Buttons do
                Button.Parent:Destroy()
            end
            table.clear(Buttons)

            local Count = 0
            for _, Value in Values do
                local FormattedValue = tostring(Info.FormatListValue and Info.FormatListValue(Value) or Value)
                if SearchBox and not FormattedValue:lower():match(SearchBox.Text:lower()) then
                    continue
                end

                Count += 1

                local IsDisabled = table.find(DisabledValues, Value)
                local Table = {}
                local ValueImage = GetValueImage(Value)
                local IsHovered = false

                local RowFrame = New("Frame", {
                    BackgroundColor3 = Color3.fromRGB(39, 39, 50),
                    BackgroundTransparency = 1,
                    LayoutOrder = IsDisabled and 1 or 0,
                    Size = UDim2.new(1, 0, 0, ROW_H),
                    ZIndex = 21,
                    Parent = MenuTable.Menu,
                })
                New("UICorner", { CornerRadius = UDim.new(0, 5), Parent = RowFrame })
                local RowStroke = Library:ApplyRimStroke(RowFrame, Color3.fromRGB(74, 74, 90), Color3.fromRGB(38, 38, 48), 1, 1)

                local Image = ValueImage and New("ImageLabel", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Image = ValueImage.Url,
                    ImageRectOffset = ValueImage.ImageRectOffset,
                    ImageRectSize = ValueImage.ImageRectSize,
                    ImageTransparency = 0.4,
                    Size = UDim2.fromOffset(15, 15),
                    Position = UDim2.new(0, 7, 0.5, 0),
                    ZIndex = 22,
                    Parent = RowFrame,
                })

                local CheckMark = New("ImageLabel", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundTransparency = 1,
                    Image = CheckIcon and CheckIcon.Url or "",
                    ImageRectOffset = CheckIcon and CheckIcon.ImageRectOffset or Vector2.zero,
                    ImageRectSize = CheckIcon and CheckIcon.ImageRectSize or Vector2.zero,
                    ImageColor3 = Color3.fromRGB(238, 238, 248),
                    ImageTransparency = 1,
                    Position = UDim2.new(1, -8, 0.5, 0),
                    Size = UDim2.fromOffset(13, 13),
                    ZIndex = 22,
                    Parent = RowFrame,
                })

                local Button = New("TextButton", {
                    BackgroundTransparency = 1,
                    Size = ValueImage and UDim2.new(1, -44, 1, 0) or UDim2.new(1, -24, 1, 0),
                    Position = ValueImage and UDim2.fromOffset(22, 0) or UDim2.fromOffset(0, 0),
                    Text = FormattedValue,
                    TextColor3 = Color3.fromRGB(168, 168, 182),
                    TextSize = 12,
                    TextTransparency = 0,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 23,
                    Parent = RowFrame,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 4),
                    Parent = Button,
                })

                local ClickHitbox = New("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 1),
                    Text = "",
                    ZIndex = 24,
                    Parent = RowFrame,
                })

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Value]
                else
                    Selected = Dropdown.Value == Value
                end

                function Table:UpdateButton()
                    if Info.Multi then
                        Selected = Dropdown.Value[Value]
                    else
                        Selected = Dropdown.Value == Value
                    end

                    if IsDisabled then
                        RowFrame.BackgroundTransparency = 1
                        RowStroke.Transparency = 1
                        Button.Text = FormattedValue
                        Button.TextColor3 = Color3.fromRGB(110, 110, 122)
                        Button.TextTransparency = 0.5
                        CheckMark.ImageTransparency = 1
                    elseif Selected then
                        RowFrame.BackgroundColor3 = IsHovered and Color3.fromRGB(42, 42, 54) or Color3.fromRGB(34, 34, 44)
                        RowFrame.BackgroundTransparency = 0
                        RowStroke.Transparency = 0.2
                        Button.Text = "<b>" .. FormattedValue .. "</b>"
                        Button.TextColor3 = Color3.fromRGB(244, 244, 250)
                        Button.TextTransparency = 0
                        CheckMark.ImageTransparency = 0
                    elseif IsHovered then
                        RowFrame.BackgroundColor3 = Color3.fromRGB(29, 29, 38)
                        RowFrame.BackgroundTransparency = 0
                        RowStroke.Transparency = 0.55
                        Button.Text = FormattedValue
                        Button.TextColor3 = Color3.fromRGB(222, 222, 234)
                        Button.TextTransparency = 0
                        CheckMark.ImageTransparency = 1
                    else
                        RowFrame.BackgroundTransparency = 1
                        RowStroke.Transparency = 1
                        Button.Text = FormattedValue
                        Button.TextColor3 = Color3.fromRGB(162, 162, 176)
                        Button.TextTransparency = 0
                        CheckMark.ImageTransparency = 1
                    end

                    if Image then
                        Image.ImageTransparency = IsDisabled and 0.8 or Selected and 0 or 0.35
                    end
                end

                if not IsDisabled then
                    ClickHitbox.MouseEnter:Connect(function()
                        IsHovered = true
                        Table:UpdateButton()
                    end)
                    ClickHitbox.MouseLeave:Connect(function()
                        IsHovered = false
                        Table:UpdateButton()
                    end)
                    ClickHitbox.MouseButton1Click:Connect(function()
                        local Try = not Selected

                        if not (Dropdown:GetActiveValues() == 1 and not Try and not Info.AllowNull) then
                            Selected = Try
                            if Info.Multi then
                                Dropdown.Value[Value] = Selected and true or nil
                            else
                                Dropdown.Value = Selected and Value or nil
                            end

                            for _, OtherButton in Buttons do
                                OtherButton:UpdateButton()
                            end
                        end

                        Table:UpdateButton()
                        Dropdown:Display()

                        Library:UpdateDependencyBoxes()
                        Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
                        Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
                    end)
                end

                Table:UpdateButton()
                Dropdown:Display()

                Buttons[Button] = Table
            end

            Dropdown:RecalculateListSize(Count)
        end

        function Dropdown:SetValue(Value)
            if Info.Multi then
                local Table = {}
				
                for Val, Active in Value or {} do
                    if typeof(Active) ~= "boolean" then
                        Table[Active] = true
                    elseif Active and table.find(Dropdown.Values, Val) then
                        Table[Val] = true
                    end
                end

                Dropdown.Value = Table
            else
                if table.find(Dropdown.Values, Value) then
                    Dropdown.Value = Value
                elseif not Value then
                    Dropdown.Value = nil
                end
            end

            Dropdown:Display()
            for _, Button in Buttons do
                Button:UpdateButton()
            end

            if not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
                Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
                Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
            end
        end

        function Dropdown:SetValues(Values)
            Dropdown.Values = Values
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddValues(Values)
            if typeof(Values) == "table" then
                for _, val in Values do
                    table.insert(Dropdown.Values, val)
                end
            elseif typeof(Values) == "string" then
                table.insert(Dropdown.Values, Values)
            else
                return
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabledValues(DisabledValues)
            Dropdown.DisabledValues = DisabledValues
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddDisabledValues(DisabledValues)
            if typeof(DisabledValues) == "table" then
                for _, val in DisabledValues do
                    table.insert(Dropdown.DisabledValues, val)
                end
            elseif typeof(DisabledValues) == "string" then
                table.insert(Dropdown.DisabledValues, DisabledValues)
            else
                return
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end
            
            Dropdown.ValueImages = ValueImages
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end
            
            for key, val in ValueImages do
                Dropdown.ValueImages[key] = val
            end
            
            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabled(Disabled: boolean)
            Dropdown.Disabled = Disabled

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable.Disabled = Dropdown.Disabled
            end

            MenuTable:Close()
            DisplayButton.Active = not Dropdown.Disabled
            Dropdown:UpdateColors()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible

            Holder.Visible = Dropdown.Visible
            Groupbox:Resize()
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text
            Holder.Size = UDim2.new(1, 0, 0, Text and 39 or 21)

            Label.Text = Text and Text or ""
            Label.Visible = not not Text
        end

        local ToggleDropdown = function()
            if Dropdown.Disabled then
                return
            end

            MenuTable:Toggle()
        end

        DisplayContainer.MouseButton1Click:Connect(ToggleDropdown)
        DisplayButton.MouseButton1Click:Connect(ToggleDropdown)

        if SearchBox then
            SearchBox:GetPropertyChangedSignal("Text"):Connect(Dropdown.BuildDropdownList)
        end

        local Defaults = {}
        if typeof(Info.Default) == "string" then
            local Index = table.find(Dropdown.Values, Info.Default)
            if Index then
                table.insert(Defaults, Index)
            end
        elseif typeof(Info.Default) == "table" then
            for _, Value in next, Info.Default do
                local Index = table.find(Dropdown.Values, Value)
                if Index then
                    table.insert(Defaults, Index)
                end
            end
        elseif Dropdown.Values[Info.Default] ~= nil then
            table.insert(Defaults, Info.Default)
        end

        if next(Defaults) then
            for i = 1, #Defaults do
                local Index = Defaults[i]
                if Info.Multi then
                    Dropdown.Value[Dropdown.Values[Index]] = true
                else
                    Dropdown.Value = Dropdown.Values[Index]
                end

                if not Info.Multi then
                    break
                end
            end
        end

        if typeof(Dropdown.Tooltip) == "string" or typeof(Dropdown.DisabledTooltip) == "string" then
            Dropdown.TooltipTable = Library:AddTooltip(Dropdown.Tooltip, Dropdown.DisabledTooltip, DisplayContainer)
            Dropdown.TooltipTable.Disabled = Dropdown.Disabled
        end

        Dropdown:UpdateColors()
        Dropdown:Display()
        Dropdown:BuildDropdownList()
        Groupbox:Resize()

        Dropdown.Holder = Holder
        table.insert(Groupbox.Elements, Dropdown)

        Dropdown.Default = Defaults
        Dropdown.DefaultValues = Dropdown.Values

        Options[Idx] = Dropdown

        return Dropdown
    end

    function Funcs:AddViewport(Idx, Info)
        Info = Library:Validate(Info, Templates.Viewport)

        local Groupbox = self
        local Container = Groupbox.Container

        local Dragging, Pinching = false, false
        local LastMousePos, LastPinchDist = nil, 0

        local ViewportObject = Info.Object
        if Info.Clone and typeof(Info.Object) == "Instance" then
            if Info.Object.Archivable then
                ViewportObject = ViewportObject:Clone()
            else
                Info.Object.Archivable = true
                ViewportObject = ViewportObject:Clone()
                Info.Object.Archivable = false
            end
        end

        local Viewport = {
            Object = ViewportObject,
            Camera = if not Info.Camera then Instance.new("Camera") else Info.Camera,
            Interactive = Info.Interactive,
            AutoFocus = Info.AutoFocus,
            Visible = Info.Visible,
            Type = "Viewport",
        }

        if Viewport.Object ~= nil then
            assert(
                typeof(Viewport.Object) == "Instance" and (Viewport.Object:IsA("BasePart") or Viewport.Object:IsA("Model")),
                "Instance must be a BasePart or Model."
            )
        end

        assert(
            typeof(Viewport.Camera) == "Instance" and Viewport.Camera:IsA("Camera"),
            "Camera must be a valid Camera instance."
        )

        local function GetModelSize(model)
            if model:IsA("BasePart") then
                return model.Size
            end

            return select(2, model:GetBoundingBox())
        end

        local function FocusCamera()
            local ModelSize = GetModelSize(Viewport.Object)
            local MaxExtent = math.max(ModelSize.X, ModelSize.Y, ModelSize.Z)
            local CameraDistance = MaxExtent * 1.22
            local ModelPosition = Viewport.Object:GetPivot().Position

            Viewport.Camera.CFrame =
                CFrame.new(ModelPosition + Vector3.new(0, MaxExtent * 0.22, CameraDistance), ModelPosition)
        end

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Viewport.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            ClipsDescendants = true,
            Parent = Holder,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 7), Parent = Box })
        New("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 27)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 17)),
            }),
            Parent = Box,
        })
        Library:ApplyRimStroke(Box, Color3.fromRGB(64, 64, 80), Color3.fromRGB(28, 28, 36), 1, 0)

        local ViewportFrame = New("ViewportFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            LightColor = Color3.fromRGB(255, 255, 255),
            Ambient = Color3.fromRGB(165, 165, 185),
            LightDirection = Vector3.new(-1, -1, -1),
            Parent = Box,
            CurrentCamera = Viewport.Camera,
            Active = Viewport.Interactive,
        })
        if Viewport.Interactive then
            New("TextLabel", {
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.new(1, -8, 1, -5),
                AutomaticSize = Enum.AutomaticSize.XY,
                BackgroundTransparency = 1,
                Text = "Drag to orbit · Scroll to zoom",
                TextColor3 = Color3.fromRGB(130, 130, 146),
                TextTransparency = 0.25,
                TextSize = 10,
                ZIndex = 3,
                Parent = Box,
            })
        end
        Viewport.Camera.Parent = ViewportFrame

        ViewportFrame.MouseEnter:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = false
            end
        end)

        ViewportFrame.MouseLeave:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = true
            end
        end)

        ViewportFrame.InputBegan:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 then
                Dragging = true
                LastMousePos = input.Position
            elseif input.UserInputType == Enum.UserInputType.Touch and not Pinching then
                Dragging = true
                LastMousePos = input.Position
            end
        end)

        Library:GiveSignal(UserInputService.InputEnded:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 then
                Dragging = false
            elseif input.UserInputType == Enum.UserInputType.Touch then
                Dragging = false
            end
        end))

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Dragging or Pinching or not Viewport.Object then
                return
            end

            if
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            then
                local MouseDelta = input.Position - LastMousePos
                LastMousePos = input.Position

                local Position = Viewport.Object:GetPivot().Position
                local Camera = Viewport.Camera

                local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), -MouseDelta.X * 0.01)
                Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

                local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, -MouseDelta.Y * 0.01)
                local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

                if PitchedCFrame.UpVector.Y > 0.1 then
                    Camera.CFrame = PitchedCFrame
                end
            end
        end))

        ViewportFrame.InputChanged:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseWheel then
                local ZoomAmount = input.Position.Z * 2
                Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * ZoomAmount
            end
        end)

        Library:GiveSignal(UserInputService.TouchPinch:Connect(function(touchPositions, scale, velocity, state)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Library:MouseIsOverFrame(ViewportFrame, touchPositions[1]) then
                return
            end

            if state == Enum.UserInputState.Begin then
                Pinching = true
                Dragging = false
                LastPinchDist = (touchPositions[1] - touchPositions[2]).Magnitude
            elseif state == Enum.UserInputState.Change then
                local currentDist = (touchPositions[1] - touchPositions[2]).Magnitude
                local delta = (currentDist - LastPinchDist) * 0.1
                LastPinchDist = currentDist
                Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * delta
            elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
                Pinching = false
            end
        end))

        if Viewport.Object then
            Viewport.Object.Parent = ViewportFrame
            if Viewport.AutoFocus then
                FocusCamera()
            end
        end

        Library:GiveSignal(RunService.RenderStepped:Connect(function(dt)
            if Library.Unloaded or not ViewportFrame.Parent or not Viewport.Object or not Viewport.Object.Parent then
                return
            end
            if (Library.MainFrame and not Library.MainFrame.Visible) or (Groupbox.Tab and Groupbox.Tab.Container and not Groupbox.Tab.Container.Visible) then
                return
            end
            if ViewportFrame.AbsoluteSize.X > 0 and not Dragging and not Pinching then
                pcall(function()
                    Viewport.Object:PivotTo(Viewport.Object:GetPivot() * CFrame.Angles(0, dt * 0.55, 0))
                end)
            end
        end))

        function Viewport:SetObject(Object: Instance, Clone: boolean?)
            assert(Object, "Object cannot be nil.")

            if Clone then
                Object = Object:Clone()
            end

            if Viewport.Object then
                Viewport.Object:Destroy()
            end

            Viewport.Object = Object
            Viewport.Object.Parent = ViewportFrame
            if Viewport.AutoFocus then
                FocusCamera()
            end

            Groupbox:Resize()
        end

        function Viewport:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Viewport:Focus()
            if not Viewport.Object then
                return
            end

            FocusCamera()
        end

        function Viewport:SetCamera(Camera: Instance)
            assert(
                Camera and typeof(Camera) == "Instance" and Camera:IsA("Camera"),
                "Camera must be a valid Camera instance."
            )

            Viewport.Camera = Camera
            ViewportFrame.CurrentCamera = Camera
        end

        function Viewport:SetInteractive(Interactive: boolean)
            Viewport.Interactive = Interactive
            ViewportFrame.Active = Interactive
        end

        function Viewport:SetVisible(Visible: boolean)
            Viewport.Visible = Visible

            Holder.Visible = Viewport.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Viewport.Holder = Holder
        table.insert(Groupbox.Elements, Viewport)

        Options[Idx] = Viewport

        return Viewport
    end

    function Funcs:AddImage(Idx, Info)
        Info = Library:Validate(Info, Templates.Image)

        local Groupbox = self
        local Container = Groupbox.Container

        local Image = {
            Image = Info.Image,
            Color = Info.Color,
            RectOffset = Info.RectOffset,
            RectSize = Info.RectSize,
            Height = Info.Height,
            ScaleType = Info.ScaleType,
            Transparency = Info.Transparency,
            BackgroundTransparency = Info.BackgroundTransparency,

            Visible = Info.Visible,
            Type = "Image",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Image.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = Color3.fromRGB(16, 16, 21),
            BorderSizePixel = 0,
            BackgroundTransparency = Image.BackgroundTransparency,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 7), Parent = Box })
        Library:ApplyRimStroke(Box, Color3.fromRGB(58, 58, 72), Color3.fromRGB(28, 28, 36), 1, 0)

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local ImageProperties = {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Image = Image.Image,
            ImageTransparency = Image.Transparency,
            ImageColor3 = Image.Color,
            ImageRectOffset = Image.RectOffset,
            ImageRectSize = Image.RectSize,
            ScaleType = Image.ScaleType,
            Parent = Box,
        }

        local Icon = Library:GetCustomIcon(ImageProperties.Image)
        assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        ImageProperties.Image = Icon.Url
        ImageProperties.ImageRectOffset = Icon.ImageRectOffset
        ImageProperties.ImageRectSize = Icon.ImageRectSize

        local ImageLabel = New("ImageLabel", ImageProperties)

        function Image:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Image.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Image:SetImage(NewImage: string)
            assert(typeof(NewImage) == "string", "Image must be a string.")

            local Icon = Library:GetCustomIcon(NewImage)
            assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            NewImage = Icon.Url
            Image.RectOffset = Icon.ImageRectOffset
            Image.RectSize = Icon.ImageRectSize

            ImageLabel.Image = NewImage
            Image.Image = NewImage
        end

        function Image:SetColor(Color: Color3)
            assert(typeof(Color) == "Color3", "Color must be a Color3 value.")

            ImageLabel.ImageColor3 = Color
            Image.Color = Color
        end

        function Image:SetRectOffset(RectOffset: Vector2)
            assert(typeof(RectOffset) == "Vector2", "RectOffset must be a Vector2 value.")

            ImageLabel.ImageRectOffset = RectOffset
            Image.RectOffset = RectOffset
        end

        function Image:SetRectSize(RectSize: Vector2)
            assert(typeof(RectSize) == "Vector2", "RectSize must be a Vector2 value.")

            ImageLabel.ImageRectSize = RectSize
            Image.RectSize = RectSize
        end

        function Image:SetScaleType(ScaleType: Enum.ScaleType)
            assert(
                typeof(ScaleType) == "EnumItem" and ScaleType:IsA("ScaleType"),
                "ScaleType must be a valid Enum.ScaleType."
            )

            ImageLabel.ScaleType = ScaleType
            Image.ScaleType = ScaleType
        end

        function Image:SetTransparency(Transparency: number)
            assert(typeof(Transparency) == "number", "Transparency must be a number between 0 and 1.")
            assert(Transparency >= 0 and Transparency <= 1, "Transparency must be between 0 and 1.")

            ImageLabel.ImageTransparency = Transparency
            Image.Transparency = Transparency
        end

        function Image:SetVisible(Visible: boolean)
            Image.Visible = Visible

            Holder.Visible = Image.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Image.Holder = Holder
        table.insert(Groupbox.Elements, Image)

        Options[Idx] = Image

        return Image
    end

    function Funcs:AddVideo(Idx, Info)
        Info = Library:Validate(Info, Templates.Video)

        local Groupbox = self
        local Container = Groupbox.Container

        local Video = {
            Video = Info.Video,
            Looped = Info.Looped,
            Playing = Info.Playing,
            Volume = Info.Volume,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "Video",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Video.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local VideoFrameInstance = New("VideoFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Video = Video.Video,
            Looped = Video.Looped,
            Volume = Video.Volume,
            Parent = Box,
        })

        VideoFrameInstance.Playing = Video.Playing

        function Video:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Video.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Video:SetVideo(NewVideo: string)
            assert(typeof(NewVideo) == "string", "Video must be a string.")

            VideoFrameInstance.Video = NewVideo
            Video.Video = NewVideo
        end

        function Video:SetLooped(Looped: boolean)
            assert(typeof(Looped) == "boolean", "Looped must be a boolean.")

            VideoFrameInstance.Looped = Looped
            Video.Looped = Looped
        end

        function Video:SetVolume(Volume: number)
            assert(typeof(Volume) == "number", "Volume must be a number between 0 and 10.")

            VideoFrameInstance.Volume = Volume
            Video.Volume = Volume
        end

        function Video:SetPlaying(Playing: boolean)
            assert(typeof(Playing) == "boolean", "Playing must be a boolean.")

            VideoFrameInstance.Playing = Playing
            Video.Playing = Playing
        end

        function Video:Play()
            VideoFrameInstance.Playing = true
            Video.Playing = true
        end

        function Video:Pause()
            VideoFrameInstance.Playing = false
            Video.Playing = false
        end

        function Video:SetVisible(Visible: boolean)
            Video.Visible = Visible

            Holder.Visible = Video.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Video.Holder = Holder
        Video.VideoFrame = VideoFrameInstance
        table.insert(Groupbox.Elements, Video)

        Options[Idx] = Video

        return Video
    end

    function Funcs:AddUIPassthrough(Idx, Info)
        Info = Library:Validate(Info, Templates.UIPassthrough)

        local Groupbox = self
        local Container = Groupbox.Container

        assert(Info.Instance, "Instance must be provided.")
        assert(
            typeof(Info.Instance) == "Instance" and Info.Instance:IsA("GuiBase2d"),
            "Instance must inherit from GuiBase2d."
        )
        assert(typeof(Info.Height) == "number" and Info.Height > 0, "Height must be a number greater than 0.")

        local Passthrough = {
            Instance = Info.Instance,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "UIPassthrough",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Passthrough.Visible,
            Parent = Container,
        })

        Passthrough.Instance.Parent = Holder

        Groupbox:Resize()

        function Passthrough:SetHeight(Height: number)
            assert(typeof(Height) == "number" and Height > 0, "Height must be a number greater than 0.")

            Passthrough.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Passthrough:SetInstance(Instance: Instance)
            assert(Instance, "Instance must be provided.")
            assert(
                typeof(Instance) == "Instance" and Instance:IsA("GuiBase2d"),
                "Instance must inherit from GuiBase2d."
            )

            if Passthrough.Instance then
                Passthrough.Instance.Parent = nil
            end

            Passthrough.Instance = Instance
            Passthrough.Instance.Parent = Holder
        end

        function Passthrough:SetVisible(Visible: boolean)
            Passthrough.Visible = Visible

            Holder.Visible = Passthrough.Visible
            Groupbox:Resize()
        end

        Passthrough.Holder = Holder
        table.insert(Groupbox.Elements, Passthrough)

        Options[Idx] = Passthrough

        return Passthrough
    end

    function Funcs:AddDependencyBox()
        local Groupbox = self
        local Container = Groupbox.Container

        local DepboxContainer
        local DepboxList

        do
            DepboxContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            DepboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepboxContainer,
            })
        end

        local Depbox = {
            Visible = false,
            Dependencies = {},

            Holder = DepboxContainer,
            Container = DepboxContainer,

            Elements = {},
            DependencyBoxes = {},
        }

        function Depbox:Resize()
            DepboxContainer.Size = UDim2.new(1, 0, 0, DepboxList.AbsoluteContentSize.Y / Library.DPIScale)
            Groupbox:Resize()
        end

        function Depbox:Update(CancelSearch)
            for _, Dependency in Depbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    end
                end
            end

            Depbox.Visible = true
            DepboxContainer.Visible = true
            if not Library.Searching then
                task.defer(function()
                    Depbox:Resize()
                end)
            elseif not CancelSearch then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        DepboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if not Depbox.Visible then
                return
            end

            Depbox:Resize()
        end)

        function Depbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            Depbox.Dependencies = Dependencies
            Depbox:Update()
        end

        DepboxContainer:GetPropertyChangedSignal("Visible"):Connect(function()
            Depbox:Resize()
        end)

        setmetatable(Depbox, BaseGroupbox)

        table.insert(Groupbox.DependencyBoxes, Depbox)
        table.insert(Library.DependencyBoxes, Depbox)

        return Depbox
    end

    function Funcs:AddDependencyGroupbox()
        local Groupbox = self
        local Tab = Groupbox.Tab
        local BoxHolder = Groupbox.BoxHolder

        local DepGroupboxContainer
        local DepGroupboxList

        do
            DepGroupboxContainer = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Size = UDim2.fromScale(1, 0),
                Visible = false,
                Parent = BoxHolder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = DepGroupboxContainer,
                })
            )
            Library:AddOutline(DepGroupboxContainer)

            DepGroupboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepGroupboxContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 7),
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                PaddingTop = UDim.new(0, 7),
                Parent = DepGroupboxContainer,
            })
        end

        local DepGroupbox = {
            Visible = false,
            Dependencies = {},

            BoxHolder = BoxHolder,
            Holder = DepGroupboxContainer,
            Container = DepGroupboxContainer,

            Tab = Tab,
            Elements = {},
            DependencyBoxes = {},
        }

        function DepGroupbox:Resize()
            DepGroupboxContainer.Size = UDim2.new(1, 0, 0, (DepGroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 18)
        end

        function DepGroupbox:Update(CancelSearch)
            for _, Dependency in DepGroupbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    end
                end
            end

            DepGroupbox.Visible = true
            if not Library.Searching then
                DepGroupboxContainer.Visible = true
                DepGroupbox:Resize()
            elseif not CancelSearch then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function DepGroupbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            DepGroupbox.Dependencies = Dependencies
            DepGroupbox:Update()
        end

        setmetatable(DepGroupbox, BaseGroupbox)

        table.insert(Tab.DependencyGroupboxes, DepGroupbox)
        table.insert(Library.DependencyBoxes, DepGroupbox)

        return DepGroupbox
    end

    BaseGroupbox.__index = Funcs
    BaseGroupbox.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

function Library:SetFont(FontFace)
    if typeof(FontFace) == "EnumItem" then
        FontFace = Font.fromEnum(FontFace)
    end

    Library.Scheme.Font = FontFace
    Library:UpdateColorsUsingRegistry()
end

function Library:SetNotifySide(Side: string)
    Library.NotifySide = Side

    if Side:lower() == "left" then
        NotificationArea.AnchorPoint = Vector2.new(0, 0)
        NotificationArea.Position = UDim2.fromOffset(6, 6)
        NotificationList.HorizontalAlignment = Enum.HorizontalAlignment.Left
    else
        NotificationArea.AnchorPoint = Vector2.new(1, 0)
        NotificationArea.Position = UDim2.new(1, -6, 0, 6)
        NotificationList.HorizontalAlignment = Enum.HorizontalAlignment.Right
    end
end

function Library:Notify(...)
    local Data = {}
    local Info = select(1, ...)

    if typeof(Info) == "table" then
        Data.Title = tostring(Info.Title)
        Data.Description = tostring(Info.Description)
        Data.Time = Info.Time or 5
        Data.SoundId = Info.SoundId
        Data.Steps = Info.Steps
        Data.Persist = Info.Persist
        Data.Icon = Info.Icon
        Data.BigIcon = Info.BigIcon
        Data.IconColor = Info.IconColor
    else
        Data.Description = tostring(Info)
        Data.Time = select(2, ...) or 5
        Data.SoundId = select(3, ...)
    end
    Data.Destroyed = false

    local DeletedInstance = false
    local DeleteConnection = nil
    if typeof(Data.Time) == "Instance" then
        DeleteConnection = Data.Time.Destroying:Connect(function()
            DeletedInstance = true

            DeleteConnection:Disconnect()
            DeleteConnection = nil
        end)
    end

    local FakeBackground = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 0),
        Visible = false,
        Parent = NotificationArea,
    })

    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Color3.new(1, 1, 1),
        Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
        Size = UDim2.fromScale(1, 1),
        ZIndex = 50,
        Parent = FakeBackground,
    })
    Library:ApplyCardSheen(Holder, Color3.fromRGB(32, 32, 40), Color3.fromRGB(17, 17, 22))
    New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Holder })
    New("UIListLayout", { Padding = UDim.new(0, 6), Parent = Holder })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 10),
        Parent = Holder,
    })
    Library:ApplyRimStroke(Holder, Color3.fromRGB(98, 98, 116), Color3.fromRGB(34, 34, 44), 1.2, 0)

    local ContentContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromScale(1, 0),
        Parent = Holder,
    })
    
    if Data.BigIcon then
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = ContentContainer,
        })
    end

    local BigIconLabel
    if Data.BigIcon then
        local ParsedIcon = Library:GetCustomIcon(Data.BigIcon)
        if ParsedIcon then
            BigIconLabel = New("ImageLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(24, 24),
                Image = ParsedIcon.Url,
                ImageColor3 = Data.IconColor or "AccentColor",
                ImageRectOffset = ParsedIcon.ImageRectOffset,
                ImageRectSize = ParsedIcon.ImageRectSize,
                Parent = ContentContainer,
            })
        end
    end

    local TextContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromScale(0, 0),
        Parent = ContentContainer,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = TextContainer,
    })
    
    local TitleContainer
    if Data.Title then
        TitleContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Parent = TextContainer,
        })
    end

    local IconLabel
    if Data.Icon and TitleContainer then
        local ParsedIcon = Library:GetCustomIcon(Data.Icon)
        if ParsedIcon then
            IconLabel = New("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 1),
                Size = UDim2.fromOffset(15, 15),
                Image = ParsedIcon.Url,
                ImageColor3 = Data.IconColor or "FontColor",
                ImageRectOffset = ParsedIcon.ImageRectOffset,
                ImageRectSize = ParsedIcon.ImageRectSize,
                Parent = TitleContainer,
            })
        end
    end

    local Title
    local Desc
    local TitleX = 0
    local DescX = 0

    local TimerFill

    if Data.Title then
        Title = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, (Data.Icon and 21 or 0), 0.5, 0),
            Size = UDim2.fromScale(0, 0),
            Text = Data.Title,
            TextColor3 = Color3.fromRGB(244, 244, 250),
            FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextWrapped = true,
            ZIndex = 52,
            Parent = TitleContainer,
        })
    end

    if Data.Description then
        Desc = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Text = Data.Description,
            TextColor3 = Color3.fromRGB(168, 168, 182),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            ZIndex = 52,
            Parent = TextContainer,
        })
    end

    function Data:Resize()
        local ExtraWidth = BigIconLabel and 32 or 0
        local IconWidth = IconLabel and 21 or 0

        if Title then
            local X, Y =
                Library:GetTextBounds(Title.Text, Title.FontFace, Title.TextSize, (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 24 - ExtraWidth - IconWidth)
            Title.Size = UDim2.fromOffset(X, Y)
            TitleX = X + IconWidth
            TitleContainer.Size = UDim2.fromOffset(TitleX, math.max(Y, IconLabel and 16 or 0))
        end

        if Desc then
            local X, Y =
                Library:GetTextBounds(Desc.Text, Desc.FontFace, Desc.TextSize, (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 24 - ExtraWidth)
            Desc.Size = UDim2.fromOffset(X, Y)
            DescX = X
        end

        FakeBackground.Size = UDim2.fromOffset(math.max(TitleX, DescX) + 24 + ExtraWidth, 0)
    end

    function Data:ChangeTitle(Text)
        if Title then
            Data.Title = tostring(Text)
            Title.Text = Data.Title
            Data:Resize()
        end
    end

    function Data:ChangeDescription(Text)
        if Desc then
            Data.Description = tostring(Text)
            Desc.Text = Data.Description
            Data:Resize()
        end
    end

    function Data:ChangeStep(NewStep)
        if TimerFill and Data.Steps then
            NewStep = math.clamp(NewStep or 0, 0, Data.Steps)
            TimerFill.Size = UDim2.fromScale(NewStep / Data.Steps, 1)
        end
    end

    function Data:Destroy()
        Data.Destroyed = true

        if typeof(Data.Time) == "Instance" then
            pcall(Data.Time.Destroy, Data.Time)
        end

        if DeleteConnection then
            DeleteConnection:Disconnect()
        end

        TweenService
            :Create(Holder, Library.NotifyTweenInfo, {
                Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
            })
            :Play()

        task.delay(Library.NotifyTweenInfo.Time, function()
            Library.Notifications[FakeBackground] = nil
            FakeBackground:Destroy()
        end)
    end

    Data:Resize()

    local TimerHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 7),
        Visible = (Data.Persist ~= true and typeof(Data.Time) ~= "Instance") or typeof(Data.Steps) == "number",
        Parent = Holder,
    })
    local TimerBar = New("Frame", {
        BackgroundColor3 = Color3.fromRGB(12, 12, 16),
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 2),
        Size = UDim2.new(1, 0, 0, 3),
        ZIndex = 52,
        Parent = TimerHolder,
    })
    New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = TimerBar })
    TimerFill = New("Frame", {
        BackgroundColor3 = Color3.fromRGB(232, 232, 242),
        Size = UDim2.fromScale(1, 1),
        ZIndex = 53,
        Parent = TimerBar,
    })
    New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = TimerFill })

    if typeof(Data.Time) == "Instance" then
        TimerFill.Size = UDim2.fromScale(0, 1)
    end
    if Data.SoundId then
        local SoundId = Data.SoundId
        if typeof(SoundId) == "number" then
            SoundId = string.format("rbxassetid://%d", SoundId)
        end

        New("Sound", {
            SoundId = SoundId,
            Volume = 3,
            PlayOnRemove = true,
            Parent = SoundService,
        }):Destroy()
    end

    Library.Notifications[FakeBackground] = Data

    FakeBackground.Visible = true
    TweenService:Create(Holder, Library.NotifyTweenInfo, {
        Position = UDim2.fromOffset(0, 0),
    }):Play()

    task.delay(Library.NotifyTweenInfo.Time, function()
        if Data.Persist then
            return
        elseif typeof(Data.Time) == "Instance" then
            repeat
                task.wait()
            until DeletedInstance or Data.Destroyed
        else
            TweenService
                :Create(TimerFill, TweenInfo.new(Data.Time, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                    Size = UDim2.fromScale(0, 1),
                })
                :Play()
            task.wait(Data.Time)
        end

        if not Data.Destroyed then
            Data:Destroy()
        end
    end)

    return Data
end

function Library:CreateWindow(WindowInfo)
    WindowInfo = Library:Validate(WindowInfo, Templates.Window)
    WindowInfo.PopCat = true
    if Library.ActiveLoading and Library.ActiveLoading.PopCatLoaderIcon then
        local isLeft = WindowInfo.MobileButtonsSide:lower() == "left"
        local dim = Vector2.new(418, 418)
        if not isLeft then
            Library.ActiveLoading.PopCatLoaderIcon.ImageRectOffset = Vector2.new(dim.X, 0)
            Library.ActiveLoading.PopCatLoaderIcon.ImageRectSize = Vector2.new(-dim.X, dim.Y)
        else
            Library.ActiveLoading.PopCatLoaderIcon.ImageRectOffset = Vector2.zero
            Library.ActiveLoading.PopCatLoaderIcon.ImageRectSize = Vector2.new(dim.X, dim.Y)
        end
    end
    local SearchResultsTab
    Library.ScrollLongText = WindowInfo.ScrollLongText
    local ViewportSize: Vector2 = workspace.CurrentCamera.ViewportSize
    if RunService:IsStudio() and ViewportSize.X <= 5 and ViewportSize.Y <= 5 then
        repeat
            ViewportSize = workspace.CurrentCamera.ViewportSize
            task.wait()
        until ViewportSize.X > 5 and ViewportSize.Y > 5
    end

    local MaxX = ViewportSize.X - 64
    local MaxY = ViewportSize.Y - 64

    Library.OriginalMinSize =
        Vector2.new(math.min(Library.OriginalMinSize.X, MaxX), math.min(Library.OriginalMinSize.Y, MaxY))
    Library.MinSize = Library.OriginalMinSize

    WindowInfo.Size = UDim2.fromOffset(
        math.clamp(WindowInfo.Size.X.Offset, Library.MinSize.X, MaxX),
        math.clamp(WindowInfo.Size.Y.Offset, Library.MinSize.Y, MaxY)
    )
    if typeof(WindowInfo.Font) == "EnumItem" then
        WindowInfo.Font = Font.fromEnum(WindowInfo.Font)
    end
    WindowInfo.CornerRadius = math.min(WindowInfo.CornerRadius, 20)
    
    --// Old Naming \\--
    if WindowInfo.Compact ~= nil then
        WindowInfo.SidebarCompacted = WindowInfo.Compact
    end
    if WindowInfo.SideBarText == false then
        WindowInfo.SidebarCompacted = true
        WindowInfo.EnableSidebarResize = false
        WindowInfo.EnableCompacting = false
        WindowInfo.DisableCompactingSnap = true
    end
    if WindowInfo.SidebarMinWidth ~= nil then
        WindowInfo.MinSidebarWidth = WindowInfo.SidebarMinWidth
    end
    WindowInfo.MinSidebarWidth = math.max(64, WindowInfo.MinSidebarWidth)
    WindowInfo.SidebarCompactWidth = math.max(48, WindowInfo.SidebarCompactWidth)
    WindowInfo.SidebarCollapseThreshold = math.clamp(WindowInfo.SidebarCollapseThreshold, 0.1, 0.9)
    WindowInfo.CompactWidthActivation = math.max(48, WindowInfo.CompactWidthActivation)

    Library.CornerRadius = WindowInfo.CornerRadius
    Library:SetNotifySide(WindowInfo.NotifySide)
    Library.Scheme.Font = WindowInfo.Font
    Library.ToggleKeybind = WindowInfo.ToggleKeybind
    Library.GlobalSearch = WindowInfo.GlobalSearch
    Library.ShowMobileButtons = WindowInfo.ShowMobileButtons
    Library.DisableFloatingMenu = WindowInfo.DisableFloatingMenu

    local Themes = {
        BobcatMinimal = {
            BackgroundColor = Color3.fromRGB(12, 12, 16),
            MainColor = Color3.fromRGB(17, 17, 22),
            SurfaceColor = Color3.fromRGB(23, 23, 30),
            AccentColor = Color3.fromRGB(240, 140, 165),
            AccentTextColor = Color3.fromRGB(255, 180, 205),
            OutlineColor = Color3.fromRGB(36, 36, 46),
            FontColor = Color3.fromRGB(238, 238, 244),
            MutedColor = Color3.fromRGB(152, 152, 166),
        },
        Bobcat = {
            BackgroundColor = Color3.fromRGB(13, 11, 16),
            MainColor = Color3.fromRGB(16, 13, 20),
            SurfaceColor = Color3.fromRGB(24, 19, 30),
            AccentColor = Color3.fromRGB(240, 140, 165),
            AccentTextColor = Color3.fromRGB(255, 180, 205),
            OutlineColor = Color3.fromRGB(48, 38, 56),
            FontColor = Color3.fromRGB(240, 235, 245),
            MutedColor = Color3.fromRGB(160, 150, 175),
        },
        Monochrome = {
            BackgroundColor = Color3.fromRGB(11, 11, 13),
            MainColor = Color3.fromRGB(16, 16, 19),
            SurfaceColor = Color3.fromRGB(23, 23, 27),
            AccentColor = Color3.fromRGB(232, 232, 238),
            AccentTextColor = Color3.fromRGB(245, 245, 250),
            OutlineColor = Color3.fromRGB(38, 38, 44),
            FontColor = Color3.fromRGB(240, 240, 244),
            MutedColor = Color3.fromRGB(148, 148, 158),
        },
    }
    if typeof(WindowInfo.Theme) == "string" and Themes[WindowInfo.Theme] then
        for k, v in pairs(Themes[WindowInfo.Theme]) do Library.Scheme[k] = v end
    elseif typeof(WindowInfo.Theme) == "table" then
        for k, v in pairs(WindowInfo.Theme) do Library.Scheme[k] = v end
    end

    local MainFrame
    local MainScale
    local DividerLine
    local HeaderLine
    local TitleHolder
    local WindowIcon
    local RightWrapper
    local CurrentTabInfo
    local CurrentTabLabel
    local CurrentTabDescription
    local ResizeButton
    local Tabs, SidebarBottom, SidebarBackground
    local Container
    local BackgroundImage
    local BottomBackground, BottomBar, BottomLine
    local FooterLabel
    local HeaderButtons
    local FooterTabs

    local IsCompact = false
    local IsTopTabs = true
    local InitialLeftWidth = 0
    local LastExpandedWidth = 0

    do
        Library.KeybindFrame, Library.KeybindContainer = Library:AddDraggableMenu("Keybinds")
        Library.KeybindFrame.AnchorPoint = Vector2.new(0, 0.5)
        Library.KeybindFrame.Position = UDim2.new(0, 6, 0.5, 0)
        Library.KeybindFrame.Visible = false

        MainFrame = New("TextButton", {
            BackgroundColor3 = Color3.fromRGB(12, 12, 16),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Name = "Main",
            Text = "",
            Position = WindowInfo.Position,
            Size = WindowInfo.Size,
            Visible = false,
            Parent = ScreenGui,
        })
        Library.MainFrame = MainFrame
        table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, WindowInfo.CornerRadius), Parent = MainFrame }))
        MainScale = New("UIScale", { Parent = MainFrame })
        table.insert(Library.Scales, MainScale)

        local WindowShell = New("Frame", {
            Name = "WindowShell",
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 0,
            Parent = MainFrame,
        })
        table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, WindowInfo.CornerRadius), Parent = WindowShell }))
        New("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 27, 34)),
                ColorSequenceKeypoint.new(0.14, Color3.fromRGB(20, 20, 26)),
                ColorSequenceKeypoint.new(0.45, Color3.fromRGB(14, 14, 19)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 14)),
            }),
            Parent = WindowShell,
        })
        Library:ApplyRimStroke(WindowShell, Color3.fromRGB(106, 106, 124), Color3.fromRGB(36, 36, 45), 1, 0)

        local TopBarDivider = New("Frame", {
            Name = "TopBarDivider",
            BackgroundColor3 = Color3.fromRGB(64, 64, 78),
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(1, 42),
            Size = UDim2.new(1, -2, 0, 1),
            ZIndex = 2,
            Parent = WindowShell,
        })
        New("UIGradient", {
            Rotation = 0,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.85),
                NumberSequenceKeypoint.new(0.12, 0.48),
                NumberSequenceKeypoint.new(0.5, 0.42),
                NumberSequenceKeypoint.new(0.88, 0.48),
                NumberSequenceKeypoint.new(1, 0.85),
            }),
            Parent = TopBarDivider,
        })

        HeaderLine = New("Frame", {
            Name = "BobcatHeaderAccent",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(0, 0),
            Visible = false,
            Parent = MainFrame,
        })

        local TabHoverTooltip = New("Frame", {
            Name = "TabHoverTooltip",
            AutomaticSize = Enum.AutomaticSize.XY,
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundColor3 = "SurfaceColor",
            Visible = false,
            ZIndex = 40,
            Parent = MainFrame,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = TabHoverTooltip })
        New("UIStroke", { Color = "OutlineColor", Thickness = 1, Parent = TabHoverTooltip })
        New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), Parent = TabHoverTooltip })
        local TabHoverTooltipLabel = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.XY,
            BackgroundTransparency = 1,
            Text = "",
            TextColor3 = "FontColor",
            TextSize = 11,
            ZIndex = 41,
            Parent = TabHoverTooltip,
        })
        Library.TabHoverTooltip = TabHoverTooltip
        Library.TabHoverTooltipLabel = TabHoverTooltipLabel

        if WindowInfo.Center then
            MainFrame.Position = UDim2.new(0.5, -MainFrame.Size.X.Offset / 2, 0.5, -MainFrame.Size.Y.Offset / 2)
        end

        local TopBar = New("Frame", {
            Name = "TopBar",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 42),
            ZIndex = 4,
            Parent = MainFrame,
        })
        Library:MakeDraggable(MainFrame, TopBar, false, true)

        TitleHolder = New("Frame", {
            Name = "TitleHolder",
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 14, 0, 0),
            Size = UDim2.new(0, 300, 1, 0),
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 7),
            Parent = TitleHolder,
        })

        local BrandIconId = (typeof(WindowInfo.Icon) == "string" and WindowInfo.Icon ~= "") and WindowInfo.Icon or "rbxassetid://104430511950805"
        WindowIcon = New("ImageLabel", {
            Name = "LogoIcon",
            BackgroundTransparency = 1,
            Image = BrandIconId,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
            ImageColor3 = Color3.new(1, 1, 1),
            Size = UDim2.fromOffset(20, 20),
            ScaleType = Enum.ScaleType.Fit,
            Parent = TitleHolder,
        })
        Library.WindowIcon = WindowIcon

        local WindowTitleLabel = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.XY,
            BackgroundTransparency = 1,
            Text = "<b>" .. (WindowInfo.Title or "Pop-cat") .. "</b>",
            TextColor3 = "FontColor",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Parent = TitleHolder,
        })
        Library.WindowTitleLabel = WindowTitleLabel
        Library:AddToRegistry(WindowTitleLabel, { TextColor3 = "FontColor" })

        if WindowInfo.Version and WindowInfo.Version ~= "" then
            local VersionPill = New("Frame", {
                Name = "VersionPill",
                AutomaticSize = Enum.AutomaticSize.XY,
                BackgroundColor3 = Color3.fromRGB(26, 26, 33),
                Parent = TitleHolder,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = VersionPill })
            Library:ApplyRimStroke(VersionPill, Color3.fromRGB(68, 68, 82), Color3.fromRGB(36, 36, 44), 1, 0)
            New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), Parent = VersionPill })
            New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.XY,
                BackgroundTransparency = 1,
                Text = tostring(WindowInfo.Version),
                TextColor3 = Color3.fromRGB(178, 178, 192),
                TextSize = 10,
                Parent = VersionPill,
            })
        end

        RightWrapper = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0), Visible = false, Parent = TopBar })
        CurrentTabInfo = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0), Visible = false, Parent = RightWrapper })
        CurrentTabLabel = New("TextLabel", { BackgroundTransparency = 1, Text = "", Parent = CurrentTabInfo })
        CurrentTabDescription = New("TextLabel", { BackgroundTransparency = 1, Text = "", Parent = CurrentTabInfo })

        HeaderButtons = New("Frame", {
            Name = "HeaderButtons",
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.new(1, -24, 1, -12),
            AutomaticSize = Enum.AutomaticSize.None,
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = HeaderButtons,
        })

        local HeaderConfigBtn = New("TextButton", {
            Name = "HeaderConfigBtn",
            AutomaticSize = Enum.AutomaticSize.None,
            Size = UDim2.fromOffset(92, 28),
            BackgroundColor3 = Color3.fromRGB(24, 24, 31),
            ClipsDescendants = true,
            AutoButtonColor = false,
            Text = "",
            Visible = false,
            LayoutOrder = 0,
            ZIndex = 6,
            Parent = HeaderButtons,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 7), Parent = HeaderConfigBtn })
        local HeaderConfigStroke = Library:ApplyRimStroke(HeaderConfigBtn, Color3.fromRGB(68, 68, 84), Color3.fromRGB(34, 34, 44), 1, 0)

        local cfgIconData = Library:GetCustomIcon("layers-2")
        if cfgIconData then
            New("ImageLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 10, 0.5, 0),
                Size = UDim2.fromOffset(13, 13),
                BackgroundTransparency = 1,
                Image = cfgIconData.Url,
                ImageRectOffset = cfgIconData.ImageRectOffset,
                ImageRectSize = cfgIconData.ImageRectSize,
                ImageColor3 = Color3.fromRGB(184, 184, 200),
                ZIndex = 7,
                Parent = HeaderConfigBtn,
            })
        end
        local HeaderConfigLabel = New("TextLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 29, 0.5, 0),
            Size = UDim2.new(1, -54, 0, 16),
            BackgroundTransparency = 1,
            Text = "Default",
            TextColor3 = Color3.fromRGB(234, 234, 244),
            FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium),
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 7,
            Parent = HeaderConfigBtn,
        })
        local chevDownData = Library:GetCustomIcon("chevron-down")
        local HeaderConfigChev = chevDownData and New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -9, 0.5, 0),
            Size = UDim2.fromOffset(12, 12),
            BackgroundTransparency = 1,
            Image = chevDownData.Url,
            ImageRectOffset = chevDownData.ImageRectOffset,
            ImageRectSize = chevDownData.ImageRectSize,
            ImageColor3 = "MutedColor",
            ZIndex = 7,
            Parent = HeaderConfigBtn,
        })

        local function ResizeHeaderConfigPill()
            local textW = math.ceil(TextService:GetTextSize(tostring(HeaderConfigLabel.Text or "Default"), 11, Enum.Font.GothamMedium, Vector2.new(140, 28)).X)
            local pillW = math.clamp(29 + textW + 26, 76, 152)
            HeaderConfigBtn.Size = UDim2.fromOffset(pillW, 28)
            return pillW
        end
        HeaderConfigLabel:GetPropertyChangedSignal("Text"):Connect(ResizeHeaderConfigPill)
        ResizeHeaderConfigPill()

        local HeaderConfigMenu = New("ScrollingFrame", {
            Name = "HeaderConfigMenu",
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            BackgroundColor3 = Color3.fromRGB(17, 17, 22),
            BorderSizePixel = 0,
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = 2,
            Size = UDim2.fromOffset(180, 0),
            Visible = false,
            ZIndex = 45,
            Parent = ScreenGui,
        })
        table.insert(Library.Scales, New("UIScale", { Parent = HeaderConfigMenu }))
        New("UICorner", { CornerRadius = UDim.new(0, 7), Parent = HeaderConfigMenu })
        Library:ApplyRimStroke(HeaderConfigMenu, Color3.fromRGB(78, 78, 92), Color3.fromRGB(32, 32, 40), 1, 0)
        New("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), Parent = HeaderConfigMenu })
        New("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = HeaderConfigMenu })

        Library.FooterConfig = {
            Button = HeaderConfigBtn,
            Label = HeaderConfigLabel,
            Chevron = HeaderConfigChev,
            Stroke = HeaderConfigStroke,
            Menu = HeaderConfigMenu,
            ResizePill = ResizeHeaderConfigPill,
            Current = "Default",
            Open = false,
            GetProfiles = nil,
            OnSelect = nil,
        }

        local function CreateHeaderIconButton(iconName, order, tooltipText, onClick)
            local iconData = Library:GetIcon(iconName)
            if not iconData then return nil end
            local btn = New("TextButton", {
                Name = iconName .. "_HeaderBtn",
                AutoButtonColor = false,
                BackgroundColor3 = "SurfaceColor",
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(26, 26),
                Text = "",
                LayoutOrder = order,
                Parent = HeaderButtons,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = btn })
            local btnStroke = New("UIStroke", { Color = "OutlineColor", Thickness = 1, Transparency = 1, Parent = btn })
            local iconImg = New("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                BackgroundTransparency = 1,
                Image = iconData.Url,
                ImageColor3 = "FontColor",
                ImageRectOffset = iconData.ImageRectOffset,
                ImageRectSize = iconData.ImageRectSize,
                ImageTransparency = 0.45,
                Size = UDim2.fromOffset(15, 15),
                Parent = btn,
            })
            Library:AddToRegistry(iconImg, { ImageColor3 = "FontColor" })

            btn.MouseEnter:Connect(function()
                TweenService:Create(btn, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
                TweenService:Create(btnStroke, Library.TweenInfo, { Transparency = 0 }):Play()
                TweenService:Create(iconImg, Library.TweenInfo, { ImageTransparency = 0.05 }):Play()
                if tooltipText and Library.TabHoverTooltip and Library.TabHoverTooltipLabel then
                    Library.TabHoverTooltipLabel.Text = tooltipText
                    local relX = (btn.AbsolutePosition.X + btn.AbsoluteSize.X * 0.5) - MainFrame.AbsolutePosition.X
                    Library.TabHoverTooltip.Position = UDim2.fromOffset(relX, 42)
                    Library.TabHoverTooltip.Visible = true
                end
            end)
            btn.MouseLeave:Connect(function()
                TweenService:Create(btn, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
                TweenService:Create(btnStroke, Library.TweenInfo, { Transparency = 1 }):Play()
                TweenService:Create(iconImg, Library.TweenInfo, { ImageTransparency = 0.45 }):Play()
                if Library.TabHoverTooltip then Library.TabHoverTooltip.Visible = false end
            end)
            btn.MouseButton1Click:Connect(function()
                if Library.TabHoverTooltip then Library.TabHoverTooltip.Visible = false end
                TweenService:Create(btn, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
                TweenService:Create(btnStroke, Library.TweenInfo, { Transparency = 1 }):Play()
                TweenService:Create(iconImg, Library.TweenInfo, { ImageTransparency = 0.45 }):Play()
                if onClick then onClick() end
            end)
            return btn, iconImg
        end

        if WindowInfo.ShowHeaderSearch then
            local HeaderSearchBox = New("Frame", {
                Name = "HeaderSearchBox",
                BackgroundColor3 = Color3.fromRGB(24, 24, 31),
                Size = UDim2.fromOffset(0, 28),
                ClipsDescendants = true,
                Visible = false,
                LayoutOrder = 1,
                ZIndex = 6,
                Parent = HeaderButtons,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 7), Parent = HeaderSearchBox })
            Library:ApplyRimStroke(HeaderSearchBox, Color3.fromRGB(88, 88, 108), Color3.fromRGB(40, 40, 52), 1, 0)

            local searchGlyph = Library:GetCustomIcon("search")
            if searchGlyph then
                New("ImageLabel", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 9, 0.5, 0),
                    Size = UDim2.fromOffset(13, 13),
                    BackgroundTransparency = 1,
                    Image = searchGlyph.Url,
                    ImageRectOffset = searchGlyph.ImageRectOffset,
                    ImageRectSize = searchGlyph.ImageRectSize,
                    ImageColor3 = "MutedColor",
                    ZIndex = 7,
                    Parent = HeaderSearchBox,
                })
            end

            local HeaderSearchInput = New("TextBox", {
                Name = "HeaderSearchInput",
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(28, 0),
                Size = UDim2.new(1, -52, 1, 0),
                PlaceholderText = "Search features...",
                PlaceholderColor3 = Color3.fromRGB(134, 134, 148),
                TextColor3 = Color3.fromRGB(242, 242, 248),
                Text = "",
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false,
                ZIndex = 7,
                Parent = HeaderSearchBox,
            })
            local HeaderSearchClear = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -5, 0.5, 0),
                Size = UDim2.fromOffset(20, 20),
                BackgroundTransparency = 1,
                AutoButtonColor = false,
                Text = "×",
                TextSize = 15,
                TextColor3 = Color3.fromRGB(160, 160, 174),
                ZIndex = 7,
                Parent = HeaderSearchBox,
            })

            local searchOpen = false
            local searchToken = 0
            local searchTween = nil
            local searchHeaderBtn

            local function getRestoredSlotWidth()
                local fc = Library.FooterConfig
                if fc and fc.HasSwitcher and fc.ResizePill then
                    return fc.ResizePill() + 6 + 26
                end
                return 26
            end

            local function setHeaderSearchOpen(open)
                if searchOpen == open then return end
                searchOpen = open
                searchToken += 1
                local myToken = searchToken
                if searchTween then
                    searchTween:Cancel()
                    searchTween = nil
                end
                local fc = Library.FooterConfig
                local slotW = getRestoredSlotWidth()

                if open then
                    if fc then
                        if fc.Close then fc.Close() end
                        if fc.Button then fc.Button.Visible = false end
                    end
                    if searchHeaderBtn then searchHeaderBtn.Visible = false end
                    HeaderSearchBox.Size = UDim2.fromOffset(slotW, 28)
                    HeaderSearchBox.Visible = true
                    searchTween = TweenService:Create(HeaderSearchBox, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(188, 28) })
                    searchTween:Play()
                    task.defer(function()
                        if searchOpen and HeaderSearchInput.Parent then
                            HeaderSearchInput:CaptureFocus()
                        end
                    end)
                else
                    HeaderSearchInput.Text = ""
                    Library:UpdateSearch("")
                    searchTween = TweenService:Create(HeaderSearchBox, TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(slotW, 28) })
                    searchTween.Completed:Once(function()
                        if myToken == searchToken and not searchOpen then
                            HeaderSearchBox.Visible = false
                            if fc and fc.HasSwitcher and fc.Button then
                                fc.ResizePill()
                                fc.Button.Visible = true
                            end
                            if searchHeaderBtn then searchHeaderBtn.Visible = true end
                        end
                    end)
                    searchTween:Play()
                end
            end

            HeaderSearchInput:GetPropertyChangedSignal("Text"):Connect(function()
                Library.GlobalSearch = true
                Library:UpdateSearch(HeaderSearchInput.Text)
            end)
            HeaderSearchClear.MouseEnter:Connect(function()
                HeaderSearchClear.TextColor3 = Color3.fromRGB(242, 242, 248)
            end)
            HeaderSearchClear.MouseLeave:Connect(function()
                HeaderSearchClear.TextColor3 = Color3.fromRGB(160, 160, 174)
            end)
            HeaderSearchClear.MouseButton1Click:Connect(function()
                if HeaderSearchInput.Text ~= "" then
                    HeaderSearchInput.Text = ""
                    Library:UpdateSearch("")
                    HeaderSearchInput:CaptureFocus()
                else
                    setHeaderSearchOpen(false)
                end
            end)
            Library:GiveSignal(UserInputService.InputBegan:Connect(function(input)
                if searchOpen and input.KeyCode == Enum.KeyCode.Escape then
                    setHeaderSearchOpen(false)
                end
            end))

            searchHeaderBtn = CreateHeaderIconButton("search", 2, "Search", function() setHeaderSearchOpen(true) end)
            Library.SetHeaderSearchOpen = setHeaderSearchOpen
        end

        local AfkHeaderBtn = CreateHeaderIconButton("moon", 3, "AFK Mode", function()
            if Window.AfkHud and Window.AfkHud.Toggle then
                Window.AfkHud:Toggle()
            end
        end)
        if AfkHeaderBtn then
            AfkHeaderBtn.Visible = false
        end
        Library.AfkHeaderBtn = AfkHeaderBtn

        CreateHeaderIconButton("settings", 4, "Settings", function()
            local SettingsTab = Library.Tabs["Settings"]
            if SettingsTab then SettingsTab:Show() end
        end)
        if WindowInfo.ShowMinimizeButton then
            CreateHeaderIconButton("minimize-2", 5, "Minimize", function()
                if Library.Toggle then Library:Toggle(false) else MainFrame.Visible = false end
            end)
        end

        if WindowInfo.Resizable then
            ResizeButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 1),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -2, 1, -2),
                Size = UDim2.fromOffset(16, 16),
                Text = "",
                ZIndex = 10,
                Parent = MainFrame,
            })
            Library:MakeResizable(MainFrame, ResizeButton, function()
                for _, Tab in Library.Tabs do
                    if Tab.Resize then Tab:Resize(true) end
                end
            end)
        end

        Tabs = New("ScrollingFrame", {
            Name = "TopTabs",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0, 69),
            Size = UDim2.new(1, -24, 0, 36),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            CanvasSize = UDim2.fromScale(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            ScrollingDirection = Enum.ScrollingDirection.X,
            ScrollBarThickness = 0,
            ClipsDescendants = false,
            ZIndex = 5,
            Parent = MainFrame,
        })
        Library:ApplyCardSheen(Tabs)
        New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Tabs })
        Library:ApplyRimStroke(Tabs, Color3.fromRGB(64, 64, 84), Color3.fromRGB(28, 28, 38), 1, 0)
        New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), Parent = Tabs })
        New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), Parent = Tabs })

        SidebarBottom = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0), Visible = false, Parent = MainFrame })
        FooterTabs = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0), Visible = false, Parent = MainFrame })

        local FooterHeight = WindowInfo.ShowFooterBar and 26 or 0
        Container = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0,
            Name = "Container",
            Position = UDim2.new(0.5, 0, 0, 95),
            Size = UDim2.new(1, -24, 1, -(103 + FooterHeight)),
            ClipsDescendants = true,
            Parent = MainFrame,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Container })
        New("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 12, 15)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(14, 14, 18)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 11, 14)),
            }),
            Parent = Container,
        })
        Library:ApplyRimStroke(Container, Color3.fromRGB(28, 28, 35), Color3.fromRGB(44, 44, 54), 1, 0)
        New("UIPadding", { PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), Parent = Container })

        if WindowInfo.ShowFooterBar then
            BottomBar = New("Frame", {
                Name = "BottomFooterBar",
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, 0, 1, 0),
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundTransparency = 1,
                ZIndex = 4,
                Parent = MainFrame,
            })
            BottomLine = New("Frame", {
                BackgroundColor3 = "OutlineColor",
                BackgroundTransparency = 0.25,
                Size = UDim2.new(1, -2, 0, 1),
                Position = UDim2.fromOffset(1, 0),
                ZIndex = 5,
                Parent = BottomBar,
            })
            FooterLabel = New("TextLabel", {
                Name = "FooterLeftLabel",
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(14, 0),
                Size = UDim2.new(0.55, -14, 1, 0),
                Text = WindowInfo.Footer or "",
                TextColor3 = "MutedColor",
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 5,
                Parent = BottomBar,
            })
            Library:AddToRegistry(FooterLabel, { TextColor3 = "MutedColor" })

            if WindowInfo.FooterLink and WindowInfo.FooterLink ~= "" then
                local FooterRightLabel = New("TextLabel", {
                    Name = "FooterRightLabel",
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -14, 0.5, 0),
                    AutomaticSize = Enum.AutomaticSize.X,
                    Size = UDim2.fromOffset(0, 20),
                    BackgroundTransparency = 1,
                    Text = tostring(WindowInfo.FooterLink),
                    TextColor3 = "MutedColor",
                    TextSize = 11,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    ZIndex = 5,
                    Parent = BottomBar,
                })
                Library:AddToRegistry(FooterRightLabel, { TextColor3 = "MutedColor" })
            end

        end
    end

    --// Window Table \\--
    local Window = {}
    Window.TabSections = {}
    Window.TabsList = {}

    function Window:ChangeTitle(title)
        assert(typeof(title) == "string", "Expected string for title got: " .. typeof(title))

        WindowInfo.Title = title
        if FooterLabel then
            FooterLabel.Text = title
        end
    end

    if WindowInfo.BackgroundImage then
        function Window:SetBackgroundImage(Image: string)
            assert(typeof(Image) == "string", "Expected string for Image got: " .. typeof(Image))
    
            BackgroundImage.Image = Image
            WindowInfo.BackgroundImage = Image
        end
    end

    function Window:SetFooter(footer: string)
        assert(typeof(footer) == "string", "Expected string for footer got: " .. typeof(footer))

        FooterLabel.Text = footer
        WindowInfo.Footer = footer
    end

    function Window:SetStatus(status: string)
        assert(typeof(status) == "string", "Expected string for status got: " .. typeof(status))

        FooterLabel.Text = status
        WindowInfo.Footer = status
    end

    function Window:SetCornerRadius(Radius: number)
        assert(typeof(Radius) == "number", "Expected number for Radius got: " .. typeof(Radius))
        Radius = math.min(Radius, 20)

        for _, UICorner in Library.Corners do
            if UICorner.CornerRadius.Offset == Library.CornerRadius / 2 then
                UICorner.CornerRadius = UDim.new(0, Radius / 2)
            else
                UICorner.CornerRadius = UDim.new(0, Radius)
            end
        end

        Library.CornerRadius = Radius
        WindowInfo.CornerRadius = Radius

        ResizeButton.Position = UDim2.new(1, -Radius / 4, 0, 0)
        BottomBackground.Size = UDim2.new(1, 0, 0, 20 + Radius)

        for _, Tab in Library.Tabs do
            if Tab.IsKeyTab then
                continue
            end

            for _, Tabbox in Tab.Tabboxes do
                Tabbox:UpdateCorners()
            end
        end
    end

    local function ApplyCompact()
        if WindowInfo.SideBarText == false then
            IsCompact = true
        else
            IsCompact = Window:GetSidebarWidth() == WindowInfo.SidebarCompactWidth
            if WindowInfo.DisableCompactingSnap then
                IsCompact = Window:GetSidebarWidth() <= WindowInfo.CompactWidthActivation
            end
        end

        if WindowIcon:IsA("TextLabel") then
            WindowIcon.Visible = IsCompact
        end

        for _, Button in Library.TabButtons do
            if not Button.Icon then
                continue
            end

            if Button.Label then
                Button.Label.Visible = not IsCompact
            end
            
            if IsCompact then
                Button.Padding.PaddingBottom = UDim.new(0, 6)
                Button.Padding.PaddingLeft = UDim.new(0, 6)
                Button.Padding.PaddingRight = UDim.new(0, 6)
                Button.Padding.PaddingTop = UDim.new(0, 6)
                Button.Icon.AnchorPoint = Vector2.new(0.5, 0.5)
                Button.Icon.Position = UDim2.fromScale(0.5, 0.5)
                Button.Icon.Size = UDim2.fromOffset(20, 20)
                Button.Icon.SizeConstraint = Enum.SizeConstraint.RelativeXY
            else
                Button.Padding.PaddingBottom = UDim.new(0, 11)
                Button.Padding.PaddingLeft = UDim.new(0, 12)
                Button.Padding.PaddingRight = UDim.new(0, 12)
                Button.Padding.PaddingTop = UDim.new(0, 11)
                Button.Icon.AnchorPoint = Vector2.new(0, 0)
                Button.Icon.Position = UDim2.new(0, 0, 0, 0)
                Button.Icon.Size = UDim2.fromScale(1, 1)
                Button.Icon.SizeConstraint = Enum.SizeConstraint.RelativeYY
            end
        end

        for _, Section in Window.TabSections do
            Section.Frame.Size = UDim2.new(1, 0, 0, IsCompact and 15 or 30)
            Section.Label.Visible = not IsCompact
            Section.Divider.Visible = IsCompact
        end
    end

    function Window:IsSidebarCompacted()
        return IsCompact
    end

    function Window:SetCompact(State)
        if WindowInfo.SideBarText == false then
            Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
        else
            Window:SetSidebarWidth(State and WindowInfo.SidebarCompactWidth or LastExpandedWidth)
        end
    end

    function Window:GetSidebarWidth()
        return Tabs.Size.X.Offset
    end

    function Window:SetSidebarWidth(Width)
        if not DividerLine then return end
    end

    function Window:ShowTabInfo(Name, Description)
        CurrentTabLabel.Text = Name
        CurrentTabDescription.Text = Description
        CurrentTabInfo.Visible = true
    end
    function Window:HideTabInfo()
        CurrentTabInfo.Visible = false
    end

    function Window:AddTabSection(Name)
        local SectionFrame = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, IsCompact and 15 or 30),
            Parent = Tabs,
        })

        local TextLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -24, 1, 0),
            Text = Name:upper(),
            TextSize = 12,
            TextColor3 = "FontColor",
            TextTransparency = 0.6,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not IsCompact,
            Parent = SectionFrame,
        })

        local Divider = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "OutlineColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, -24, 0, 1),
            Visible = IsCompact,
            Parent = SectionFrame,
        })

        table.insert(Window.TabSections, {
            Frame = SectionFrame,
            Label = TextLabel,
            Divider = Divider,
        })
    end

    function Window:AddTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Side = "Sidebar"
        local TabVisible = true
        local ShowOnFloating = true

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Side = Info.Side or "Sidebar"
            if Info.Visible ~= nil then
                TabVisible = Info.Visible
            end
            if Info.ShowOnFloating ~= nil then
                ShowOnFloating = Info.ShowOnFloating
            end
        else
            Name = select(1, ...)
            Icon = select(2, ...)
            Description = select(3, ...)
        end

        local TabButton: TextButton | ImageButton
        local TabLabel
        local TabIcon
        local TabStroke

        local TabContainer
        local TabLeft
        local TabRight
        local TabMiddle

        Icon = Library:GetCustomIcon(Icon)

        do
            if Side == "Header" or Side == "SidebarBottom" then
                TabButton = New("ImageButton", {
                    BackgroundTransparency = 1,
                    Image = Icon and Icon.Url or "",
                    ImageColor3 = Icon and (Icon.Custom and "WhiteColor" or "AccentColor") or "FontColor",
                    ImageRectOffset = Icon and Icon.ImageRectOffset or Vector2.zero,
                    ImageRectSize = Icon and Icon.ImageRectSize or Vector2.zero,
                    ImageTransparency = 0.5,
                    Size = UDim2.fromOffset(20, 20),
                    Visible = false,
                    Parent = SidebarBottom,
                })
            elseif Side == "Footer" then
                TabButton = New("TextButton", {
                    BackgroundTransparency = 1,
                    Text = Name,
                    TextSize = 12,
                    TextColor3 = "FontColor",
                    TextTransparency = 0.5,
                    Size = UDim2.new(0, 50, 1, 0),
                    ZIndex = 3,
                    Parent = FooterTabs,
                })
            else
                local CompactTabW = 33
                local LabelTextW = math.ceil(TextService:GetTextSize(tostring(Name), 12, Enum.Font.GothamBold, Vector2.new(260, 28)).X) + 4
                local ExpandedTabW = Icon and (9 + 15 + 6 + LabelTextW + 10) or (LabelTextW + 20)

                TabButton = New("TextButton", {
                    Name = "Tab_" .. tostring(Name),
                    AutomaticSize = Enum.AutomaticSize.None,
                    BackgroundColor3 = Color3.fromRGB(14, 14, 18),
                    BackgroundTransparency = 0,
                    ClipsDescendants = true,
                    Size = UDim2.fromOffset(CompactTabW, 28),
                    Text = "",
                    AutoButtonColor = false,
                    Parent = Tabs,
                })
                TabButton:SetAttribute("CompactW", CompactTabW)
                TabButton:SetAttribute("ExpandedW", ExpandedTabW)
                New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = TabButton })
                TabStroke = New("UIStroke", { Color = "OutlineColor", Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = TabButton })
                if Icon then
                    TabIcon = New("ImageLabel", {
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 9, 0.5, 0),
                        Size = UDim2.fromOffset(15, 15),
                        Image = Icon.Url,
                        ImageColor3 = "MutedColor",
                        ImageRectOffset = Icon.ImageRectOffset,
                        ImageRectSize = Icon.ImageRectSize,
                        ImageTransparency = 0.15,
                        ScaleType = Enum.ScaleType.Fit,
                        Parent = TabButton,
                    })
                end
                TabLabel = New("TextLabel", {
                    Name = "PillLabel",
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = Icon and UDim2.new(0, 30, 0.5, 0) or UDim2.new(0, 10, 0.5, 0),
                    Size = UDim2.fromOffset(LabelTextW, 16),
                    BackgroundTransparency = 1,
                    Text = tostring(Name),
                    TextColor3 = Color3.fromRGB(244, 244, 250),
                    FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
                    TextSize = 12,
                    TextTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Visible = true,
                    Parent = TabButton,
                })
            end

            TabContainer = New("Frame", {
                Name = "Page_" .. tostring(Name),
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            TabMiddle = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.None,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarImageColor3 = "OutlineColor",
                ScrollBarImageTransparency = 0.3,
                ScrollBarThickness = 2,
                Size = UDim2.new(1, 0, 1, 0),
                Parent = TabContainer,
            })
            local TabMiddleList = New("UIListLayout", { Padding = UDim.new(0, 6), Parent = TabMiddle })
            local function SyncTabCanvas()
                local contentH = math.ceil(TabMiddleList.AbsoluteContentSize.Y / math.max(Library.DPIScale or 1, 0.01))
                TabMiddle.CanvasSize = UDim2.new(0, 0, 0, contentH > 0 and (contentH + 4) or 0)
            end
            TabMiddleList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(SyncTabCanvas)
            New("UIPadding", { PaddingBottom = UDim.new(0, 2), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 2), Parent = TabMiddle })
        end

        --// Warning Box \\--
        local WarningBoxHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 7),
            Size = UDim2.fromScale(1, 0),
            Visible = false,
            Parent = TabContainer,
        })

        local WarningBox
        local WarningBoxOutline
        local WarningBoxShadowOutline
        local WarningBoxScrollingFrame
        local WarningTitle
        local WarningStroke
        local WarningText
        do
            WarningBox = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -5, 0, 0),
                Parent = WarningBoxHolder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = WarningBox,
                })
            )
            WarningBoxOutline, WarningBoxShadowOutline = Library:AddOutline(WarningBox)

            WarningBoxScrollingFrame = New("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollBarThickness = 3,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Parent = WarningBox,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                PaddingTop = UDim.new(0, 4),
                Parent = WarningBoxScrollingFrame,
            })

            WarningTitle = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -4, 0, 14),
                Text = "",
                TextColor3 = Color3.fromRGB(255, 50, 50),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = WarningBoxScrollingFrame,
            })

            WarningStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = Color3.fromRGB(169, 0, 0),
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningTitle,
            })

            WarningText = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 16),
                Size = UDim2.new(1, -4, 0, 0),
                Text = "",
                TextSize = 14,
                TextWrapped = true,
                Parent = WarningBoxScrollingFrame,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
            })

            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = "DarkColor",
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningText,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},
            Description = Description,
            Sides = {
                TabMiddle,
            },
            LayoutOrderCount = 0,
            CurrentRow = nil,
            WarningBox = {
                IsNormal = false,
                LockSize = false,
                Visible = false,
                Title = "WARNING",
                Text = "",
            },
        }

        function Tab:GetNextLayoutOrder()
            Tab.LayoutOrderCount = Tab.LayoutOrderCount + 1
            return Tab.LayoutOrderCount
        end

        function Tab:GetSideContainer(Side)
            if Side == 3 then
                Tab.CurrentRow = nil
                return TabMiddle
            end

            if not Tab.CurrentRow then
                local RowFrame = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    LayoutOrder = Tab:GetNextLayoutOrder(),
                    Size = UDim2.new(1, 0, 0, 0),
                    Parent = TabMiddle,
                })
                
                local RowLayout = New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = RowFrame,
                })

                local LeftColumn = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0.5, -3, 0, 0),
                    LayoutOrder = 1,
                    Parent = RowFrame,
                })
                New("UIListLayout", {
                    Padding = UDim.new(0, 6),
                    Parent = LeftColumn,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 1),
                    PaddingTop = UDim.new(0, 1),
                    Parent = LeftColumn,
                })

                local Spacer1 = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 6, 0, 0),
                    LayoutOrder = 2,
                    Parent = RowFrame,
                })

                local RightColumn = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0.5, -3, 0, 0),
                    LayoutOrder = 5,
                    Parent = RowFrame,
                })
                New("UIListLayout", {
                    Padding = UDim.new(0, 6),
                    Parent = RightColumn,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 1),
                    PaddingTop = UDim.new(0, 1),
                    Parent = RightColumn,
                })

                Tab.CurrentRow = {
                    Frame = RowFrame,
                    Spacer1 = Spacer1,
                    Columns = {
                        [1] = LeftColumn,
                        [2] = RightColumn,
                    }
                }
            end

            if Side == 3 and not Tab.CurrentRow.Columns[3] then
                local MiddleColumn = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0.333, -4, 0, 0),
                    LayoutOrder = 3,
                    Parent = Tab.CurrentRow.Frame,
                })
                New("UIListLayout", {
                    Padding = UDim.new(0, 6),
                    Parent = MiddleColumn,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 1),
                    PaddingTop = UDim.new(0, 1),
                    Parent = MiddleColumn,
                })

                local Spacer2 = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 6, 0, 0),
                    LayoutOrder = 4,
                    Parent = Tab.CurrentRow.Frame,
                })

                Tab.CurrentRow.Spacer2 = Spacer2
                Tab.CurrentRow.Columns[3] = MiddleColumn

                Tab.CurrentRow.Columns[1].Size = UDim2.new(0.333, -4, 0, 0)
                Tab.CurrentRow.Columns[2].Size = UDim2.new(0.333, -4, 0, 0)
            end

            local container = Tab.CurrentRow.Columns[Side]
            if Side == 3 then
                Tab.CurrentRow = nil
            end
            return container
        end

        function Tab:UpdateWarningBox(Info)
            if typeof(Info.IsNormal) == "boolean" then
                Tab.WarningBox.IsNormal = Info.IsNormal
            end
            if typeof(Info.LockSize) == "boolean" then
                Tab.WarningBox.LockSize = Info.LockSize
            end
            if typeof(Info.Visible) == "boolean" then
                Tab.WarningBox.Visible = Info.Visible
            end
            if typeof(Info.Title) == "string" then
                Tab.WarningBox.Title = Info.Title
            end
            if typeof(Info.Text) == "string" then
                Tab.WarningBox.Text = Info.Text
            end

            WarningBoxHolder.Visible = Tab.WarningBox.Visible
            WarningTitle.Text = Tab.WarningBox.Title
            WarningText.Text = Tab.WarningBox.Text
            Tab:Resize(true)

            WarningBox.BackgroundColor3 = Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor
                or Color3.fromRGB(127, 0, 0)

            WarningBoxShadowOutline.Color = Tab.WarningBox.IsNormal == true and Library.Scheme.DarkColor
                or Color3.fromRGB(85, 0, 0)
            WarningBoxOutline.Color = Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor
                or Color3.fromRGB(255, 50, 50)

            WarningTitle.TextColor3 = Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor
                or Color3.fromRGB(255, 50, 50)
            WarningStroke.Color = Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor
                or Color3.fromRGB(169, 0, 0)

            if not Library.Registry[WarningBox] then
                Library:AddToRegistry(WarningBox, {})
            end
            if not Library.Registry[WarningBoxShadowOutline] then
                Library:AddToRegistry(WarningBoxShadowOutline, {})
            end
            if not Library.Registry[WarningBoxOutline] then
                Library:AddToRegistry(WarningBoxOutline, {})
            end
            if not Library.Registry[WarningTitle] then
                Library:AddToRegistry(WarningTitle, {})
            end
            if not Library.Registry[WarningStroke] then
                Library:AddToRegistry(WarningStroke, {})
            end

            Library.Registry[WarningBox].BackgroundColor3 = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor or Color3.fromRGB(127, 0, 0)
            end

            Library.Registry[WarningBoxShadowOutline].Color = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.DarkColor or Color3.fromRGB(85, 0, 0)
            end

            Library.Registry[WarningBoxOutline].Color = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(255, 50, 50)
            end

            Library.Registry[WarningTitle].TextColor3 = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor or Color3.fromRGB(255, 50, 50)
            end

            Library.Registry[WarningStroke].Color = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(169, 0, 0)
            end
        end

        function Tab:RefreshSides()
            local Offset = WarningBoxHolder.Visible and WarningBox.Size.Y.Offset + 8 or 0
            for _, Side in Tab.Sides do
                Side.Position = UDim2.new(Side.Position.X.Scale, 0, 0, Offset)
                Side.Size = UDim2.new(Side.Size.X.Scale, Side.Size.X.Offset, 1, -Offset)
            end
        end

        function Tab:Resize(ResizeWarningBox: boolean?)
            if ResizeWarningBox then
                local MaximumSize = math.floor(TabContainer.AbsoluteSize.Y / 3.25)
                local _, YText = Library:GetTextBounds(
                    WarningText.Text,
                    Library.Scheme.Font,
                    WarningText.TextSize,
                    WarningText.AbsoluteSize.X
                )

                local YBox = 24 + YText
                if Tab.WarningBox.LockSize == true and YBox >= MaximumSize then
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, YBox)
                    YBox = MaximumSize
                else
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, 0)
                end

                WarningText.Size = UDim2.new(1, -4, 0, YText)
                WarningBox.Size = UDim2.new(1, -5, 0, YBox + 4)
            end

            Tab:RefreshSides()
        end

        function Tab:AddGroupbox(Info)
            local ParentContainer = Tab:GetSideContainer(Info.Side)
            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = Info.Side == 3 and Tab:GetNextLayoutOrder() or 0,
                Size = UDim2.fromScale(1, 0),
                Parent = ParentContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, Info.Headerless and 0 or 1),
                PaddingTop = UDim.new(0, Info.Headerless and 0 or 1),
                Parent = BoxHolder,
            })

            local GroupboxHolder
            local GroupboxLabel
            local LabelContainer
            local GroupboxContainer
            local GroupboxList
            local GroupboxDivider

            local Headerless = not not Info.Headerless
            local HeaderHeight = Headerless and 0 or 38
            local ContainerPadY = Headerless and 0 or 10
            local ContainerPadX = Headerless and 0 or 10
            local HeaderBottomSquare

            do
                GroupboxHolder = New("Frame", {
                    BackgroundColor3 = Headerless and "BackgroundColor" or Color3.new(1, 1, 1),
                    BackgroundTransparency = Headerless and 1 or 0,
                    Size = UDim2.fromScale(1, 0),
                    ClipsDescendants = false,
                    Parent = BoxHolder,
                })
                if not Headerless then
                    Library:ApplyCardSheen(GroupboxHolder)
                    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = GroupboxHolder }))
                    Library:ApplyRimStroke(GroupboxHolder, Color3.fromRGB(64, 64, 78), Color3.fromRGB(28, 28, 36), 1, 0)

                    local HeaderCap = New("Frame", {
                        Name = "HeaderStrip",
                        BackgroundColor3 = "HeaderColor",
                        Size = UDim2.new(1, 0, 0, HeaderHeight),
                        ZIndex = 3,
                        Parent = GroupboxHolder,
                    })
                    New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = HeaderCap })
                    HeaderBottomSquare = New("Frame", {
                        BackgroundColor3 = "HeaderColor",
                        Position = UDim2.fromOffset(0, HeaderHeight - 8),
                        Size = UDim2.new(1, 0, 0, 8),
                        ZIndex = 3,
                        Parent = HeaderCap,
                    })

                    GroupboxDivider = Library:MakeLine(GroupboxHolder, { Position = UDim2.fromOffset(0, HeaderHeight), Size = UDim2.new(1, 0, 0, 1) })
                    GroupboxDivider.ZIndex = 3

                    local BoxIcon = Library:GetCustomIcon(Info.IconName)
                    if BoxIcon then
                        New("ImageLabel", {
                            Image = BoxIcon.Url,
                            ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentTextColor",
                            ImageRectOffset = BoxIcon.ImageRectOffset,
                            ImageRectSize = BoxIcon.ImageRectSize,
                            ImageTransparency = 0.1,
                            AnchorPoint = Vector2.new(0, 0.5),
                            Position = UDim2.fromOffset(11, HeaderHeight * 0.5),
                            Size = UDim2.fromOffset(15, 15),
                            ZIndex = 4,
                            Parent = GroupboxHolder,
                        })
                    end

                    local LeftOffset = BoxIcon and 31 or 12
                    local RightMargin = (not Info.Center and Info.Collapsible) and 28 or 12
                    local xOffset = -LeftOffset - RightMargin
                    LabelContainer = New("Frame", {
                        BackgroundTransparency = 1,
                        ClipsDescendants = true,
                        Position = Info.Center and UDim2.fromOffset(0, 0) or UDim2.fromOffset(LeftOffset, 0),
                        Size = Info.Center and UDim2.new(1, 0, 0, HeaderHeight) or UDim2.new(1, xOffset, 0, HeaderHeight),
                        ZIndex = 4,
                        Parent = GroupboxHolder,
                    })
                    GroupboxLabel = New("TextLabel", {
                        BackgroundTransparency = 1,
                        Size = UDim2.fromScale(1, 1),
                        Text = "<b>" .. tostring(Info.Name or "") .. "</b>",
                        TextColor3 = "FontColor",
                        TextSize = 13,
                        TextXAlignment = Info.Center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        ZIndex = 4,
                        Parent = LabelContainer,
                    })
                    Library:AddToRegistry(GroupboxLabel, { TextColor3 = "FontColor" })
                    local SidePadding = Info.Center and 32 or 0
                    New("UIPadding", { PaddingLeft = UDim.new(0, SidePadding), PaddingRight = UDim.new(0, SidePadding), Parent = LabelContainer })
                end

                GroupboxContainer = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, Headerless and 0 or (HeaderHeight + 1)),
                    Size = UDim2.fromScale(1, 0),
                    ZIndex = 1,
                    Parent = GroupboxHolder,
                })
                GroupboxList = New("UIListLayout", { Padding = UDim.new(0, 10), Parent = GroupboxContainer })
                New("UIPadding", { PaddingBottom = UDim.new(0, ContainerPadY), PaddingLeft = UDim.new(0, ContainerPadX), PaddingRight = UDim.new(0, ContainerPadX), PaddingTop = UDim.new(0, ContainerPadY), Parent = GroupboxContainer })
            end

            local CollapseButton
            local Groupbox = {
                Name = Info.Name,
                BoxHolder = BoxHolder,
                Holder = GroupboxHolder,
                Container = GroupboxContainer,
                Divider = GroupboxDivider,
                Tab = Tab,
                DependencyBoxes = {},
                Elements = {},
                Collapsed = not not (not Headerless and Info.Collapsible and Info.DefaultCollapsed),
                Collapsible = not not (not Headerless and Info.Collapsible),
            }

            local HeaderButton
            if not Headerless then
                HeaderButton = New("TextButton", { BackgroundTransparency = 0.99, Active = true, Size = UDim2.new(1, 0, 0, HeaderHeight), Text = "", ZIndex = 6, Parent = GroupboxHolder })
            end

            if not Headerless and Info.Collapsible then
                local ChevronIcon = Library:GetCustomIcon("chevron-down")
                if ChevronIcon then
                    CollapseButton = New("ImageLabel", {
                        Image = ChevronIcon.Url,
                        ImageColor3 = "MutedColor",
                        ImageRectOffset = ChevronIcon.ImageRectOffset,
                        ImageRectSize = ChevronIcon.ImageRectSize,
                        ImageTransparency = 0.25,
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, -12, 0, HeaderHeight * 0.5),
                        Size = UDim2.fromOffset(15, 15),
                        ZIndex = 5,
                        Parent = GroupboxHolder,
                    })
                end
                Groupbox.CollapseButton = CollapseButton
                HeaderButton.MouseButton1Click:Connect(function() Groupbox:SetCollapsed(not Groupbox.Collapsed) end)
            end

            if GroupboxLabel and LabelContainer and HeaderButton then
                Library:SetUpMarquee(GroupboxLabel, HeaderButton, LabelContainer)
            end

            local TotalVerticalOverhead = Headerless and 0 or (HeaderHeight + 1 + ContainerPadY * 2)
            local ResizeTween, RotateTween
            local CollapseToken = 0
            function Groupbox:SetCollapsed(Collapsed, Instant)
                if not Groupbox.Collapsible then return end
                Groupbox.Collapsed = Collapsed
                CollapseToken += 1
                local myToken = CollapseToken
                local TargetRotation = Collapsed and -90 or 0
                local TargetHeight = Collapsed and HeaderHeight or ((GroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + TotalVerticalOverhead)
                if ResizeTween then ResizeTween:Cancel() end
                if RotateTween then RotateTween:Cancel() end
                if Collapsed then
                    GroupboxHolder.ClipsDescendants = true
                    if GroupboxDivider then GroupboxDivider.Visible = false end
                    if Instant then
                        if HeaderBottomSquare then HeaderBottomSquare.Visible = false end
                        GroupboxHolder.Size = UDim2.new(1, 0, 0, TargetHeight)
                        if CollapseButton then CollapseButton.Rotation = TargetRotation end
                        GroupboxContainer.Visible = false
                    else
                        ResizeTween = TweenService:Create(GroupboxHolder, Library.TweenInfo, { Size = UDim2.new(1, 0, 0, TargetHeight) })
                        if CollapseButton then RotateTween = TweenService:Create(CollapseButton, Library.TweenInfo, { Rotation = TargetRotation }) RotateTween:Play() end
                        ResizeTween.Completed:Once(function()
                            if myToken == CollapseToken and Groupbox.Collapsed then
                                if HeaderBottomSquare then HeaderBottomSquare.Visible = false end
                                GroupboxContainer.Visible = false
                            end
                        end)
                        ResizeTween:Play()
                    end
                else
                    if HeaderBottomSquare then HeaderBottomSquare.Visible = true end
                    GroupboxContainer.Visible = true
                    if GroupboxDivider then GroupboxDivider.Visible = true end
                    if Instant then
                        GroupboxHolder.ClipsDescendants = false
                        GroupboxHolder.Size = UDim2.new(1, 0, 0, TargetHeight)
                        if CollapseButton then CollapseButton.Rotation = TargetRotation end
                    else
                        GroupboxHolder.ClipsDescendants = true
                        ResizeTween = TweenService:Create(GroupboxHolder, Library.TweenInfo, { Size = UDim2.new(1, 0, 0, TargetHeight) })
                        if CollapseButton then RotateTween = TweenService:Create(CollapseButton, Library.TweenInfo, { Rotation = TargetRotation }) RotateTween:Play() end
                        ResizeTween.Completed:Once(function()
                            if myToken == CollapseToken and not Groupbox.Collapsed then
                                GroupboxHolder.ClipsDescendants = false
                            end
                        end)
                        ResizeTween:Play()
                    end
                end
            end

            function Groupbox:Resize()
                if Groupbox.Collapsed and not Library.Searching then
                    GroupboxHolder.ClipsDescendants = true
                    GroupboxHolder.Size = UDim2.new(1, 0, 0, HeaderHeight)
                else
                    GroupboxHolder.ClipsDescendants = false
                    GroupboxHolder.Size = UDim2.new(1, 0, 0, (GroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + TotalVerticalOverhead)
                end
            end

            GroupboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                if not Groupbox.Collapsed then
                    Groupbox:Resize()
                end
            end)

            setmetatable(Groupbox, BaseGroupbox)

            Groupbox:SetCollapsed(Groupbox.Collapsed, true)
            Tab.Groupboxes[Info.Name] = Groupbox

            return Groupbox
        end

        function Tab:AddLeftGroupbox(...)
            local First = select(1, ...)
            if typeof(First) == "table" then
                local Info = First
                Info.Side = 1
                return Tab:AddGroupbox(Info)
            else
                local Name, IconName, Center, Collapsible, DefaultCollapsed = ...
                return Tab:AddGroupbox({ Side = 1, Name = Name, IconName = IconName, Center = Center, Collapsible = Collapsible, DefaultCollapsed = DefaultCollapsed })
            end
        end

        function Tab:AddRightGroupbox(...)
            local First = select(1, ...)
            if typeof(First) == "table" then
                local Info = First
                Info.Side = 2
                return Tab:AddGroupbox(Info)
            else
                local Name, IconName, Center, Collapsible, DefaultCollapsed = ...
                return Tab:AddGroupbox({ Side = 2, Name = Name, IconName = IconName, Center = Center, Collapsible = Collapsible, DefaultCollapsed = DefaultCollapsed })
            end
        end

        function Tab:AddMiddleGroupbox(...)
            local First = select(1, ...)
            if typeof(First) == "table" then
                local Info = First
                Info.Side = 3
                return Tab:AddGroupbox(Info)
            else
                local Name, IconName, Center, Collapsible, DefaultCollapsed = ...
                return Tab:AddGroupbox({ Side = 3, Name = Name, IconName = IconName, Center = Center, Collapsible = Collapsible, DefaultCollapsed = DefaultCollapsed })
            end
        end

        function Tab:AddTabbox(Info)
            local ParentContainer = Tab:GetSideContainer(Info.Side)
            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = Info.Side == 3 and Tab:GetNextLayoutOrder() or 0,
                Size = UDim2.fromScale(1, 0),
                Parent = ParentContainer,
            })
            New("UIListLayout", { Padding = UDim.new(0, 6), Parent = BoxHolder })
            New("UIPadding", { PaddingBottom = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), Parent = BoxHolder })

            local HasHeader = not not (Info.Collapsible or Info.Name)
            local HeaderHeight = HasHeader and 38 or 0
            local SwitcherHeight = 32
            local SwitcherTop = HeaderHeight + (HasHeader and 9 or 8)
            local ContentTop = SwitcherTop + SwitcherHeight + 4
            local HeaderBottomSquare
            local HeaderDivider

            local TabboxHolder = New("Frame", {
                BackgroundColor3 = Color3.new(1, 1, 1),
                Size = UDim2.fromScale(1, 0),
                ClipsDescendants = false,
                Parent = BoxHolder,
            })
            Library:ApplyCardSheen(TabboxHolder)
            table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = TabboxHolder }))
            Library:ApplyRimStroke(TabboxHolder, Color3.fromRGB(66, 66, 78), Color3.fromRGB(26, 26, 32), 1, 0)

            local TitleLabel, LabelContainer
            if HasHeader then
                local HeaderCap = New("Frame", {
                    Name = "HeaderStrip",
                    BackgroundColor3 = "HeaderColor",
                    Size = UDim2.new(1, 0, 0, HeaderHeight),
                    ZIndex = 4,
                    Parent = TabboxHolder,
                })
                New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = HeaderCap })
                HeaderBottomSquare = New("Frame", {
                    BackgroundColor3 = "HeaderColor",
                    Position = UDim2.fromOffset(0, HeaderHeight - 8),
                    Size = UDim2.new(1, 0, 0, 8),
                    ZIndex = 4,
                    Parent = HeaderCap,
                })
                HeaderDivider = Library:MakeLine(TabboxHolder, { Position = UDim2.fromOffset(0, HeaderHeight), Size = UDim2.new(1, 0, 0, 1) })
                HeaderDivider.ZIndex = 4

                local BoxIcon = Library:GetCustomIcon(Info.IconName or "layers-2")
                if BoxIcon then
                    New("ImageLabel", {
                        Image = BoxIcon.Url,
                        ImageColor3 = "AccentTextColor",
                        ImageRectOffset = BoxIcon.ImageRectOffset,
                        ImageRectSize = BoxIcon.ImageRectSize,
                        ImageTransparency = 0.1,
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.fromOffset(11, HeaderHeight * 0.5),
                        Size = UDim2.fromOffset(15, 15),
                        ZIndex = 5,
                        Parent = TabboxHolder,
                    })
                end

                local LeftOffset = BoxIcon and 31 or 12
                local RightMargin = Info.Collapsible and 28 or 12
                LabelContainer = New("Frame", {
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    Position = UDim2.fromOffset(LeftOffset, 0),
                    Size = UDim2.new(1, -(LeftOffset + RightMargin), 0, HeaderHeight),
                    ZIndex = 5,
                    Parent = TabboxHolder,
                })
                TitleLabel = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 1),
                    Text = "<b>" .. tostring(Info.Name or "Tabbox") .. "</b>",
                    TextSize = 13,
                    TextColor3 = "FontColor",
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 5,
                    Parent = LabelContainer,
                })
                New("UIPadding", { PaddingLeft = UDim.new(0, 0), PaddingRight = UDim.new(0, 0), Parent = LabelContainer })
            end

            local TabboxButtons = New("Frame", {
                Name = "SegmentedTrack",
                BackgroundColor3 = Color3.fromRGB(11, 11, 14),
                Position = UDim2.fromOffset(10, SwitcherTop),
                Size = UDim2.new(1, -20, 0, SwitcherHeight),
                ZIndex = 2,
                Parent = TabboxHolder,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 7), Parent = TabboxButtons })
            Library:ApplyRimStroke(TabboxButtons, Color3.fromRGB(30, 30, 38), Color3.fromRGB(48, 48, 58), 1, 0)
            New("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3), Parent = TabboxButtons })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalFlex = Enum.UIFlexAlignment.Fill,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 4),
                Parent = TabboxButtons,
            })

            local Tabbox = {
                Name = Info.Name,
                ActiveTab = nil,
                BoxHolder = BoxHolder,
                Holder = TabboxHolder,
                ButtonsFrame = TabboxButtons,
                Tabs = {},
                Collapsed = not not (Info.Collapsible and Info.DefaultCollapsed),
                Collapsible = not not Info.Collapsible,
            }

            function Tabbox:UpdateCorners() end

            local HeaderButton
            if HasHeader then
                HeaderButton = New("TextButton", {
                    BackgroundTransparency = 0.99,
                    Active = true,
                    Size = UDim2.new(1, 0, 0, HeaderHeight),
                    Text = "",
                    ZIndex = 7,
                    Parent = TabboxHolder,
                })
            end

            if Info.Collapsible and HeaderButton then
                local ChevronIcon = Library:GetCustomIcon("chevron-down")
                local CollapseButton
                if ChevronIcon then
                    CollapseButton = New("ImageLabel", {
                        BackgroundTransparency = 1,
                        Image = ChevronIcon.Url,
                        ImageColor3 = "MutedColor",
                        ImageRectOffset = ChevronIcon.ImageRectOffset,
                        ImageRectSize = ChevronIcon.ImageRectSize,
                        ImageTransparency = 0.25,
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, -12, 0, HeaderHeight * 0.5),
                        Size = UDim2.fromOffset(15, 15),
                        ZIndex = 5,
                        Parent = TabboxHolder,
                    })
                end
                Tabbox.CollapseButton = CollapseButton
                HeaderButton.MouseButton1Click:Connect(function()
                    Tabbox:SetCollapsed(not Tabbox.Collapsed)
                end)
            end

             local ResizeTween, RotateTween
            local CollapseToken = 0
            function Tabbox:SetCollapsed(Collapsed, Instant)
                if not Tabbox.Collapsible then return end
                Tabbox.Collapsed = Collapsed
                CollapseToken += 1
                local myToken = CollapseToken
                local TargetRotation = Collapsed and -90 or 0
                local ActiveSub = Tabbox.ActiveTab
                local TargetHeight = HeaderHeight
                if not Collapsed and ActiveSub then
                    local SubTabList = ActiveSub.Container:FindFirstChildOfClass("UIListLayout")
                    local ListY = SubTabList and SubTabList.AbsoluteContentSize.Y or 0
                    TargetHeight = (ListY / Library.DPIScale) + ContentTop + 16
                end
                if ResizeTween then ResizeTween:Cancel() end
                if RotateTween then RotateTween:Cancel() end
                if Collapsed then
                    TabboxHolder.ClipsDescendants = true
                    if HeaderDivider then HeaderDivider.Visible = false end
                    if Instant then
                        if HeaderBottomSquare then HeaderBottomSquare.Visible = false end
                        TabboxHolder.Size = UDim2.new(1, 0, 0, TargetHeight)
                        if Tabbox.CollapseButton then Tabbox.CollapseButton.Rotation = TargetRotation end
                        TabboxButtons.Visible = false
                        if ActiveSub then ActiveSub.Container.Visible = false end
                    else
                        ResizeTween = TweenService:Create(TabboxHolder, Library.TweenInfo, { Size = UDim2.new(1, 0, 0, TargetHeight) })
                        if Tabbox.CollapseButton then RotateTween = TweenService:Create(Tabbox.CollapseButton, Library.TweenInfo, { Rotation = TargetRotation }) RotateTween:Play() end
                        ResizeTween.Completed:Once(function()
                            if myToken == CollapseToken and Tabbox.Collapsed then
                                if HeaderBottomSquare then HeaderBottomSquare.Visible = false end
                                TabboxButtons.Visible = false
                                if Tabbox.ActiveTab then Tabbox.ActiveTab.Container.Visible = false end
                            end
                        end)
                        ResizeTween:Play()
                    end
                else
                    if HeaderBottomSquare then HeaderBottomSquare.Visible = true end
                    if HeaderDivider then HeaderDivider.Visible = true end
                    TabboxButtons.Visible = true
                    if ActiveSub then ActiveSub.Container.Visible = true end
                    if Instant then
                        TabboxHolder.ClipsDescendants = false
                        TabboxHolder.Size = UDim2.new(1, 0, 0, TargetHeight)
                        if Tabbox.CollapseButton then Tabbox.CollapseButton.Rotation = TargetRotation end
                    else
                        TabboxHolder.ClipsDescendants = true
                        ResizeTween = TweenService:Create(TabboxHolder, Library.TweenInfo, { Size = UDim2.new(1, 0, 0, TargetHeight) })
                        if Tabbox.CollapseButton then RotateTween = TweenService:Create(Tabbox.CollapseButton, Library.TweenInfo, { Rotation = TargetRotation }) RotateTween:Play() end
                        ResizeTween.Completed:Once(function()
                            if myToken == CollapseToken and not Tabbox.Collapsed then
                                TabboxHolder.ClipsDescendants = false
                            end
                        end)
                        ResizeTween:Play()
                    end
                end
            end

            function Tabbox:AddTab(Name)
                local Button = New("TextButton", {
                    BackgroundColor3 = Color3.fromRGB(38, 38, 46),
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0.5, -2, 1, 0),
                    Text = "",
                    ZIndex = 3,
                    Parent = TabboxButtons,
                })
                New("UICorner", { CornerRadius = UDim.new(0, 5), Parent = Button })
                local SegStroke = Library:ApplyRimStroke(Button, Color3.fromRGB(78, 78, 92), Color3.fromRGB(36, 36, 44), 1, 1)

                local ButtonLabel = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 1),
                    Text = tostring(Name),
                    TextColor3 = Color3.fromRGB(154, 154, 168),
                    TextSize = 12,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    ZIndex = 4,
                    Parent = Button,
                })

                local SubContainer = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, ContentTop),
                    Size = UDim2.fromScale(1, 0),
                    Visible = false,
                    ZIndex = 1,
                    Parent = TabboxHolder,
                })
                local List = New("UIListLayout", { Padding = UDim.new(0, 10), Parent = SubContainer })
                New("UIPadding", { PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), Parent = SubContainer })

                local SubTab = {
                    ButtonHolder = Button,
                    Container = SubContainer,
                    Tab = Tab,
                    Elements = {},
                    DependencyBoxes = {},
                }

                function SubTab:Show(IsInitial)
                    if Tabbox.ActiveTab and Tabbox.ActiveTab ~= SubTab then
                        Tabbox.ActiveTab:Hide()
                    end
                    Button.BackgroundTransparency = 0
                    SegStroke.Transparency = 0
                    ButtonLabel.Text = "<b>" .. tostring(Name) .. "</b>"
                    ButtonLabel.TextColor3 = Color3.fromRGB(244, 244, 250)
                    SubContainer.Visible = true
                    Tabbox.ActiveTab = SubTab
                    if Tabbox.Collapsed and IsInitial ~= true then
                        Tabbox:SetCollapsed(false)
                    else
                        SubTab:Resize()
                    end
                end

                function SubTab:Hide()
                    Button.BackgroundTransparency = 1
                    SegStroke.Transparency = 1
                    ButtonLabel.Text = tostring(Name)
                    ButtonLabel.TextColor3 = Color3.fromRGB(154, 154, 168)
                    SubContainer.Visible = false
                    if Tabbox.ActiveTab == SubTab then
                        Tabbox.ActiveTab = nil
                    end
                end

                function SubTab:Resize()
                    if Tabbox.ActiveTab ~= SubTab then return end
                    if Tabbox.Collapsed and not Library.Searching then
                        TabboxHolder.ClipsDescendants = true
                        TabboxHolder.Size = UDim2.new(1, 0, 0, HeaderHeight)
                    else
                        TabboxHolder.ClipsDescendants = false
                        TabboxHolder.Size = UDim2.new(1, 0, 0, (List.AbsoluteContentSize.Y / Library.DPIScale) + ContentTop + 16)
                    end
                end

                function SubTab:UpdateCorners() end

                List:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    if Tabbox.ActiveTab == SubTab and not Tabbox.Collapsed then
                        SubTab:Resize()
                    end
                end)

                Button.MouseEnter:Connect(function()
                    if Tabbox.ActiveTab ~= SubTab then
                        ButtonLabel.TextColor3 = Color3.fromRGB(218, 218, 228)
                    end
                end)
                Button.MouseLeave:Connect(function()
                    if Tabbox.ActiveTab ~= SubTab then
                        ButtonLabel.TextColor3 = Color3.fromRGB(154, 154, 168)
                    end
                end)
                Button.MouseButton1Click:Connect(function()
                    SubTab:Show()
                end)

                if not Tabbox.ActiveTab then
                    SubTab:Show(true)
                end

                setmetatable(SubTab, BaseGroupbox)
                Tabbox.Tabs[Name] = SubTab
                return SubTab
            end

            if Info.Name then
                Tab.Tabboxes[Info.Name] = Tabbox
            else
                table.insert(Tab.Tabboxes, Tabbox)
            end

            Tabbox:SetCollapsed(Tabbox.Collapsed, true)
            setmetatable(Tabbox, {
                __index = function(self, key)
                    local active = rawget(self, "ActiveTab")
                    if active then return active[key] end
                    return nil
                end
            })
            return Tabbox
        end

        function Tab:AddLeftTabbox(...)
            local First = select(1, ...)
            if typeof(First) == "table" then
                local Info = First
                Info.Side = 1
                return Tab:AddTabbox(Info)
            else
                local Name, Collapsible, DefaultCollapsed = ...
                return Tab:AddTabbox({ Side = 1, Name = Name, Collapsible = Collapsible, DefaultCollapsed = DefaultCollapsed })
            end
        end

        function Tab:AddRightTabbox(...)
            local First = select(1, ...)
            if typeof(First) == "table" then
                local Info = First
                Info.Side = 2
                return Tab:AddTabbox(Info)
            else
                local Name, Collapsible, DefaultCollapsed = ...
                return Tab:AddTabbox({ Side = 2, Name = Name, Collapsible = Collapsible, DefaultCollapsed = DefaultCollapsed })
            end
        end

        function Tab:AddMiddleTabbox(...)
            local First = select(1, ...)
            if typeof(First) == "table" then
                local Info = First
                Info.Side = 3
                return Tab:AddTabbox(Info)
            else
                local Name, Collapsible, DefaultCollapsed = ...
                return Tab:AddTabbox({ Side = 3, Name = Name, Collapsible = Collapsible, DefaultCollapsed = DefaultCollapsed })
            end
        end

        function Tab:Hover(Hovering)
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then return end
            if not Tab.IsSearchResultsTab and Library.Searching then
                Library.PreSearchTab = nil
                for _, item in ipairs(Library.ReparentedContainers or {}) do
                    item.Container.Parent = item.OriginalParent
                    item.Container.LayoutOrder = item.OriginalLayoutOrder
                    RestoreContainerElements(item.ContainerObject)
                end
                if SearchResultsTab then SearchResultsTab:SetVisible(false) end
            end

            if Library.ActiveTab then Library.ActiveTab:Hide() end

            if Side ~= "Header" and Side ~= "SidebarBottom" and Side ~= "Footer" then
                local pillTween = TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                if TabButton then
                    local expW = TabButton:GetAttribute("ExpandedW") or 78
                    TweenService:Create(TabButton, pillTween, {
                        BackgroundColor3 = Color3.fromRGB(30, 30, 38),
                        Size = UDim2.fromOffset(expW, 28),
                    }):Play()
                end
                if TabLabel then
                    TabLabel.Visible = true
                    TweenService:Create(TabLabel, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
                end
                if TabStroke then
                    TabStroke.Thickness = 1.2
                    TweenService:Create(TabStroke, pillTween, { Color = Library.Scheme.AccentColor }):Play()
                end
                if TabIcon then
                    TweenService:Create(TabIcon, pillTween, { ImageColor3 = Library.Scheme.AccentTextColor or Library.Scheme.AccentColor, ImageTransparency = 0 }):Play()
                end
                if TabMiddle then TabMiddle.CanvasPosition = Vector2.zero end
            end

            TabContainer.Visible = true
            Tab:RefreshSides()
            Library.ActiveTab = Tab

            if Library.Searching then Library:UpdateSearch(Library.SearchText) end
        end

        function Tab:Hide()
            if Side ~= "Header" and Side ~= "SidebarBottom" and Side ~= "Footer" then
                local pillTween = TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                if TabButton then
                    local cmpW = TabButton:GetAttribute("CompactW") or 33
                    TweenService:Create(TabButton, pillTween, {
                        BackgroundColor3 = Color3.fromRGB(14, 14, 18),
                        Size = UDim2.fromOffset(cmpW, 28),
                    }):Play()
                end
                if TabLabel then
                    TweenService:Create(TabLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 1 }):Play()
                end
                if TabStroke then
                    TabStroke.Thickness = 1
                    TweenService:Create(TabStroke, pillTween, { Color = Library.Scheme.OutlineColor }):Play()
                end
                if TabIcon then
                    TweenService:Create(TabIcon, pillTween, { ImageColor3 = Library.Scheme.MutedColor or Color3.fromRGB(150, 150, 162), ImageTransparency = 0.15 }):Play()
                end
            end
            TabContainer.Visible = false
            Window:HideTabInfo()
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            if TabButton then TabButton.Visible = Visible end
            if not Visible and Library.ActiveTab == Tab then Tab:Hide() end
        end

        if TabButton then TabButton.Visible = TabVisible end
        if TabVisible and not Library.ActiveTab then Tab:Show() end

        if Side ~= "Header" and Side ~= "SidebarBottom" and Side ~= "Footer" and TabButton then
            TabButton.MouseEnter:Connect(function()
                if Library.ActiveTab ~= Tab then
                    TweenService:Create(TabButton, Library.TweenInfo, { BackgroundColor3 = Color3.fromRGB(24, 24, 30) }):Play()
                    if TabIcon then
                        TweenService:Create(TabIcon, Library.TweenInfo, { ImageColor3 = Library.Scheme.FontColor, ImageTransparency = 0 }):Play()
                    end
                    if Library.TabHoverTooltip and Library.TabHoverTooltipLabel and Name and Name ~= "" then
                        Library.TabHoverTooltipLabel.Text = tostring(Name)
                        local relX = (TabButton.AbsolutePosition.X + TabButton.AbsoluteSize.X * 0.5) - MainFrame.AbsolutePosition.X
                        Library.TabHoverTooltip.Position = UDim2.fromOffset(relX, 90)
                        Library.TabHoverTooltip.Visible = true
                    end
                end
            end)
            TabButton.MouseLeave:Connect(function()
                if Library.ActiveTab ~= Tab then
                    TweenService:Create(TabButton, Library.TweenInfo, { BackgroundColor3 = Color3.fromRGB(14, 14, 18) }):Play()
                    if TabIcon then
                        TweenService:Create(TabIcon, Library.TweenInfo, { ImageColor3 = Library.Scheme.MutedColor or Color3.fromRGB(150, 150, 162), ImageTransparency = 0.15 }):Play()
                    end
                end
                if Library.TabHoverTooltip then Library.TabHoverTooltip.Visible = false end
            end)
            TabButton.MouseButton1Click:Connect(function()
                if Library.TabHoverTooltip then Library.TabHoverTooltip.Visible = false end
                Tab:Show()
            end)
        end

        Tab.Name = Name
        Tab.IconName = Icon
        Tab.Side = Side
        Tab.TabVisible = TabVisible
        Tab.Button = TabButton
        Tab.ShowOnFloating = ShowOnFloating

        table.insert(Window.TabsList, Tab)

        Library.Tabs[Name] = Tab

        return Tab
    end

    function Window:AddKeyTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
        end

        Icon = Icon or "key"

        local TabButton: TextButton
        local TabLabel
        local TabIcon

        local TabContainer

        Icon = if Icon == "key" then KeyIcon else Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                Parent = Tabs,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = TabButton,
            })

            local LabelContainer = New("Frame", {
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Visible = not IsCompact,
                Parent = TabButton,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = LabelContainer,
            })

            if Icon then
                TabIcon = New("ImageLabel", {
                    AnchorPoint = IsCompact and Vector2.new(0.5, 0.5) or Vector2.new(0, 0),
                    Position = IsCompact and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 0, 0, 0),
                    Image = Icon.Url,
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageRectOffset = Icon.ImageRectOffset,
                    ImageRectSize = Icon.ImageRectSize,
                    ImageTransparency = 0.5,
                    ScaleType = Enum.ScaleType.Fit,
                    Size = IsCompact and UDim2.fromOffset(20, 20) or UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = TabButton,
                })
            end

            Library:SetUpMarquee(TabLabel, TabButton, LabelContainer)

            table.insert(Library.TabButtons, {
                Label = LabelContainer,
                Padding = ButtonPadding,
                Icon = TabIcon,
            })

            --// Tab Container \\--
            TabContainer = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarThickness = 0,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
            New("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 8),
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabContainer,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                Parent = TabContainer,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Elements = {},
            Description = Description,
            IsKeyTab = true,
        }

        function Tab:AddKeyBox(Callback)
            assert(typeof(Callback) == "function", "Callback must be a function")

            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.75, 0, 0, 21),
                Parent = TabContainer,
            })

            local Box = New("TextBox", {
                BackgroundColor3 = "MainColor",
                PlaceholderText = "Key",
                Size = UDim2.new(1, -71, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Box,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Box,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Box,
                })
            )

            local Button = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0, 63, 1, 0),
                Text = "Execute",
                TextSize = 14,
                Parent = Holder,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Button,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
            )

            Button.InputBegan:Connect(function(Input)
                if not IsClickInput(Input) then
                    return
                end

                if not Library:MouseIsOverFrame(Button, Input.Position) then
                    return
                end

                Callback(Box.Text)
            end)
        end

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = Hovering and 0.25 or 0.5,
                }):Play()
            end
        end

        function Tab:Show()
            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0,
                }):Play()
            end
            TabContainer.Visible = true

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Tab:RefreshSides()

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0.5,
                }):Play()
            end
            TabContainer.Visible = false

            Window:HideTabInfo()

            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end
        end

        --// Execution \\--
        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Tab.Container = TabContainer
        setmetatable(Tab, BaseGroupbox)

        Library.Tabs[Name] = Tab

        return Tab
    end

    function Window:AddDialog(Idx, Info)
        Info = Library:Validate(Info, Templates.Dialog)

        local DialogFrame
        local DialogOverlay
        local DialogContainer
        local ButtonsHolder
        local FooterButtonsList = {}

        DialogOverlay = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = Color3.fromRGB(6, 6, 9),
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Active = true,
            ZIndex = 9000,
            Visible = true,
            Parent = MainFrame,
        })
        New("UICorner", { CornerRadius = UDim.new(0, WindowInfo.CornerRadius), Parent = DialogOverlay })
        TweenService:Create(DialogOverlay, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0.38,
        }):Play()

        DialogFrame = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Color3.new(1, 1, 1),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(340, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 9001,
            Parent = DialogOverlay,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 10), Parent = DialogFrame })
        New("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 26, 34)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 16, 21)),
            }),
            Parent = DialogFrame,
        })
        Library:ApplyRimStroke(DialogFrame, Color3.fromRGB(98, 98, 118), Color3.fromRGB(36, 36, 46), 1, 0)

        local InnerContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 9002,
            Parent = DialogFrame,
        })
        local DialogScale = New("UIScale", {
            Scale = 0.95,
            Parent = DialogFrame,
        })
        TweenService:Create(DialogScale, Library.TweenInfo, {
            Scale = 1
        }):Play()
        local _InnerPadding = New("UIPadding", {
            PaddingBottom = UDim.new(0, 15),
            PaddingLeft = UDim.new(0, 15),
            PaddingRight = UDim.new(0, 15),
            PaddingTop = UDim.new(0, 15),
            Parent = InnerContainer,
        })
        local _InnerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = InnerContainer,
        })

        local HeaderContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 9002,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = HeaderContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = HeaderContainer,
        })

        local TitleRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 9002,
            Parent = HeaderContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TitleRow,
        })

        if Info.Icon then
            local ParsedIcon = Library:GetCustomIcon(Info.Icon)
            if ParsedIcon then
                local IconImg = New("ImageLabel", {
                    BackgroundTransparency = 1,
                    Size = UDim2.fromOffset(16, 16),
                    Image = ParsedIcon.Url,
                    ImageColor3 = "FontColor",
                    ImageRectOffset = ParsedIcon.ImageRectOffset,
                    ImageRectSize = ParsedIcon.ImageRectSize,
                    LayoutOrder = 1,
                    ZIndex = 9002,
                    Parent = TitleRow,
                })
                if Info.TitleColor then
                    IconImg.ImageColor3 = Info.TitleColor
                end
            end
        end

        local TitleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "<b>" .. tostring(Info.Title or "Dialog") .. "</b>",
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            ZIndex = 9002,
            Parent = TitleRow,
        })
        if Info.TitleColor then
            TitleLabel.TextColor3 = Info.TitleColor
        end

        local DescriptionLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Description,
            TextColor3 = Color3.fromRGB(168, 168, 184),
            TextSize = 12,
            TextTransparency = 0,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 2,
            ZIndex = 9002,
            Parent = HeaderContainer,
        })
        if Info.DescriptionColor then
            DescriptionLabel.TextColor3 = Info.DescriptionColor
        end

        DialogContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 4,
            ZIndex = 9002,
            Parent = InnerContainer,
        })
        local _DialogContainerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DialogContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = DialogContainer,
        })
        
        local _Sep2 = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            LayoutOrder = 5,
            ZIndex = 9002,
            Parent = InnerContainer,
        })

        ButtonsHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 6,
            ZIndex = 9002,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Wraps = true,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ButtonsHolder,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 5),
            Parent = ButtonsHolder,
        })

        local Dialog = {
            Elements = {},
            Container = DialogContainer,
        }

        function Dialog:Resize()
            local MaxWidth = MainFrame.AbsoluteSize.X * 0.75
            local MinWidth = 400

            local TotalButtonWidth = 0
            local ButtonCount = 0
            local HasButtons = false

            for _, BtnWrap in FooterButtonsList do
                HasButtons = true
                ButtonCount = ButtonCount + 1
                TotalButtonWidth = TotalButtonWidth + BtnWrap.Container.Size.X.Offset
            end

            local TargetWidth = MinWidth
            if HasButtons then
                local RequiredWidth = TotalButtonWidth + ((ButtonCount - 1) * 8) + 30
                TargetWidth = math.max(MinWidth, math.min(RequiredWidth, MaxWidth))
            end

            DialogFrame.Size = UDim2.fromOffset(TargetWidth, 0)

            local _DescX, DescY = Library:GetTextBounds(DescriptionLabel.Text, Library.Scheme.Font, 14, TargetWidth - 30)
            DescriptionLabel.Size = UDim2.new(1, 0, 0, DescY)

            local HasElements = false
            for _, v in DialogContainer:GetChildren() do
                if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then
                    HasElements = true
                    break
                end
            end
            DialogContainer.Visible = HasElements

            ButtonsHolder.Visible = HasButtons
            _Sep2.Visible = HasButtons
        end

        function Dialog:SetTitle(Title)
            TitleLabel.Text = Title
            Dialog:Resize()
        end

        function Dialog:SetDescription(Description)
            DescriptionLabel.Text = Description
            Dialog:Resize()
        end

        function Dialog:Dismiss()
            Library.ActiveDialog = nil
            local CloseTween = TweenService:Create(DialogScale, Library.TweenInfo, { Scale = 0.95 })
            TweenService:Create(DialogOverlay, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            CloseTween:Play()
            
            task.delay(Library.TweenInfo.Time, function()
                DialogOverlay:Destroy()
            end)
            Library.Dialogues[Idx] = nil
        end

        DialogOverlay.MouseButton1Click:Connect(function()
            if Info.OutsideClickDismiss then
                Dialog:Dismiss()
            end
        end)

        function Dialog:RemoveFooterButton(ButtonIdx)
            if FooterButtonsList[ButtonIdx] then
                FooterButtonsList[ButtonIdx].Container:Destroy()
                FooterButtonsList[ButtonIdx] = nil
            end
        end

        function Dialog:SetButtonDisabled(ButtonIdx, Disabled)
            if FooterButtonsList[ButtonIdx] and type(FooterButtonsList[ButtonIdx].SetDisabled) == "function" then
                FooterButtonsList[ButtonIdx]:SetDisabled(Disabled)
            end
        end

        function Dialog:SetButtonOrder(ButtonIdx, Order)
            if FooterButtonsList[ButtonIdx] and FooterButtonsList[ButtonIdx].Container then
                FooterButtonsList[ButtonIdx].Container.LayoutOrder = Order
            end
        end

        function Dialog:AddFooterButton(ButtonIdx, ButtonInfo)
            Dialog:RemoveFooterButton(ButtonIdx)

            local WaitTime = ButtonInfo.WaitTime or 0

            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                LayoutOrder = ButtonInfo.Order or 0,
                ZIndex = 9002,
                Parent = ButtonsHolder,
            })
            
            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"
            
            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local ResolvedBg = Color3.fromRGB(30, 30, 38)
            local StrokeTop = Color3.fromRGB(78, 78, 94)
            local StrokeBot = Color3.fromRGB(38, 38, 48)
            local TextColor = Color3.fromRGB(238, 238, 248)
            if Variant == "Primary" then
                ResolvedBg = Color3.fromRGB(232, 232, 240)
                StrokeTop = Color3.fromRGB(248, 248, 255)
                StrokeBot = Color3.fromRGB(180, 180, 194)
                TextColor = Color3.fromRGB(14, 14, 18)
            elseif Variant == "Destructive" then
                ResolvedBg = Color3.fromRGB(198, 56, 68)
                StrokeTop = Color3.fromRGB(240, 112, 122)
                StrokeBot = Color3.fromRGB(130, 32, 42)
                TextColor = Color3.fromRGB(255, 255, 255)
            elseif Variant == "Ghost" then
                ResolvedBg = Color3.fromRGB(18, 18, 24)
                StrokeTop = Color3.fromRGB(48, 48, 60)
                StrokeBot = Color3.fromRGB(28, 28, 36)
                TextColor = Color3.fromRGB(182, 182, 196)
            end
            BtnColor = ResolvedBg

            local TextBtn = New("TextButton", {
                BackgroundColor3 = ResolvedBg,
                BackgroundTransparency = WaitTime > 0 and 0.5 or 0,
                Size = UDim2.fromOffset(0, 28),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 9002,
                Parent = ButtonContainer,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = TextBtn })
            Library:ApplyRimStroke(TextBtn, StrokeTop, StrokeBot, 1, 0)

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "<b>" .. tostring(ButtonInfo.Title or ButtonIdx) .. "</b>",
                TextColor3 = TextColor,
                TextTransparency = WaitTime > 0 and 0.5 or 0,
                TextSize = 12,
                ZIndex = 9003,
                Parent = TextBtn,
            })

            local LabelX = math.ceil(TextService:GetTextSize(tostring(ButtonInfo.Title or ButtonIdx), 12, Enum.Font.GothamBold, Vector2.new(250, 28)).X)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 28, 28)
            TextBtn.Size = UDim2.fromOffset(LabelX + 28, 28)

            local ProgressBar
            if WaitTime > 0 then
                ProgressBar = New("Frame", {
                    BackgroundColor3 = "AccentColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 1, -2),
                    Size = UDim2.new(0, 0, 0, 2),
                    ZIndex = 2,
                    Parent = TextBtn,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", { 
                        CornerRadius = UDim.new(0, Library.CornerRadius), 
                        Parent = ProgressBar 
                    })
                )
            end

            local IsActive = WaitTime <= 0

            local ButtonWrap = {
                Container = ButtonContainer,
                SetDisabled = function(self, Disabled)
                    IsActive = not Disabled
                    if Disabled then
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0.5 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0.5 }):Play()
                    else
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0 }):Play()
                    end
                end
            }

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if not IsActive then return end
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Dialog)
                end
                if Info.AutoDismiss then
                    Dialog:Dismiss()
                end
            end)

            if WaitTime > 0 then
                TweenService:Create(ProgressBar, TweenInfo.new(WaitTime, Enum.EasingStyle.Linear), {
                    Size = UDim2.new(1, 0, 0, 2)
                }):Play()
                
                task.delay(WaitTime, function()
                    ButtonWrap:SetDisabled(false)
                    if ProgressBar then
                        TweenService:Create(ProgressBar, Library.TweenInfo, {
                            BackgroundTransparency = 1
                        }):Play()
                    end
                end)
            end

            FooterButtonsList[ButtonIdx] = ButtonWrap
        end

        for BIdx, BInfo in Info.FooterButtons do
            if type(BIdx) == "number" and BInfo.Id then BIdx = BInfo.Id end
            Dialog:AddFooterButton(BIdx, BInfo)
        end

        setmetatable(Dialog, BaseGroupbox)
        Library.Dialogues[Idx] = Dialog

        Dialog:Resize()
        
        Library.ActiveDialog = Dialog
        return Dialog
    end

    local ToggleToken = 0
    local ToggleTween = nil
    function Window:Toggle(Value: boolean?)
        if Library.ActiveLoading then
            if Value == true then
                return
            end

            if not Library.Toggled then
                return
            end
        end

        if typeof(Value) == "boolean" then
            Library.Toggled = Value
        else
            Library.Toggled = not Library.Toggled
        end

        ToggleToken += 1
        local myToken = ToggleToken
        if ToggleTween then
            ToggleTween:Cancel()
            ToggleTween = nil
        end

        local baseScale = Library.DPIScale or 1
        if Library.Toggled then
            if Window.AfkHud and Window.AfkHud.IsEnabled and Window.AfkHud:IsEnabled() then
                Window.AfkHud:SetEnabled(false, true)
            end
            MainScale.Scale = baseScale * 0.96
            MainFrame.Visible = true
            ToggleTween = TweenService:Create(MainScale, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Scale = baseScale })
            ToggleTween:Play()
        else
            if Library.FooterConfig and Library.FooterConfig.Close then
                Library.FooterConfig.Close()
            end
            TooltipLabel.Visible = false

            for _, Option in Library.Options do
                if Option.Type == "ColorPicker" then
                    Option.ColorMenu:Close()
                    Option.ContextMenu:Close()
                elseif Option.Type == "Dropdown" or Option.Type == "KeyPicker" then
                    Option.Menu:Close()
                end
            end

            ToggleTween = TweenService:Create(MainScale, TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = baseScale * 0.96 })
            ToggleTween.Completed:Once(function()
                if myToken == ToggleToken and not Library.Toggled then
                    MainFrame.Visible = false
                    MainScale.Scale = Library.DPIScale or 1
                end
            end)
            ToggleTween:Play()
        end

        if WindowInfo.UnlockMouseWhileOpen then
            ModalElement.Modal = Library.Toggled
        end
    end

    function Library:Toggle(Value: boolean?)
        return Window:Toggle(Value)
    end

    if WindowInfo.EnableSidebarResize then
        local Threshold = (WindowInfo.MinSidebarWidth + WindowInfo.SidebarCompactWidth) * WindowInfo.SidebarCollapseThreshold
        local StartPos, StartWidth
        local Dragging = false
        local Changed

        local SidebarGrabber = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.new(0, 8, 1, 0),
            Text = "",
            Parent = DividerLine,
        })
        SidebarGrabber.MouseEnter:Connect(function()
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library:GetLighterColor(Library.Scheme.OutlineColor),
            }):Play()
        end)
        SidebarGrabber.MouseLeave:Connect(function()
            if Dragging then
                return
            end
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.OutlineColor,
            }):Play()
        end)

        SidebarGrabber.InputBegan:Connect(function(Input: InputObject)
            if not IsClickInput(Input) then
                return
            end

            Library.CantDragForced = true

            StartPos = Input.Position
            StartWidth = Window:GetSidebarWidth()
            Dragging = true

            Changed = Input.Changed:Connect(function()
                if Input.UserInputState ~= Enum.UserInputState.End then
                    return
                end

                Library.CantDragForced = false
                TweenService:Create(DividerLine, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme.OutlineColor,
                }):Play()

                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end
            end)
        end)

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
            if not Library.Toggled or not (ScreenGui and ScreenGui.Parent) then
                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end

                return
            end

            if Dragging and IsHoverInput(Input) then
                local Delta = Input.Position - StartPos
                local Width = StartWidth + Delta.X

                if WindowInfo.DisableCompactingSnap then
                    Window:SetSidebarWidth(Width)
                    return
                end

                if Width > Threshold then
                    Window:SetSidebarWidth(math.max(Width, WindowInfo.MinSidebarWidth))
                else
                    Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
                end
            end
        end))
    end
    if WindowInfo.SideBarText == false or (WindowInfo.EnableCompacting and WindowInfo.SidebarCompacted) then
        Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
    else
        Window:SetSidebarWidth(InitialLeftWidth)
    end
    local function DoesContainerMatch(Container, SearchQuery)
        local q = SearchQuery:lower()
        if Container.Name and Container.Name:lower():find(q, 1, true) then
            return true
        end
        if Container.Elements then
            for _, ElementInfo in ipairs(Container.Elements) do
                if ElementInfo.Type == "Dropdown" then
                    if ElementInfo.Text and ElementInfo.Text:lower():find(q, 1, true) then
                        return true
                    end
                    if ElementInfo.Values then
                        for _, Val in ipairs(ElementInfo.Values) do
                            if tostring(Val):lower():find(q, 1, true) then
                                return true
                            end
                        end
                    end
                end
            end
            if Container.DependencyBoxes then
                local function checkDepbox(Box)
                    if Box.Elements then
                        for _, ElementInfo in ipairs(Box.Elements) do
                            if ElementInfo.Type == "Dropdown" then
                                if ElementInfo.Text and ElementInfo.Text:lower():find(q, 1, true) then
                                    return true
                                end
                                if ElementInfo.Values then
                                    for _, Val in ipairs(ElementInfo.Values) do
                                        if tostring(Val):lower():find(q, 1, true) then
                                            return true
                                        end
                                    end
                                end
                            end
                        end
                    end
                    if Box.DependencyBoxes then
                        for _, SubBox in ipairs(Box.DependencyBoxes) do
                            if checkDepbox(SubBox) then
                                return true
                            end
                        end
                    end
                    return false
                end
                for _, Box in ipairs(Container.DependencyBoxes) do
                    if checkDepbox(Box) then
                        return true
                    end
                end
            end
        end
        if Container.Tabs then
            for SubTabName, SubTab in pairs(Container.Tabs) do
                if tostring(SubTabName):lower():find(q, 1, true) then
                    return true
                end
                if SubTab.Elements then
                    for _, ElementInfo in ipairs(SubTab.Elements) do
                        if ElementInfo.Type == "Dropdown" then
                            if ElementInfo.Text and ElementInfo.Text:lower():find(q, 1, true) then
                                return true
                            end
                            if ElementInfo.Values then
                                for _, Val in ipairs(ElementInfo.Values) do
                                    if tostring(Val):lower():find(q, 1, true) then
                                        return true
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        return false
    end

    local function FilterElementsForSearch(Container, query, forceShowAllDropdowns)
        Container.BoxHolder.Visible = true
        if Container.Elements then
            for _, ElementInfo in ipairs(Container.Elements) do
                ElementInfo.Holder.Visible = typeof(ElementInfo.Visible) == "boolean" and ElementInfo.Visible or true
            end
        end
        if Container.Tabs then
            for _, SubTab in pairs(Container.Tabs) do
                if SubTab.Elements then
                    for _, ElementInfo in ipairs(SubTab.Elements) do
                        ElementInfo.Holder.Visible = typeof(ElementInfo.Visible) == "boolean" and ElementInfo.Visible or true
                    end
                end
            end
        end
    end

    local function RestoreContainerElements(Container)
        Container.BoxHolder.Visible = true
        if Container.Elements then
            for _, ElementInfo in ipairs(Container.Elements) do
                ElementInfo.Holder.Visible = typeof(ElementInfo.Visible) == "boolean" and ElementInfo.Visible or true
            end
        end
        if Container.Tabs then
            for _, SubTab in pairs(Container.Tabs) do
                if SubTab.Elements then
                    for _, ElementInfo in ipairs(SubTab.Elements) do
                        ElementInfo.Holder.Visible = typeof(ElementInfo.Visible) == "boolean" and ElementInfo.Visible or true
                    end
                end
            end
        end
    end

    local function RunSearch(SearchText)
        local query = SearchText
        local queryActive = query:gsub("%s+", "") ~= ""
        for _, item in ipairs(Library.ReparentedContainers or {}) do
            item.Container.Parent = item.OriginalParent
            item.Container.LayoutOrder = item.OriginalLayoutOrder
            RestoreContainerElements(item.ContainerObject)
        end
        Library.ReparentedContainers = {}
        if not queryActive then
            Library.Searching = false
            if SearchResultsTab then
                SearchResultsTab:SetVisible(false)
            end
            if Library.PreSearchTab then
                local pre = Library.PreSearchTab
                Library.PreSearchTab = nil
                pre:Show()
            else
                local fallbackTab = nil
                for _, Tab in ipairs(Window.TabsList) do
                    if not Tab.IsSearchResultsTab and not Tab.IsKeyTab then
                        fallbackTab = Tab
                        break
                    end
                end
                if fallbackTab then
                    fallbackTab:Show()
                end
            end
            return
        end
        if not Library.Searching then
            if Library.ActiveTab and not Library.ActiveTab.IsSearchResultsTab then
                Library.PreSearchTab = Library.ActiveTab
            end
        end
        Library.Searching = true
        local currentLayout = 1
        for _, Tab in ipairs(Window.TabsList) do
            if not Tab.IsSearchResultsTab and not Tab.IsKeyTab then
                local tabMatches = Tab.Name:lower():find(query:lower(), 1, true)
                for _, Groupbox in pairs(Tab.Groupboxes or {}) do
                    local match = tabMatches or DoesContainerMatch(Groupbox, query)
                    if match then
                        if not Groupbox.OriginalParent then
                            Groupbox.OriginalParent = Groupbox.BoxHolder.Parent
                            Groupbox.OriginalLayoutOrder = Groupbox.BoxHolder.LayoutOrder
                        end
                        Groupbox.BoxHolder.Parent = SearchResultsTab:GetSideContainer(3)
                        Groupbox.BoxHolder.LayoutOrder = currentLayout
                        currentLayout = currentLayout + 1
                        FilterElementsForSearch(Groupbox, query, tabMatches)
                        table.insert(Library.ReparentedContainers, { Container = Groupbox.BoxHolder, ContainerObject = Groupbox, OriginalParent = Groupbox.OriginalParent, OriginalLayoutOrder = Groupbox.OriginalLayoutOrder })
                    end
                end
                for _, Tabbox in pairs(Tab.Tabboxes or {}) do
                    local match = tabMatches or DoesContainerMatch(Tabbox, query)
                    if match then
                        if not Tabbox.OriginalParent then
                            Tabbox.OriginalParent = Tabbox.BoxHolder.Parent
                            Tabbox.OriginalLayoutOrder = Tabbox.BoxHolder.LayoutOrder
                        end
                        Tabbox.BoxHolder.Parent = SearchResultsTab:GetSideContainer(3)
                        Tabbox.BoxHolder.LayoutOrder = currentLayout
                        currentLayout = currentLayout + 1
                        FilterElementsForSearch(Tabbox, query, tabMatches)
                        table.insert(Library.ReparentedContainers, { Container = Tabbox.BoxHolder, ContainerObject = Tabbox, OriginalParent = Tabbox.OriginalParent, OriginalLayoutOrder = Tabbox.OriginalLayoutOrder })
                    end
                end
            end
        end
        if SearchResultsTab then
            SearchResultsTab:SetVisible(true)
            SearchResultsTab:Show()
        end
    end

    local ShowFAB = Library.IsMobile or WindowInfo.ShowMobileButtons
    if WindowInfo.AutoShow and not Library.ActiveLoading and not ShowFAB then
        task.spawn(Library.Toggle)
    end

    local ShowFABBlock = ShowFAB
    if ShowFABBlock then
        local UpdateMenu
        local BuildMenuButtons
        local justOpenedSearch = false
        local FABIcon
        local UpdateFABIconFlip
        
        local function MakeFABDraggable(UI, DragFrame)
            local Dragging = false
            local StartPos
            local ButtonPos
            local Dragged = false
            
            DragFrame.InputBegan:Connect(function(Input)
                if not IsClickInput(Input) then return end
                if Library.CantDragForced then return end
                
                StartPos = Input.Position
                ButtonPos = UI.Position
                Dragging = true
                Dragged = false
                
                local Changed
                Changed = Input.Changed:Connect(function()
                    if Input.UserInputState ~= Enum.UserInputState.End then return end
                    
                    Dragging = false
                    if Changed then
                        Changed:Disconnect()
                        Changed = nil
                    end
                    
                    local ViewportSize = workspace.CurrentCamera.ViewportSize
                    local ButtonAbsolutePos = UI.AbsolutePosition
                    local ButtonCenterX = ButtonAbsolutePos.X + UI.AbsoluteSize.X / 2
                    
                    local clampedY = math.clamp(UI.AbsolutePosition.Y + UI.AbsoluteSize.Y / 2, 32, ViewportSize.Y - 32)
                    local TargetX, AnchorX
                    local IsLeftHalf = ButtonCenterX < ViewportSize.X / 2
                    if IsLeftHalf then
                        TargetX = UDim2.new(0, 16, 0, clampedY)
                        AnchorX = Vector2.new(0, 0.5)
                    else
                        TargetX = UDim2.new(1, -16, 0, clampedY)
                        AnchorX = Vector2.new(1, 0.5)
                    end
                    
                    if UpdateFABIconFlip then
                        UpdateFABIconFlip(IsLeftHalf)
                    end
                    
                    UI.AnchorPoint = AnchorX
                    TweenService:Create(UI, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                        Position = TargetX
                    }):Play()
                end)
            end)
            
            Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input)
                if Dragging and IsHoverInput(Input) then
                    local Delta = Input.Position - StartPos
                    if Delta.Magnitude > 5 then
                        if not Dragged and UpdateMenu then
                            UpdateMenu(false)
                        end
                        Dragged = true
                    end
                    if Dragged then
                        UI.Position = UDim2.new(
                            ButtonPos.X.Scale, ButtonPos.X.Offset + Delta.X,
                            ButtonPos.Y.Scale, ButtonPos.Y.Offset + Delta.Y
                        )
                    end
                end
            end))
            
            return function()
                return Dragged
            end
        end

        local IsLeft = WindowInfo.MobileButtonsSide:lower() == "left"
        
        local FABContainer = New("Frame", {
            BackgroundTransparency = 1,
            ClipsDescendants = false,
            Size = UDim2.fromOffset(48, 48),
            Visible = not Library.ActiveLoading,
            ZIndex = 100,
            Parent = ScreenGui,
        })
        
        FABContainer.Position = IsLeft and UDim2.new(0, 20, 0.5, -24) or UDim2.new(1, -20, 0.5, -24)
        FABContainer.AnchorPoint = IsLeft and Vector2.new(0, 0.5) or Vector2.new(1, 0.5)
        Library.FABContainer = FABContainer

        local SearchContainer = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = UDim2.fromOffset(180, 36),
            Visible = false,
            ZIndex = 105,
            Parent = ScreenGui,
        })
        local SearchOutline = New("UIStroke", {
            Color = Library.Scheme.AccentColor,
            Thickness = 1,
            ZIndex = 2,
            Parent = SearchContainer,
        })
        Library:AddToRegistry(SearchOutline, {
            Color = "AccentColor",
        })
        table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, 8), Parent = SearchContainer }))

        local SearchInput = New("TextBox", {
            BackgroundTransparency = 1,
            ClearTextOnFocus = false,
            PlaceholderText = "Search...",
            PlaceholderColor3 = Color3.fromRGB(150, 150, 150),
            TextColor3 = "FontColor",
            TextSize = 14,
            Font = "Code",
            Position = UDim2.new(0, 10, 0, 0),
            Size = UDim2.new(1, -38, 1, 0),
            Text = "",
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = SearchContainer,
        })
        Library:AddToRegistry(SearchInput, {
            TextColor3 = "FontColor",
        })

        local SearchClear = New("TextButton", {
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -28, 0.5, -8),
            Size = UDim2.fromOffset(16, 16),
            Text = "×",
            TextSize = 18,
            TextColor3 = "FontColor",
            TextTransparency = 0.5,
            Visible = false,
            ZIndex = 106,
            Parent = SearchContainer,
        })
        Library:AddToRegistry(SearchClear, {
            TextColor3 = "FontColor",
        })

        SearchClear.MouseEnter:Connect(function()
            TweenService:Create(SearchClear, Library.TweenInfo, { TextTransparency = 0.25 }):Play()
        end)
        SearchClear.MouseLeave:Connect(function()
            TweenService:Create(SearchClear, Library.TweenInfo, { TextTransparency = 0.5 }):Play()
        end)
        SearchClear.MouseButton1Click:Connect(function()
            SearchInput.Text = ""
            task.defer(function()
                SearchInput:CaptureFocus()
            end)
        end)

        SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
            Library.GlobalSearch = true
            SearchClear.Visible = SearchInput.Text ~= ""
            if RunSearch then
                RunSearch(SearchInput.Text)
            end
            if MenuExpanded then
                if BuildMenuButtons then
                    BuildMenuButtons()
                end
                if UpdateMenu then
                    UpdateMenu(MenuExpanded, true)
                end
            end
        end)

        
        local FABButton = New("TextButton", {
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 0.35,
            Size = UDim2.fromOffset(48, 48), 
            Position = UDim2.new(0.5, 0, 0.5, 0), 
            AnchorPoint = Vector2.new(0.5, 0.5),
            Text = "",
            ZIndex = 102,
            Parent = FABContainer,
        })
        Library.FABButton = FABButton
        table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = FABButton }))
        local OutStroke, ShadStroke = Library:AddOutline(FABButton)
        ShadStroke.Enabled = false
        New("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 38, 42)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 20))
            }),
            Rotation = 45,
            Parent = FABButton
        })
        local Accent = Library.Scheme.AccentColor
        New("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Accent),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 40, 45))
            }),
            Rotation = -45,
            Parent = OutStroke
        })
        
        UpdateFABIconFlip = function(IsLeftHalf)
            if not FABIcon then return end
            local dim = WindowInfo.PopCatDimensions
            if IsLeftHalf then
                FABIcon.ImageRectOffset = Vector2.new(dim.X, 0)
                FABIcon.ImageRectSize = Vector2.new(-dim.X, dim.Y)
            else
                FABIcon.ImageRectOffset = Vector2.new(0, 0)
                FABIcon.ImageRectSize = Vector2.new(dim.X, dim.Y)
            end
        end

        FABIcon = New("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(34, 34),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Image = CustomImageManager.GetAsset("PopCatSmirkClosed"),
            ImageColor3 = Color3.fromRGB(255, 255, 255),
            ZIndex = 103,
            Parent = FABButton,
        })
        UpdateFABIconFlip(IsLeft)
        
        local IsDragged = MakeFABDraggable(FABContainer, FABButton)
        
        local MenuExpanded = false
        local MenuButtons = {}
        local isHoveringMenu = false
        
        local fadeSeq = 0
        local isFaded = false
        local FADE_IDLE_TIME = 5  
        local FADE_OPACITY = 0.6   
        
        local function FadeOut()
            if isFaded then return end
            if MenuExpanded then return end
            if SearchContainer and SearchContainer.Visible then return end
            isFaded = true
            FABIcon.Image = CustomImageManager.GetAsset("PopCatIdleClosed")
            TweenService:Create(FABButton, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundTransparency = 0.75
            }):Play()
            TweenService:Create(FABIcon, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                ImageTransparency = FADE_OPACITY
            }):Play()
            for _, Stroke in FABButton:GetChildren() do
                if Stroke:IsA("UIStroke") then
                    TweenService:Create(Stroke, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Transparency = 1
                    }):Play()
                end
            end
        end
        
        local function FadeIn()
            if not isFaded then return end
            isFaded = false
            FABIcon.Image = CustomImageManager.GetAsset(isHoveringMenu and "PopCatOpen" or "PopCatSmirkClosed")
            TweenService:Create(FABButton, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundTransparency = 0.35
            }):Play()
            TweenService:Create(FABIcon, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                ImageTransparency = 0
            }):Play()
            for _, Stroke in FABButton:GetChildren() do
                if Stroke:IsA("UIStroke") then
                    TweenService:Create(Stroke, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Transparency = 0
                    }):Play()
                end
            end
        end
        
        local function ResetFadeTimer()
            FadeIn()
            fadeSeq = fadeSeq + 1
            local mySeq = fadeSeq
            task.delay(FADE_IDLE_TIME, function()
                if fadeSeq == mySeq then
                    FadeOut()
                end
            end)
        end
        
        ResetFadeTimer()
        
        FABButton.MouseEnter:Connect(function()
            isHoveringMenu = true
            FABIcon.Image = CustomImageManager.GetAsset("PopCatOpen")
            ResetFadeTimer()
            TweenService:Create(FABButton, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(54, 54)
            }):Play()
            TweenService:Create(FABIcon, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(40, 40)
            }):Play()
        end)
        
        FABButton.MouseLeave:Connect(function()
            isHoveringMenu = false
            FABIcon.Image = CustomImageManager.GetAsset("PopCatSmirkClosed")
            TweenService:Create(FABButton, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(48, 48)
            }):Play()
            TweenService:Create(FABIcon, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(34, 34)
            }):Play()
        end)
        
        UpdateMenu = function(Expand, Force)
            if MenuExpanded == Expand and not Force then return end
            MenuExpanded = Expand
            
            if Expand then
                if BuildMenuButtons then
                    BuildMenuButtons()
                end
                ResetFadeTimer()
            end
            
            local ViewportSize = workspace.CurrentCamera.ViewportSize
            local IsLeftHalf = FABContainer.AbsolutePosition.X < ViewportSize.X / 2
            local TotalButtons = #MenuButtons
            local R = 75 + math.max(0, (TotalButtons - 5) * 8)
            
            for idx, item in ipairs(MenuButtons) do
                local Btn = item.Button
                local Stroke = item.Stroke
                local IconLabel = item.IconLabel
                local action = item.Action
                
                if Expand then
                    Btn.Visible = true
                    
                    local spacing = 35
                    if TotalButtons > 1 then
                        spacing = math.min(35, 140 / (TotalButtons - 1))
                    end
                    local angle
                    if IsLeftHalf then
                        angle = math.rad((idx - (TotalButtons + 1) / 2) * spacing)
                    else
                        angle = math.rad(180 - (idx - (TotalButtons + 1) / 2) * spacing)
                    end
                    
                    local targetX = R * math.cos(angle)
                    local targetY = R * math.sin(angle)
                    
                    local targetStrokeColor = Library.Scheme.OutlineColor
                    local targetIconColor = Library.Scheme.FontColor
                    local targetTransparency = 0.15
                    
                    if action.Name == "Lock Drag" and Library.CantDragForced then
                        targetStrokeColor = Library.Scheme.AccentColor
                        targetIconColor = Library.Scheme.AccentColor
                        targetTransparency = 0
                    end
                    
                    TweenService:Create(Btn, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                        Size = UDim2.fromOffset(36, 36),
                        Position = UDim2.new(0.5, targetX, 0.5, targetY),
                        BackgroundTransparency = 0.2,
                    }):Play()
                    TweenService:Create(Stroke, Library.TweenInfo, {
                        Color = targetStrokeColor,
                        Transparency = 0
                    }):Play()
                    TweenService:Create(IconLabel, Library.TweenInfo, {
                        Size = UDim2.fromOffset(20, 20),
                        ImageColor3 = targetIconColor,
                        ImageTransparency = targetTransparency
                    }):Play()
                else
                    local tween = TweenService:Create(Btn, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.fromOffset(0, 0),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        BackgroundTransparency = 1,
                    })
                    tween:Play()
                    TweenService:Create(Stroke, Library.TweenInfo, {
                        Transparency = 1
                    }):Play()
                    TweenService:Create(IconLabel, Library.TweenInfo, {
                        Size = UDim2.fromOffset(18, 18),
                        ImageTransparency = 1
                    }):Play()
                    
                    task.delay(0.2, function()
                        if not MenuExpanded then
                            Btn.Visible = false
                        end
                    end)
                end
            end
        end
        
        BuildMenuButtons = function()
            for _, item in ipairs(MenuButtons) do
                item.Button:Destroy()
            end
            table.clear(MenuButtons)
            
            local Actions = {}

            local InfoTabObject
            local SettingsTabObject
            for _, Tab in ipairs(Window.TabsList) do
                if Tab.Name == "Info" then
                    InfoTabObject = Tab
                elseif Tab.Name == "Settings" then
                    SettingsTabObject = Tab
                end
            end

            if not (Library.ActiveTab and Library.ActiveTab.IsKeyTab) then
                table.insert(Actions, {
                    Name = "Search UI",
                    Icon = "search",
                    Func = function()
                        local ViewportSize = workspace.CurrentCamera.ViewportSize
                        local IsLeftHalf = FABContainer.AbsolutePosition.X < ViewportSize.X / 2
                        if IsLeftHalf then
                            SearchContainer.Position = UDim2.new(0, FABContainer.AbsolutePosition.X + 60, 0, FABContainer.AbsolutePosition.Y + 6)
                        else
                            SearchContainer.Position = UDim2.new(0, FABContainer.AbsolutePosition.X - 192, 0, FABContainer.AbsolutePosition.Y + 6)
                        end
                        SearchContainer.Visible = not SearchContainer.Visible
                        if SearchContainer.Visible then
                            justOpenedSearch = true
                            task.defer(function()
                                justOpenedSearch = false
                            end)
                            Library:Toggle(true)
                            task.defer(function()
                                SearchInput:CaptureFocus()
                            end)
                            if SearchInput.Text ~= "" and RunSearch then
                                RunSearch(SearchInput.Text)
                            end
                        else
                            if SearchInput.Text ~= "" then
                                SearchInput.Text = ""
                            end
                            ResetFadeTimer()
                        end
                        UpdateMenu(false)
                    end
                })
            end

            if InfoTabObject then
                table.insert(Actions, {
                    Name = InfoTabObject.Name,
                    Icon = InfoTabObject.IconName,
                    Func = function()
                        InfoTabObject:Show()
                        Library:Toggle(true)
                        UpdateMenu(false)
                    end
                })
            end

            table.insert(Actions, {
                Name = "Toggle UI",
                Icon = "eye",
                Func = function()
                    Library:Toggle()
                    UpdateMenu(false)
                end
            })

            if SettingsTabObject then
                table.insert(Actions, {
                    Name = SettingsTabObject.Name,
                    Icon = SettingsTabObject.IconName,
                    Func = function()
                        SettingsTabObject:Show()
                        Library:Toggle(true)
                        UpdateMenu(false)
                    end
                })
            end

            table.insert(Actions, {
                Name = "Lock Drag",
                Icon = "lock",
                Func = function(self)
                    Library.CantDragForced = not Library.CantDragForced
                    local LockIcon = Library:GetCustomIcon("lock")
                    if LockIcon then
                        self.Button.IconLabel.Image = LockIcon.Url
                        self.Button.IconLabel.ImageRectOffset = LockIcon.ImageRectOffset
                        self.Button.IconLabel.ImageRectSize = LockIcon.ImageRectSize
                    end
                    if Library.CantDragForced then
                        TweenService:Create(self.Button.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
                            Color = Library.Scheme.AccentColor,
                            Thickness = 2,
                        }):Play()
                        TweenService:Create(self.Button.IconLabel, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
                            ImageColor3 = Library.Scheme.AccentColor,
                            ImageTransparency = 0,
                        }):Play()
                    else
                        TweenService:Create(self.Button.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
                            Color = Library.Scheme.OutlineColor,
                            Thickness = 1,
                        }):Play()
                        TweenService:Create(self.Button.IconLabel, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
                            ImageColor3 = Library.Scheme.FontColor,
                            ImageTransparency = 0.15,
                        }):Play()
                    end
                end
            })
            
            for _, action in ipairs(Actions) do
                local Btn = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    Size = UDim2.fromOffset(0, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = "",
                    Visible = false,
                    ZIndex = 101,
                    Parent = FABContainer,
                })
                table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = Btn }))
                local Stroke = New("UIStroke", { Color = "OutlineColor", Transparency = 1, Parent = Btn })
                
                local IconData
                if typeof(action.Icon) == "table" then
                    IconData = action.Icon
                else
                    IconData = Library:GetCustomIcon(action.Icon)
                end
                
                local IconLabel = New("ImageLabel", {
                    Name = "IconLabel",
                    BackgroundTransparency = 1,
                    Size = UDim2.fromOffset(18, 18),
                    Position = UDim2.fromScale(0.5, 0.5),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Image = IconData and IconData.Url or "",
                    ImageRectOffset = IconData and IconData.ImageRectOffset or Vector2.zero,
                    ImageRectSize = IconData and IconData.ImageRectSize or Vector2.zero,
                    ImageColor3 = "FontColor",
                    ImageTransparency = 1,
                    ZIndex = 102,
                    Parent = Btn,
                })
                
                local item = {
                    Button = Btn,
                    Action = action,
                    Stroke = Stroke,
                    IconLabel = IconLabel
                }
                Btn.MouseButton1Click:Connect(function()
                    TweenService:Create(Btn, TweenInfo.new(0.08, Enum.EasingStyle.Quad), {
                        BackgroundTransparency = 0,
                    }):Play()
                    task.delay(0.12, function()
                        if MenuExpanded then
                            TweenService:Create(Btn, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
                                BackgroundTransparency = 0.2,
                            }):Play()
                        end
                    end)
                    action.Func(item)
                end)
                
                Btn.MouseEnter:Connect(function()
                    isHoveringMenu = true
                    if MenuExpanded then
                        TweenService:Create(Btn, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                            Size = UDim2.fromOffset(42, 42)
                        }):Play()
                        TweenService:Create(IconLabel, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                            Size = UDim2.fromOffset(20, 20),
                            ImageTransparency = 0
                        }):Play()
                    end
                end)
                
                Btn.MouseLeave:Connect(function()
                    isHoveringMenu = false
                    if MenuExpanded then
                        TweenService:Create(Btn, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Size = UDim2.fromOffset(36, 36)
                        }):Play()
                        local targetIconColor = Library.Scheme.FontColor
                        local targetStrokeColor = Library.Scheme.OutlineColor
                        local targetIconTransparency = 0.3
                        if action.Name == "Lock Drag" and Library.CantDragForced then
                            targetIconColor = Library.Scheme.AccentColor
                            targetStrokeColor = Library.Scheme.AccentColor
                            targetIconTransparency = 0
                        end
                        TweenService:Create(IconLabel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Size = UDim2.fromOffset(18, 18),
                            ImageColor3 = targetIconColor,
                            ImageTransparency = targetIconTransparency
                        }):Play()
                        TweenService:Create(Stroke, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Color = targetStrokeColor
                        }):Play()
                    end
                end)
                
                table.insert(MenuButtons, item)
            end
        end
        
        task.defer(BuildMenuButtons)
        
        local clickCount = 0
        local clickSequenceNum = 0
        local fabClicked = false
        FABButton.MouseButton1Click:Connect(function()
            if IsDragged() then return end
            
            local currentSize = FABButton.Size
            local currentIconSize = FABIcon.Size
            
            FABIcon.Image = CustomImageManager.GetAsset("PopCatOpen")
            
            TweenService:Create(FABButton, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(currentSize.X.Offset * 0.75, currentSize.Y.Offset * 1.15)
            }):Play()
            
            TweenService:Create(FABIcon, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(currentIconSize.X.Offset * 0.75, currentIconSize.Y.Offset * 1.15)
            }):Play()
            
            task.delay(0.08, function()
                local restoreSize = isHoveringMenu and UDim2.fromOffset(54, 54) or UDim2.fromOffset(48, 48)
                local restoreIconSize = isHoveringMenu and UDim2.fromOffset(40, 40) or UDim2.fromOffset(34, 34)
                
                TweenService:Create(FABButton, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Size = restoreSize
                }):Play()
                
                TweenService:Create(FABIcon, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Size = restoreIconSize
                }):Play()
                
                task.delay(0.12, function()
                    if not isHoveringMenu then
                        FABIcon.Image = CustomImageManager.GetAsset("PopCatSmirkClosed")
                    end
                end)
            end)
            
            fabClicked = true
            task.delay(0.3, function() fabClicked = false end)
            
            ResetFadeTimer()
            
            if Library.DisableFloatingMenu then
                Library:Toggle()
                return
            end
            
            clickCount = clickCount + 1
            local currentSeq = clickSequenceNum + 1
            clickSequenceNum = currentSeq
            
            task.delay(0.25, function()
                if clickSequenceNum == currentSeq then
                    if clickCount == 1 then
                        UpdateMenu(not MenuExpanded)
                    elseif clickCount >= 2 then
                        Library:Toggle()
                    end
                    clickCount = 0
                end
            end)
        end)

        Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if MenuExpanded then
                    task.defer(function()
                        if not MenuExpanded then return end
                        if isHoveringMenu then return end
                        if fabClicked then return end
                        
                        local clickedInside = false
                        for _, item in ipairs(MenuButtons) do
                            if item.Button.Visible and Library:MouseIsOverFrame(item.Button, Input.Position) then
                                clickedInside = true
                                break
                            end
                        end
                        if not clickedInside then
                            UpdateMenu(false)
                        end
                    end)
                end
                if SearchContainer.Visible then
                    task.defer(function()
                        if not SearchContainer.Visible then return end
                        if justOpenedSearch then return end
                        
                        local clickedInside = Library:MouseIsOverFrame(SearchContainer, Input.Position)
                        if not clickedInside and SearchInput.Text:gsub("%s+", "") == "" then
                            SearchContainer.Visible = false
                            ResetFadeTimer()
                        end
                    end)
                end
            end
        end))
    end

    Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
        if Library.Unloaded then
            return
        end

        if UserInputService:GetFocusedTextBox() then
            return
        end

        if
            (
                typeof(Library.ToggleKeybind) == "table"
                and Library.ToggleKeybind.Type == "KeyPicker"
                and Input.KeyCode.Name == Library.ToggleKeybind.Value
            ) or Input.KeyCode == Library.ToggleKeybind
        then
            Library.Toggle()
        end
    end))

    Library:GiveSignal(UserInputService.WindowFocused:Connect(function()
        Library.IsRobloxFocused = true
    end))
    Library:GiveSignal(UserInputService.WindowFocusReleased:Connect(function()
        Library.IsRobloxFocused = false
    end))

    SearchResultsTab = Window:AddTab({ Name = "Search Results", Icon = "search", Side = "Sidebar", Visible = false, ShowOnFloating = false })
    SearchResultsTab.IsSearchResultsTab = true
    if SearchResultsTab.Button then
        SearchResultsTab.Button.Visible = false
        SearchResultsTab.Button.Size = UDim2.new(0, 0, 0, 0)
    end

    if WindowInfo.FloatingButton or WindowInfo.ShowFloatingButton then
        local EXPANDED_W = 110
        local COMPACT_W = 34
        local FAB_H = 34
        local EDGE_MARGIN = 12
        local IDLE_DELAY = 2.2

        local fabBtn = Instance.new("TextButton")
        fabBtn.Name = "FloatingSquircle"
        fabBtn.Size = UDim2.fromOffset(EXPANDED_W, FAB_H)
        fabBtn.AnchorPoint = Vector2.new(0.5, 0.5)
        fabBtn.Position = UDim2.new(0, EDGE_MARGIN + EXPANDED_W * 0.5, 0.5, 0)
        fabBtn.BackgroundColor3 = Color3.new(1, 1, 1)
        fabBtn.BackgroundTransparency = 0.02
        fabBtn.ClipsDescendants = true
        fabBtn.Text = ""
        fabBtn.AutoButtonColor = false
        fabBtn.Active = true
        fabBtn.ZIndex = 200
        fabBtn.Parent = ScreenGui

        local fabCorner = Instance.new("UICorner")
        fabCorner.CornerRadius = UDim.new(1, 0)
        fabCorner.Parent = fabBtn

        local fabGrad = Instance.new("UIGradient")
        fabGrad.Rotation = 90
        fabGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 28, 35)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 14, 19)),
        })
        fabGrad.Parent = fabBtn

        local fabStroke = Instance.new("UIStroke")
        fabStroke.Color = Color3.new(1, 1, 1)
        fabStroke.Thickness = 1
        fabStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        fabStroke.Parent = fabBtn

        local strokeGrad = Instance.new("UIGradient")
        strokeGrad.Rotation = 90
        strokeGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(92, 92, 110)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 34, 42)),
        })
        strokeGrad.Parent = fabStroke

        local fabBrandId = (typeof(WindowInfo.FloatingIcon) == "string" and WindowInfo.FloatingIcon ~= "") and WindowInfo.FloatingIcon
            or ((typeof(WindowInfo.Icon) == "string" and WindowInfo.Icon ~= "") and WindowInfo.Icon or "rbxassetid://104430511950805")
        local fabIcon = Instance.new("ImageLabel")
        fabIcon.Name = "Icon"
        fabIcon.AnchorPoint = Vector2.new(0, 0.5)
        fabIcon.Position = UDim2.new(0, 7, 0.5, 0)
        fabIcon.Size = UDim2.fromOffset(20, 20)
        fabIcon.BackgroundTransparency = 1
        fabIcon.Image = fabBrandId
        fabIcon.ImageRectOffset = Vector2.zero
        fabIcon.ImageRectSize = Vector2.zero
        fabIcon.ImageColor3 = Color3.new(1, 1, 1)
        fabIcon.ScaleType = Enum.ScaleType.Fit
        fabIcon.ZIndex = 202
        fabIcon.Parent = fabBtn

        local fabTitle = Instance.new("TextLabel")
        fabTitle.Name = "Title"
        fabTitle.BackgroundTransparency = 1
        fabTitle.Position = UDim2.fromOffset(33, 0)
        fabTitle.Size = UDim2.fromOffset(56, FAB_H)
        fabTitle.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)
        fabTitle.Text = tostring(WindowInfo.Title or "Pop-cat")
        fabTitle.TextColor3 = Color3.fromRGB(242, 242, 248)
        fabTitle.TextSize = 12
        fabTitle.TextXAlignment = Enum.TextXAlignment.Left
        fabTitle.TextTruncate = Enum.TextTruncate.AtEnd
        fabTitle.ZIndex = 202
        fabTitle.Parent = fabBtn

        local statusDot = Instance.new("Frame")
        statusDot.Name = "StatusDot"
        statusDot.AnchorPoint = Vector2.new(0.5, 0.5)
        statusDot.Position = UDim2.new(1, -13, 0.5, 0)
        statusDot.Size = UDim2.fromOffset(6, 6)
        statusDot.BackgroundColor3 = Color3.fromRGB(110, 215, 160)
        statusDot.ZIndex = 203
        statusDot.Parent = fabBtn

        local dotCorner = Instance.new("UICorner")
        dotCorner.CornerRadius = UDim.new(1, 0)
        dotCorner.Parent = statusDot

        local isHovered = false
        local isDragging = false
        local dragged = false
        local isIdle = false
        local snappedLeft = true
        local idleToken = 0
        local dragStartPos = Vector2.zero
        local btnStartPos = fabBtn.Position

        local morphTweenInfo = TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

        local function getEdgeCenterX(width)
            local cam = workspace.CurrentCamera
            local vpX = (cam and cam.ViewportSize.X > 0) and cam.ViewportSize.X or 1280
            if snappedLeft then
                return EDGE_MARGIN + width * 0.5
            else
                return vpX - EDGE_MARGIN - width * 0.5
            end
        end

        local function applyFabState(targetIdle, instant)
            isIdle = targetIdle
            local isOpen = MainFrame.Visible
            local targetW = isIdle and COMPACT_W or EXPANDED_W
            local curYScale = fabBtn.Position.Y.Scale
            local curYOffset = fabBtn.Position.Y.Offset
            local targetPos = isDragging and fabBtn.Position or UDim2.new(0, getEdgeCenterX(targetW), curYScale, curYOffset)

            local topRim = (isHovered or not isOpen) and Color3.fromRGB(142, 142, 162) or Color3.fromRGB(92, 92, 110)
            local botRim = (isHovered or not isOpen) and Color3.fromRGB(54, 54, 66) or Color3.fromRGB(34, 34, 42)
            strokeGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, topRim),
                ColorSequenceKeypoint.new(1, botRim),
            })
            fabGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, isHovered and Color3.fromRGB(36, 36, 45) or Color3.fromRGB(28, 28, 35)),
                ColorSequenceKeypoint.new(1, isHovered and Color3.fromRGB(19, 19, 25) or Color3.fromRGB(14, 14, 19)),
            })
            statusDot.BackgroundColor3 = isOpen and Color3.fromRGB(110, 215, 160) or Color3.fromRGB(228, 228, 238)

            local btnTrans = isIdle and 0.56 or 0.02
            local strokeTrans = isIdle and 0.62 or 0
            local iconTrans = isIdle and 0.42 or 0
            local titleTrans = isIdle and 1 or 0
            local dotPos = isIdle and UDim2.new(1, -7, 1, -7) or UDim2.new(1, -13, 0.5, 0)
            local dotSize = isIdle and UDim2.fromOffset(5, 5) or UDim2.fromOffset(6, 6)
            local dotTrans = isIdle and 0.42 or 0

            if instant then
                fabBtn.Size = UDim2.fromOffset(targetW, FAB_H)
                fabBtn.Position = targetPos
                fabBtn.BackgroundTransparency = btnTrans
                fabStroke.Transparency = strokeTrans
                fabIcon.ImageTransparency = iconTrans
                fabTitle.TextTransparency = titleTrans
                statusDot.Position = dotPos
                statusDot.Size = dotSize
                statusDot.BackgroundTransparency = dotTrans
            else
                TweenService:Create(fabBtn, morphTweenInfo, {
                    Size = UDim2.fromOffset(targetW, FAB_H),
                    Position = targetPos,
                    BackgroundTransparency = btnTrans,
                }):Play()
                TweenService:Create(fabStroke, morphTweenInfo, { Transparency = strokeTrans }):Play()
                TweenService:Create(fabIcon, morphTweenInfo, { ImageTransparency = iconTrans }):Play()
                TweenService:Create(fabTitle, TweenInfo.new(isIdle and 0.14 or 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = titleTrans }):Play()
                TweenService:Create(statusDot, morphTweenInfo, {
                    Position = dotPos,
                    Size = dotSize,
                    BackgroundTransparency = dotTrans,
                }):Play()
            end
        end

        local function scheduleFabIdle()
            idleToken += 1
            local myToken = idleToken
            task.delay(IDLE_DELAY, function()
                if myToken == idleToken and not isHovered and not isDragging and fabBtn.Parent then
                    applyFabState(true, false)
                end
            end)
        end

        local function wakeFab()
            idleToken += 1
            applyFabState(false, false)
            if not isHovered and not isDragging then
                scheduleFabIdle()
            end
        end

        fabBtn.MouseEnter:Connect(function()
            isHovered = true
            idleToken += 1
            applyFabState(false, false)
        end)

        fabBtn.MouseLeave:Connect(function()
            isHovered = false
            applyFabState(false, false)
            if not isDragging then
                scheduleFabIdle()
            end
        end)

        fabBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                isDragging = true
                dragged = false
                idleToken += 1
                if isIdle then
                    applyFabState(false, true)
                end
                dragStartPos = Vector2.new(input.Position.X, input.Position.Y)
                btnStartPos = fabBtn.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End and isDragging then
                        isDragging = false
                        if dragged then
                            local cam = workspace.CurrentCamera
                            local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
                            local curX = fabBtn.AbsolutePosition.X + fabBtn.AbsoluteSize.X * 0.5
                            local curY = math.clamp(fabBtn.AbsolutePosition.Y + fabBtn.AbsoluteSize.Y * 0.5, 36, vp.Y - 36)
                            snappedLeft = (curX < vp.X * 0.5)
                            fabBtn.Position = UDim2.fromOffset(curX, curY)
                            applyFabState(false, false)
                            scheduleFabIdle()
                        else
                            Window:Toggle()
                            wakeFab()
                        end
                    end
                end)
            end
        end)

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(input)
            if not isDragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local cur = Vector2.new(input.Position.X, input.Position.Y)
                local delta = cur - dragStartPos
                if delta.Magnitude > 5 then dragged = true end
                if dragged then
                    fabBtn.Position = UDim2.new(btnStartPos.X.Scale, btnStartPos.X.Offset + delta.X, btnStartPos.Y.Scale, btnStartPos.Y.Offset + delta.Y)
                end
            end
        end))

        MainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
            wakeFab()
        end)

        applyFabState(false, true)
        scheduleFabIdle()
        Window.FloatingButton = fabBtn
        Window.SetFloatingIdle = function(state, instant)
            idleToken += 1
            applyFabState(state, instant)
        end
        Window.ClampFloatingToViewport = function()
            if not fabBtn.Parent or isDragging then return end
            local cam = workspace.CurrentCamera
            local vp = (cam and cam.ViewportSize.X > 0) and cam.ViewportSize or Vector2.new(1280, 720)
            local targetW = isIdle and COMPACT_W or EXPANDED_W
            local curY = math.clamp(fabBtn.AbsolutePosition.Y + fabBtn.AbsoluteSize.Y * 0.5, 36, math.max(36, vp.Y - 36))
            fabBtn.Position = UDim2.fromOffset(getEdgeCenterX(targetW), curY)
        end
    end

    function Window:SetConfigSwitcher(Opts)
        local fc = Library.FooterConfig
        if not fc then return end
        Opts = Opts or {}
        fc.GetProfiles = Opts.GetProfiles
        fc.OnSelect = Opts.OnSelect
        fc.Current = tostring(Opts.Current or "Default")
        fc.HasSwitcher = true
        fc.Label.Text = fc.Current
        fc.Button.Visible = true

        local checkAsset = Library:GetCustomIcon("check")
        local function closeMenu()
            fc.Open = false
            fc.Menu.Visible = false
            if fc.Chevron then
                TweenService:Create(fc.Chevron, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = 0 }):Play()
            end
        end
        fc.Close = closeMenu

        local function rebuildMenu()
            for _, ch in ipairs(fc.Menu:GetChildren()) do
                if ch:IsA("GuiObject") then ch:Destroy() end
            end
            local list = (typeof(fc.GetProfiles) == "function") and fc.GetProfiles() or {}
            if #list == 0 then
                list = { fc.Current }
            end
            local menuW, rowH, rowGap, padY = 180, 28, 4, 12
            local count = #list
            local visCount = math.clamp(count, 1, 6)
            local menuH = visCount * rowH + math.max(0, visCount - 1) * rowGap + padY
            local canvasH = count * rowH + math.max(0, count - 1) * rowGap + padY
            fc.Menu.Size = UDim2.fromOffset(menuW, menuH)
            fc.Menu.CanvasSize = UDim2.fromOffset(0, canvasH)

            for idx, profName in ipairs(list) do
                local nameStr = tostring(profName)
                local isSel = (nameStr == fc.Current)
                local hovered = false

                local row = New("Frame", {
                    BackgroundColor3 = isSel and Color3.fromRGB(34, 34, 44) or Color3.fromRGB(29, 29, 38),
                    BackgroundTransparency = isSel and 0 or 1,
                    Size = UDim2.new(1, 0, 0, rowH),
                    LayoutOrder = idx,
                    ZIndex = 46,
                    Parent = fc.Menu,
                })
                New("UICorner", { CornerRadius = UDim.new(0, 5), Parent = row })
                local rStroke = Library:ApplyRimStroke(row, Color3.fromRGB(74, 74, 90), Color3.fromRGB(38, 38, 48), 1, isSel and 0.2 or 1)

                local lbl = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(9, 0),
                    Size = UDim2.new(1, -30, 1, 0),
                    Text = isSel and ("<b>" .. nameStr .. "</b>") or nameStr,
                    TextColor3 = isSel and Color3.fromRGB(244, 244, 250) or Color3.fromRGB(168, 168, 182),
                    TextSize = 12,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 47,
                    Parent = row,
                })
                local chk = New("ImageLabel", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -9, 0.5, 0),
                    Size = UDim2.fromOffset(13, 13),
                    BackgroundTransparency = 1,
                    Image = checkAsset and checkAsset.Url or "",
                    ImageRectOffset = checkAsset and checkAsset.ImageRectOffset or Vector2.zero,
                    ImageRectSize = checkAsset and checkAsset.ImageRectSize or Vector2.zero,
                    ImageColor3 = Color3.fromRGB(238, 238, 248),
                    ImageTransparency = isSel and 0 or 1,
                    ZIndex = 47,
                    Parent = row,
                })
                local hit = New("TextButton", {
                    BackgroundTransparency = 1,
                    AutoButtonColor = false,
                    Size = UDim2.fromScale(1, 1),
                    Text = "",
                    ZIndex = 48,
                    Parent = row,
                })

                local function paint()
                    if isSel then
                        row.BackgroundColor3 = hovered and Color3.fromRGB(42, 42, 54) or Color3.fromRGB(34, 34, 44)
                        row.BackgroundTransparency = 0
                        rStroke.Transparency = 0.2
                        lbl.TextColor3 = Color3.fromRGB(244, 244, 250)
                        chk.ImageTransparency = 0
                    elseif hovered then
                        row.BackgroundColor3 = Color3.fromRGB(29, 29, 38)
                        row.BackgroundTransparency = 0
                        rStroke.Transparency = 0.55
                        lbl.TextColor3 = Color3.fromRGB(224, 224, 236)
                        chk.ImageTransparency = 1
                    else
                        row.BackgroundTransparency = 1
                        rStroke.Transparency = 1
                        lbl.TextColor3 = Color3.fromRGB(168, 168, 182)
                        chk.ImageTransparency = 1
                    end
                end

                hit.MouseEnter:Connect(function() hovered = true paint() end)
                hit.MouseLeave:Connect(function() hovered = false paint() end)
                hit.MouseButton1Click:Connect(function()
                    fc.Current = nameStr
                    fc.Label.Text = nameStr
                    closeMenu()
                    if typeof(fc.OnSelect) == "function" then
                        Library:SafeCallback(fc.OnSelect, nameStr)
                    end
                end)
            end

            local scale = math.max(Library.DPIScale or 1, 0.01)
            local cam = workspace.CurrentCamera
            local vp = (cam and cam.ViewportSize.X > 0) and cam.ViewportSize or Vector2.new(1280, 720)
            local scaledW = menuW * scale
            local scaledH = menuH * scale
            local btnRight = fc.Button.AbsolutePosition.X + fc.Button.AbsoluteSize.X
            local posX = math.clamp(math.floor(btnRight - scaledW), 8, math.max(8, math.floor(vp.X - scaledW - 8)))
            local posY = math.floor(fc.Button.AbsolutePosition.Y + fc.Button.AbsoluteSize.Y + 6)
            if posY + scaledH > vp.Y - 8 then
                posY = math.max(8, math.floor(fc.Button.AbsolutePosition.Y - scaledH - 6))
            end
            fc.Menu.Position = UDim2.fromOffset(posX, posY)
        end

        if not fc.Wired then
            fc.Wired = true
            local sGrad = fc.Stroke:FindFirstChildOfClass("UIGradient")
            local function resetBtn()
                fc.Button.BackgroundColor3 = Color3.fromRGB(24, 24, 31)
                if sGrad then
                    sGrad.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(68, 68, 84)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 34, 44)),
                    })
                end
            end
            fc.Button.MouseEnter:Connect(function()
                fc.Button.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
                if sGrad then
                    sGrad.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(118, 118, 138)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 48, 62)),
                    })
                end
            end)
            fc.Button.MouseLeave:Connect(resetBtn)
            fc.Button.MouseButton1Click:Connect(function()
                if fc.Open then
                    closeMenu()
                else
                    rebuildMenu()
                    fc.Open = true
                    fc.Menu.Visible = true
                    if fc.Chevron then
                        TweenService:Create(fc.Chevron, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = 180 }):Play()
                    end
                end
                resetBtn()
            end)
            Library:GiveSignal(UserInputService.InputBegan:Connect(function(input)
                if not fc.Open then return end
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    local pos = Vector2.new(input.Position.X, input.Position.Y)
                    if not Library:MouseIsOverFrame(fc.Menu, pos) and not Library:MouseIsOverFrame(fc.Button, pos) then
                        closeMenu()
                    end
                end
            end))
        end
    end

    function Window:SetCurrentConfig(Name)
        local fc = Library.FooterConfig
        if not fc or not Name then return end
        fc.Current = tostring(Name)
        fc.Label.Text = fc.Current
    end

    local function ClampAllToViewport()
        local cam = workspace.CurrentCamera
        if not cam or cam.ViewportSize.X <= 0 then return end
        local vp = cam.ViewportSize
        local scale = math.max(Library.DPIScale or 1, 0.01)

        if MainFrame and MainFrame.Parent then
            local winW = MainFrame.AbsoluteSize.X
            local winH = MainFrame.AbsoluteSize.Y
            if winW <= 0 then winW = MainFrame.Size.X.Offset * scale end
            if winH <= 0 then winH = MainFrame.Size.Y.Offset * scale end
            local absX = MainFrame.AbsolutePosition.X
            local absY = MainFrame.AbsolutePosition.Y
            local clampedX = (winW + 16 < vp.X) and math.clamp(absX, 8, vp.X - winW - 8) or math.floor((vp.X - winW) * 0.5)
            local clampedY = (winH + 16 < vp.Y) and math.clamp(absY, 8, vp.Y - winH - 8) or math.floor((vp.Y - winH) * 0.5)
            if math.abs(clampedX - absX) > 1 or math.abs(clampedY - absY) > 1 then
                MainFrame.Position = UDim2.fromOffset(math.floor(clampedX), math.floor(clampedY))
            end
        end

        if Window.ClampFloatingToViewport then
            Window.ClampFloatingToViewport()
        end
    end

    local vpConn = nil
    local function HookCameraViewport()
        if vpConn then
            vpConn:Disconnect()
            vpConn = nil
        end
        local cam = workspace.CurrentCamera
        if cam then
            vpConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(ClampAllToViewport)
            Library:GiveSignal(vpConn)
        end
    end
    HookCameraViewport()
    Library:GiveSignal(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(HookCameraViewport))

    function Window:CreateAfkHud(Info)
        Info = typeof(Info) == "table" and Info or {}
        if Window.AfkHud and Window.AfkHud.Destroy then
            Window.AfkHud:Destroy()
        end

        local brandIconId = (typeof(WindowInfo.Icon) == "string" and WindowInfo.Icon ~= "") and WindowInfo.Icon or "rbxassetid://104430511950805"
        local brandTitle = tostring(Info.Title or WindowInfo.Title or "Pop-cat")
        local brandVersion = tostring(Info.Version or WindowInfo.Version or "")
        local brandInvite = tostring(Info.Invite or WindowInfo.FooterLink or "discord.gg/bobcat")
        local disable3DOnBlackout = Info.Disable3DOnBlackout ~= false

        local isEnabled = false
        local isBlackout = false
        local defaultBlackout = not not Info.DefaultBlackout
        local autoIdleEnabled = not not Info.AutoIdle
        local autoIdleDelay = math.max(tonumber(Info.AutoIdleDelay) or 30, 5)
        local autoIdleBlackout = Info.AutoIdleBlackout ~= false
        local lastActivityTime = os.clock()
        local startTime = os.clock()
        local runtimeStatKey = nil
        local animToken = 0
        local activeTweens = {}
        local statMap = {}

        local function clearTweens()
            for _, tw in ipairs(activeTweens) do
                tw:Cancel()
            end
            table.clear(activeTweens)
        end

        local function trackTween(inst, info, props)
            local tw = TweenService:Create(inst, info, props)
            table.insert(activeTweens, tw)
            tw:Play()
            return tw
        end

        local AfkCard = New("Frame", {
            Name = "AfkHudCard",
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 18),
            Size = UDim2.fromOffset(440, 114),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 150,
            Parent = ScreenGui,
        })
        local AfkScale = New("UIScale", { Scale = Library.DPIScale or 1, Parent = AfkCard })
        table.insert(Library.Scales, AfkScale)
        New("UICorner", { CornerRadius = UDim.new(0, 10), Parent = AfkCard })
        New("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 25, 32)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 14, 19)),
            }),
            Parent = AfkCard,
        })
        Library:ApplyRimStroke(AfkCard, Color3.fromRGB(98, 98, 118), Color3.fromRGB(34, 34, 44), 1, 0)
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 12),
            PaddingRight = UDim.new(0, 12),
            PaddingTop = UDim.new(0, 10),
            PaddingBottom = UDim.new(0, 10),
            Parent = AfkCard,
        })

        local TopRow = New("Frame", {
            Name = "AfkTopRow",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 26),
            ZIndex = 151,
            Parent = AfkCard,
        })
        Library:MakeDraggable(AfkCard, TopRow, false, true)

        New("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(18, 18),
            BackgroundTransparency = 1,
            Image = brandIconId,
            ImageColor3 = Color3.new(1, 1, 1),
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 152,
            Parent = TopRow,
        })

        local MiniStatusDot = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 26, 0.5, 0),
            Size = UDim2.fromOffset(6, 6),
            BackgroundColor3 = Color3.fromRGB(110, 215, 160),
            ZIndex = 152,
            Parent = TopRow,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = MiniStatusDot })

        local MiniStatusText = New("TextLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 38, 0.5, 0),
            Size = UDim2.new(1, -186, 1, 0),
            BackgroundTransparency = 1,
            Text = tostring(Info.Status or "Farming · Active"),
            TextColor3 = Color3.fromRGB(240, 240, 248),
            FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 152,
            Parent = TopRow,
        })

        local MiniBlackoutBtn = New("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -70, 0.5, 0),
            Size = UDim2.fromOffset(68, 24),
            BackgroundColor3 = Color3.fromRGB(26, 26, 34),
            AutoButtonColor = false,
            Text = "Blackout",
            TextColor3 = Color3.fromRGB(196, 196, 212),
            FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium),
            TextSize = 10,
            ZIndex = 153,
            Parent = TopRow,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = MiniBlackoutBtn })
        Library:ApplyRimStroke(MiniBlackoutBtn, Color3.fromRGB(68, 68, 84), Color3.fromRGB(34, 34, 44), 1, 0)

        local MiniOpenBtn = New("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(64, 24),
            BackgroundColor3 = Color3.fromRGB(232, 232, 240),
            AutoButtonColor = false,
            Text = "<b>Open UI</b>",
            TextColor3 = Color3.fromRGB(14, 14, 18),
            TextSize = 10,
            ZIndex = 153,
            Parent = TopRow,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = MiniOpenBtn })
        Library:ApplyRimStroke(MiniOpenBtn, Color3.fromRGB(248, 248, 255), Color3.fromRGB(178, 178, 192), 1, 0)

        local TopDivider = New("Frame", {
            BackgroundColor3 = Color3.fromRGB(72, 72, 88),
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, 32),
            Size = UDim2.new(1, 0, 0, 1),
            ZIndex = 151,
            Parent = AfkCard,
        })
        New("UIGradient", {
            Rotation = 0,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.92),
                NumberSequenceKeypoint.new(0.16, 0.42),
                NumberSequenceKeypoint.new(0.84, 0.42),
                NumberSequenceKeypoint.new(1, 0.92),
            }),
            Parent = TopDivider,
        })

        local MiniStatsRow = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 41),
            Size = UDim2.new(1, 0, 1, -41),
            ZIndex = 151,
            Parent = AfkCard,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = MiniStatsRow,
        })

        local AfkBackdrop = New("Frame", {
            Name = "AfkBlackoutBackdrop",
            BackgroundColor3 = Color3.fromRGB(7, 7, 10),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, -64),
            Size = UDim2.new(1, 0, 1, 128),
            Visible = false,
            ZIndex = 160,
            Parent = ScreenGui,
        })

        local HeroCard = New("Frame", {
            Name = "AfkKaitunHero",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(620, 210),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 165,
            Parent = ScreenGui,
        })
        local HeroScale = New("UIScale", { Scale = Library.DPIScale or 1, Parent = HeroCard })
        table.insert(Library.Scales, HeroScale)
        New("UICorner", { CornerRadius = UDim.new(0, 12), Parent = HeroCard })
        New("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 25, 32)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(16, 16, 22)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 16)),
            }),
            Parent = HeroCard,
        })
        Library:ApplyRimStroke(HeroCard, Color3.fromRGB(108, 108, 128), Color3.fromRGB(34, 34, 44), 1, 0)
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 18),
            PaddingRight = UDim.new(0, 18),
            PaddingTop = UDim.new(0, 16),
            PaddingBottom = UDim.new(0, 15),
            Parent = HeroCard,
        })

        local HeroTopRow = New("Frame", {
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundTransparency = 1,
            ZIndex = 166,
            Parent = HeroCard,
        })

        local BrandRow = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromScale(0, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 34),
            BackgroundTransparency = 1,
            ZIndex = 166,
            Parent = HeroTopRow,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 9),
            Parent = BrandRow,
        })
        New("ImageLabel", {
            Size = UDim2.fromOffset(30, 30),
            BackgroundTransparency = 1,
            Image = brandIconId,
            ImageColor3 = Color3.new(1, 1, 1),
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 167,
            Parent = BrandRow,
        })
        New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.XY,
            BackgroundTransparency = 1,
            Text = "<b>" .. brandTitle .. "</b>",
            TextColor3 = Color3.fromRGB(246, 246, 252),
            TextSize = 20,
            ZIndex = 167,
            Parent = BrandRow,
        })
        if brandVersion ~= "" then
            local vBadge = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 20),
                BackgroundColor3 = Color3.fromRGB(26, 26, 34),
                ZIndex = 167,
                Parent = BrandRow,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = vBadge })
            Library:ApplyRimStroke(vBadge, Color3.fromRGB(70, 70, 86), Color3.fromRGB(36, 36, 46), 1, 0)
            New("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9), Parent = vBadge })
            New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromScale(0, 1),
                BackgroundTransparency = 1,
                Text = brandVersion,
                TextColor3 = Color3.fromRGB(186, 186, 202),
                TextSize = 10,
                ZIndex = 168,
                Parent = vBadge,
            })
        end

        local HeroStatusPill = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.fromScale(1, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 28),
            BackgroundColor3 = Color3.fromRGB(16, 16, 22),
            ZIndex = 166,
            Parent = HeroTopRow,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = HeroStatusPill })
        Library:ApplyRimStroke(HeroStatusPill, Color3.fromRGB(64, 64, 80), Color3.fromRGB(30, 30, 40), 1, 0)
        New("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 13), Parent = HeroStatusPill })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 7),
            Parent = HeroStatusPill,
        })
        local HeroStatusDot = New("Frame", {
            Size = UDim2.fromOffset(7, 7),
            BackgroundColor3 = Color3.fromRGB(110, 215, 160),
            ZIndex = 167,
            Parent = HeroStatusPill,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = HeroStatusDot })
        local HeroStatusText = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromScale(0, 1),
            BackgroundTransparency = 1,
            Text = tostring(Info.Status or "Farming · Active"),
            TextColor3 = Color3.fromRGB(242, 242, 250),
            FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
            TextSize = 12,
            ZIndex = 167,
            Parent = HeroStatusPill,
        })

        local HeroDiv1 = New("Frame", {
            BackgroundColor3 = Color3.fromRGB(72, 72, 88),
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, 45),
            Size = UDim2.new(1, 0, 0, 1),
            ZIndex = 166,
            Parent = HeroCard,
        })
        New("UIGradient", {
            Rotation = 0,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.9),
                NumberSequenceKeypoint.new(0.14, 0.42),
                NumberSequenceKeypoint.new(0.86, 0.42),
                NumberSequenceKeypoint.new(1, 0.9),
            }),
            Parent = HeroDiv1,
        })

        local HeroStatsRow = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 56),
            Size = UDim2.new(1, 0, 0, 76),
            ZIndex = 166,
            Parent = HeroCard,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = HeroStatsRow,
        })

        local HeroDiv2 = New("Frame", {
            BackgroundColor3 = Color3.fromRGB(72, 72, 88),
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, 141),
            Size = UDim2.new(1, 0, 0, 1),
            ZIndex = 166,
            Parent = HeroCard,
        })
        New("UIGradient", {
            Rotation = 0,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.9),
                NumberSequenceKeypoint.new(0.14, 0.42),
                NumberSequenceKeypoint.new(0.86, 0.42),
                NumberSequenceKeypoint.new(1, 0.9),
            }),
            Parent = HeroDiv2,
        })

        local HeroFooterRow = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundTransparency = 1,
            ZIndex = 166,
            Parent = HeroCard,
        })

        local BrandFooterLeft = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromScale(0, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 22),
            BackgroundTransparency = 1,
            ZIndex = 167,
            Parent = HeroFooterRow,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = BrandFooterLeft,
        })
        if brandInvite ~= "" then
            New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.XY,
                BackgroundTransparency = 1,
                Text = "<b>" .. brandInvite .. "</b>",
                TextColor3 = Color3.fromRGB(210, 210, 224),
                TextSize = 12,
                ZIndex = 167,
                Parent = BrandFooterLeft,
            })
        end

        local HeroFooterBtns = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.fromScale(1, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 30),
            BackgroundTransparency = 1,
            ZIndex = 167,
            Parent = HeroFooterRow,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = HeroFooterBtns,
        })

        local HeroCompactBtn = New("TextButton", {
            Size = UDim2.fromOffset(118, 28),
            BackgroundColor3 = Color3.fromRGB(26, 26, 34),
            AutoButtonColor = false,
            Text = "<b>Compact HUD</b>",
            TextColor3 = Color3.fromRGB(218, 218, 232),
            TextSize = 11,
            ZIndex = 168,
            Parent = HeroFooterBtns,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = HeroCompactBtn })
        Library:ApplyRimStroke(HeroCompactBtn, Color3.fromRGB(76, 76, 94), Color3.fromRGB(36, 36, 46), 1, 0)

        local HeroOpenBtn = New("TextButton", {
            Size = UDim2.fromOffset(98, 28),
            BackgroundColor3 = Color3.fromRGB(234, 234, 242),
            AutoButtonColor = false,
            Text = "<b>Open UI</b>",
            TextColor3 = Color3.fromRGB(14, 14, 18),
            TextSize = 11,
            ZIndex = 168,
            Parent = HeroFooterBtns,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = HeroOpenBtn })
        Library:ApplyRimStroke(HeroOpenBtn, Color3.fromRGB(248, 248, 255), Color3.fromRGB(180, 180, 194), 1, 0)

        local defaultStats = Info.Stats or {
            { Key = "Money", Label = "Money", Value = "0" },
            { Key = "Gems", Label = "Gems", Value = "0" },
            { Key = "Runtime", Label = "Runtime", Value = "00m 00s", AutoRuntime = true },
        }

        local function buildStatCell(parentRow, idx, statDef, isHero)
            local cell = New("Frame", {
                Size = UDim2.new(1 / math.max(#defaultStats, 1), -6, 1, 0),
                BackgroundColor3 = Color3.fromRGB(16, 16, 22),
                LayoutOrder = idx,
                ZIndex = isHero and 167 or 152,
                Parent = parentRow,
            })
            New("UICorner", { CornerRadius = UDim.new(0, isHero and 8 or 6), Parent = cell })
            Library:ApplyRimStroke(cell, Color3.fromRGB(54, 54, 68), Color3.fromRGB(28, 28, 36), 1, 0)
            New("UIPadding", {
                PaddingLeft = UDim.new(0, isHero and 13 or 9),
                PaddingRight = UDim.new(0, isHero and 13 or 9),
                PaddingTop = UDim.new(0, isHero and 10 or 6),
                PaddingBottom = UDim.new(0, isHero and 10 or 6),
                Parent = cell,
            })

            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.6, 0, 0, isHero and 14 or 12),
                Text = string.upper(tostring(statDef.Label or statDef.Key)),
                TextColor3 = Color3.fromRGB(134, 134, 150),
                FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
                TextSize = isHero and 10 or 9,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = isHero and 168 or 153,
                Parent = cell,
            })

            local deltaLbl = New("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.fromScale(1, 0),
                BackgroundTransparency = 1,
                Size = UDim2.new(0.5, 0, 0, isHero and 14 or 12),
                Text = tostring(statDef.Delta or ""),
                TextColor3 = Color3.fromRGB(110, 215, 160),
                FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
                TextSize = isHero and 10 or 9,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = isHero and 168 or 153,
                Parent = cell,
            })

            local valLbl = New("TextLabel", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.fromScale(0, 1),
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, isHero and 26 or 18),
                Text = tostring(statDef.Value or "--"),
                TextColor3 = Color3.fromRGB(244, 244, 252),
                FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
                TextSize = isHero and 21 or 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = isHero and 168 or 153,
                Parent = cell,
            })

            return valLbl, deltaLbl
        end

        for idx, statDef in ipairs(defaultStats) do
            local key = tostring(statDef.Key or statDef.Label or ("Stat" .. idx))
            if statDef.AutoRuntime then
                runtimeStatKey = key
            end
            local miniVal, miniDelta = buildStatCell(MiniStatsRow, idx, statDef, false)
            local heroVal, heroDelta = buildStatCell(HeroStatsRow, idx, statDef, true)
            statMap[key] = {
                MiniValue = miniVal,
                MiniDelta = miniDelta,
                HeroValue = heroVal,
                HeroDelta = heroDelta,
            }
        end

        local function apply3DRendering(enable3D)
            if not disable3DOnBlackout then return end
            if RunService:IsRunning() and RunService:IsClient() then
                pcall(function()
                    RunService:Set3dRenderingEnabled(enable3D)
                end)
            end
        end

        local AfkHud = {}
        local smoothIn = TweenInfo.new(0.18, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
        local smoothOut = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

        local function renderMode(instant)
            animToken += 1
            local myToken = animToken
            clearTweens()
            local baseScale = Library.DPIScale or 1

            if not isEnabled then
                apply3DRendering(true)
                if instant then
                    AfkCard.Visible = false
                    HeroCard.Visible = false
                    AfkBackdrop.Visible = false
                    AfkBackdrop.BackgroundTransparency = 1
                    AfkScale.Scale = baseScale
                    HeroScale.Scale = baseScale
                else
                    if AfkBackdrop.Visible then
                        trackTween(AfkBackdrop, smoothOut, { BackgroundTransparency = 1 })
                    end
                    local outTarget = HeroCard.Visible and HeroScale or AfkScale
                    local tw = trackTween(outTarget, smoothOut, { Scale = baseScale * 0.96 })
                    tw.Completed:Once(function()
                        if myToken == animToken and not isEnabled then
                            AfkCard.Visible = false
                            HeroCard.Visible = false
                            AfkBackdrop.Visible = false
                            AfkScale.Scale = baseScale
                            HeroScale.Scale = baseScale
                        end
                    end)
                end
                return
            end

            if isBlackout then
                AfkCard.Visible = false
                AfkBackdrop.Visible = true
                HeroCard.Visible = true
                if instant then
                    AfkBackdrop.BackgroundTransparency = 0.02
                    HeroScale.Scale = baseScale
                    apply3DRendering(false)
                else
                    AfkBackdrop.BackgroundTransparency = 0.85
                    HeroScale.Scale = baseScale * 0.96
                    local bgTw = trackTween(AfkBackdrop, smoothIn, { BackgroundTransparency = 0.02 })
                    trackTween(HeroScale, smoothIn, { Scale = baseScale })
                    bgTw.Completed:Once(function()
                        if myToken == animToken and isEnabled and isBlackout then
                            apply3DRendering(false)
                        end
                    end)
                end
            else
                apply3DRendering(true)
                HeroCard.Visible = false
                AfkCard.Visible = true
                if instant then
                    AfkBackdrop.Visible = false
                    AfkBackdrop.BackgroundTransparency = 1
                    AfkScale.Scale = baseScale
                else
                    if AfkBackdrop.Visible then
                        local fadeTw = trackTween(AfkBackdrop, smoothOut, { BackgroundTransparency = 1 })
                        fadeTw.Completed:Once(function()
                            if myToken == animToken and not isBlackout then
                                AfkBackdrop.Visible = false
                            end
                        end)
                    end
                    AfkScale.Scale = baseScale * 0.96
                    trackTween(AfkScale, smoothIn, { Scale = baseScale })
                end
            end
        end

        function AfkHud:SetBlackout(state, instant)
            isBlackout = not not state
            if isEnabled then
                renderMode(instant)
            end
        end

        function AfkHud:SetStatus(text, mode)
            if text ~= nil then
                local s = tostring(text)
                MiniStatusText.Text = s
                HeroStatusText.Text = s
            end
            local col = Color3.fromRGB(110, 215, 160)
            if mode == false or mode == "idle" then
                col = Color3.fromRGB(154, 154, 170)
            elseif mode == "warn" or mode == "paused" then
                col = Color3.fromRGB(245, 195, 85)
            elseif mode == "error" or mode == "recording" then
                col = Color3.fromRGB(240, 110, 120)
            end
            MiniStatusDot.BackgroundColor3 = col
            HeroStatusDot.BackgroundColor3 = col
        end

        function AfkHud:SetStat(key, value, delta)
            local entry = statMap[tostring(key)]
            if not entry then return end
            if value ~= nil then
                local s = tostring(value)
                entry.MiniValue.Text = s
                entry.HeroValue.Text = s
            end
            if delta ~= nil then
                local d = tostring(delta)
                entry.MiniDelta.Text = d
                entry.HeroDelta.Text = d
            end
        end

        function AfkHud:IsEnabled()
            return isEnabled
        end

        function AfkHud:SetEnabled(enabled, skipWindowToggle, forceBlackout)
            enabled = not not enabled
            if isEnabled == enabled then return end
            isEnabled = enabled

            if isEnabled then
                startTime = os.clock()
                if forceBlackout ~= nil then
                    isBlackout = not not forceBlackout
                elseif defaultBlackout then
                    isBlackout = true
                end
                if not skipWindowToggle and Library.Toggled then
                    Window:Toggle(false)
                end
                renderMode(false)
            else
                isBlackout = false
                lastActivityTime = os.clock()
                renderMode(false)
                if not skipWindowToggle and not Library.Toggled then
                    Window:Toggle(true)
                end
            end

            if typeof(Info.OnToggle) == "function" then
                Library:SafeCallback(Info.OnToggle, isEnabled)
            end
        end

        function AfkHud:SetAutoIdle(enabled, delaySeconds)
            autoIdleEnabled = not not enabled
            if typeof(delaySeconds) == "number" then
                autoIdleDelay = math.max(delaySeconds, 5)
            end
            lastActivityTime = os.clock()
        end

        function AfkHud:SetAutoIdleDelay(delaySeconds)
            if typeof(delaySeconds) == "number" then
                autoIdleDelay = math.max(delaySeconds, 5)
                lastActivityTime = os.clock()
            end
        end

        function AfkHud:Toggle()
            AfkHud:SetEnabled(not isEnabled)
        end

        function AfkHud:Destroy()
            isEnabled = false
            isBlackout = false
            clearTweens()
            apply3DRendering(true)
            if AfkCard then AfkCard:Destroy() end
            if HeroCard then HeroCard:Destroy() end
            if AfkBackdrop then AfkBackdrop:Destroy() end
        end

        MiniBlackoutBtn.MouseButton1Click:Connect(function() AfkHud:SetBlackout(true) end)
        MiniOpenBtn.MouseButton1Click:Connect(function() AfkHud:SetEnabled(false) end)
        HeroCompactBtn.MouseButton1Click:Connect(function() AfkHud:SetBlackout(false) end)
        HeroOpenBtn.MouseButton1Click:Connect(function() AfkHud:SetEnabled(false) end)

        local function markUserActive()
            lastActivityTime = os.clock()
        end
        Library:GiveSignal(UserInputService.InputBegan:Connect(markUserActive))
        Library:GiveSignal(UserInputService.InputChanged:Connect(markUserActive))

        task.spawn(function()
            while not Library.Unloaded and AfkCard.Parent do
                task.wait(1)
                if isEnabled then
                    if runtimeStatKey and statMap[runtimeStatKey] then
                        local elapsed = math.floor(os.clock() - startTime)
                        local hrs = math.floor(elapsed / 3600)
                        local mins = math.floor((elapsed % 3600) / 60)
                        local secs = elapsed % 60
                        local fmt = hrs > 0 and string.format("%dh %02dm", hrs, mins) or string.format("%02dm %02ds", mins, secs)
                        statMap[runtimeStatKey].MiniValue.Text = fmt
                        statMap[runtimeStatKey].HeroValue.Text = fmt
                    end
                elseif autoIdleEnabled and RunService:IsRunning() and (os.clock() - lastActivityTime) >= autoIdleDelay then
                    AfkHud:SetEnabled(true, false, autoIdleBlackout)
                end
            end
        end)

        table.insert(Library.UnloadSignals, {
            Disconnect = function()
                clearTweens()
                apply3DRendering(true)
                if AfkCard and AfkCard.Parent then AfkCard:Destroy() end
                if HeroCard and HeroCard.Parent then HeroCard:Destroy() end
                if AfkBackdrop and AfkBackdrop.Parent then AfkBackdrop:Destroy() end
            end,
        })

        Window.AfkHud = AfkHud
        if Library.AfkHeaderBtn then
            Library.AfkHeaderBtn.Visible = true
        end
        return AfkHud
    end

    return Window
end

function Library:CreateLoading(LoadingInfo)
    if Library.ActiveLoading then
        warn("Loading GUI already exists, you cannot create multiple Loading GUIs.")
        return Library.ActiveLoading
    end

    local PopCatLoaderIcon
    local PopCatDonutImage
    local LoaderStroke
    local Gradient
    local MainCorner

    LoadingInfo = Library:Validate(LoadingInfo, Templates.Loading)
    LoadingInfo.PopCat = true

    local Loading = {
        CurrentStep = LoadingInfo.CurrentStep,
        TotalSteps = LoadingInfo.TotalSteps,

        ShowSidebar = LoadingInfo.ShowSidebar,
        AutoResizeHeight = LoadingInfo.AutoResizeHeight,
        IsError = false,
        Destroyed = false,
        EatingDonut = false,
        StoppedSpinning = false,

        WindowWidth = LoadingInfo.WindowWidth,
        WindowHeight = LoadingInfo.WindowHeight,
        BaseWindowHeight = LoadingInfo.WindowHeight,
        WindowErrorHeight = LoadingInfo.WindowHeight,

        ContentWidth = LoadingInfo.ContentWidth,
        SidebarWidth = LoadingInfo.SidebarWidth,
    }

    Loading.WindowWidth = 300
    Loading.WindowHeight = 100
    Loading.ContentWidth = 300
    Loading.ShowSidebar = false

    --// ScreenGui \\--
    local ScreenGui = New("ScreenGui", {
        Name = "ObsidianLoading",
        DisplayOrder = 999,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    ParentUI(ScreenGui)
    Loading.ScreenGui = ScreenGui

    ScreenGui.DescendantRemoving:Connect(function(Instance)
        Library:RemoveFromRegistry(Instance)
    end)

    --// Main Frame \\--
    local MainFrame = New("TextButton", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = function()
            return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
        end,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(64, 64),
        ClipsDescendants = true,
        Text = "",
        AutoButtonColor = false,
        Parent = ScreenGui,
    })

    LoaderStroke = New("UIStroke", {
        Color = "AccentColor",
        Thickness = 2.5,
        Parent = MainFrame,
    })
    Gradient = New("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Library.Scheme.AccentColor),
            ColorSequenceKeypoint.new(0.5, Library.Scheme.BackgroundColor),
            ColorSequenceKeypoint.new(1, Library.Scheme.AccentColor),
        }),
        Parent = LoaderStroke,
    })
    task.spawn(function()
        local rot = 0
        while not Loading.Destroyed do
            if not Loading.StoppedSpinning then
                rot = (rot + 4) % 360
                Gradient.Rotation = rot
            end
            task.wait()
        end
    end)

    MainCorner = New("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = MainFrame })
    table.insert(Library.Corners, MainCorner)
    
	local MainScale = New("UIScale", {
		Scale = Library.IsMobile and 0.8 or 1,
		Parent = MainFrame
	})
	table.insert(Library.Scales, MainScale)
	Library.ScalesOffset[MainScale] = Library.IsMobile and 0.2 or 0

    --// Layout Containers \\--
    local Container = New("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, Loading.ContentWidth, 1, 0),
        Parent = MainFrame,
    })

    Container.Visible = false
    local isLeft = true
    if LoadingInfo.MobileButtonsSide then
        isLeft = LoadingInfo.MobileButtonsSide:lower() == "left"
    end
    local dim = Vector2.new(418, 418)
    PopCatLoaderIcon = New("ImageLabel", {
        Name = "PopCatLoaderIcon",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.75, 0.75),
        Image = CustomImageManager.GetAsset("PopCatIdleClosed"),
        ImageRectOffset = (not isLeft) and Vector2.new(dim.X, 0) or Vector2.zero,
        ImageRectSize = (not isLeft) and Vector2.new(-dim.X, dim.Y) or Vector2.zero,
        ZIndex = 3,
        Parent = MainFrame,
    })
    PopCatDonutImage = New("ImageLabel", {
        Name = "PopCatDonutImage",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 50, 0.5, 0),
        Size = UDim2.fromOffset(0, 0),
        Image = CustomImageManager.GetAsset("PopCatDonut"),
        ZIndex = 4,
        Visible = false,
        Parent = MainFrame,
    })
    task.spawn(function()
        local isOpen = false
        while not Loading.Destroyed do
            if not Loading.EatingDonut then
                isOpen = not isOpen
                PopCatLoaderIcon.Image = CustomImageManager.GetAsset(isOpen and "PopCatOpen" or "PopCatIdleClosed")
            end
            task.wait(0.15)
        end
    end)
    Loading.PopCatLoaderIcon = PopCatLoaderIcon

    --// Top Bar \\--
    local TopBar = New("Frame", {
        Name = "TopBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38),
        ZIndex = 2,
        Parent = Container,
    })
    Library:MakeDraggable(MainFrame, TopBar, true, true)

    local TitleHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = TopBar,
    })

    local _WindowTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Text = LoadingInfo.Title,
        TextSize = 20,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = TitleHolder,
    })

    local TitleLine = Library:MakeLine(Container, {
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 0, 1),
    })
    TitleLine.Visible = false

    --// Error Frame \\--
    local ErrorFrame = New("Frame", {
        Name = "Error",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        ClipsDescendants = true,
        Visible = false,
        Parent = Container,
    })

    local _ErrorTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 15),
        Size = UDim2.new(1, -30, 0, 18),
        Text = "Error",
        TextColor3 = "RedColor",
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = ErrorFrame,
    })

    local ErrorLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 39),
        Size = UDim2.new(1, -30, 1, -90),
        Text = "Error Message",
        TextSize = 14,
        TextTransparency = 0.2,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = ErrorFrame,
    })

    local ErrorButtonsDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, -48),
        Size = UDim2.new(1, -30, 0, 1),
        Visible = false,
        Parent = ErrorFrame,
    })

    local ErrorButtonsHolder = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 42),
        Visible = false,
        Parent = ErrorFrame,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = ErrorButtonsHolder,
    })
    New("UIPadding", {
        PaddingTop = UDim.new(0, 5),
        PaddingBottom = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 15),
        Parent = ErrorButtonsHolder,
    })

    function Loading:UpdateLayout()
        if Loading.IsError then
            Loading:RecalculateErrorHeight()
            
            if PopCatLoaderIcon then PopCatLoaderIcon.Visible = false end
            if PopCatDonutImage then PopCatDonutImage.Visible = false end
            Loading.StoppedSpinning = true
            
            Container.Visible = true
            ErrorFrame.Visible = true
            
            if MainCorner then
                MainCorner.CornerRadius = UDim.new(0, Library.CornerRadius)
            end
            
            local FinalWidth = Loading.WindowWidth
            local FinalHeight = Loading.WindowErrorHeight
            
            TweenService:Create(MainFrame, Library.TweenInfo, { Size = UDim2.fromOffset(FinalWidth, FinalHeight) }):Play()
            TweenService:Create(Container, Library.TweenInfo, { Size = UDim2.new(1, 0, 1, 0) }):Play()
        else
            if PopCatLoaderIcon then PopCatLoaderIcon.Visible = true end
            Loading.StoppedSpinning = false
            
            Container.Visible = false
            ErrorFrame.Visible = false
            
            if MainCorner then
                MainCorner.CornerRadius = UDim.new(0.5, 0)
            end
            
            TweenService:Create(MainFrame, Library.TweenInfo, { Size = UDim2.fromOffset(64, 64) }):Play()
        end
    end

    --// Content Page \\--
    function Loading:RecalculateLoadingHeight()
    end

    function Loading:SetMessage(Text)
    end

    function Loading:SetDescription(Text)
    end

    function Loading:SetLoadingIcon(Icon)
    end

    function Loading:SetLoadingIconTweenTime(TweenTime)
    end

    function Loading:SetLoadingIconColor(Color)
    end

    function Loading:SetCurrentStep(Step)
        Loading.CurrentStep = math.clamp(Step, 0, Loading.TotalSteps)
    end

    function Loading:SetTotalSteps(Steps)
        Loading.TotalSteps = Steps
        Loading:SetCurrentStep(Loading.CurrentStep)
    end

    --// Size \\--
    function Loading:SetWindowHeight(Height)
        Loading.WindowHeight = Height
        Loading:UpdateLayout()
    end

    function Loading:SetWindowWidth(Width)
        Loading.WindowWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetContentWidth(Width)
        Loading.ContentWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetSidebarWidth(Width)
        Loading.SidebarWidth = Width
        Loading:UpdateLayout()
    end

    --// Sidebar \\--
    function Loading:ShowSidebarPage(Bool)
        Loading.ShowSidebar = Bool
    end

    --// Error Page \\--
    function Loading:ShowErrorPage(Enabled)
        Loading.IsError = Enabled
        ErrorFrame.Visible = Enabled

        Loading:UpdateLayout()
    end

    function Loading:RecalculateErrorHeight()
        local TargetWidth = (Loading.ShowSidebar and Loading.ContentWidth or Loading.WindowWidth) - 30
        local _, ErrorY = Library:GetTextBounds(ErrorLabel.Text, Library.Scheme.Font, 14, TargetWidth)

        ErrorLabel.Size = UDim2.new(1, -30, 0, ErrorY)

        local HasButtons = ErrorButtonsHolder.Visible
        local RequiredHeight =
              49                        -- TopBar
            + 15                        -- Padding Top
            + 18                        -- Title Height
            + 6                         -- Padding between Title and Label
            + ErrorY                    -- Label Height
            + 15                        -- Padding between Label and Buttons
            + (HasButtons and 48 or 0)  -- Buttons Area

        Loading.WindowErrorHeight = RequiredHeight 
    end

    function Loading:SetErrorMessage(Text)
        ErrorLabel.Text = Text
        Loading:UpdateLayout()
    end

    function Loading:SetErrorButtons(Buttons)
        assert(typeof(Buttons) == "table", "Buttons must be a table")

        for _, button in ErrorButtonsHolder:GetChildren() do
            if button:IsA("Frame") then 
                button:Destroy() 
            end
        end

        local HasButtons = GetTableSize(Buttons) > 0
        ErrorButtonsHolder.Visible = HasButtons
        ErrorButtonsDivider.Visible = HasButtons

        for Idx, ButtonInfo in Buttons do
            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                Parent = ErrorButtonsHolder,
            })
            
            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"
            
            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", { 
                    CornerRadius = UDim.new(0, Library.CornerRadius), 
                    Parent = TextBtn 
                })
            )

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or Idx,
                TextColor3 = TextColor,
                TextSize = 14,
                Parent = TextBtn,
            })
            
            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Loading)
                end
            end)
        end

        Loading:UpdateLayout()
    end

    --// Destroy/Continue \\--
    function Loading:Destroy()
        if RotationTween then
            RotationTween:Cancel()
        end

        Loading.EatingDonut = true

        local function performBite(size, donutSize, offset)
            if not PopCatLoaderIcon then return end
            
            local origClips = MainFrame.ClipsDescendants
            MainFrame.ClipsDescendants = false

            PopCatLoaderIcon.Image = CustomImageManager.GetAsset("PopCatOpen")

            local donutCount = 8
            local activeDonuts = {}

            for i = 1, donutCount do
                local angle = math.rad(math.random(0, 360))
                local startRadius = math.random(55, 85)
                local startX = math.cos(angle) * startRadius
                local startY = math.sin(angle) * startRadius

                local miniDonut = New("ImageLabel", {
                    Name = "MiniDonut",
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, startX, 0.5, startY),
                    Size = UDim2.fromOffset(0, 0),
                    Image = CustomImageManager.GetAsset("PopCatDonut"),
                    ZIndex = 4,
                    Parent = MainFrame,
                })

                table.insert(activeDonuts, miniDonut)

                task.spawn(function()
                    task.wait((i - 1) * 0.04)
                    if Loading.Destroyed or not miniDonut.Parent then return end

                    local duration = math.random(300, 420) / 1000

                    TweenService:Create(miniDonut, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.fromOffset(donutSize, donutSize)
                    }):Play()
                    task.wait(0.08)

                    TweenService:Create(miniDonut, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        Position = UDim2.fromScale(0.5, 0.5),
                        Size = UDim2.fromOffset(0, 0),
                        Rotation = math.random(180, 540) * (math.random(1, 2) == 1 and 1 or -1)
                    }):Play()

                    task.wait(duration)
                    miniDonut:Destroy()
                end)
            end

            task.wait(0.8)

            PopCatLoaderIcon.Image = CustomImageManager.GetAsset("PopCatIdleClosed")

            TweenService:Create(MainFrame, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), {
                Size = UDim2.fromOffset(size, size)
            }):Play()

            for j = 1, 8 do
                local crumb = New("Frame", {
                    BackgroundColor3 = Color3.fromRGB(120, 68, 33),
                    BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(math.random(2, 4), math.random(2, 4)),
                    ZIndex = 4,
                    Parent = MainFrame,
                })
                local angle = math.rad(math.random(0, 360))
                local force = math.random(15, 30)
                local targetX = math.cos(angle) * force
                local targetY = math.sin(angle) * force
                TweenService:Create(crumb, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Position = UDim2.new(0.5, targetX, 0.5, targetY),
                    Size = UDim2.fromOffset(0, 0),
                    BackgroundTransparency = 1,
                }):Play()
                task.delay(0.4, function()
                    crumb:Destroy()
                end)
            end
            task.wait(0.25)
            MainFrame.ClipsDescendants = origClips
        end

        performBite(76, 24, 50)

        TweenService:Create(MainFrame, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.fromOffset(0, 0)
        }):Play()
        task.wait(0.15)

        ScreenGui:Destroy()
        Loading.Destroyed = true
        Library.ActiveLoading = nil

        if Library.FABContainer and Library.FABButton then
            Library.FABContainer.Visible = true
            Library.FABButton.Visible = true
            Library.FABButton.Size = UDim2.fromOffset(0, 0)
            TweenService:Create(Library.FABButton, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(48, 48)
            }):Play()
        end

        if Library.MainFrame then
            Library.MainFrame.Visible = false
            Library.Toggled = false
        end
    end

    Loading.Continue = Loading.Destroy;

    if Library.Toggle and Library.Toggled and Library.Unloaded ~= true then
        Library:Toggle(false)
    end

    Loading:SetCurrentStep(Loading.CurrentStep)

    Library.ActiveLoading = Loading
    return Loading
end

local function OnPlayerChange()
    if Library.Unloaded then
        return
    end

    local PlayerList, ExcludedPlayerList = GetPlayers(), GetPlayers(true)
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Player" then
            Dropdown:SetValues(Dropdown.ExcludeLocalPlayer and ExcludedPlayerList or PlayerList)
        end
    end
end

local function OnTeamChange()
    if Library.Unloaded then
        return
    end

    local TeamList = GetTeams()
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Team" then
            Dropdown:SetValues(TeamList)
        end
    end
end

Library:GiveSignal(Players.PlayerAdded:Connect(OnPlayerChange))
Library:GiveSignal(Players.PlayerRemoving:Connect(OnPlayerChange))

Library:GiveSignal(Teams.ChildAdded:Connect(OnTeamChange))
Library:GiveSignal(Teams.ChildRemoved:Connect(OnTeamChange))

--// Collapsible Widget Feature \\--
local WidgetClass = {}
WidgetClass.__index = WidgetClass

function Library:CreateWidget(Config)
    Config = Library:Validate(Config, {
        Title = "",
        Position = UDim2.new(1, -255, 0, 90),
        Width = 240,
        Visible = false,
    })

    local Widget = setmetatable({}, WidgetClass)
    Widget.Config = Config
    Widget.Rows = {}
    Widget.Expanded = true
    Widget.Visible = Config.Visible

    local ScreenGui = New("ScreenGui", {
        Name = "ObsidianWidget_" .. (Config.Title ~= "" and Config.Title or "Unnamed"),
        DisplayOrder = 995,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    ParentUI(ScreenGui)
    Widget.ScreenGui = ScreenGui

    local Container = New("Frame", {
        Name = "Container",
        Size = UDim2.new(0, Config.Width, 0, 0),
        Position = Config.Position,
        BackgroundColor3 = "MainColor",
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.Y,
        Visible = Config.Visible,
        Parent = ScreenGui,
    })
    Widget.Container = Container

    local Corner = New("UICorner", {
        CornerRadius = UDim.new(0, 8),
        Parent = Container,
    })

    local Stroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Transparency = 0.5,
        Parent = Container,
    })

    local ListLayout = New("UIListLayout", {
        Padding = UDim.new(0, 4),
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Container,
    })

    local Padding = New("UIPadding", {
        PaddingTop = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 6),
        PaddingRight = UDim.new(0, 6),
        Parent = Container,
    })

    if Config.Title ~= "" then
        local Header = New("Frame", {
            Name = "Header",
            Size = UDim2.new(1, 0, 0, 24),
            BackgroundTransparency = 1,
            Parent = Container,
        })
        
        local TitleLabel = New("TextLabel", {
            Name = "TitleText",
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = Config.Title:upper(),
            TextColor3 = "AccentColor",
            TextSize = 12,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = Header,
        })
        
        local HeaderDivider = New("Frame", {
            Name = "Divider",
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            Parent = Header,
            Position = UDim2.new(0, 0, 1, 0),
        })
    end

    local ToggleButton = New("ImageButton", {
        Name = "Toggle",
        Size = UDim2.fromOffset(20, 36),
        Position = UDim2.new(1, Config.Position.X.Offset - 20, Config.Position.Y.Scale, Config.Position.Y.Offset + 10),
        BackgroundColor3 = "MainColor",
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ImageColor3 = "FontColor",
        Visible = Config.Visible,
        Parent = ScreenGui,
    })
    Widget.ToggleButton = ToggleButton

    local ToggleCorner = New("UICorner", {
        CornerRadius = UDim.new(0, 6),
        Parent = ToggleButton,
    })

    local ToggleStroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Transparency = 0.5,
        Parent = ToggleButton,
    })

    local chevronRight = Library:GetCustomIcon("chevron-right")
    if chevronRight then
        ToggleButton.Image = chevronRight.Url
        ToggleButton.ImageRectOffset = chevronRight.ImageRectOffset
        ToggleButton.ImageRectSize = chevronRight.ImageRectSize
    end

    ToggleButton.MouseButton1Click:Connect(function()
        Widget:SetExpanded(not Widget.Expanded)
    end)

    table.insert(Library.UnloadSignals, {
        Disconnect = function()
            Widget:Destroy()
        end
    })

    return Widget
end

function WidgetClass:SetExpanded(State)
    self.Expanded = State
    
    local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local targetPos
    local targetTogglePos
    
    local chevronLeft = Library:GetCustomIcon("chevron-left")
    local chevronRight = Library:GetCustomIcon("chevron-right")
    
    if State then
        self.Container.Visible = true
        targetPos = self.Config.Position
        targetTogglePos = UDim2.new(1, self.Config.Position.X.Offset - 20, self.Config.Position.Y.Scale, self.Config.Position.Y.Offset + 10)
        if chevronRight then
            self.ToggleButton.Image = chevronRight.Url
            self.ToggleButton.ImageRectOffset = chevronRight.ImageRectOffset
            self.ToggleButton.ImageRectSize = chevronRight.ImageRectSize
        end
    else
        targetPos = UDim2.new(1, 0, self.Config.Position.Y.Scale, self.Config.Position.Y.Offset)
        targetTogglePos = UDim2.new(1, -20, self.Config.Position.Y.Scale, self.Config.Position.Y.Offset + 10)
        if chevronLeft then
            self.ToggleButton.Image = chevronLeft.Url
            self.ToggleButton.ImageRectOffset = chevronLeft.ImageRectOffset
            self.ToggleButton.ImageRectSize = chevronLeft.ImageRectSize
        end
    end
    
    TweenService:Create(self.Container, tweenInfo, { Position = targetPos }):Play()
    TweenService:Create(self.ToggleButton, tweenInfo, { Position = targetTogglePos }):Play()
end

function WidgetClass:SetVisible(State)
    self.Visible = State
    self.ScreenGui.Enabled = State
    self.ToggleButton.Visible = State
end

function WidgetClass:AddRow(Id, RowConfig)
    RowConfig = Library:Validate(RowConfig, {
        Icon = nil,
        Text = "",
        Value = "",
        Color = Color3.fromRGB(240, 240, 240),
    })

    if self.Rows[Id] then
        self:UpdateRow(Id, RowConfig)
        return
    end

    local Row = New("Frame", {
        Name = Id,
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = "OutlineColor",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = self.Container,
    })

    local RowCorner = New("UICorner", {
        CornerRadius = UDim.new(0, 4),
        Parent = Row,
    })

    local IconImage = New("ImageLabel", {
        Name = "Icon",
        Position = UDim2.new(0, 6, 0.5, -10),
        Size = UDim2.new(0, 20, 0, 20),
        BackgroundTransparency = 1,
        Visible = false,
        Parent = Row,
    })

    local NameLabel = New("TextLabel", {
        Name = "Name",
        Position = UDim2.new(0, 32, 0, 0),
        Size = UDim2.new(0.5, -32, 1, 0),
        BackgroundTransparency = 1,
        Text = RowConfig.Text,
        TextColor3 = "FontColor",
        TextSize = 13,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Row,
    })

    local ValueLabel = New("TextLabel", {
        Name = "Value",
        Position = UDim2.new(0.5, 0, 0, 0),
        Size = UDim2.new(0.5, -6, 1, 0),
        BackgroundTransparency = 1,
        Text = RowConfig.Value,
        TextColor3 = RowConfig.Color,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = Row,
    })

    if RowConfig.Icon then
        local customIcon = Library:GetCustomIcon(RowConfig.Icon)
        if customIcon then
            IconImage.Image = customIcon.Url
            IconImage.ImageRectOffset = customIcon.ImageRectOffset
            IconImage.ImageRectSize = customIcon.ImageRectSize
            IconImage.ImageColor3 = RowConfig.Color or Color3.fromRGB(255, 255, 255)
            IconImage.Visible = true
        end
        NameLabel.Position = UDim2.new(0, 32, 0, 0)
        NameLabel.Size = UDim2.new(0.5, -32, 1, 0)
    else
        IconImage.Visible = false
        NameLabel.Position = UDim2.new(0, 6, 0, 0)
        NameLabel.Size = UDim2.new(0.5, -6, 1, 0)
    end

    self.Rows[Id] = {
        Frame = Row,
        Icon = IconImage,
        NameLabel = NameLabel,
        ValueLabel = ValueLabel,
    }
end

function WidgetClass:UpdateRow(Id, UpdateConfig)
    local RowData = self.Rows[Id]
    if not RowData then return end

    if UpdateConfig.Text ~= nil then
        RowData.NameLabel.Text = UpdateConfig.Text
    end

    if UpdateConfig.Value ~= nil then
        RowData.ValueLabel.Text = UpdateConfig.Value
    end

    if UpdateConfig.Color ~= nil then
        RowData.ValueLabel.TextColor3 = UpdateConfig.Color
        if RowData.Icon.Visible then
            RowData.Icon.ImageColor3 = UpdateConfig.Color
        end
    end

    if UpdateConfig.Icon ~= nil then
        local customIcon = Library:GetCustomIcon(UpdateConfig.Icon)
        if customIcon then
            RowData.Icon.Image = customIcon.Url
            RowData.Icon.ImageRectOffset = customIcon.ImageRectOffset
            RowData.Icon.ImageRectSize = customIcon.ImageRectSize
            RowData.Icon.Visible = true
            RowData.NameLabel.Position = UDim2.new(0, 32, 0, 0)
            RowData.NameLabel.Size = UDim2.new(0.5, -32, 1, 0)
        else
            RowData.Icon.Visible = false
            RowData.NameLabel.Position = UDim2.new(0, 6, 0, 0)
            RowData.NameLabel.Size = UDim2.new(0.5, -6, 1, 0)
        end
    end
end

function WidgetClass:RemoveRow(Id)
    local RowData = self.Rows[Id]
    if RowData then
        pcall(function() RowData.Frame:Destroy() end)
        self.Rows[Id] = nil
    end
end

function WidgetClass:Clear()
    for Id, RowData in pairs(self.Rows) do
        pcall(function() RowData.Frame:Destroy() end)
    end
    table.clear(self.Rows)
end

function WidgetClass:Destroy()
    self:Clear()
    pcall(function() self.ScreenGui:Destroy() end)
end

function Library:Prompt(Info)
    Info = Info or {}
    local title = Info.Title or "Notification"
    local desc = Info.Description or ""
    local buttons = Info.Buttons or {
        {
            Text = "OK",
            Color = Color3.fromRGB(0, 180, 90),
            Callback = function() end
        }
    }
    
    local LocalPlayer = game:GetService("Players").LocalPlayer
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "LibraryPrompt"
    screenGui.ResetOnSpawn = false
    
    local playerGui = LocalPlayer:WaitForChild("PlayerGui", 5)
    if playerGui then
        screenGui.Parent = playerGui
    else
        screenGui.Parent = game:GetService("CoreGui")
    end
    
    local Overlay = New("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = "DarkColor",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        Active = true,
        ZIndex = 9000,
        Parent = screenGui,
    })
    
    local DialogFrame = New("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(340, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 9001,
        Parent = Overlay,
    })
    
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius or 6),
            Parent = DialogFrame,
        })
    )
    Library:AddOutline(DialogFrame)
    
    local InnerContainer = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 9002,
        Parent = DialogFrame,
    })
    
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 15),
        PaddingLeft = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 15),
        PaddingTop = UDim.new(0, 15),
        Parent = InnerContainer,
    })
    
    New("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = InnerContainer,
    })
    
    local HeaderContainer = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 1,
        ZIndex = 9002,
        Parent = InnerContainer,
    })
    
    New("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = HeaderContainer,
    })
    
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 5),
        Parent = HeaderContainer,
    })
    
    local TitleRow = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 1,
        ZIndex = 9002,
        Parent = HeaderContainer,
    })
    
    New("UIListLayout", {
        Padding = UDim.new(0, 6),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = TitleRow,
    })
    
    local TitleLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 18),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = title,
        TextSize = 18,
        TextColor3 = "FontColor",
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamMedium,
        LayoutOrder = 2,
        ZIndex = 9002,
        Parent = TitleRow,
    })
    
    local DescriptionLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 14),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = desc,
        TextSize = 14,
        TextColor3 = "FontColor",
        TextTransparency = 0.2,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        Font = Enum.Font.GothamMedium,
        LayoutOrder = 2,
        ZIndex = 9002,
        Parent = HeaderContainer,
    })
    
    local _Sep = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 1),
        LayoutOrder = 5,
        ZIndex = 9002,
        Parent = InnerContainer,
    })
    
    local ButtonsHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 6,
        ZIndex = 9002,
        Parent = InnerContainer,
    })
    
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = ButtonsHolder,
    })
    
    New("UIPadding", {
        PaddingTop = UDim.new(0, 5),
        Parent = ButtonsHolder,
    })
    
    local buttonCount = #buttons
    local totalWidth = 340 - 30
    local availableWidth = totalWidth - ((buttonCount - 1) * 8)
    local buttonWidth = math.floor(availableWidth / buttonCount)
    
    for i, btnInfo in ipairs(buttons) do
        local ButtonContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(buttonWidth, 26),
            LayoutOrder = i,
            ZIndex = 9002,
            Parent = ButtonsHolder,
        })
        
        local TextBtn = New("TextButton", {
            BackgroundColor3 = btnInfo.Color or "MainColor",
            BackgroundTransparency = 0,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            AutoButtonColor = false,
            ZIndex = 9002,
            Parent = ButtonContainer,
        })
        Library:AddOutline(TextBtn)
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius or 6),
                Parent = TextBtn
            })
        )
        
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 15),
            PaddingRight = UDim.new(0, 15),
            Parent = TextBtn,
        })
        
        New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = btnInfo.Text or "Button",
            TextColor3 = btnInfo.TextColor or "FontColor",
            TextSize = 14,
            Font = Enum.Font.GothamMedium,
            ZIndex = 9002,
            Parent = TextBtn,
        })
        
        TextBtn.MouseButton1Click:Connect(function()
            screenGui:Destroy()
            if btnInfo.Callback then
                pcall(btnInfo.Callback)
            end
        end)
    end
    return screenGui
end

print("bobcat")
getgenv().Library = Library
return Library