-- Tower Heroes Hub | Decks and settings
-- File storage is optional. Without it, settings and decks last for this session.
if not game:IsLoaded() then game.Loaded:Wait() end
if game.GameId ~= 1531130248 then return end
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Http=game:GetService("HttpService")
local UIS=game:GetService("UserInputService")
local player=Players.LocalPlayer
while not player do task.wait(); player=Players.LocalPlayer end
local pg=player:WaitForChild("PlayerGui",20)
if not pg then warn("TowerHub: PlayerGui was not ready."); return end
local function startupNotice(message)
    warn("TowerHub: "..message)
    local notice=Instance.new("ScreenGui")
    notice.Name="TowerHubStartupNotice"; notice.ResetOnSpawn=false
    local text=Instance.new("TextLabel")
    text.Size=UDim2.new(.8,0,0,60); text.Position=UDim2.new(.1,0,.08,0)
    text.BackgroundColor3=Color3.fromRGB(35,42,55); text.TextColor3=Color3.new(1,1,1)
    text.TextWrapped=true; text.TextSize=15; text.Text="TowerHub: "..message
    text.Parent=notice; notice.Parent=pg
    task.delay(9,function() notice:Destroy() end)
end
local deadline=os.clock()+35
local function readyChild(parent,name)
    if not parent then return nil end
    local found=parent:FindFirstChild(name)
    if found then return found end
    local remaining=deadline-os.clock()
    if remaining<=0 then return nil end
    return parent:WaitForChild(name,remaining)
end
local gameStuff=readyChild(workspace,"GameStuff")
local dataFolder=readyChild(gameStuff,"Data")
local data=readyChild(dataFolder,player.Name)
local troops=readyChild(data,"Troops")
local modules=readyChild(RS,"Troops")
local events=readyChild(RS,"Events")
local maps=readyChild(RS,"Maps")
if not data or not troops or not modules or not events or not maps then
    startupNotice("Game data did not load. Try again after entering the lobby or match.")
    return
end
local previous=pg:FindFirstChild("TowerHub")
if previous then previous:Destroy() end
local oldPrompt=pg:FindFirstChild("TowerHubFollowPrompt")
if oldPrompt then oldPrompt:Destroy() end
local legacy=pg:FindFirstChild("TowerDecks")
if legacy then legacy:Destroy() end
local equipRemote=events:FindFirstChild("EquipTroop")
local deckFile="TowerDecks_"..player.UserId..".json"
local settingsFile="TowerHubSettings_"..player.UserId..".json"
local memoryFiles={}
local fileReadable=type(readfile)=="function"
local fileWritable=type(writefile)=="function"
local function readJSON(path)
    if memoryFiles[path] then return memoryFiles[path] end
    local ok,v=pcall(function()
        if fileReadable then return Http:JSONDecode(readfile(path)) end
        return nil
    end)
    if ok and type(v)=="table" then return v end
    return {}
end
local function saveJSON(path,value)
    memoryFiles[path]=value
    if not fileWritable then return true end
    return pcall(function() writefile(path,Http:JSONEncode(value)) end)
end

local themes={
    Slate={bg={24,29,39},panel={33,40,53},card={44,53,69},accent={105,167,255}},
    Violet={bg={28,22,42},panel={40,30,59},card={56,42,78},accent={174,130,255}},
    Ocean={bg={15,31,39},panel={22,44,54},card={31,60,72},accent={57,211,210}},
    Rose={bg={38,23,32},panel={52,31,44},card={72,43,60},accent={255,125,170}},
    Ember={bg={36,26,21},panel={50,36,28},card={70,49,37},accent={255,173,91}}
}
local saved=readJSON(settingsFile)
local settings={
    autoSkipWave=saved.autoSkipWave==true,
    autoPickupMaterials=saved.autoPickupMaterials==true,
    autoReady=saved.autoReady==true,
    alwaysRunMacro=saved.alwaysRunMacro==true,
    autoMacroName=type(saved.autoMacroName)=="string" and saved.autoMacroName or "",
    pendingReplay=saved.pendingReplay==true,
    fastUpgrades=saved.fastUpgrades~=false,
    endMode=({Off=true,Lobby=true,Replay=true})[saved.endMode] and saved.endMode or "Off",
    replayDifficulty=({Easy=true,Medium=true,Hard=true})[saved.replayDifficulty] and saved.replayDifficulty or "Easy",
    theme=themes[saved.theme] and saved.theme or "Slate",
    antiAfk=saved.antiAfk~=false,
    map=type(saved.map)=="string" and saved.map or "",
    difficulty=({Easy=true,Medium=true,Hard=true})[saved.difficulty] and saved.difficulty or "Easy",
    skipReveal=saved.skipReveal~=false,
    shopChoice=type(saved.shopChoice)=="string" and saved.shopChoice or "",
    buyCount=math.clamp(math.floor(tonumber(saved.buyCount) or 3),1,50),
    reserve=math.max(0,math.floor(tonumber(saved.reserve) or 0)),
    x=math.clamp(tonumber(saved.x) or .5,.05,.95),
    y=math.clamp(tonumber(saved.y) or .5,.05,.95),
    minimized=saved.minimized==true
}
local function saveSettings() return saveJSON(settingsFile,settings) end
local function color(t) return Color3.fromRGB(t[1],t[2],t[3]) end
local ink=Color3.fromRGB(236,242,252)
local dim=Color3.fromRGB(155,170,192)
local danger=Color3.fromRGB(168,64,84)
local roles=setmetatable({},{__mode="k"})
local function skin(o,prop,role)
    roles[o]=roles[o] or {}
    roles[o][prop]=role
    o[prop]=color(themes[settings.theme][role])
    return o
end
local function recolor()
    for o,props in pairs(roles) do
        if o.Parent then
            for prop,role in pairs(props) do o[prop]=color(themes[settings.theme][role]) end
        end
    end
end
local function make(class,props,parent)
    local o=Instance.new(class)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end
local function round(o,r) make("UICorner",{CornerRadius=UDim.new(0,r)},o) end
local function label(parent,str,x,y,w,h,size,col,bold)
    return make("TextLabel",{BackgroundTransparency=1,Text=str,Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,h),TextSize=size,TextColor3=col or ink,
        Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},parent)
end
local function frame(parent,x,y,w,h,role)
    local f=make("Frame",{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BorderSizePixel=0},parent)
    skin(f,"BackgroundColor3",role); round(f,10)
    return f
end
local function button(parent,str,x,y,w,h,role)
    local b=make("TextButton",{Text=str,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BorderSizePixel=0,TextColor3=ink,TextSize=13,Font=Enum.Font.GothamBold,
        AutoButtonColor=true},parent)
    skin(b,"BackgroundColor3",role or "card"); round(b,8)
    return b
end
local function textbox(parent,placeholder,x,y,w,h)
    local b=make("TextBox",{Text="",PlaceholderText=placeholder,ClearTextOnFocus=false,
        Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BorderSizePixel=0,
        TextColor3=ink,PlaceholderColor3=dim,TextSize=13,Font=Enum.Font.Gotham,
        TextXAlignment=Enum.TextXAlignment.Left},parent)
    skin(b,"BackgroundColor3","card"); round(b,8)
    make("UIPadding",{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,8)},b)
    return b
end
local function scroll(parent,x,y,w,h)
    return make("ScrollingFrame",{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,
        ScrollBarImageColor3=dim,CanvasSize=UDim2.new()},parent)
end

local gui=make("ScreenGui",{Name="TowerHub",ResetOnSpawn=false,IgnoreGuiInset=true,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling},pg)
local root=make("Frame",{Size=UDim2.fromOffset(680,462),AnchorPoint=Vector2.new(.5,.5),
    Position=UDim2.fromScale(settings.x,settings.y),BorderSizePixel=0,Active=true},gui)
skin(root,"BackgroundColor3","bg"); round(root,14)
local stroke=make("UIStroke",{Thickness=1,Transparency=.25},root)
skin(stroke,"Color","accent")
local scale=make("UIScale",{Scale=1},root)
local compact=false
local layout,redraw,clampPosition
local function resize()
    local camera=workspace.CurrentCamera
    if camera then
        local v=camera.ViewportSize
        local touch=UIS.TouchEnabled and (not UIS.KeyboardEnabled or v.Y<600)
        local small=touch and v.X/v.Y<1.45
        local changed=small~=compact
        compact=small
        scale.Scale=small and math.max(.25,math.min(2,(v.X*.96)/496,(v.Y*.90)/620))
            or (touch and math.max(.25,math.min(2,(v.X*.96)/680,(v.Y*.90)/462)))
            or math.max(.25,math.min(2,(v.X*.60)/680,(v.Y*.76)/462))
        if changed and layout then
            layout()
            if redraw then redraw() end
            if clampPosition then task.defer(clampPosition) end
        end
    end
end
resize()
local connections={}
local function on(signal,fn)
    local c=signal:Connect(fn); table.insert(connections,c); return c
end
on(game:GetService("RunService").Heartbeat,resize)
local header=make("Frame",{Size=UDim2.fromOffset(680,49),BackgroundTransparency=1,Active=true},root)
local dots={}
for i=1,3 do
    local d=make("Frame",{Position=UDim2.fromOffset(14+(i-1)*15,17),
        Size=UDim2.fromOffset(10,10),BorderSizePixel=0},header)
    skin(d,"BackgroundColor3","accent"); round(d,10); dots[i]=d
end
label(header,"Tower Hub",68,5,140,24,18,ink,true)
local subtitle=label(header,"CONTROL PANEL",69,28,140,15,10,dim,true)
local coinChip=button(header,"Coins",312,9,139,30,"panel")
local eventChip=button(header,"Event",459,9,151,30,"panel")
local minimize=button(header,"−",620,9,43,30,"card")
local sidebar=frame(root,12,50,174,399,"panel")
local main=frame(root,196,50,472,399,"panel")
label(sidebar,"NAVIGATION",10,8,148,21,10,dim,true)
local navDeck=button(sidebar,"Decks",9,32,156,34,"accent")
local navMaps=button(sidebar,"Maps",9,71,156,34,"card")
local navCollection=button(sidebar,"Collection",9,110,156,32,"card")
local navShop=button(sidebar,"Shop",9,146,156,32,"card")
local navGame=button(sidebar,"Macro",9,176,156,32,"card")
local navSettings=button(sidebar,"Settings",9,212,156,32,"card")
local navMaterials=button(sidebar,"Materials",9,180,156,26,"card")
local navCrafting=button(sidebar,"Crafting",9,210,156,26,"card")
local navScripts=button(sidebar,"Smurfs Scripts",9,219,156,26,"card")
local navCredits=button(sidebar,"Credits",9,246,156,23,"card")
local navStats=button(sidebar,"Player Stats",9,184,156,20,"card")
local savedLabel=label(sidebar,"SAVED DECKS",10,249,122,22,10,dim,true)
local add=button(sidebar,"+",135,249,29,25,"accent")
local deckSearch=textbox(sidebar,"Find deck",9,252,156,29)
local deckList=scroll(sidebar,9,286,156,101)
local deckPage=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1},main)
local settingsPage=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},main)
local mapsPage=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},main)
local collectionPage=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},main)
local shopPage=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},main)
local gamePage=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},main)
local craftingPage=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},main)
local materialsPage=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},main)
local scriptsPage=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},main)
local creditsPage=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},main)
local statsPage=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},main)
label(mapsPage,"Maps",14,8,300,28,21,ink,true)
local mapSearch=textbox(mapsPage,"Search maps",14,41,444,31)
local mapList=scroll(mapsPage,14,82,211,303)
local mapDetail=make("Frame",{Position=UDim2.fromOffset(235,82),Size=UDim2.fromOffset(223,303),
    BackgroundTransparency=1},mapsPage)
local mapImage=make("ImageLabel",{Position=UDim2.fromOffset(0,0),Size=UDim2.fromOffset(223,90),
    BackgroundTransparency=1,ScaleType=Enum.ScaleType.Crop},mapDetail)
round(mapImage,8)
local mapTitle=label(mapDetail,"Select a map",0,94,223,25,15,ink,true)
local mapMeta=label(mapDetail,"",0,119,223,20,11,dim,false)
local diffButtons={}
for i,d in ipairs({"Easy","Medium","Hard"}) do
    diffButtons[d]=button(mapDetail,d,(i-1)*75,145,70,32,"card")
end
local joinMap=button(mapDetail,"Join lobby",0,186,223,34,"card")
local autoStart=button(mapDetail,"Auto start",0,225,223,34,"accent")
local mapStatus=label(mapDetail,"",0,261,223,40,11,dim,false)
mapStatus.TextWrapped=true
local title=label(deckPage,"Decks",14,8,430,28,21,ink,true)
local favorite=button(deckPage,"Favorite",309,8,149,28,"card")
local nameBox=textbox(deckPage,"Deck name",14,42,444,31)
nameBox.TextEditable=false
local slotsFrame=make("Frame",{Position=UDim2.fromOffset(14,81),Size=UDim2.fromOffset(444,246),
    BackgroundTransparency=1},deckPage)
local equip=button(deckPage,"Equip",14,335,139,33,"accent")
local edit=button(deckPage,"Edit",162,335,139,33,"card")
local delete=button(deckPage,"Delete",310,335,148,33,"card")
local status=label(deckPage,"",15,373,440,20,11,dim,false)
local picker=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},main)
label(picker,"Choose a tower",14,8,340,28,19,ink,true)
local back=button(picker,"Back",391,9,67,27,"card")
local heroSearch=textbox(picker,"Search towers",14,42,444,31)
local heroList=scroll(picker,14,82,444,303)
label(settingsPage,"Settings",14,8,430,29,21,ink,true)
label(settingsPage,"Hub color",14,43,430,23,13,dim,true)
local themeNames={"Slate","Violet","Ocean","Rose","Ember"}
local themeButtons={}
for i,n in ipairs(themeNames) do
    local b=button(settingsPage,n,14+(i-1)*89,72,82,32,"card")
    roles[b]=nil
    b.BackgroundColor3=color(themes[n].accent)
    b.TextColor3=Color3.fromRGB(17,24,36)
    themeButtons[n]=b
end
local anti=button(settingsPage,"",14,122,444,40,"card")
local reset=button(settingsPage,"Reset hub position",14,170,444,36,"card")
local unload=button(settingsPage,"Close hub",14,214,444,36,"card")
local fastUpgrades=button(settingsPage,"",14,258,444,36,"card")
local settingsNote=label(settingsPage,"",14,306,442,75,12,dim,false)
settingsNote.TextWrapped=true
settingsNote.TextYAlignment=Enum.TextYAlignment.Top
local function settingsText()
    anti.Text="Anti AFK     •     "..(settings.antiAfk and "ON" or "OFF")
    fastUpgrades.Text="Fast macro upgrades     •     "..(settings.fastUpgrades and "ON" or "OFF")
    settingsNote.Text="Fast upgrades spend mana as soon as earlier recorded actions finish."..((fileReadable and fileWritable) and "" or "\nFile storage unavailable. Decks and settings last for this session.")
end
settingsText()
local minimized=settings.minimized
local function place(o,x,y,w,h)
    o.Position=UDim2.fromOffset(x,y); o.Size=UDim2.fromOffset(w,h)
end
layout=function()
    local width=compact and 496 or 680
    local height=compact and 620 or 462
    root.Size=UDim2.fromOffset(minimized and 250 or width,minimized and 49 or height)
    header.Size=UDim2.fromOffset(minimized and 250 or width,49)
    place(minimize,minimized and 196 or width-60,9,43,30)
    coinChip.Visible=not minimized; eventChip.Visible=not minimized
    if compact then
        place(coinChip,208,9,103,30); place(eventChip,315,9,112,30)
    else
        place(coinChip,312,9,139,30); place(eventChip,459,9,151,30)
    end
    sidebar.Visible=not minimized; main.Visible=not minimized
    if compact then
        place(sidebar,12,50,472,158); place(main,12,214,472,399)
        place(navDeck,8,6,110,32); place(navMaps,123,6,110,32)
        place(navCollection,238,6,110,32); place(navShop,353,6,110,32)
        place(navGame,8,42,110,32); place(navMaterials,123,42,110,32)
        place(navCrafting,238,42,110,32); place(navStats,353,42,110,32)
        place(navScripts,8,78,150,32); place(navSettings,164,78,150,32); place(navCredits,320,78,144,32)
        place(add,437,119,29,33)
        for _,b in ipairs({navDeck,navMaps,navCollection,navShop,navGame,navMaterials,navCrafting,navScripts,navSettings,navCredits,navStats}) do b.TextSize=11 end
        place(deckSearch,9,119,129,33); place(deckList,145,119,285,33)
        savedLabel.Visible=false
        deckList.ScrollingDirection=Enum.ScrollingDirection.X
    else
        place(sidebar,12,50,174,399); place(main,196,50,472,399)
        place(navDeck,9,30,156,20); place(navMaps,9,52,156,20)
        place(navCollection,9,74,156,20); place(navShop,9,96,156,20)
        place(navGame,9,118,156,20); place(navMaterials,9,140,156,20)
        place(navCrafting,9,162,156,20); place(navStats,9,184,156,20)
        place(navScripts,9,206,156,20); place(navSettings,9,228,156,20); place(navCredits,9,250,156,20)
        place(add,135,272,29,25); place(savedLabel,10,272,122,22)
        place(deckSearch,9,300,156,29); place(deckList,9,334,156,53)
        for _,b in ipairs({navDeck,navMaps,navCollection,navShop,navGame,navMaterials,navCrafting,navScripts,navSettings,navCredits,navStats}) do b.TextSize=12 end
        savedLabel.Visible=true
        deckList.ScrollingDirection=Enum.ScrollingDirection.Y
    end
end
clampPosition=function()
    local camera=workspace.CurrentCamera
    if not camera then return end
    local v=camera.ViewportSize
    local size=root.AbsoluteSize
    local x=math.clamp(settings.x*v.X,math.min(size.X/2,v.X/2),math.max(v.X-size.X/2,v.X/2))
    local y=math.clamp(settings.y*v.Y,math.min(size.Y/2,v.Y/2),math.max(v.Y-size.Y/2,v.Y/2))
    root.Position=UDim2.fromOffset(x,y)
end
local function setMinimized(v)
    minimized=v; settings.minimized=v
    layout()
    minimize.Text=v and "+" or "−"
    task.defer(clampPosition)
end
setMinimized(minimized)
on(minimize.Activated,function() setMinimized(not minimized); saveSettings() end)
local dragging,dragStart,centerStart=false,nil,nil
on(header.InputBegan,function(e)
    if e.UserInputType==Enum.UserInputType.MouseButton1 or e.UserInputType==Enum.UserInputType.Touch then
        dragging=true; dragStart=e.Position
        centerStart=root.AbsolutePosition+root.AbsoluteSize/2
    end
end)
on(UIS.InputChanged,function(e)
    if not dragging or (e.UserInputType~=Enum.UserInputType.MouseMovement and e.UserInputType~=Enum.UserInputType.Touch) then return end
    local cam=workspace.CurrentCamera
    if not cam then return end
    local v=cam.ViewportSize
    local delta=e.Position-dragStart
    settings.x=math.clamp((centerStart.X+delta.X)/v.X,0,1)
    settings.y=math.clamp((centerStart.Y+delta.Y)/v.Y,0,1)
    clampPosition()
end)
on(UIS.InputEnded,function(e)
    if e.UserInputType==Enum.UserInputType.MouseButton1 or e.UserInputType==Enum.UserInputType.Touch then
        if dragging then dragging=false; saveSettings() end
    end
end)
on(UIS.InputBegan,function(e,processed)
    if not processed and e.KeyCode==Enum.KeyCode.RightShift then root.Visible=not root.Visible end
end)
saveSettings() -- Drop the old auto-execute setting from the saved file.
on(anti.Activated,function() settings.antiAfk=not settings.antiAfk; saveSettings(); settingsText() end)
on(fastUpgrades.Activated,function() settings.fastUpgrades=not settings.fastUpgrades; saveSettings(); settingsText() end)
on(reset.Activated,function()
    settings.x,settings.y=.5,.5; clampPosition(); saveSettings()
end)
local VirtualUser=game:GetService("VirtualUser")
on(player.Idled,function()
    if not settings.antiAfk then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button2Down(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
        task.wait(.15)
        VirtualUser:Button2Up(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
    end)
end)
for n,b in pairs(themeButtons) do
    on(b.Activated,function() settings.theme=n; recolor(); saveSettings() end)
end
local openMaps,openCollection,openShop,openMaterials,openCrafting,openMaterialSearch,closeRewards,openStats
local function page(which)
    deckPage.Visible=which=="Decks"
    settingsPage.Visible=which=="Settings"
    mapsPage.Visible=which=="Maps"
    collectionPage.Visible=which=="Collection"
    shopPage.Visible=which=="Shop"
    gamePage.Visible=which=="Macro"
    if which~="Maps" and closeRewards then closeRewards() end
    craftingPage.Visible=which=="Crafting"
    skin(navCrafting,"BackgroundColor3",which=="Crafting" and "accent" or "card")
    materialsPage.Visible=which=="Materials"
    scriptsPage.Visible=which=="Scripts"
    creditsPage.Visible=which=="Credits"
    statsPage.Visible=which=="Stats"
    skin(navStats,"BackgroundColor3",which=="Stats" and "accent" or "card")
    skin(navCredits,"BackgroundColor3",which=="Credits" and "accent" or "card")
    skin(navScripts,"BackgroundColor3",which=="Scripts" and "accent" or "card")
    skin(navMaterials,"BackgroundColor3",which=="Materials" and "accent" or "card")
    picker.Visible=false
    skin(navDeck,"BackgroundColor3",which=="Decks" and "accent" or "card")
    skin(navMaps,"BackgroundColor3",which=="Maps" and "accent" or "card")
    skin(navSettings,"BackgroundColor3",which=="Settings" and "accent" or "card")
    skin(navCollection,"BackgroundColor3",which=="Collection" and "accent" or "card")
    skin(navShop,"BackgroundColor3",which=="Shop" and "accent" or "card")
    skin(navGame,"BackgroundColor3",which=="Macro" and "accent" or "card")
    if which=="Maps" and openMaps then openMaps() end
    if which=="Collection" and openCollection then openCollection() end
    if which=="Shop" and openShop then openShop() end
    if which=="Materials" and openMaterials then openMaterials() end
    if which=="Crafting" and openCrafting then openCrafting() end
    if which=="Stats" and openStats then openStats() end
end
on(navDeck.Activated,function() page("Decks") end)
on(navMaps.Activated,function() page("Maps") end)
on(navSettings.Activated,function() page("Settings") end)
on(navCollection.Activated,function() page("Collection") end)
on(navShop.Activated,function() page("Shop") end)
on(navGame.Activated,function() page("Macro") end)
on(navMaterials.Activated,function() page("Materials") end)
on(navCrafting.Activated,function() page("Crafting") end)
on(navScripts.Activated,function() page("Scripts") end)
on(navCredits.Activated,function() page("Credits") end)
on(navStats.Activated,function() page("Stats") end)
on(coinChip.Activated,function() page("Shop") end)
on(eventChip.Activated,function() page("Shop") end)
page("Decks")
-- The catalog includes the hub loader and the bundled standalone scripts.
;(function()
    label(scriptsPage,"Smurfs Scripts",14,8,310,28,21,ink,true)
    local requestButton=button(scriptsPage,"Request",345,8,113,28,"card")
    local search=textbox(scriptsPage,"Search games or scripts",14,42,444,31)
    local catalogList=scroll(scriptsPage,14,82,444,278)
    local catalogStatus=label(scriptsPage,"",14,369,444,22,11,dim,false)
    local entries={
        {name="Tower Heroes Hub",game="Tower Heroes",placeId=4646477729,description="Decks, macros, maps and collection",
            source="loadstring(game:HttpGet('https://raw.githubusercontent.com/TowerHeroesHub/Scripts/refs/heads/main/TowerHub.luau'))()"}
    }
    local function showCatalog()
        for _,o in ipairs(catalogList:GetChildren()) do
            if o:IsA("GuiObject") then o:Destroy() end
        end
        local count=0
        local query=search.Text:lower()
        for _,entry in ipairs(entries) do
            if (entry.game.." "..entry.name.." "..entry.description):lower():find(query,1,true) then
                local col=count%2
                local row=math.floor(count/2)
                local card=frame(catalogList,col*218,row*194,211,187,"card")
                local picture=make("ImageLabel",{Position=UDim2.fromOffset(7,7),Size=UDim2.fromOffset(197,105),
                    BackgroundColor3=color(themes[settings.theme].bg),BorderSizePixel=0,
                    ScaleType=Enum.ScaleType.Crop,
                    Image="rbxthumb://type=GameThumbnail&id="..entry.placeId.."&w=384&h=216"},card)
                round(picture,7)
                label(card,entry.game,9,115,193,19,12,dim,true)
                label(card,entry.name,9,134,193,21,13,ink,true)
                local copy=button(card,"Copy script",9,157,193,25,"accent")
                copy.Activated:Connect(function()
                    if type(setclipboard)~="function" then
                        catalogStatus.Text="Clipboard unavailable in this executor."; return
                    end
                    local ok=pcall(setclipboard,entry.source)
                    catalogStatus.Text=ok and ("Copied "..entry.name) or "Could not copy the script."
                end)
                count+=1
            end
        end
        catalogList.CanvasSize=UDim2.fromOffset(0,math.ceil(count/2)*194)
        catalogStatus.Text=count.." scripts"
    end
    on(search:GetPropertyChangedSignal("Text"),showCatalog)
    showCatalog()
    local requestPanel=frame(scriptsPage,0,0,472,399,"panel")
    requestPanel.Active=true; requestPanel.Visible=false
    label(requestPanel,"Request a game script",14,8,320,28,19,ink,true)
    local back=button(requestPanel,"Back",383,8,75,28,"card")
    label(requestPanel,"Game name",14,48,430,20,12,dim,true)
    local gameName=textbox(requestPanel,"e.g. Tower Heroes",14,71,444,32)
    label(requestPanel,"What should the script do?",14,112,430,20,12,dim,true)
    local details=textbox(requestPanel,"Describe the features",14,135,444,92)
    details.MultiLine=true; details.TextWrapped=true; details.TextYAlignment=Enum.TextYAlignment.Top
    local prepare=button(requestPanel,"Prepare GitHub request",14,238,444,34,"accent")
    local link=textbox(requestPanel,"Request link appears here",14,280,444,32)
    local status=label(requestPanel,"Submit the request on GitHub after copying the link.",14,320,444,58,12,dim,false)
    status.TextWrapped=true; status.TextYAlignment=Enum.TextYAlignment.Top
    on(requestButton.Activated,function() requestPanel.Visible=true end)
    on(back.Activated,function() requestPanel.Visible=false end)
    on(prepare.Activated,function()
        local gameTitle=gameName.Text:match("^%s*(.-)%s*$"):sub(1,80)
        if gameTitle=="" then status.Text="Enter a game name first."; return end
        local body="Game: "..gameTitle.."\n\nRequested features:\n"..details.Text:sub(1,500)
        local url="https://github.com/TowerHeroesHub/Scripts/issues/new?title="..
            Http:UrlEncode("Game request: "..gameTitle).."&body="..Http:UrlEncode(body)
        link.Text=url
        local copied=type(setclipboard)=="function" and pcall(setclipboard,url)
        status.Text=copied and "Link copied. Open it in your browser and submit on GitHub."
            or "Select and copy the link, then submit it on GitHub."
    end)
end)()

;(function()
    label(creditsPage,"Credits",14,8,430,28,21,ink,true)
    local profile=frame(creditsPage,14,49,444,200,"card")
    local avatar=make("ImageLabel",{Position=UDim2.fromOffset(12,14),Size=UDim2.fromOffset(112,112),
        BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,
        Image="rbxthumb://type=AvatarHeadShot&id=1948512051&w=150&h=150"},profile)
    round(avatar,10)
    label(profile,"Hub creator",139,18,290,23,13,dim,true)
    label(profile,"pro_thebest14",139,43,290,30,19,ink,true)
    label(profile,"Roblox User ID  •  1948512051",139,77,290,22,12,dim,false)
    local copyProfile=button(profile,"Copy Roblox profile link",12,139,420,36,"accent")
    local creditStatus=label(creditsPage,"",14,259,444,25,12,dim,false)
    copyProfile.Activated:Connect(function()
        if type(setclipboard)~="function" then
            creditStatus.Text="Clipboard unavailable. Profile ID: 1948512051"; return
        end
        local ok=pcall(setclipboard,"https://www.roblox.com/users/1948512051/profile")
        creditStatus.Text=ok and "Profile link copied." or "Could not copy the profile link."
    end)
end)()

local function copySlots(src)
    local out={}
    for i=1,5 do out[i]=type(src[i])=="string" and src[i] or "" end
    return out
end
local function slotOf(name)
    local v=troops:FindFirstChild(name)
    if v and (v:IsA("NumberValue") or v:IsA("IntValue")) then return v.Value end
    return nil
end
local function currentSlots()
    local out={"","","","",""}
    for _,v in ipairs(troops:GetChildren()) do
        if (v:IsA("NumberValue") or v:IsA("IntValue")) and v.Value>=1 and v.Value<=5 then
            out[v.Value]=v.Name
        end
    end
    return out
end
local decks={}
for _,d in ipairs(readJSON(deckFile)) do
    if type(d)=="table" and type(d.name)=="string" and type(d.slots)=="table" then
        table.insert(decks,{name=d.name:sub(1,24),slots=copySlots(d.slots),favorite=d.favorite==true})
    end
end
if #decks==0 then table.insert(decks,{name="Current loadout",slots=currentSlots()}) end
local selected,editing,draft,picking,busy,confirm=1,false,nil,nil,false,false
local function message(s) status.Text=s end
local function clear(f)
    for _,v in ipairs(f:GetChildren()) do if v:IsA("GuiObject") then v:Destroy() end end
end
local icons={}
local function iconFor(name)
    if icons[name] then return icons[name] end
    local result={}
    local mod=modules:FindFirstChild(name)
    if mod and mod:IsA("ModuleScript") then
        local ok,t=pcall(require,mod)
        if ok and type(t)=="table" then
            local box=t.IconBox or {}
            local stage=t.Stages and t.Stages[1] or {}
            result={image=box.Image or stage.Image,offset=box.Offset or Vector2.new(50,80),
                size=box.Size or Vector2.new(800,800)}
        end
    end
    icons[name]=result
    return result
end
local function portrait(parent,name,x,y,size)
    local image=make("ImageLabel",{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(size,size),
        BorderSizePixel=0,BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit},parent)
    round(image,7)
    if name~="" then
        local info=iconFor(name)
        if info.image then
            image.Image="rbxassetid://"..tostring(info.image)
            image.ImageRectOffset=info.offset or Vector2.zero
            image.ImageRectSize=info.size or Vector2.zero
        end
    end
    return image
end
local render, populateHeroes
render=function()
    clear(deckList)
    local count=0
    local order={}
    for i=1,#decks do table.insert(order,i) end
    table.sort(order,function(a,b)
        if (decks[a].favorite==true)~=(decks[b].favorite==true) then
            return decks[a].favorite==true
        end
        return a<b
    end)
    for _,i in ipairs(order) do
        local d=decks[i]
        if d.name:lower():find(deckSearch.Text:lower(),1,true) then
            local b=button(deckList,(d.favorite and "★ " or "")..d.name,compact and count*133 or 0,compact and 0 or count*34,
                compact and 128 or 151,compact and 32 or 29,i==selected and "accent" or "card")
            count+=1
            b.Activated:Connect(function()
                if busy then return end
                selected=i; editing=false; draft=nil; picking=nil; confirm=false
                page("Decks"); render(); message("Deck selected")
            end)
        end
    end
    deckList.CanvasSize=compact and UDim2.fromOffset(count*133,0) or UDim2.fromOffset(0,count*34)
    local d=editing and draft or decks[selected]
    favorite.Text=not editing and d and d.favorite and "★ Favorited" or "☆ Favorite"
    skin(favorite,"BackgroundColor3",not editing and d and d.favorite and "accent" or "card")
    nameBox.Text=d and d.name or ""
    nameBox.TextEditable=editing
    clear(slotsFrame)
    for i=1,5 do
        local name=d and d.slots[i] or ""
        local row=button(slotsFrame,"",0,(i-1)*49,444,44,"card")
        portrait(row,name,5,3,38)
        label(row,"SLOT "..i,51,3,70,16,9,dim,true)
        label(row,name~="" and name or "Empty slot",51,19,340,22,14,ink,true)
        if editing then label(row,"Edit ›",392,10,48,24,11,dim,true) end
        row.Activated:Connect(function()
            if not editing or busy then return end
            picking=i; deckPage.Visible=false; picker.Visible=true
            heroSearch.Text=""
            -- The picker is populated below.
            populateHeroes()
        end)
    end
    edit.Text=editing and "Save" or "Edit"
    delete.Text=editing and "Cancel" or (confirm and "Confirm delete" or "Delete")
    equip.Text=busy and "Applying…" or "Equip"
end
redraw=render
populateHeroes=function()
    clear(heroList)
    local names={""}
    for _,v in ipairs(troops:GetChildren()) do
        if (v:IsA("NumberValue") or v:IsA("IntValue")) and modules:FindFirstChild(v.Name)
            and v.Name:lower():find(heroSearch.Text:lower(),1,true) then
            table.insert(names,v.Name)
        end
    end
    table.sort(names)
    for i,name in ipairs(names) do
        local col=(i-1)%3
        local row=math.floor((i-1)/3)
        local b=button(heroList,"",col*147,row*102,139,95,"card")
        portrait(b,name,43,4,53)
        local l=label(b,name=="" and "Clear slot" or name,4,61,131,29,12,ink,true)
        l.TextXAlignment=Enum.TextXAlignment.Center
        b.Activated:Connect(function()
            if not editing or not draft or not picking then return end
            if name~="" then
                for j=1,5 do
                    if j~=picking and draft.slots[j]==name then
                        heroSearch.PlaceholderText="Already in another slot"; return
                    end
                end
            end
            draft.slots[picking]=name; picking=nil
            picker.Visible=false; deckPage.Visible=true; render()
        end)
    end
    heroList.CanvasSize=UDim2.fromOffset(0,math.ceil(#names/3)*102)
end
on(heroSearch:GetPropertyChangedSignal("Text"),function()
    if picker.Visible then populateHeroes() end
end)
on(back.Activated,function() picking=nil; picker.Visible=false; deckPage.Visible=true end)
on(deckSearch:GetPropertyChangedSignal("Text"),function() render() end)
on(favorite.Activated,function()
    if busy or editing or not decks[selected] then return end
    local d=decks[selected]
    local old=d.favorite
    d.favorite=not d.favorite
    if not saveJSON(deckFile,decks) then d.favorite=old; message("File save failed"); return end
    render(); message(d.favorite and "Deck favorited" or "Favorite removed")
end)
on(nameBox:GetPropertyChangedSignal("Text"),function()
    if editing and draft then draft.name=nameBox.Text:sub(1,24) end
end)
on(add.Activated,function()
    if busy then return end
    page("Decks"); selected=0; editing=true; confirm=false
    draft={name="Deck "..(#decks+1),slots={"","","","",""}}
    render(); message("Choose slots, then save")
end)
on(edit.Activated,function()
    if busy then return end
    confirm=false
    if editing and draft then
        local n=nameBox.Text:match("^%s*(.-)%s*$"):sub(1,24)
        draft.name=n~="" and n or "Deck"
        if selected==0 then table.insert(decks,draft); selected=#decks else decks[selected]=draft end
        editing=false; draft=nil
        local ok=saveJSON(deckFile,decks); render(); message(ok and "Deck saved" or "File save failed")
    elseif decks[selected] then
        editing=true; draft={name=decks[selected].name,slots=copySlots(decks[selected].slots),
            favorite=decks[selected].favorite==true}
        render(); message("Select a slot or rename the deck")
    end
end)
on(delete.Activated,function()
    if busy then return end
    if editing then
        editing=false; draft=nil; if selected==0 then selected=math.min(1,#decks) end
        render(); message("Edit cancelled"); return
    end
    if not decks[selected] then return end
    if not confirm then confirm=true; render(); message("Press Confirm delete to remove"); return end
    table.remove(decks,selected); selected=math.min(selected,#decks)
    confirm=false
    local ok=saveJSON(deckFile,decks); render(); message(ok and "Deck deleted" or "File save failed")
end)
local function waitSlot(name,slot)
    local deadline=os.clock()+4
    repeat
        if not gui.Parent then return false end
        if slotOf(name)==slot then return true end
        task.wait(.15)
    until os.clock()>deadline
    return false
end
on(equip.Activated,function()
    if busy or editing or not decks[selected] then return end
    if not equipRemote then message("Deck changes are available in the lobby."); return end
    local target=copySlots(decks[selected].slots)
    local wanted={}
    for i,n in ipairs(target) do
        if n~="" then
            if wanted[n] or slotOf(n)==nil or not modules:FindFirstChild(n) then
                message("Invalid or unowned tower: "..n); return
            end
            wanted[n]=i
        end
    end
    local level=data:FindFirstChild("Level")
    if target[5]~="" and level and level.Value<15 then message("Slot 5 unlocks at level 15"); return end
    busy=true; render(); message("Applying deck…")
    task.spawn(function()
        local ok,err=pcall(function()
            for _,v in ipairs(troops:GetChildren()) do
                if not gui.Parent then return end
                if (v:IsA("NumberValue") or v:IsA("IntValue")) and v.Value>=1 and v.Value<=5
                    and wanted[v.Name]~=v.Value then
                    local mod=modules:FindFirstChild(v.Name)
                    assert(mod and equipRemote:InvokeServer(mod),"Unequip rejected: "..v.Name)
                    assert(waitSlot(v.Name,0),"Unequip not confirmed: "..v.Name)
                end
            end
            for i,n in ipairs(target) do
                if not gui.Parent then return end
                if n~="" and slotOf(n)~=i then
                    assert(equipRemote:InvokeServer(modules:FindFirstChild(n),i),"Equip rejected: "..n)
                    assert(waitSlot(n,i),"Equip not confirmed: "..n)
                end
            end
        end)
        busy=false
        if gui.Parent then render(); message(ok and "Deck equipped" or tostring(err):sub(1,65)) end
    end)
end)
-- Map catalog comes from the same modules used by the game's lobby menu.
local mapModules=RS:WaitForChild("Maps")
local serverData=RS:FindFirstChild("ServerData")
local lobbyEvent=RS:WaitForChild("Events"):FindFirstChild("PrivateServerEvent")
local catalog,chosen={},nil
local catalogReady,catalogLoading=false,false
local mapBusy,operation=false,0
local difficulties={"Easy","Medium","Hard"}
local difficultyIndex={Easy=2,Medium=3,Hard=4}
local function mapAllowed(entry)
    local info=entry.info
    local level=data:FindFirstChild("Level")
    if level and (info.MinLvl or 0)>level.Value then return false,"Level "..info.MinLvl end
    if info.BadgeMap or info.BadgeOnly then
        local badges=data:FindFirstChild("Badges")
        local found=false
        for _,id in pairs(info.Badge or {}) do
            if badges and badges:FindFirstChild(tostring(id)) then found=true end
        end
        if not found then return false,"Badge required" end
    end
    return true,""
end
local function updateDetail()
    for d,b in pairs(diffButtons) do skin(b,"BackgroundColor3",d==settings.difficulty and "accent" or "card") end
    if not chosen then
        mapTitle.Text="Select a map"; mapMeta.Text=""; mapImage.Image=""; return
    end
    local info=chosen.info
    mapTitle.Text=info.Title or chosen.module.Name
    local allowed,reason=mapAllowed(chosen)
    mapMeta.Text=allowed and ("Campaign  •  Lv. "..tostring(info.MinLvl or 0)) or reason
    local img=tostring(info.Image or "")
    mapImage.Image=img~="" and (img:find("rbxassetid://",1,true) and img or "rbxassetid://"..img) or ""
end
local function drawMaps()
    clear(mapList)
    local n=0
    for _,entry in ipairs(catalog) do
        local titleText=entry.info.Title or entry.module.Name
        if titleText:lower():find(mapSearch.Text:lower(),1,true) then
            local allowed=mapAllowed(entry)
            local b=button(mapList,(allowed and "" or "🔒 ")..titleText,0,n*36,204,32,
                entry==chosen and "accent" or "card")
            b.TextTruncate=Enum.TextTruncate.AtEnd
            n+=1
            b.Activated:Connect(function()
                if mapBusy then return end
                chosen=entry; settings.map=entry.module.Name; saveSettings()
                drawMaps(); updateDetail(); mapStatus.Text=""
            end)
        end
    end
    mapList.CanvasSize=UDim2.fromOffset(0,n*36)
end
openMaps=function()
    if catalogReady then drawMaps(); updateDetail(); return end
    if catalogLoading then return end
    catalogLoading=true
    mapStatus.Text="Loading maps…"
    task.spawn(function()
        local children=mapModules:GetChildren()
        for i,mod in ipairs(children) do
            if mod:IsA("ModuleScript") then
                local ok,info=pcall(require,mod)
                if ok and type(info)=="table" and info.Title and info.MapModule
                    and not info.Hidden and not info.Contributor and not info.Random then
                    local entry={module=mod,info=info}
                    table.insert(catalog,entry)
                    if mod.Name==settings.map then chosen=entry end
                end
            end
            if i%5==0 then task.wait() end
        end
        table.sort(catalog,function(a,b) return a.info.Title:lower()<b.info.Title:lower() end)
        if not chosen then
            for _,entry in ipairs(catalog) do if entry.module.Name=="AlienAttack" then chosen=entry; break end end
        end
        chosen=chosen or catalog[1]
        catalogReady,catalogLoading=true,false
        mapStatus.Text=#catalog.." maps available"
        if gui.Parent then drawMaps(); updateDetail() end
    end)
end
on(mapSearch:GetPropertyChangedSignal("Text"),function() if catalogReady then drawMaps() end end)
for d,b in pairs(diffButtons) do
    on(b.Activated,function()
        if mapBusy then return end
        settings.difficulty=d; saveSettings(); updateDetail()
    end)
end
local function currentLobby()
    local menu=pg:FindFirstChild("Menu")
    local info=menu and menu:FindFirstChild("Info")
    local current=info and info:FindFirstChild("CurrentServer")
    return current and current.Value or nil
end
local function ownsLobby(s)
    local owner=s and s:FindFirstChild("Owner")
    return owner and tostring(owner.Value)==player.Name
end
local function matches(s,entry,difficulty)
    local m=s:FindFirstChild("MapModule")
    local mode=s:FindFirstChild("Mode")
    local diff=s:FindFirstChild("setDiff")
    return m and m.Value==entry.module and mode and mode.Value=="Challenge Mode"
        and (not difficulty or (diff and diff.Value==difficulty))
end
local function waitLobby(test,token,seconds)
    local untilTime=os.clock()+seconds
    repeat
        if not gui.Parent or operation~=token then return nil end
        local result=test()
        if result then return result end
        task.wait(.25)
    until os.clock()>untilTime
    return nil
end
local function finishMap(token,msg)
    if operation~=token then return end
    mapBusy=false; autoStart.Text="Auto start"; joinMap.Text="Join lobby"
    mapStatus.Text=msg
end
local function beginMap(join)
    if not serverData or not lobbyEvent then mapStatus.Text="Map controls are available in the lobby."; return end
    if mapBusy then
        operation+=1; mapBusy=false
        autoStart.Text="Auto start"; joinMap.Text="Join lobby"
        mapStatus.Text="Stopped. Check your lobby in the game menu."
        return
    end
    if not chosen then mapStatus.Text="Select a map first"; return end
    local allowed,reason=mapAllowed(chosen)
    if not allowed then mapStatus.Text=reason; return end
    if currentLobby() then mapStatus.Text="Leave your current lobby first"; return end
    mapBusy=true; operation+=1
    local token,entry,difficulty=operation,chosen,settings.difficulty
    autoStart.Text="Cancel"; joinMap.Text="Cancel"
    mapStatus.Text=join and "Looking for a matching lobby…" or "Creating your lobby…"
    task.spawn(function()
        local ok,err=pcall(function()
            if join then
                local found
                for _,s in ipairs(serverData:GetChildren()) do
                    local public=s:FindFirstChild("Public")
                    local players=s:FindFirstChild("Players")
                    local max=s:FindFirstChild("MaxPlayers")
                    if matches(s,entry,difficulty) and public and public.Value and players and max
                        and #players:GetChildren()<max.Value then found=s; break end
                end
                if not found then finishMap(token,"No matching public lobby"); return end
                lobbyEvent:FireServer("Join",{Creator=found.Name})
                local joined=waitLobby(function() return currentLobby()==found and found or nil end,token,10)
                finishMap(token,joined and "Joined lobby" or "Join not confirmed")
                return
            end
            local before={}
            for _,s in ipairs(serverData:GetChildren()) do before[s]=true end
            lobbyEvent:FireServer("Create",{Mode="Challenge Mode",Map=entry.module})
            local lobby=waitLobby(function()
                for _,s in ipairs(serverData:GetChildren()) do
                    if not before[s] and ownsLobby(s) and matches(s,entry,nil) then return s end
                end
                return nil
            end,token,12)
            if not lobby then finishMap(token,"Lobby creation not confirmed"); return end
            mapStatus.Text="Setting "..difficulty.."…"
            lobbyEvent:FireServer("Difficulty",difficultyIndex[difficulty])
            local set=waitLobby(function() return matches(lobby,entry,difficulty) and lobby or nil end,token,8)
            if not set then finishMap(token,"Difficulty not confirmed"); return end
            local players=lobby:FindFirstChild("Players")
            local minimum=lobby:FindFirstChild("MinPlayers")
            local global=lobby:FindFirstChild("GLOBAL_NUM")
            if not players or not minimum or #players:GetChildren()+(global and global.Value or 0)<minimum.Value then
                finishMap(token,"Lobby needs more players"); return
            end
            if operation~=token or not gui.Parent or not ownsLobby(lobby) then return end
            lobbyEvent:FireServer("Start")
            finishMap(token,"Start requested")
        end)
        if not ok then finishMap(token,"Lobby request failed") end
    end)
end
on(joinMap.Activated,function() beginMap(true) end)
on(autoStart.Activated,function() beginMap(false) end)

-- Currency and collection browser
local function child(o,n) return o and o:FindFirstChild(n) end
local function numberValue(o)
    return o and (o:IsA("NumberValue") or o:IsA("IntValue")) and o.Value or 0
end
local function balances()
    local event=child(data,"EventID")
    local currency=child(event,"Currency")
    local name=currency and currency.Name or "Event"
    if not currency then name="Event" end
    return numberValue(child(data,"Money")),numberValue(currency),name,event and tostring(event.Value) or ""
end
local function amount(n)
    local s=tostring(math.floor(n))
    local sign=s:sub(1,1)=="-" and "-" or ""
    if sign~="" then s=s:sub(2) end
    local reversed=s:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
    return sign..reversed
end
local function updateCurrency()
    local coins,event,name=balances()
    if name=="Currency" then name=select(4,balances())=="Christmas" and "Cookies" or "Event" end
    coinChip.Text="Coins  "..amount(coins)
    eventChip.Text=name.."  "..amount(event)
end
updateCurrency()
task.spawn(function()
    while gui.Parent do updateCurrency(); task.wait(2) end
end)

local function moduleTable(m)
    if not m or not m:IsA("ModuleScript") then return {} end
    local ok,v=pcall(require,m)
    return ok and type(v)=="table" and v or {}
end
local function imageKey(v)
    if type(v)=="table" then v=v[1] end
    return v~=nil and tostring(v) or nil
end
local towerModules={}
for _,m in ipairs(modules:GetChildren()) do
    if m:IsA("ModuleScript") and child(m,"Skins") then table.insert(towerModules,m) end
end
table.sort(towerModules,function(a,b) return a.Name:lower()<b.Name:lower() end)

;(function()
label(collectionPage,"Collection",14,8,430,28,21,ink,true)
local categories={"Tower skins","Shared","Mimics","Stickers","Profile"}
local categoryButtons={}
for i,n in ipairs(categories) do
    categoryButtons[n]=button(collectionPage,n,14+(i-1)*89,41,85,31,"card")
    categoryButtons[n].TextSize=11
end
local collectionSearch=textbox(collectionPage,"Search collection",14,78,300,31)
local filterButton=button(collectionPage,"All",320,78,138,31,"card")
local towerPrev=button(collectionPage,"‹",14,115,35,29,"card")
local towerNext=button(collectionPage,"›",423,115,35,29,"card")
local collectionInfo=label(collectionPage,"",55,115,362,29,12,dim,true)
local towerSearch=textbox(collectionPage,"Find tower",55,115,224,29)
local towerCount=label(collectionPage,"",286,115,130,29,11,dim,true)
local collectionList=scroll(collectionPage,14,150,444,205)
local prevResults=button(collectionPage,"Previous",14,363,96,28,"card")
local nextResults=button(collectionPage,"Next",362,363,96,28,"card")
local resultPage=label(collectionPage,"",119,363,233,28,12,dim,false)
resultPage.TextXAlignment=Enum.TextXAlignment.Center
local category,filter,towerIndex,resultIndex="Tower skins","All",1,1
local mimicIds={"BlastMimic","Locker","Mimic","MimicBattle","MimicBee","MimicBig",
    "MimicBot","MimicBusiness","MimicCAT","MimicCandy","MimicCrab","MimicEaster",
    "MimicFairy","MimicFish","MimicGiant","MimicGift","MimicMeta","MimicMinecart",
    "MimicXmas","Wicky","bounty_Mimic"}
local function collectRows()
    local rows,seen={},{}
    local function addRow(key,name,count,extra,picture)
        if not key or seen[key] then return end
        seen[key]=true
        table.insert(rows,{name=tostring(name or key),count=count,extra=extra,picture=picture})
    end
    if category=="Tower skins" or category=="Shared" then
        local m=category=="Tower skins" and towerModules[towerIndex] or nil
        local source=m and child(m,"Skins") or child(child(RS,"ChangeModules"),"Skins")
        for _,v in pairs(moduleTable(source)) do
            if type(v)=="table" then
                local key=imageKey(v.Image)
                local owned=key and child(child(data,"Skins"),key)
                local count=owned and (child(owned,"Count") and numberValue(child(owned,"Count")) or 1) or 0
                if owned and owned:IsA("BoolValue") and not owned.Value then count=0 end
                addRow(key,v.Name,count,v.Rarity,v.Picture or v.Image)
            end
        end
    elseif category=="Stickers" then
        local source=child(child(RS,"ChangeModules"),"Stickers")
        local owned=child(child(data,"Stickers"),"Owned")
        local stickerList=moduleTable(source).Stickers or {}
        for _,v in pairs(stickerList) do
            if type(v)=="table" then
                local key=imageKey(v.Image)
                addRow(key,v.Name,numberValue(key and child(owned,key)),v.Rarity,v.Image)
            end
        end
    elseif category=="Mimics" then
        local enemies=child(RS,"Enemies")
        local owned=child(child(data,"Enemies"),"Owned")
        local progress=child(child(data,"Enemies"),"Progress")
        for _,id in ipairs(mimicIds) do
            local stats=moduleTable(child(child(enemies,id),"Stats"))
            local p=child(progress,id)
            addRow(id,stats.Title or id,child(owned,id) and 1 or 0,
                p and ("Progress: "..tostring(p.Value)) or nil)
        end
    else
        local coins,event,eventName=balances()
        if eventName=="Currency" then eventName=select(4,balances())=="Christmas" and "Cookies" or "Event" end
        local function profileRow(name,value)
            addRow(name,name,1,tostring(value))
        end
        profileRow("Coins",amount(coins)); profileRow(eventName,amount(event))
        for _,name in ipairs({"Level","Wins"}) do profileRow(name,numberValue(child(data,name))) end
        for _,name in ipairs({"Troops","Skins","Badges","Mods","Gamepass","RecipeList","Codes"}) do
            local folder=child(data,name)
            profileRow(name.." entries",folder and #folder:GetChildren() or 0)
        end
        local stickerOwned=child(child(data,"Stickers"),"Owned")
        local enemyOwned=child(child(data,"Enemies"),"Owned")
        profileRow("Sticker entries",stickerOwned and #stickerOwned:GetChildren() or 0)
        profileRow("Enemy entries",enemyOwned and #enemyOwned:GetChildren() or 0)
    end
    table.sort(rows,function(a,b) return a.name:lower()<b.name:lower() end)
    return rows
end
local function drawCollection()
    local rows=collectRows()
    local owned,total=0,#rows
    local matches={}
    local query=collectionSearch.Text:lower()
    for _,r in ipairs(rows) do
        if r.count>0 then owned+=1 end
        if r.name:lower():find(query,1,true) and
            (filter=="All" or (filter=="Owned" and r.count>0) or (filter=="Missing" and r.count==0)) then
            table.insert(matches,r)
        end
    end
    local pages=math.max(1,math.ceil(#matches/40))
    resultIndex=math.clamp(resultIndex,1,pages)
    for n,b in pairs(categoryButtons) do skin(b,"BackgroundColor3",n==category and "accent" or "card") end
    local isTower=category=="Tower skins"
    towerPrev.Visible=isTower; towerNext.Visible=isTower
    towerSearch.Visible=isTower; towerCount.Visible=isTower; collectionInfo.Visible=not isTower
    filterButton.Visible=category~="Profile"
    local tower=towerModules[towerIndex]
    if isTower then towerSearch.Text=tower and tower.Name or ""; towerCount.Text=owned.."/"..total.." owned" end
    collectionInfo.Text=category=="Profile" and "Player data" or owned.."/"..total.." owned"
    filterButton.Text=filter
    resultPage.Text=resultIndex.." / "..pages.."  •  "..#matches.." results"
    clear(collectionList)
    local n=0
    for i=(resultIndex-1)*40+1,math.min(resultIndex*40,#matches) do
        local r=matches[i]
        local row=frame(collectionList,0,n*32,436,29,"card")
        local picture=imageKey(r.picture)
        local hasPicture=picture and picture:match("^%d+$")
        if hasPicture then
            local icon=make("ImageLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(3,2),
                Size=UDim2.fromOffset(25,25),Image="rbxassetid://"..picture},row)
            round(icon,4)
        end
        label(row,r.name,hasPicture and 34 or 9,0,hasPicture and 220 or 245,29,12,ink,true)
        local state=r.count>0 and ("Owned ×"..r.count) or "Missing"
        local detail=category=="Profile" and tostring(r.extra) or (r.extra and (state.."  •  "..tostring(r.extra)) or state)
        label(row,detail,255,0,176,29,11,dim,false)
        n+=1
    end
    if n==0 then label(collectionList,"No matching entries",4,0,400,28,12,dim,false) end
    collectionList.CanvasSize=UDim2.fromOffset(0,n*32)
    collectionList.CanvasPosition=Vector2.zero
end
openCollection=drawCollection
for n,b in pairs(categoryButtons) do
    on(b.Activated,function() category=n; filter="All"; resultIndex=1; drawCollection() end)
end
on(towerSearch.FocusLost,function()
    local query=towerSearch.Text:lower()
    for i,m in ipairs(towerModules) do
        if m.Name:lower()==query then towerIndex=i; resultIndex=1; drawCollection(); return end
    end
    for i,m in ipairs(towerModules) do
        if query~="" and m.Name:lower():find(query,1,true) then towerIndex=i; resultIndex=1; drawCollection(); return end
    end
    local m=towerModules[towerIndex]; towerSearch.Text=m and m.Name or ""
end)
on(filterButton.Activated,function()
    filter=({All="Owned",Owned="Missing",Missing="All"})[filter]
    resultIndex=1; drawCollection()
end)
on(towerPrev.Activated,function()
    if #towerModules>0 then towerIndex=(towerIndex-2)%#towerModules+1 end
    resultIndex=1; drawCollection()
end)
on(towerNext.Activated,function()
    if #towerModules>0 then towerIndex=towerIndex%#towerModules+1 end
    resultIndex=1; drawCollection()
end)
on(prevResults.Activated,function() resultIndex-=1; drawCollection() end)
on(nextResults.Activated,function() resultIndex+=1; drawCollection() end)
local searchVersion=0
on(collectionSearch:GetPropertyChangedSignal("Text"),function()
    searchVersion+=1
    local v=searchVersion
    task.delay(.2,function()
        if gui.Parent and v==searchVersion and collectionPage.Visible then resultIndex=1; drawCollection() end
    end)
end)
end)()

-- Player statistics use replicated ownership and progress data.
;(function()
    label(statsPage,"Player Stats",14,8,300,28,21,ink,true)
    local refresh=button(statsPage,"Refresh",365,8,93,28,"card")
    local cards={}
    for i,name in ipairs({"Enemy defeats","Badges (known)","Modifiers","Towers","Skins","Maps completed"}) do
        local x=((i-1)%2)*227+14
        local y=43+math.floor((i-1)/2)*47
        local card=frame(statsPage,x,y,217,41,"card")
        label(card,name,8,2,200,17,11,dim,true)
        cards[name]=label(card,"Loading…",8,18,200,21,14,ink,true)
    end
    label(statsPage,"Map completions by difficulty",14,188,444,22,13,ink,true)
    local mapList=scroll(statsPage,14,214,444,171)
    local status=label(statsPage,"",14,385,444,13,10,dim,false)
    local loading=false
    local function count(folder)
        return folder and #folder:GetChildren() or 0
    end
    local function runStats()
        if loading then return end
        loading=true; status.Text="Loading game catalogs…"
        task.spawn(function()
            local ok,err=pcall(function()
                local current=child(child(workspace:FindFirstChild("GameStuff"),"Data"),player.Name)
                assert(current,"Player data unavailable")
                local progress=child(child(current,"Enemies"),"Progress")
                local defeats=0
                if progress then
                    for _,v in ipairs(progress:GetChildren()) do defeats+=numberValue(v) end
                end
                local badges=child(current,"Badges")
                local badgeIds={}
                local function addBadge(id)
                    if type(id)=="number" or (type(id)=="string" and id:match("^%d+$")) then
                        badgeIds[tostring(id)]=true
                    elseif type(id)=="table" then
                        for _,v in pairs(id) do addBadge(v) end
                    end
                end
                if badges then for _,v in ipairs(badges:GetChildren()) do addBadge(v.Name) end end
                local rows={}
                local complete,easy,medium,hard=0,0,0,0
                local totals={Easy=0,Medium=0,Hard=0}
                local earned={Easy=0,Medium=0,Hard=0}
                local mods=maps:GetChildren()
                for i,m in ipairs(mods) do
                    if m:IsA("ModuleScript") then
                        local info=moduleTable(m)
                        if info.Title and info.MapModule and not info.Hidden and not info.Contributor and not info.Random
                            and type(info.Badge)=="table" then
                            local flags={}; local hasBadge=false; local won=false
                            for _,d in ipairs({"Easy","Medium","Hard"}) do
                                local id=info.Badge[d]
                                if id then
                                    hasBadge=true; addBadge(id); totals[d]+=1
                                    local got=badges and badges:FindFirstChild(tostring(id))~=nil
                                    flags[d]=got
                                    if got then earned[d]+=1; won=true end
                                end
                            end
                            if hasBadge then
                                if won then complete+=1 end
                                table.insert(rows,{name=info.Title,flags=flags})
                            end
                        end
                    end
                    if i%8==0 then task.wait() end
                end
                local quests=moduleTable(child(child(RS,"ChangeModules"),"Quests"))
                for _,q in pairs(quests) do if type(q)=="table" then addBadge(q.Badge) end end
                local badgeTotal=0; for _ in pairs(badgeIds) do badgeTotal+=1 end
                local modifier=moduleTable(child(child(RS,"ChangeModules"),"ModifierModule"))
                local modOk,modTotal=pcall(function() return modifier.CountMods() end)
                local skinIds={}
                local function addSkins(source)
                    for _,v in pairs(moduleTable(source)) do
                        if type(v)=="table" and v.Image and (v.Rarity or 0)<=5 then
                            local key=imageKey(v.Image)
                            if key then skinIds[key]=true end
                        end
                    end
                end
                addSkins(child(child(RS,"ChangeModules"),"Skins"))
                for i,m in ipairs(towerModules) do
                    addSkins(child(m,"Skins"))
                    if i%8==0 then task.wait() end
                end
                local skinTotal=0; for _ in pairs(skinIds) do skinTotal+=1 end
                local function ratio(a,b) return tostring(a).." / "..tostring(math.max(a,b or 0)) end
                cards["Enemy defeats"].Text=progress and tostring(math.floor(defeats)) or "Unavailable"
                cards["Badges (known)"].Text=ratio(count(badges),badgeTotal)
                cards.Modifiers.Text=modOk and type(modTotal)=="number" and ratio(count(child(current,"Mods")),modTotal)
                    or (count(child(current,"Mods")).." owned")
                cards.Towers.Text=ratio(count(child(current,"Troops")),#towerModules)
                cards.Skins.Text=ratio(count(child(current,"Skins")),skinTotal)
                cards["Maps completed"].Text=ratio(complete,#rows)
                table.sort(rows,function(a,b) return a.name:lower()<b.name:lower() end)
                for _,v in ipairs(mapList:GetChildren()) do if v:IsA("GuiObject") then v:Destroy() end end
                local function flag(f,d) return f[d]==nil and "N/A" or (f[d] and "Done" or "—") end
                for i,r in ipairs(rows) do
                    local line=frame(mapList,0,(i-1)*32,435,28,"card")
                    label(line,r.name,7,2,173,24,12,ink,true)
                    label(line,"E "..flag(r.flags,"Easy").."  M "..flag(r.flags,"Medium")..
                        "  H "..flag(r.flags,"Hard"),184,2,247,24,11,dim,false)
                end
                mapList.CanvasSize=UDim2.fromOffset(0,#rows*32)
                status.Text="Easy "..earned.Easy.."/"..totals.Easy.."  •  Medium "..earned.Medium.."/"..totals.Medium..
                    "  •  Hard "..earned.Hard.."/"..totals.Hard
            end)
            if not ok then status.Text="Stats unavailable: "..tostring(err):sub(1,70) end
            loading=false
        end)
    end
    openStats=runStats
    on(refresh.Activated,runStats)
end)()

-- Purchases use the same crate remote as the game shop. Nothing buys on launch.
;(function()
label(shopPage,"Crates & stickers",14,8,430,28,21,ink,true)
local shopSearch=textbox(shopPage,"Search shop",14,42,205,31)
local shopList=scroll(shopPage,14,82,205,300)
local shopName=label(shopPage,"Select an item",231,42,227,26,16,ink,true)
local shopCost=label(shopPage,"",231,69,227,23,12,dim,false)
label(shopPage,"Maximum purchases",231,100,227,20,12,dim,true)
local countBox=textbox(shopPage,"1–50",231,122,227,30)
label(shopPage,"Keep this balance",231,158,227,20,12,dim,true)
local reserveBox=textbox(shopPage,"Reserve",231,180,227,30)
local skipButton=button(shopPage,"",231,218,227,33,"card")
local buyButton=button(shopPage,"Start buying",231,258,227,36,"accent")
local shopStatus=label(shopPage,"",231,300,227,82,12,dim,false)
shopStatus.TextWrapped=true
shopStatus.TextYAlignment=Enum.TextYAlignment.Top
local shopEntries,shopReady,shopSelected={},{} :: any,nil
local buying,shopToken,inFlight=false,0,false
local reveal=frame(shopPage,231,300,227,78,"card")
reveal.Visible=false
local revealTitle=label(reveal,"Opening…",9,5,210,25,13,ink,true)
local revealTrack=frame(reveal,9,51,209,10,"bg")
local revealBar=frame(revealTrack,0,0,1,10,"accent")
local policyAllowed=false
local policyReady=false
local policyService=game:GetService("PolicyService")
task.spawn(function()
    local ok,info=pcall(function() return policyService:GetPolicyInfoForPlayerAsync(player) end)
    policyAllowed=ok and type(info)=="table" and info.ArePaidRandomItemsRestricted==false
    policyReady=true
    if not policyAllowed and gui.Parent then
        shopStatus.Text="Random item purchases unavailable under your account policy."
    end
end)
local function entryCurrency(info)
    if info.Currency==nil then return "Coins",numberValue(child(data,"Money")) end
    if type(info.Currency)~="table" then return nil,0 end
    local _,balance,name,id=balances()
    if tostring(info.Currency.ID)~=id then return nil,0 end
    if name=="Currency" then name=id=="Christmas" and "Cookies" or "Event" end
    return name,balance
end
local function loadShop()
    if shopReady.loaded then return end
    shopReady.loaded=true
    for _,folderName in ipairs({"Crates","StickerPacks"}) do
        local folder=child(RS,folderName)
        if folder then
            for _,m in ipairs(folder:GetChildren()) do
                if m:IsA("ModuleScript") then
                    local info=moduleTable(m)
                    local currency=entryCurrency(info)
                    if m.Name~="MaterialCrate" and info.Name and type(info.Cost)=="number" and info.Cost>=0
                        and info.Active~=false and not info.MaterialBuy and not info.Modifier and currency then
                        local e={module=m,info=info,key=folderName.."/"..m.Name}
                        table.insert(shopEntries,e)
                        if e.key==settings.shopChoice then shopSelected=e end
                    end
                end
            end
        end
    end
    table.sort(shopEntries,function(a,b) return a.info.Name:lower()<b.info.Name:lower() end)
    shopSelected=shopSelected or shopEntries[1]
end
local function shopDetail()
    if shopSelected then
        local currency,balance=entryCurrency(shopSelected.info)
        shopName.Text=shopSelected.info.Name
        shopCost.Text=currency and (amount(shopSelected.info.Cost).." "..currency.."  •  "..amount(balance).." left") or "Unavailable"
    else
        shopName.Text="No items available"; shopCost.Text=""
    end
    skipButton.Text="Skip reveal     •     "..(settings.skipReveal and "ON" or "OFF")
    buyButton.Text=buying and "Stop buying" or "Start buying"
end
local function drawShop()
    clear(shopList)
    local n=0
    for _,e in ipairs(shopEntries) do
        if e.info.Name:lower():find(shopSearch.Text:lower(),1,true) then
            local b=button(shopList,e.info.Name,0,n*35,198,31,e==shopSelected and "accent" or "card")
            b.TextTruncate=Enum.TextTruncate.AtEnd
            b.Activated:Connect(function()
                if buying then return end
                shopSelected=e; settings.shopChoice=e.key; saveSettings(); drawShop(); shopDetail()
            end)
            n+=1
        end
    end
    shopList.CanvasSize=UDim2.fromOffset(0,n*35)
end
openShop=function()
    if not shopReady.showHistory then
        local toggle=button(shopPage,"History",340,8,118,28,"card")
        local historyList=scroll(shopPage,14,42,205,340)
        historyList.Visible=false
        local history,skins,stickers={},{},{}
        local prepared=false
        local rarityNames={"Common","Uncommon","Rare","Legendary","Mythic"}
        local function showHistory(visible)
            historyList.Visible=visible
            shopList.Visible=not visible
            shopSearch.Visible=not visible
            toggle.Text=visible and "Shop items" or "History"
        end
        shopReady.showHistory=showHistory
        toggle.Activated:Connect(function() showHistory(not historyList.Visible) end)
        shopReady.prepare=function()
            if prepared then return end
            local shared=moduleTable(child(child(RS,"ChangeModules"),"Skins"))
            for _,v in pairs(shared) do
                if type(v)=="table" and imageKey(v.Image) then
                    skins[imageKey(v.Image)]={data=v,hero="All heroes (wrap)"}
                end
            end
            for i,m in ipairs(towerModules) do
                for _,v in pairs(moduleTable(child(m,"Skins"))) do
                    if type(v)=="table" and imageKey(v.Image) and not skins[imageKey(v.Image)] then
                        skins[imageKey(v.Image)]={data=v,hero=m.Name}
                    end
                end
                if i%10==0 then task.wait() end
            end
            local list=moduleTable(child(child(RS,"ChangeModules"),"Stickers")).Stickers or {}
            for _,v in pairs(list) do
                if type(v)=="table" and imageKey(v.Image) then stickers[imageKey(v.Image)]=v end
            end
            prepared=true
        end
        shopReady.record=function(entries,target)
            if type(entries)~="table" then return end
            local results=entries.Image and {entries} or entries
            local pack=target.info.Sticker==true
            for _,entry in ipairs(results) do
                if type(entry)=="table" and entry.Image then
                    local key=imageKey(entry.Image)
                    local skinInfo=not pack and skins[key] or nil
                    local info=pack and stickers[key] or (skinInfo and skinInfo.data)
                    local rarity=info and info.Rarity or entry.Rarity
                    local rarityText=(rarity==0 and "Common") or rarityNames[rarity]
                        or (rarity and ("Rarity "..tostring(rarity)) or "Unknown rarity")
                    table.insert(history,1,{
                        name=info and info.Name or ("Unknown reward ("..tostring(key)..")"),
                        hero=pack and "Sticker" or (skinInfo and skinInfo.hero or "Unknown hero"),
                        rarity=rarityText, picture=info and (info.Picture or info.Image)
                    })
                end
            end
            while #history>100 do table.remove(history) end
            clear(historyList)
            for i,item in ipairs(history) do
                local row=frame(historyList,0,(i-1)*61,199,57,"card")
                local pic=imageKey(item.picture)
                local inset=8
                if pic and pic:match("^%d+$") then
                    local icon=make("ImageLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(4,6),
                        Size=UDim2.fromOffset(24,24),Image="rbxassetid://"..pic},row)
                    round(icon,4); inset=33
                end
                label(row,item.name,inset,2,194-inset,19,12,ink,true)
                label(row,item.hero,8,21,186,17,11,dim,false)
                label(row,item.rarity,8,38,186,17,11,dim,true)
            end
            historyList.CanvasSize=UDim2.fromOffset(0,#history*61)
            historyList.CanvasPosition=Vector2.zero
            showHistory(true)
        end
    end
    loadShop(); countBox.Text=tostring(settings.buyCount); reserveBox.Text=tostring(settings.reserve)
    drawShop(); shopDetail()
    if policyReady and not policyAllowed then shopStatus.Text="Random item purchases unavailable under your account policy." end
end
on(shopSearch:GetPropertyChangedSignal("Text"),drawShop)
on(skipButton.Activated,function()
    settings.skipReveal=not settings.skipReveal; saveSettings(); shopDetail()
end)
on(countBox.FocusLost,function()
    settings.buyCount=math.clamp(math.floor(tonumber(countBox.Text) or 3),1,50)
    countBox.Text=tostring(settings.buyCount); saveSettings()
end)
on(reserveBox.FocusLost,function()
    settings.reserve=math.max(0,math.floor(tonumber(reserveBox.Text) or 0))
    reserveBox.Text=tostring(settings.reserve); saveSettings()
end)
on(buyButton.Activated,function()
    if buying then
        buying=false; shopToken+=1
        shopStatus.Text="Stopped. An in-flight purchase may still finish."
        shopDetail(); return
    end
    if not policyReady then shopStatus.Text="Checking account policy…"; return end
    if not policyAllowed then shopStatus.Text="Purchases unavailable under account policy."; return end
    if inFlight then shopStatus.Text="Waiting for the previous purchase to finish."; return end
    if not shopSelected then shopStatus.Text="Select an item first."; return end
    settings.buyCount=math.clamp(math.floor(tonumber(countBox.Text) or 3),1,50)
    settings.reserve=math.max(0,math.floor(tonumber(reserveBox.Text) or 0))
    countBox.Text=tostring(settings.buyCount); reserveBox.Text=tostring(settings.reserve)
    saveSettings()
    local target,limit,reserve=shopSelected,settings.buyCount,settings.reserve
    buying=true; shopToken+=1
    local token=shopToken
    shopDetail()
    task.spawn(function()
        local completed=0
        local reason="Limit reached"
        if shopReady.prepare then
            shopStatus.Text="Loading reward details…"
            pcall(shopReady.prepare)
        end
        local remote=child(child(RS,"Events"),"BuyCrate")
        for i=1,limit do
            if not gui.Parent or not buying or shopToken~=token then return end
            local currency,balance=entryCurrency(target.info)
            if not currency or target.info.Active==false then reason="Item unavailable"; break end
            if balance-target.info.Cost<reserve then reason="Reserve reached"; break end
            if not remote or not remote:IsA("RemoteFunction") then reason="Shop unavailable"; break end
            shopStatus.Text="Buying "..i.." / "..limit.."…"
            inFlight=true
            local ok,entries=pcall(function() return remote:InvokeServer(tostring(target.module)) end)
            inFlight=false
            if not ok or not entries then reason="Purchase rejected or failed"; break end
            completed+=1
            if not gui.Parent then return end
            if shopReady.record then pcall(shopReady.record,entries,target) end
            if shopToken~=token then return end
            if not settings.skipReveal then
                reveal.Visible=true
                revealTitle.Text="Opened "..target.info.Name
                revealBar.Size=UDim2.fromOffset(1,10)
                for step=1,15 do
                    if not gui.Parent or shopToken~=token then reveal.Visible=false; return end
                    revealBar.Size=UDim2.fromOffset(209*step/15,10)
                    task.wait(.1)
                end
                reveal.Visible=false
            end
            if i<limit then task.wait(3) end
        end
        if shopToken~=token or not gui.Parent then return end
        buying=false; shopDetail()
        shopStatus.Text=reason.."  •  "..completed.." purchased"
    end)
end)
end)()

-- Match controls and local macro files.
local function setupGameTab()
    local g=workspace:WaitForChild("GameStuff")
    local events=RS:WaitForChild("Events")
    local function value(parent,name,fallback)
        local o=parent and parent:FindFirstChild(name)
        return o and o:IsA("ValueBase") and o.Value or fallback
    end
    local function inElevator() return value(g,"InElevator",false)==true end
    local function complete() return value(g,"Complete",false)==true end
    local matchStarted=false
    local function active()
        if inElevator() or complete() then matchStarted=false; return false end
        if value(g,"Wave",0)>0 then matchStarted=true end
        return matchStarted
    end
    local function remote(name) return events:FindFirstChild(name) end
    local function fire(name,...)
        local r=remote(name)
        if not r or not r:IsA("RemoteEvent") then return false end
        return pcall(function(...) r:FireServer(...) end,...)
    end
    label(gamePage,"Macro",14,8,280,28,21,ink,true)
    local auto=button(gamePage,"",14,41,214,32,"card")
    local ready=button(gamePage,"",237,41,221,32,"card")
    local waveStatus=label(gamePage,"",300,8,158,28,12,dim,false)
    waveStatus.TextXAlignment=Enum.TextXAlignment.Right
    local record=button(gamePage,"Record Macro",14,81,140,33,"accent")
    local save=button(gamePage,"Save Macro",162,81,140,33,"card")
    local delete=button(gamePage,"Delete Macro",310,81,148,33,"card")
    local help=button(gamePage,"How recording works",14,120,205,30,"card")
    local rename=button(gamePage,"Rename selected",231,120,227,30,"card")
    local name=textbox(gamePage,"Macro name",14,157,444,30)
    local list=scroll(gamePage,14,195,205,151)
    local pickup=button(gamePage,"",14,350,205,28,"card")
    local detail=label(gamePage,"Select a saved macro",231,195,227,35,12,dim,false)
    detail.TextWrapped=true
    local run=button(gamePage,"Run selected macro",231,232,227,28,"card")
    local always=button(gamePage,"",231,263,227,29,"card")
    local replay=button(gamePage,"",231,296,227,27,"card")
    local leave=button(gamePage,"",231,327,227,27,"card")
    local difficultyButton=button(gamePage,"",231,358,227,25,"card")
    local note=label(gamePage,"",14,385,444,14,10,dim,false)
    local overlay=frame(gamePage,0,0,472,399,"panel")
    overlay.Visible=false
    label(overlay,"Recording guide",14,10,330,28,19,ink,true)
    local close=button(overlay,"Close",383,9,75,29,"card")
    local guide=label(overlay,
        "1. Press Record Macro in the elevator or during a match. In the elevator, recording begins when the match starts.\n\n"..
        "2. Play normally. The hub tracks placements, upgrades, ability activations and removals. A removal during play is treated as a sell.\n\n"..
        "3. Recording freezes when the match ends. Press Save Macro and enter a name. You can also save early.\n\n"..
        "4. Select a saved macro to rename, delete or run it. Run requires the same map and difficulty. Timing and placement may vary with game state.\n\n"..
        "Auto Ready readies you in the elevator. When Auto Replay is on, it waits for the selected difficulty vote before readying you up.",
        16,49,439,326,13,ink,false)
    guide.TextWrapped=true; guide.TextYAlignment=Enum.TextYAlignment.Top
    on(help.Activated,function() overlay.Visible=true end)
    on(close.Activated,function() overlay.Visible=false end)
    local difficultyPanel=frame(gamePage,0,0,472,399,"panel")
    difficultyPanel.Visible=false
    label(difficultyPanel,"Replay difficulty",14,10,330,28,19,ink,true)
    local closeDifficulty=button(difficultyPanel,"Close",383,9,75,29,"card")
    label(difficultyPanel,"Choose the difficulty to use for every replay.",14,48,442,27,13,dim,false)
    local enableAfterChoice=false
    local errorPanel=frame(gamePage,49,129,374,140,"card")
    errorPanel.Visible=false
    label(errorPanel,"End-of-match mode",14,10,340,24,16,ink,true)
    local errorText=label(errorPanel,"Only one mode can be active.",14,40,346,43,13,ink,false)
    errorText.TextWrapped=true
    local errorOK=button(errorPanel,"OK",126,94,122,32,"accent")
    on(errorOK.Activated,function() errorPanel.Visible=false end)
    local function showError(text)
        errorText.Text=text; errorPanel.Visible=true
    end
    on(closeDifficulty.Activated,function() difficultyPanel.Visible=false; enableAfterChoice=false end)

    local file="TowerHubMacros_"..player.UserId..".json"
    local macros={}
    for _,m in ipairs(readJSON(file)) do
        if type(m)=="table" and type(m.name)=="string" and type(m.actions)=="table" then
            table.insert(macros,m)
        end
    end
    local selectedMacro=1
    if settings.alwaysRunMacro then
        for i,m in ipairs(macros) do
            if m.name==settings.autoMacroName then selectedMacro=i; break end
        end
    end
    local phase="idle"
    local captured,tracked={},{}
    local started=0
    local meta={}
    local serial=0
    local running=false
    local runToken=0
    local deletePending=false
    local attemptedDifficulty=nil
    local elevatorBusy=false
    local elevatorCharacter=nil
    local nextElevatorAttempt=0
    local nextReadyAttempt=0
    local queueHub
    local function inform(s) note.Text=s end
    local function persist() return saveJSON(file,macros) end
    local function cleanName(s)
        return (tostring(s):gsub("^%s+",""):gsub("%s+$","")):sub(1,32)
    end
    local function unique(n,except)
        for i,m in ipairs(macros) do if i~=except and m.name==n then return false end end
        return true
    end
    local function draw()
        clear(list)
        for i,m in ipairs(macros) do
            local b=button(list,(settings.alwaysRunMacro and m.name==settings.autoMacroName and "★ " or "")..m.name,
                0,(i-1)*34,198,30,i==selectedMacro and "accent" or "card")
            b.TextTruncate=Enum.TextTruncate.AtEnd
            b.Activated:Connect(function()
                selectedMacro=i; name.Text=m.name; deletePending=false; delete.Text="Delete Macro"
                if settings.alwaysRunMacro then settings.autoMacroName=m.name; saveSettings() end
                draw()
            end)
        end
        list.CanvasSize=UDim2.fromOffset(0,#macros*34)
        local m=macros[selectedMacro]
        detail.Text=m and (m.name.."\n"..#m.actions.." actions  •  "..tostring(m.difficulty or "?")) or "No saved macros"
        if settings.alwaysRunMacro and m and m.name==settings.autoMacroName then
            detail.Text=detail.Text.."  •  Auto"
        end
        detail.TextYAlignment=Enum.TextYAlignment.Center
        if phase=="recording" or phase=="armed" then record.Text="Stop recording" else record.Text="Record Macro" end
        run.Text=running and "Stop macro" or "Run selected macro"
        auto.Text="Auto skip wave  •  "..(settings.autoSkipWave and "ON" or "OFF")
        pickup.Text="Auto pick up materials  •  "..(settings.autoPickupMaterials and "ON" or "OFF")
        pickup.TextSize=11
        skin(pickup,"BackgroundColor3",settings.autoPickupMaterials and "accent" or "card")
        ready.Text="Auto ready  •  "..(settings.autoReady and "ON" or "OFF")
        always.Text="Always Run Macro  •  "..(settings.alwaysRunMacro and "ON" or "OFF")
        always.TextSize=11
        skin(always,"BackgroundColor3",settings.alwaysRunMacro and "accent" or "card")
        skin(ready,"BackgroundColor3",settings.autoReady and "accent" or "card")
        replay.Text="Auto replay  •  "..(settings.endMode=="Replay" and "ON" or "OFF")
        leave.Text="Auto lobby  •  "..(settings.endMode=="Lobby" and "ON" or "OFF")
        difficultyButton.Text="Replay difficulty: "..settings.replayDifficulty.."  ▾"
        skin(replay,"BackgroundColor3",settings.endMode=="Replay" and "accent" or "card")
        skin(leave,"BackgroundColor3",settings.endMode=="Lobby" and "accent" or "card")
    end
    local difficultyOptions={}
    local function choosePanel(enable)
        enableAfterChoice=enable
        for d,b in pairs(difficultyOptions) do
            skin(b,"BackgroundColor3",d==settings.replayDifficulty and "accent" or "card")
        end
        difficultyPanel.Visible=true
    end
    for i,d in ipairs({"Easy","Medium","Hard"}) do
        local b=button(difficultyPanel,d,14+(i-1)*150,94,140,43,"card")
        difficultyOptions[d]=b
        on(b.Activated,function()
            if enableAfterChoice and settings.endMode=="Lobby" then
                difficultyPanel.Visible=false; enableAfterChoice=false
                showError("Only one mode can be active. Turn off Auto lobby first."); return
            end
            settings.replayDifficulty=d
            if enableAfterChoice then settings.endMode="Replay" end
            enableAfterChoice=false; difficultyPanel.Visible=false
            saveSettings(); draw()
            if queueHub and settings.endMode=="Replay" then queueHub() end
            inform("Replay difficulty set to "..d..".")
        end)
    end
    on(difficultyButton.Activated,function() choosePanel(false) end)
    on(replay.Activated,function()
        if settings.endMode=="Lobby" then
            showError("Only one mode can be active. Turn off Auto lobby first."); return
        end
        if settings.endMode=="Replay" then
            settings.endMode="Off"; saveSettings(); draw()
        else choosePanel(true) end
    end)
    on(leave.Activated,function()
        if settings.endMode=="Replay" then
            showError("Only one mode can be active. Turn off Auto replay first."); return
        end
        settings.endMode=settings.endMode=="Lobby" and "Off" or "Lobby"
        saveSettings(); draw()
    end)
    local function mapName()
        local mod=value(g:FindFirstChild("Rewards"),"MapModule",nil)
        if not mod then mod=value(g:FindFirstChild("ChallengeInfo"),"MapModule",nil) end
        return typeof(mod)=="Instance" and mod.Name or (mod and tostring(mod) or nil)
    end
    local function inspect(model)
        if not model:IsA("Model") then return nil end
        local stats=model:FindFirstChild("Stats")
        if not stats or tostring(value(stats,"Owner",""))~=player.Name then return nil end
        local mod=value(stats,"Module",nil)
        if typeof(mod)~="Instance" or not mod:IsA("ModuleScript") or mod.Parent~=modules then return nil end
        local part=model.PrimaryPart
        local pos=value(stats,"Position",nil)
        if typeof(pos)~="Vector3" then
            if not part then return nil end
            pos=part.Position-part.CFrame.UpVector*(part.Size.Y*.5)
        end
        return {hero=mod.Name,pos={pos.X,pos.Y,pos.Z},rot=value(stats,"Rotation",0),
            level=value(stats,"Level",1),abilityTick=value(stats,"AbilityTick",nil),model=model}
    end
    local function snapshot()
        local out={}
        local folder=workspace:FindFirstChild("Troop")
        if folder then
            for _,m in ipairs(folder:GetChildren()) do
                local info=inspect(m)
                if info then out[m]=info end
            end
        end
        return out
    end
    -- Only these towers have activatable abilities in the current game.
    local abilityHeroes={
        yasuke=true,wizard=true,spectre=true,balloonpal=true,discountdog=true,
        buzzer=true,quinn=true,slimeking=true,elgoblino=true,lure=true
    }
    local function hasAbility(hero)
        if type(hero)~="string" then return false end
        return abilityHeroes[hero:lower():gsub("[^%w]","")]==true
    end
    local function append(kind,t,level)
        if #captured>=5000 then phase="finished"; inform("Recording limit reached. Save the macro."); return end
        table.insert(captured,{t=math.max(0,os.clock()-started),kind=kind,id=t.id,
            hero=t.hero,pos=t.pos,rot=t.rot,level=level})
    end
    local watches={}
    local function unwatch(model)
        local list=watches[model]
        if list then for _,connection in ipairs(list) do connection:Disconnect() end end
        watches[model]=nil
    end
    local function clearWatches()
        for model in pairs(watches) do unwatch(model) end
    end
    gui.Destroying:Connect(clearWatches)
    local function updateTracked(t,level,tick)
        if phase~="recording" then return end
        if type(level)=="number" and level>t.level then
            for lvl=t.level+1,level do append("Upgrade",t,lvl) end
            t.level=level
        end
        if hasAbility(t.hero) and type(tick)=="number" and type(t.abilityTick)=="number" and tick>t.abilityTick then
            append("Ability",t,t.level)
        end
        if type(tick)=="number" then t.abilityTick=tick end
    end
    local function watchModel(model,t)
        unwatch(model)
        local stats=model:FindFirstChild("Stats")
        if not stats then return end
        local list={}; watches[model]=list
        local watched={}
        local function changed()
            if tracked[model]~=t then return end
            updateTracked(t,value(stats,"Level",t.level),value(stats,"AbilityTick",nil))
        end
        local function attach(child)
            if watched[child] or not child:IsA("ValueBase")
                or (child.Name~="Level" and child.Name~="AbilityTick") then return end
            watched[child]=true
            table.insert(list,child:GetPropertyChangedSignal("Value"):Connect(changed))
        end
        for _,child in ipairs(stats:GetChildren()) do attach(child) end
        table.insert(list,stats.ChildAdded:Connect(function(child) attach(child); changed() end))
    end
    local function beginRecording()
        clearWatches()
        captured={}; tracked={}; serial=0
        meta={map=mapName(),difficulty=value(g,"Difficulty","Easy")}
        started=os.clock(); phase="recording"
        for model,t in pairs(snapshot()) do
            serial+=1; t.id=serial; t.seen=os.clock(); tracked[model]=t
            watchModel(model,t)
        end
        inform("Recording your hero actions.")
        draw()
    end
    local function sample()
        meta.map=meta.map or mapName()
        local current=snapshot()
        for model,t in pairs(current) do
            local old=tracked[model]
            if not old then
                serial+=1; t.id=serial; t.seen=os.clock(); tracked[model]=t
                append("Place",t,1)
                for lvl=2,t.level do append("Upgrade",t,lvl) end
                watchModel(model,t)
            else
                old.seen=os.clock()
                updateTracked(old,t.level,t.abilityTick)
            end
        end
        for model,t in pairs(tracked) do
            if not current[model] and os.clock()-t.seen>0.7 then
                append("Sell",t,t.level)
                unwatch(model); tracked[model]=nil
            end
        end
    end
    on(record.Activated,function()
        if not g:FindFirstChild("InElevator") then inform("Record inside a match or elevator."); return end
        if running then inform("Stop the running macro first."); return end
        if phase=="recording" then
            sample(); phase="finished"; clearWatches(); inform("Recording stopped. Press Save Macro.")
        elseif phase=="armed" then
            phase="finished"; inform("Recording stopped.")
        else
            captured={}; tracked={}
            if active() then beginRecording()
            else phase="armed"; inform("Armed. Waiting for the match to start.") end
        end
        draw()
    end)
    on(save.Activated,function()
        if phase=="recording" then sample(); phase="finished"; clearWatches() end
        if phase=="armed" then phase="finished" end
        if phase=="idle" or #captured==0 then inform("Record some actions first."); draw(); return end
        local n=cleanName(name.Text)
        if n=="" then n="Macro "..tostring(#macros+1) end
        if not unique(n,nil) then inform("Choose a different name."); draw(); return end
        local m={name=n,actions=captured,map=meta.map,difficulty=meta.difficulty}
        table.insert(macros,m); selectedMacro=#macros
        if not persist() then table.remove(macros); selectedMacro=math.max(1,#macros); inform("File save failed."); return end
        phase="idle"; captured={}; tracked={}; name.Text=n
        inform("Macro saved."); draw()
    end)
    on(rename.Activated,function()
        local m=macros[selectedMacro]; local n=cleanName(name.Text)
        if not m or n=="" then inform("Select a macro and enter a name."); return end
        if not unique(n,selectedMacro) then inform("That name is already used."); return end
        local old=m.name; m.name=n
        if not persist() then m.name=old; inform("Rename failed."); return end
        if settings.autoMacroName==old then settings.autoMacroName=n; saveSettings() end
        inform("Macro renamed."); draw()
    end)
    on(delete.Activated,function()
        if running then inform("Stop the running macro first."); return end
        if not macros[selectedMacro] then inform("Select a macro first."); return end
        if not deletePending then
            deletePending=true; delete.Text="Confirm delete"; inform("Press again to delete this macro."); return
        end
        local removed=table.remove(macros,selectedMacro)
        if not persist() then table.insert(macros,selectedMacro,removed); inform("Delete failed.") end
        if removed and removed.name==settings.autoMacroName and not table.find(macros,removed) then
            settings.alwaysRunMacro=false; settings.pendingReplay=false; settings.autoMacroName=""; saveSettings()
        end
        selectedMacro=math.max(1,math.min(selectedMacro,#macros))
        deletePending=false; delete.Text="Delete Macro"; name.Text=""; draw()
    end)
    local function near(t,action)
        if t.hero~=action.hero or type(action.pos)~="table" then return false end
        local p=t.pos
        local dx,dz=p[1]-action.pos[1],p[3]-action.pos[3]
        return dx*dx+dz*dz<6.25 and math.abs(p[2]-action.pos[2])<8
    end
    local function startMacro(m)
        if running then return false end
        if phase=="recording" or phase=="armed" then inform("Save or stop recording first."); return false end
        if not m or not active() then inform("Select a macro during an active match."); return false end
        if not m.map or m.map~=mapName() or m.difficulty~=value(g,"Difficulty","") then
            inform("Run on the recorded map and difficulty."); return false
        end
        running=true; runToken+=1; local token=runToken; draw()
        task.spawn(function()
            local refs,states,lastById={},{},{}
            local start=os.clock()
            local function live()
                return gui.Parent and running and token==runToken and active()
            end
            local function nearModel(a,t)
                return near(t,a)
            end
            local function resolve(a,current,excluded)
                local direct=refs[a.id]
                if direct and current[direct] then return direct,current[direct] end
                local best,dist=nil,math.huge
                for model,t in pairs(current) do
                    local claimed=false
                    for id,other in pairs(refs) do
                        if id~=a.id and other==model then claimed=true; break end
                    end
                    if not claimed and not (excluded and excluded[model]) and nearModel(a,t) then
                        local p=t.pos
                        local d=(Vector3.new(p[1],p[2],p[3])-Vector3.new(a.pos[1],a.pos[2],a.pos[3])).Magnitude
                        if d<dist then best,dist=model,d end
                    end
                end
                if best then refs[a.id]=best; return best,current[best] end
                return nil,nil
            end
            local skippedAbilities=0
            for i,a in ipairs(m.actions) do
                local skip=a.kind=="Ability" and not hasAbility(a.hero)
                local s={action=a,index=i,previous=lastById[a.id],nextSend=0,done=skip}
                states[i]=s
                if skip then skippedAbilities+=1 else lastById[a.id]=s end
            end
            local remaining=#states-skippedAbilities
            local prefix=1
            local ok,err=pcall(function()
                while live() and remaining>0 do
                    local now=os.clock()
                    local elapsed=now-start
                    local current=snapshot()
                    local processed=0
                    local shown=nil
                    for _,s in ipairs(states) do
                        if not s.done and (not s.previous or s.previous.done) then
                            local a=s.action
                            local due=elapsed>=(tonumber(a.t) or 0)
                            if not due and settings.fastUpgrades and a.kind=="Upgrade"
                                and s.index==prefix and elapsed+2>=(tonumber(a.t) or 0) then due=true end
                            if due then
                                local mod=modules:FindFirstChild(a.hero or "")
                                if not mod or not mod:IsA("ModuleScript") then
                                    error("Action "..s.index..": hero unavailable: "..tostring(a.hero))
                                end
                                local found,info
                                if a.kind=="Place" then
                                    if s.before then found,info=resolve(a,current,s.before) end
                                else
                                    found,info=resolve(a,current,nil)
                                end
                                local msg="Waiting for "..tostring(a.hero)
                                if a.kind=="Place" then
                                    if found then s.done=true
                                    elseif now>=s.nextSend and processed<12 then
                                        if not s.before then
                                            s.before={}
                                            for model in pairs(current) do s.before[model]=true end
                                        end
                                        assert(fire("TroopPlace",mod,Vector3.new(a.pos[1],a.pos[2],a.pos[3]),a.rot or 0),"Place unavailable")
                                        processed+=1
                                        s.firstSent=s.firstSent or now; s.nextSend=now+3
                                        msg="Placing "..a.hero
                                    end
                                elseif a.kind=="Upgrade" then
                                    msg=found and "Waiting for upgrade confirmation or mana" or msg
                                    if found and info.level>=(a.level or 2) then s.done=true
                                    elseif found and info.level>=1 and now>=s.nextSend and processed<12 then
                                        assert(fire("TroopEvent","Upgrade",found),"Upgrade unavailable")
                                        processed+=1
                                        s.firstSent=s.firstSent or now; s.nextSend=now+3
                                        msg="Upgrading "..a.hero
                                    end
                                elseif a.kind=="Sell" then
                                    msg=found and "Waiting for sell confirmation" or msg
                                    if s.target and not s.target.Parent then refs[a.id]=nil; s.done=true
                                    elseif found and now>=s.nextSend and processed<12 then
                                        s.target=found
                                        assert(fire("TroopEvent","Sell",found),"Sell unavailable")
                                        processed+=1
                                        s.firstSent=s.firstSent or now; s.nextSend=now+3
                                        msg="Selling "..a.hero
                                    end
                                elseif a.kind=="Ability" then
                                    msg=found and "Waiting for ability confirmation" or msg
                                    local tick=info and info.abilityTick
                                    if s.baseline and type(tick)=="number" and tick>s.baseline then s.done=true
                                    elseif found and type(tick)=="number" and now>=s.nextSend and processed<12 then
                                        s.baseline=s.baseline or tick
                                        assert(fire("TroopEvent","Ability",found),"Ability unavailable")
                                        processed+=1
                                        s.firstSent=s.firstSent or now; s.nextSend=now+3
                                        msg="Activating "..a.hero
                                    end
                                else
                                    error("Unknown action: "..tostring(a.kind))
                                end
                                if s.done then
                                    remaining-=1
                                else
                                    s.dueSince=s.dueSince or now
                                    if now-s.dueSince>180 then
                                        error("Action "..s.index.." timed out: "..a.kind.." "..a.hero)
                                    end
                                    if not shown or s.index<shown then
                                        shown=s.index
                                        detail.Text="Action "..s.index.." / "..#states.."\n"..msg
                                    end
                                end
                            end
                        end
                    end
                    while states[prefix] and states[prefix].done do prefix+=1 end
                    task.wait(.15)
                end
                return remaining==0
            end)
            if token==runToken then
                running=false
                draw()
                if ok and err==true then
                    inform(skippedAbilities>0 and ("Macro completed; skipped "..skippedAbilities.." invalid abilities.") or "Macro completed.")
                elseif not ok then
                    local message="Macro stopped: "..tostring(err):sub(1,110)
                    inform(message); detail.Text=message
                else inform("Macro stopped because the match ended.") end
            end
        end)
        return true
    end
    on(run.Activated,function()
        if running then running=false; runToken+=1; inform("Macro stopped."); draw(); return end
        startMacro(macros[selectedMacro])
    end)
    local hubQueued=false
    queueHub=function()
        if hubQueued or type(queue_on_teleport)~="function" or type(readfile)~="function"
            or type(loadstring)~="function"
            or (settings.endMode=="Off" and not settings.autoReady and not settings.alwaysRunMacro) then return end
        local ok=pcall(queue_on_teleport,[[local p=game:GetService("Players").LocalPlayer
if game.GameId==1531130248 and p then
local f="TowerHubSettings_"..p.UserId..".json"
local ok,s=pcall(function() return game:GetService("HttpService"):JSONDecode(readfile(f)) end)
if ok and type(s)=="table" and (s.endMode=="Replay" or s.endMode=="Lobby" or s.autoReady==true or s.alwaysRunMacro==true) then
    local loaded,run=pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/TowerHeroesHub/Scripts/refs/heads/main/TowerHub.luau"))
    end)
    if loaded and type(run)=="function" then run() end
end
end]])
        if ok then hubQueued=true end
    end
    on(always.Activated,function()
        if settings.alwaysRunMacro then
            settings.alwaysRunMacro=false; settings.pendingReplay=false
            saveSettings(); draw(); return
        end
        local m=macros[selectedMacro]
        if not m then inform("Select a saved macro first."); return end
        settings.alwaysRunMacro=true; settings.autoMacroName=m.name
        settings.pendingReplay=false
        saveSettings(); queueHub(); draw()
        inform("Always run: "..m.name)
    end)
    on(player.OnTeleport,function(state)
        if state==Enum.TeleportState.Started then queueHub() end
    end)
    local function handleEnd()
        if settings.endMode=="Off" then return false end
        local menu=pg:FindFirstChild("Menu")
        local result=child(menu,"ResultScreen")
        if result and result:IsA("GuiObject") and not result.Visible then return false end
        local buttonName=settings.endMode=="Replay" and "Retry" or "Leave"
        local control=child(result,buttonName)
        if control and control:IsA("GuiButton") and not control.Active then return false end
        queueHub()
        local action=settings.endMode=="Replay" and "Retry" or "Leave"
        if fire("ResultEvent",action) then
            inform(action=="Retry" and "Replay requested." or "Lobby return requested.")
            return true
        end
        inform("End-of-match control unavailable.")
        return false
    end
    local function prepareElevator(difficulty)
        local character=player.Character
        local function valid()
            return gui.Parent and inElevator() and settings.endMode=="Replay"
                and settings.replayDifficulty==difficulty and player.Character==character
        end
        if not valid() then return false end
        local rootPart=child(character,"HumanoidRootPart")
        if not rootPart or not rootPart:IsA("BasePart") then
            inform("Waiting for your elevator character."); return false
        end
        if player:GetAttribute("IS_READY_ELE") then
            fire("ReadyUp_ELE",false)
            local deadline=os.clock()+3
            repeat
                if not valid() then return false end
                task.wait(.2)
            until not player:GetAttribute("IS_READY_ELE") or os.clock()>deadline
            if player:GetAttribute("IS_READY_ELE") then return false end
        end
        if not valid() then return false end
        -- The live elevator exposes three numbered touch pads. Resolve their
        -- positions from the current map and verify the resulting personal vote.
        local padIndex=({Easy="1",Medium="2",Hard="3"})[difficulty]
        local extras=workspace:FindFirstChild("Extras")
        local elevator=child(extras,"Elevator")
        local pads=child(elevator,"Buttons")
        local pad=child(child(pads,padIndex or ""),"Hitbox")
        if not pad or not pad:IsA("BasePart") then
            inform("Waiting for the elevator pads."); return false
        end
        local target=pad.Position+Vector3.new(0,pad.Size.Y/2+rootPart.Size.Y/2+1,0)
        local moved=pcall(function() character:PivotTo(character:GetPivot()+(target-rootPart.Position)) end)
        if not moved then inform("Could not reach the difficulty pad."); return false end
        task.wait(.8)
        if not valid() then return false end
        if (rootPart.Position-pad.Position).Magnitude>pad.Size.Magnitude/2+5 then
            inform("Retrying the elevator pad."); return false
        end
        -- Always request the selected vote after moving. The numbered pad
        -- may differ between elevators or may not register a touch.
        if not fire("ModeVote",difficulty) then inform("Difficulty vote unavailable."); return false end
        task.wait(1)
        if not valid() then return false end
        local currentData=child(child(g,"Data"),player.Name)
        local vote=value(currentData,"ModeVote","")
        if vote~="" and vote~=difficulty then
            inform("Waiting to confirm "..difficulty.." vote."); return false
        end
        if not player:GetAttribute("IS_READY_ELE") then
            if not fire("ReadyUp_ELE",true) then return false end
            task.wait(1)
        end
        if not valid() then return false end
        local readyNow=player:GetAttribute("IS_READY_ELE")==true
        inform(readyNow and (difficulty.." vote requested, ready.") or "Waiting for ready confirmation.")
        return readyNow
    end
    on(auto.Activated,function()
        settings.autoSkipWave=not settings.autoSkipWave; saveSettings(); draw()
    end)
    on(ready.Activated,function()
        settings.autoReady=not settings.autoReady; saveSettings(); draw()
        if settings.autoReady then queueHub() end
    end)
    -- Drop names vary between updates. Only move toward explicitly marked
    -- material pickups in the world, never enemies or tower models.
    local drops=setmetatable({},{__mode="k"})
    local attempts=setmetatable({},{__mode="k"})
    local materialNames={}
    local dropRoots={Ignore=true,Debri=true,Debris=true,Drops=true,Pickups=true,Materials=true}
    local function loadDropNames()
        local ok,mod=pcall(require,child(child(RS,"ChangeModules"),"RecipeModule"))
        if not ok or not mod then return end
        local found,materials=pcall(function() return mod:GetAllMaterials() end)
        if not found or type(materials)~="table" then return end
        for _,m in pairs(materials) do
            if type(m)=="table" and type(m.Name)=="string" then
                materialNames[m.Name:lower():gsub("[^%w]","")]=true
            end
        end
    end
    local function considerDrop(x)
        if not settings.autoPickupMaterials or not x then return end
        if not (x:IsA("BasePart") or x:IsA("Model")) then return end
        local n=x.Name:lower():gsub("[^%w]","")
        local explicit=n=="materialdrop" or n=="materialpickup" or n=="droppedmaterial"
            or (x:GetAttribute("Type")=="Material" and x:GetAttribute("IsPickup")==true)
        if n=="material" and x:FindFirstChildWhichIsA("TouchTransmitter",true) then explicit=true end
        if materialNames[n] and x:FindFirstChildWhichIsA("TouchTransmitter",true) then explicit=true end
        if not explicit then return end
        local ancestor=x
        while ancestor.Parent and ancestor.Parent~=workspace do ancestor=ancestor.Parent end
        if ancestor~=x and not dropRoots[ancestor.Name] then return end
        if ancestor==x and x.Parent~=workspace then return end
        local part=x:IsA("BasePart") and x or x:FindFirstChildWhichIsA("BasePart",true)
        if part then drops[x]=part end
    end
    local function scanDrops()
        if not settings.autoPickupMaterials then return end
        loadDropNames()
        for _,x in ipairs(workspace:GetDescendants()) do considerDrop(x) end
    end
    on(workspace.DescendantAdded,function(x)
        if not settings.autoPickupMaterials then return end
        considerDrop(x)
        if x:IsA("TouchTransmitter") then
            local parent=x.Parent
            for _=1,3 do
                if not parent or parent==workspace then break end
                considerDrop(parent); parent=parent.Parent
            end
        end
    end)
    on(pickup.Activated,function()
        settings.autoPickupMaterials=not settings.autoPickupMaterials
        saveSettings(); draw()
        if settings.autoPickupMaterials then
            scanDrops()
            inform("Pickup mode on. Waiting for identified material drops.")
        else
            table.clear(drops); inform("Material pickup mode off.")
        end
    end)
    if settings.autoPickupMaterials then task.defer(scanDrops) end
    task.spawn(function()
        while gui.Parent do
            if settings.autoPickupMaterials and active() then
                for drop,part in pairs(drops) do
                    if not drop.Parent or not part.Parent then
                        drops[drop]=nil
                    elseif not attempts[drop] or os.clock()-attempts[drop]>10 then
                        local character=player.Character
                        local root=character and character:FindFirstChild("HumanoidRootPart")
                        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
                        if root and root:IsA("BasePart") and humanoid and humanoid.Health>0 then
                            attempts[drop]=os.clock()
                            local original=character:GetPivot()
                            local target=part.Position+Vector3.new(0,2,0)
                            local moved=pcall(function()
                                character:PivotTo(character:GetPivot()+(target-root.Position))
                            end)
                            if moved then
                                inform("Moved to a material candidate; pickup unconfirmed.")
                                task.wait(.7)
                                if player.Character==character and root.Parent and humanoid.Parent
                                    and humanoid.MoveDirection.Magnitude<.1 and (root.Position-target).Magnitude<12 then
                                    pcall(function() character:PivotTo(original) end)
                                end
                            end
                            break
                        end
                    end
                end
            end
            task.wait(.5)
        end
    end)
    local lastSkipWave=nil
    local nextEndAttempt=0
    local endObserved=false
    task.spawn(function()
        while gui.Parent do
            local currentGame=workspace:FindFirstChild("GameStuff")
            if currentGame and currentGame~=g then
                g=currentGame
                attemptedDifficulty=nil; elevatorCharacter=nil
                nextElevatorAttempt=0; nextEndAttempt=0; endObserved=false; matchStarted=false
            end
            local wave=value(g,"Wave",0)
            waveStatus.Text=inElevator() and "Elevator" or (complete() and "Match ended" or ("Wave "..wave))
            if not active() then lastSkipWave=nil end
            if settings.autoSkipWave and active() and value(g,"Skip",-1)>=0 and lastSkipWave~=wave then
                if fire("SkipWave") then lastSkipWave=wave end
            end
            if phase=="armed" and active() then beginRecording()
            elseif phase=="recording" then
                if active() then sample()
                else
                    phase="finished"; clearWatches(); inform("Match ended. Save your recording."); draw()
                end
            end
            if phase=="finished" then clearWatches() end
            local result=child(child(pg,"Menu"),"ResultScreen")
            local resultVisible=result and result:IsA("GuiObject") and result.Visible
            local ended=not inElevator() and (complete() or resultVisible==true)
            if ended and not endObserved then
                endObserved=true
                if settings.alwaysRunMacro and settings.endMode~="Lobby" then
                    settings.pendingReplay=true; saveSettings(); queueHub()
                end
            elseif not ended then
                endObserved=false; nextEndAttempt=0
            end
            if ended and settings.endMode~="Off" and os.clock()>=nextEndAttempt then
                nextEndAttempt=os.clock()+3
                handleEnd()
            end
            if settings.alwaysRunMacro and settings.pendingReplay and active() and not ended
                and not running and phase~="recording" and phase~="armed" then
                local chosen=nil
                for _,m in ipairs(macros) do if m.name==settings.autoMacroName then chosen=m; break end end
                local currentMap=mapName()
                local currentDifficulty=value(g,"Difficulty","")
                if chosen and (not currentMap or currentDifficulty=="") then
                    inform("Waiting for match details before starting the macro.")
                elseif chosen and chosen.map==currentMap and chosen.difficulty==currentDifficulty then
                    if startMacro(chosen) then settings.pendingReplay=false; saveSettings() end
                else
                    settings.pendingReplay=false; saveSettings()
                    inform("Auto macro needs its recorded map and difficulty.")
                end
            end
            if not inElevator() or settings.endMode~="Replay" then
                attemptedDifficulty=nil
                elevatorCharacter=nil
            elseif not elevatorBusy and os.clock()>=nextElevatorAttempt then
                local difficulty=settings.replayDifficulty
                local character=player.Character
                if attemptedDifficulty~=difficulty or elevatorCharacter~=character
                    or not player:GetAttribute("IS_READY_ELE") then
                    elevatorBusy=true
                    task.spawn(function()
                        local ok,done=pcall(prepareElevator,difficulty)
                        if ok and done then
                            attemptedDifficulty=difficulty; elevatorCharacter=character
                        end
                        elevatorBusy=false
                        nextElevatorAttempt=os.clock()+3
                    end)
                end
            end
            -- Replay owns the vote-then-ready sequence whenever it is enabled.
            -- Standalone Auto Ready only runs when Replay is off.
            if not inElevator() or not settings.autoReady or settings.endMode=="Replay" then
                nextReadyAttempt=0
            elseif not player:GetAttribute("IS_READY_ELE") and os.clock()>=nextReadyAttempt then
                nextReadyAttempt=os.clock()+3
                if fire("ReadyUp_ELE",true) then inform("Ready requested.") end
            end
            task.wait(.25)
        end
    end)
    queueHub()
    draw()
end
setupGameTab()
;(function()
    local rewardsButton=button(mapsPage,"Compare rewards",329,8,129,28,"card")
    local panel=frame(mapsPage,0,0,472,399,"panel")
    panel.ZIndex=5
    panel.Active=true
    panel.Visible=false
    local heading=label(panel,"Map rewards",14,8,340,28,20,ink,true)
    local back=button(panel,"Back",384,8,74,28,"card")
    local body=scroll(panel,14,45,444,340)
    closeRewards=function() panel.Visible=false end
    local function idText(value)
        if type(value)=="number" then return string.format("%.0f",value) end
        return tostring(value or "—")
    end
    local function rewardValue(rewards,key,difficulty)
        local value=nil
        if type(rewards)=="table" then value=rewards[key] end
        if type(value)=="table" then value=value[difficulty] end
        return value~=nil and tostring(value) or "—"
    end
    local function showRewards()
        if not chosen then mapStatus.Text="Select a map first."; return end
        local info=chosen.info
        heading.Text=(info.Title or chosen.module.Name).." rewards"
        clear(body)
        body.CanvasSize=UDim2.new()
        body.CanvasPosition=Vector2.zero
        local header=frame(body,0,0,432,30,"card")
        label(header,"Difficulty",8,0,95,30,12,ink,true)
        label(header,"Coins",108,0,65,30,12,ink,true)
        label(header,"XP",177,0,55,30,12,ink,true)
        label(header,"Badge ID",235,0,187,30,12,ink,true)
        local y=35
        local function row(d,rewards)
            local r=frame(body,0,y,432,32,"card")
            label(r,d,8,0,95,32,12,ink,true)
            label(r,rewardValue(rewards,"Coins",d),108,0,65,32,12,ink,false)
            label(r,rewardValue(rewards,"Exp",d),177,0,55,32,12,ink,false)
            label(r,idText(type(info.Badge)=="table" and info.Badge[d] or nil),235,0,187,32,11,dim,false)
            y+=37
        end
        for _,d in ipairs({"Easy","Medium","Hard"}) do row(d,info.Rewards) end
        if type(info.CasualRewards)=="table" then
            label(body,"Casual rewards",8,y,420,26,13,ink,true); y+=29
            for _,d in ipairs({"Easy","Medium","Hard"}) do row(d,info.CasualRewards) end
        end
        local special={}
        if type(info.ModRewards)=="table" then
            local ok,mods=pcall(require,RS.ChangeModules.ModifierModule)
            for _,id in ipairs(info.ModRewards) do
                local mod
                if ok and mods then
                    local found,v=pcall(function() return mods:GetModifier(tostring(id)) end)
                    if found then mod=v end
                end
                table.insert(special, type(mod)=="table" and tostring(mod.Name or id) or tostring(id))
            end
        end
        if #special>0 then
            label(body,"Special map rewards",8,y,420,26,13,ink,true); y+=28
            for _,name in ipairs(special) do
                local r=frame(body,0,y,432,28,"card")
                label(r,name,8,0,414,28,12,dim,false); y+=32
            end
        end
        if type(info.Mimic)=="table" then
            local m=info.Mimic
            label(body,"Mimic: "..tostring(m.Type or "Unknown").."  •  Rarity: "..tostring(m.Rarity or "—"),
                8,y,420,25,12,dim,false); y+=28
        end
        body.CanvasSize=UDim2.fromOffset(0,y+5)
        panel.Visible=true
    end
    on(rewardsButton.Activated,showRewards)
    on(back.Activated,closeRewards)
end)()
;(function()
    label(craftingPage,"Crafting planner",14,8,280,28,21,ink,true)
    local refresh=button(craftingPage,"Refresh",370,8,88,28,"card")
    local search=textbox(craftingPage,"Search recipes",14,41,310,31)
    local filter=button(craftingPage,"All",330,41,128,31,"card")
    local list=scroll(craftingPage,14,82,190,290)
    local detail=scroll(craftingPage,215,82,243,258)
    local craftButton=button(craftingPage,"Craft selected",215,345,243,30,"accent")
    local craftBusy=false
    local status=label(craftingPage,"Published recipes only.",14,378,444,18,11,dim,false)
    local recipes,selected={},nil
    local mode="All"
    local recipeModule
    local function materialData(name)
        if not recipeModule then return 0,nil end
        local ok,count=pcall(function() return recipeModule:GetMaterialCount(player,name) end)
        local _,mat=pcall(function() return recipeModule:GetMaterial(name) end)
        return ok and tonumber(count) or 0,type(mat)=="table" and mat or nil
    end
    local function readRecipes()
        recipes={}
        local ok,mod=pcall(require,RS.ChangeModules.RecipeModule)
        recipeModule=ok and mod or nil
        local folder=data:FindFirstChild("Publish_Recipe")
        if not folder or not recipeModule then return end
        for _,reward in ipairs(folder:GetChildren()) do
            local title=reward.Name
            local found,quest=pcall(function() return recipeModule:GetRecipeReward(reward.Name) end)
            if found and type(quest)=="table" then title=tostring(quest.Title or reward.Name) end
            for _,variant in ipairs(reward:GetChildren()) do
                if variant:IsA("ValueBase") and type(variant.Value)=="number" then
                    local needed,ingredients={},{}
                    local total=math.clamp(math.floor(variant.Value),0,30)
                    for i=1,total do
                        local name=variant:GetAttribute("Material_"..i)
                        if type(name)=="string" then
                            needed[name]=(needed[name] or 0)+1
                            table.insert(ingredients,name)
                        end
                    end
                    if next(needed) and #ingredients==total and total==3 then
                        local missing=0
                        for name,n in pairs(needed) do
                            local count=materialData(name)
                            missing+=math.max(0,n-count)
                        end
                        table.insert(recipes,{title=title,id=reward.Name,needed=needed,ingredients=ingredients,missing=missing})
                    end
                end
            end
        end
        table.sort(recipes,function(a,b) return a.title:lower()<b.title:lower() end)
    end
    local function drawDetail()
        clear(detail)
        detail.CanvasSize=UDim2.new()
        detail.CanvasPosition=Vector2.zero
        local ready=selected~=nil and selected.missing==0 and not craftBusy
        craftButton.Text=craftBusy and "Crafting…" or (not selected and "Select a recipe" or (ready and "Craft selected" or "Materials missing"))
        craftButton.AutoButtonColor=ready
        skin(craftButton,"BackgroundColor3",ready and "accent" or "card")
        if not selected then label(detail,"Select a recipe",0,0,232,30,13,dim,false); return end
        label(detail,selected.title,0,0,232,25,15,ink,true)
        label(detail,selected.missing==0 and "Ready to craft" or (selected.missing.." materials missing"),
            0,26,232,22,12,dim,false)
        local names={}
        for name in pairs(selected.needed) do table.insert(names,name) end
        table.sort(names)
        local y=54
        for _,name in ipairs(names) do
            local have,mat=materialData(name)
            local need=selected.needed[name]
            local r=button(detail,"",0,y,232,39,"card")
            local image=mat and tostring(mat.Image or "") or ""
            local id=image:match("^%d+$") or image:match("^rbxassetid://(%d+)$")
            if id then
                make("ImageLabel",{BackgroundTransparency=1,Image="rbxassetid://"..id,
                    Position=UDim2.fromOffset(4,4),Size=UDim2.fromOffset(31,31)},r)
            end
            label(r,name,40,2,186,19,12,ink,true)
            label(r,tostring(have).." / "..need..(have<need and "  •  Missing "..(need-have) or "  •  Ready"),
                40,19,186,18,10,dim,false)
            r.Activated:Connect(function()
                page("Materials")
                if openMaterialSearch then openMaterialSearch(name) end
            end)
            y+=44
        end
        detail.CanvasSize=UDim2.fromOffset(0,y)
    end
    local function drawList()
        clear(list)
        local n=0
        for _,recipe in ipairs(recipes) do
            if recipe.title:lower():find(search.Text:lower(),1,true)
                and (mode=="All" or (mode=="Ready" and recipe.missing==0)
                    or (mode=="Missing" and recipe.missing>0)) then
                local b=button(list,recipe.title,0,n*34,182,30,recipe==selected and "accent" or "card")
                b.TextTruncate=Enum.TextTruncate.AtEnd
                n+=1
                b.Activated:Connect(function() selected=recipe; drawList(); drawDetail() end)
            end
        end
        if n==0 then label(list,"No matching recipes",0,0,180,30,12,dim,false) end
        list.CanvasSize=UDim2.fromOffset(0,n*34)
        status.Text=#recipes>0 and (#recipes.." published recipe variants  •  Tap a material to find maps")
            or "No published recipes available. Check the game's crafting menu."
    end
    openCrafting=function()
        readRecipes()
        selected=recipes[1]
        drawList(); drawDetail()
    end
    on(craftButton.Activated,function()
        if craftBusy or not selected or selected.missing~=0 then return end
        local recipe=selected
        for name,need in pairs(recipe.needed) do
            local have=materialData(name)
            if have<need then
                openCrafting()
                status.Text="Materials changed. Refreshing your recipe."
                return
            end
        end
        local remote=events:FindFirstChild("CraftItem")
        if not remote or not remote:IsA("RemoteFunction") then
            status.Text="Crafting is unavailable here."
            return
        end
        craftBusy=true
        drawDetail()
        status.Text="Crafting requested…"
        task.spawn(function()
            local ok,result=pcall(function() return remote:InvokeServer(table.clone(recipe.ingredients)) end)
            craftBusy=false
            if not gui.Parent then return end
            openCrafting()
            if ok and result then
                local found,reward=pcall(function() return recipeModule:GetRecipeReward(result) end)
                local title=found and type(reward)=="table" and reward.Title or tostring(result)
                status.Text="Craft result: "..tostring(title)
            else
                status.Text=ok and "Craft was not confirmed. Check the game inventory." or "Craft request failed."
            end
        end)
    end)
    on(refresh.Activated,openCrafting)
    on(search:GetPropertyChangedSignal("Text"),drawList)
    on(filter.Activated,function()
        mode=({All="Ready",Ready="Missing",Missing="All"})[mode]
        filter.Text=mode
        drawList()
    end)
end)()

;(function()
    label(materialsPage,"Materials",14,8,430,28,21,ink,true)
    local search=textbox(materialsPage,"Search materials, e.g. Fish",14,41,444,31)
    openMaterialSearch=function(name) search.Text=name end
    local status=label(materialsPage,"Open this tab to load materials.",14,76,444,22,11,dim,false)
    local mapHeading=label(materialsPage,"Maps with matching enemies",14,99,444,20,12,ink,true)
    local mapChips=scroll(materialsPage,14,122,444,58)
    local results=scroll(materialsPage,14,102,444,285)
    local index,enemyCache={},{}
    local materialAliases,materialImages={},{}
    local function loadMaterialCatalog()
        local ok,mod=pcall(require,RS.ChangeModules.RecipeModule)
        if not ok or not mod then return end
        local found,materials=pcall(function() return mod:GetAllMaterials() end)
        if not found or type(materials)~="table" then return end
        for _,m in pairs(materials) do
            if type(m)=="table" and type(m.Name)=="string" and not m.Name:match("^%d+$") then
                materialAliases[m.Name:lower()]=m.Name
                if m.EnemyID then materialAliases[tostring(m.EnemyID):lower()]=m.Name end
                if m.Image then
                    local image=tostring(m.Image):match("^rbxassetid://(%d+)$") or tostring(m.Image):match("^(%d+)$")
                    if image then
                        materialAliases[image]=m.Name
                        materialImages[m.Name]="rbxassetid://"..image
                    end
                end
            end
        end
    end
    local function materialName(raw)
        if type(raw)~="string" and type(raw)~="number" then return nil end
        local value=tostring(raw)
        local key=value:match("^rbxassetid://(%d+)$") or value
        local known=materialAliases[key:lower()]
        if known then return known end
        if key:match("^%d+$") or key:match("^mat_") or key=="" then return nil end
        return value
    end
    local function readableName(value,fallback)
        local name=tostring(value or "")
        if name=="" or name:match("^%d+$") then
            return (tostring(fallback):gsub("(%l)(%u)","%1 %2"))
        end
        return name
    end
    local loaded,loading=false,false
    local renderVersion=0
    local limit=24
    local selectedMap=nil
    local function enemyInfo(name)
        if enemyCache[name]~=nil then return enemyCache[name] end
        local folder=RS:FindFirstChild("Enemies")
        local enemy=folder and folder:FindFirstChild(name)
        local stats=enemy and enemy:FindFirstChild("Stats")
        local result=false
        if stats and stats:IsA("ModuleScript") then
            local ok,info=pcall(require,stats)
            if ok and type(info)=="table" then result=info end
        end
        enemyCache[name]=result
        return result
    end
    local function mapEnemies(info)
        local names,seen={},{}
        local function add(name)
            if type(name)=="string" and enemyInfo(name) then names[name]=true end
        end
        local function scan(value,depth)
            if depth>12 then return end
            if type(value)=="string" then add(value)
            elseif type(value)=="table" and not seen[value] then
                seen[value]=true
                local parts={}
                for _,v in ipairs(value) do
                    if type(v)=="string" then table.insert(parts,v) else parts={}; break end
                end
                if #parts>1 then add(table.concat(parts)) end
                for _,v in pairs(value) do scan(v,depth+1) end
            end
        end
        local wave=info.WaveData
        if type(wave)=="table" then
            scan(wave.EnemyTypes,0); scan(wave.EnemyList,0)
            scan(wave.EnemyWaveSpecifics,0); scan(wave.WaveSpecifics,0)
        end
        scan(info.Waves,0)
        return names
    end
    local function enemyPicture(parent,name)
        local stats=enemyInfo(name)
        local image=stats and stats.Image
        local id=type(image)=="number" and tostring(image) or type(image)=="string" and image or ""
        id=id:match("^rbxassetid://(%d+)$") or id:match("^(%d+)$") or ""
        if id~="" then
            make("ImageLabel",{Position=UDim2.fromOffset(6,6),Size=UDim2.fromOffset(56,56),
                BackgroundTransparency=1,Image="rbxassetid://"..id,ScaleType=Enum.ScaleType.Fit},parent)
            return
        end
        local fallback=label(parent,"?",6,6,56,56,22,dim,true)
        fallback.TextXAlignment=Enum.TextXAlignment.Center
        local folder=RS:FindFirstChild("Enemies")
        local model=folder and folder:FindFirstChild(name)
        if not model or not model:IsA("Model") then return end
        local ok=pcall(function()
            local clone=model:Clone()
            if not clone then return end
            for _,v in ipairs(clone:GetDescendants()) do
                if v:IsA("BaseScript") or v:IsA("ModuleScript") or v:IsA("Sound")
                    or v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") then
                    v:Destroy()
                elseif v:IsA("BasePart") then
                    v.Anchored=true; v.CanCollide=false
                end
            end
            local cf,size=clone:GetBoundingBox()
            if size.Magnitude<0.01 then clone:Destroy(); return end
            local view=make("ViewportFrame",{Position=UDim2.fromOffset(6,6),Size=UDim2.fromOffset(56,56),
                BackgroundTransparency=1,Ambient=Color3.fromRGB(180,180,180),
                LightColor=Color3.fromRGB(255,255,255),LightDirection=Vector3.new(-1,-1,-1)},parent)
            local world=make("WorldModel",{},view)
            clone.Parent=world
            local camera=make("Camera",{},view)
            camera.FieldOfView=35
            local distance=math.max(size.X,size.Y,size.Z)*2.2
            camera.CFrame=CFrame.lookAt(cf.Position+Vector3.new(0.55,0.28,1).Unit*distance,cf.Position)
            view.CurrentCamera=camera
            fallback.Visible=false
        end)
        if not ok then fallback.Visible=true end
    end
    local function draw()
        if not gui.Parent or not loaded then return end
        clear(results)
        results.CanvasSize=UDim2.new()
        results.CanvasPosition=Vector2.zero
        local query=(search.Text:match("^%s*(.-)%s*$") or ""):lower()
        mapHeading.Visible=query~=""
        mapChips.Visible=query~=""
        clear(mapChips)
        mapChips.CanvasSize=UDim2.new()
        results.Position=UDim2.fromOffset(14,query=="" and 102 or 186)
        results.Size=UDim2.fromOffset(444,query=="" and 285 or 201)
        local keys={}
        for material in pairs(index) do
            if query=="" or material:lower():find(query,1,true) then table.insert(keys,material) end
        end
        table.sort(keys)
        if query=="" then
            status.Text="Select a material or type its name."
            for i,material in ipairs(keys) do
                local b=button(results,"",0,(i-1)*35,432,30,"card")
                local image=materialImages[material]
                if image then
                    make("ImageLabel",{Position=UDim2.fromOffset(5,3),Size=UDim2.fromOffset(24,24),
                        BackgroundTransparency=1,Image=image},b)
                end
                label(b,material,image and 36 or 10,0,380,30,13,ink,true)
                b.Activated:Connect(function() search.Text=material end)
            end
            results.CanvasSize=UDim2.fromOffset(0,#keys*35)
            return
        end
        local rows={}
        local maps,seenMaps={},{}
        for _,material in ipairs(keys) do
            for _,row in ipairs(index[material]) do
                if not seenMaps[row.map] then
                    seenMaps[row.map]=true
                    table.insert(maps,row.map)
                end
                if not selectedMap or selectedMap==row.map then
                    table.insert(rows,{material=material,map=row.map,enemy=row.enemy,title=row.title})
                end
            end
        end
        table.sort(maps)
        if selectedMap and not seenMaps[selectedMap] then selectedMap=nil end
        local x,y=0,0
        for _,map in ipairs(maps) do
            local width=math.clamp(#map*7+22,64,210)
            if x+width>432 then x=0; y+=28 end
            local chip=button(mapChips,map,x,y,width,25,selectedMap==map and "accent" or "card")
            chip.TextSize=11
            chip.TextTruncate=Enum.TextTruncate.AtEnd
            chip.Activated:Connect(function()
                if selectedMap==map then selectedMap=nil else selectedMap=map end
                limit=24
                draw()
            end)
            x+=width+5
        end
        mapChips.CanvasSize=UDim2.fromOffset(0,#maps>0 and y+28 or 0)
        if #maps==0 then mapHeading.Text="No matching maps"
        else mapHeading.Text=selectedMap and "Maps • tap selected map to show all" or "Maps with matching enemies • tap to filter" end
        status.Text=tostring(#rows).." map and enemy matches"
        if #rows==0 then
            label(results,"No matching material drops found.",0,0,430,30,13,dim,false)
            return
        end
        local n=math.min(#rows,limit)
        for i=1,n do
            local row=rows[i]
            local card=frame(results,0,(i-1)*72,432,66,"card")
            enemyPicture(card,row.enemy)
            label(card,row.title,72,3,350,22,14,ink,true)
            label(card,row.map.."  •  "..row.material,72,27,350,27,12,dim,false)
        end
        if n<#rows then
            local more=button(results,"Show more",0,n*72,432,30,"accent")
            more.Activated:Connect(function() limit+=24; draw() end)
        end
        results.CanvasSize=UDim2.fromOffset(0,n*72+(n<#rows and 35 or 0))
    end
    on(search:GetPropertyChangedSignal("Text"),function()
        renderVersion+=1
        local version=renderVersion
        limit=24
        selectedMap=nil
        mapChips.CanvasPosition=Vector2.zero
        task.delay(.2,function() if version==renderVersion and loaded then draw() end end)
    end)
    openMaterials=function()
        if loaded then draw(); return end
        if loading then return end
        loading=true
        task.spawn(function()
            loadMaterialCatalog()
            local maps=RS.Maps:GetChildren()
            for i,mod in ipairs(maps) do
                if not gui.Parent then return end
                status.Text="Loading material sources… "..i.."/"..#maps
                if mod:IsA("ModuleScript") then
                    local ok,info=pcall(require,mod)
                    if ok and type(info)=="table" and type(info.Title)=="string" and info.MapModule
                        and not info.Hidden and not info.Contributor and not info.Random then
                        for enemy in pairs(mapEnemies(info)) do
                            local stats=enemyInfo(enemy)
                            if stats and type(stats.MaterialDrop)=="table" then
                                local unique={}
                                for _,raw in pairs(stats.MaterialDrop) do
                                    local material=materialName(raw)
                                    if material and not unique[material] then
                                        unique[material]=true
                                        index[material]=index[material] or {}
                                        table.insert(index[material],{map=readableName(info.Title,mod.Name),enemy=enemy,
                                            title=readableName(stats.Title or stats.Name,enemy)})
                                    end
                                end
                            end
                        end
                    end
                end
                task.wait()
            end
            for _,rows in pairs(index) do
                table.sort(rows,function(a,b)
                    if a.map==b.map then return a.title<b.title end
                    return a.map<b.map
                end)
            end
            loaded=true; loading=false
            if gui.Parent then draw() end
        end)
    end
end)()

on(unload.Activated,function() gui:Destroy() end)
gui.Destroying:Connect(function()
    for _,c in ipairs(connections) do c:Disconnect() end
end)
render()
if workspace:WaitForChild("GameStuff"):FindFirstChild("InElevator") then page("Macro")
else message("Select a deck or press + to create one") end
