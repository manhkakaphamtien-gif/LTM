--=============================================================
--        PHANTOM HUB  |  XENO-SAFE EDITION
--        (Crash-proof: fallback Drawing + no hooks)
--=============================================================
local Players     = game:GetService("Players")
local RunService  = game:GetService("RunService")
local TweenService= game:GetService("TweenService")
local UIS         = game:GetService("UserInputService")
local WS          = game:GetService("Workspace")
local CoreGui     = game:GetService("CoreGui")

local LP   = Players.LocalPlayer
local Cam  = WS.CurrentCamera

-- Dọn dẹp
for _, n in ipairs({"PhantomHub","PhantomIcon"}) do
    local o = CoreGui:FindFirstChild(n)
    if o then o:Destroy() end
end

--=================== STATE ===================
local S = {
    speed = 16, jump = 50,
    god = false, flyEnabled = false, flying = false,
    noclip = false, under = false,
    wallbang = false, infAmmo = false, invis = false, longHit = false,
    espMaster = false, espBox = false, boxSize = 10, boxOpacity = 100,
    espLine = false, linePos = "center", espHealth = false, espName = false,
    chams = false,
    aimHead = false, aimBody = false, aimScape = false, magicBullet = false,
    fovSize = 150, fovOpacity = 100,
}

--=================== UI HELPERS ===================
local function new(cls, props)
    local o = Instance.new(cls)
    for k,v in pairs(props) do if k ~= "Parent" then pcall(function() o[k] = v end) end end
    if props.Parent then o.Parent = props.Parent end
    return o
end
local function corner(p, r) return new("UICorner",{CornerRadius=UDim.new(0,r or 8),Parent=p}) end
local function stroke(p,c,t,tr) return new("UIStroke",{Color=c,Thickness=t or 1,Transparency=tr or 0,Parent=p}) end

--=================== MAIN GUI ===================
local GUI = new("ScreenGui",{Name="PhantomHub",ResetOnSpawn=false,
    Parent=CoreGui,IgnoreGuiInset=true,DisplayOrder=999})

--=================== ICON ===================
local IconWrap = new("Frame",{Parent=GUI,Size=UDim2.fromOffset(54,54),
    Position=UDim2.fromOffset(20,20),
    BackgroundColor3=Color3.fromRGB(18,8,30),BorderSizePixel=0,
    Active=true,ZIndex=10})
corner(IconWrap,27)
local iconStroke = stroke(IconWrap,Color3.fromRGB(168,85,247),2)

new("TextLabel",{Parent=IconWrap,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,
    Text="👻",TextScaled=true,Font=Enum.Font.GothamBlack,
    TextColor3=Color3.fromRGB(200,150,255),ZIndex=11})

task.spawn(function()
    while IconWrap.Parent do
        pcall(function()
            TweenService:Create(iconStroke,TweenInfo.new(1,Enum.EasingStyle.Sine),{Transparency=0.7}):Play()
        end)
        task.wait(1)
        if not IconWrap.Parent then break end
        pcall(function()
            TweenService:Create(iconStroke,TweenInfo.new(1,Enum.EasingStyle.Sine),{Transparency=0}):Play()
        end)
        task.wait(1)
    end
end)

--=================== MAIN WINDOW ===================
local Main = new("Frame",{Parent=GUI,Size=UDim2.fromOffset(560,400),
    Position=UDim2.new(0.5,-280,0.5,-200),
    BackgroundColor3=Color3.fromRGB(10,6,18),BorderSizePixel=0,Visible=false,
    ZIndex=5})
corner(Main,12)
stroke(Main,Color3.fromRGB(139,92,246),1.5)

new("UIGradient",{Parent=Main,
    Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(18,8,32)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(8,4,16)),
    }), Rotation=45})

local Top = new("Frame",{Parent=Main,Size=UDim2.new(1,0,0,42),
    BackgroundColor3=Color3.fromRGB(25,12,45),BorderSizePixel=0})
corner(Top,12)
new("Frame",{Parent=Top,Size=UDim2.new(1,0,0,12),Position=UDim2.new(0,0,1,-12),
    BackgroundColor3=Color3.fromRGB(25,12,45),BorderSizePixel=0})

new("TextLabel",{Parent=Top,Size=UDim2.new(0.5,0,1,0),
    Position=UDim2.new(0,16,0,0),BackgroundTransparency=1,
    Text="PHANTOM HUB",Font=Enum.Font.GothamBlack,TextSize=18,
    TextColor3=Color3.fromRGB(200,150,255),TextXAlignment=Enum.TextXAlignment.Left})

local MinBtn = new("TextButton",{Parent=Top,Size=UDim2.fromOffset(28,28),
    Position=UDim2.new(1,-72,0,7),BackgroundColor3=Color3.fromRGB(50,30,20),
    Text="—",Font=Enum.Font.GothamBold,TextSize=14,
    TextColor3=Color3.fromRGB(255,200,100),AutoButtonColor=false})
corner(MinBtn,6)

local CloseBtn = new("TextButton",{Parent=Top,Size=UDim2.fromOffset(28,28),
    Position=UDim2.new(1,-38,0,7),BackgroundColor3=Color3.fromRGB(60,20,40),
    Text="✕",Font=Enum.Font.GothamBold,TextSize=14,
    TextColor3=Color3.fromRGB(255,100,120),AutoButtonColor=false})
corner(CloseBtn,6)

MinBtn.MouseButton1Click:Connect(function() Main.Visible=false end)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible=false end)

local function makeDraggable(frame, handle)
    local dragging, dragStart, startPos = false, nil, nil
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos  = frame.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                                       startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end
makeDraggable(Main, Top)

--=================== ICON CLICK ===================
local iconPressPos = nil
local iconDragging = false

IconWrap.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1
    or inp.UserInputType == Enum.UserInputType.Touch then
        iconPressPos = inp.Position
        iconDragging = false
    end
end)

UIS.InputChanged:Connect(function(inp)
    if iconPressPos and (inp.UserInputType == Enum.UserInputType.MouseMovement
    or inp.UserInputType == Enum.UserInputType.Touch) then
        if (inp.Position - iconPressPos).Magnitude > 5 then
            iconDragging = true
            local d = inp.Position - iconPressPos
            IconWrap.Position = UDim2.new(0, IconWrap.AbsolutePosition.X + d.X,
                                          0, IconWrap.AbsolutePosition.Y + d.Y)
            iconPressPos = inp.Position
        end
    end
end)

UIS.InputEnded:Connect(function(inp)
    if (inp.UserInputType == Enum.UserInputType.MouseButton1
    or inp.UserInputType == Enum.UserInputType.Touch) and iconPressPos then
        if not iconDragging then
            Main.Visible = not Main.Visible
        end
        iconPressPos = nil
        iconDragging = false
    end
end)

--=================== SIDEBAR + TABS ===================
local Side = new("Frame",{Parent=Main,Size=UDim2.new(0,130,1,-42),
    Position=UDim2.new(0,0,0,42),BackgroundColor3=Color3.fromRGB(14,8,26),
    BorderSizePixel=0})

local Content = new("Frame",{Parent=Main,Size=UDim2.new(1,-130,1,-42),
    Position=UDim2.new(0,130,0,42),BackgroundTransparency=1,BorderSizePixel=0})

local Tabs, Sections = {}, {}
local tabNames = {"Admin","Player","ESP","Aim"}
local tabIcons = {Admin="👑 ",Player="🎮 ",ESP="👁 ",Aim="🎯 "}

for i,name in ipairs(tabNames) do
    local btn = new("TextButton",{Parent=Side,Size=UDim2.new(1,-20,0,40),
        Position=UDim2.new(0,10,0,10+(i-1)*48),
        BackgroundColor3=Color3.fromRGB(22,12,40),
        Text=tabIcons[name]..name,Font=Enum.Font.GothamMedium,TextSize=14,
        TextColor3=Color3.fromRGB(200,200,220),
        TextXAlignment=Enum.TextXAlignment.Left,AutoButtonColor=false})
    corner(btn,8)
    Tabs[name] = btn
    local sec = new("Frame",{Parent=Content,Size=UDim2.fromScale(1,1),
        BackgroundTransparency=1,Visible=false})
    Sections[name] = sec
end

--=================== WIDGETS ===================
local function makeToggle(parent,text,default,callback)
    local row = new("Frame",{Parent=parent,Size=UDim2.new(1,0,0,32),BackgroundTransparency=1})
    new("TextLabel",{Parent=row,Size=UDim2.new(1,-50,1,0),BackgroundTransparency=1,
        Text=text,Font=Enum.Font.Gotham,TextSize=13,
        TextColor3=Color3.fromRGB(220,220,240),TextXAlignment=Enum.TextXAlignment.Left})
    local btn = new("TextButton",{Parent=row,Size=UDim2.fromOffset(36,20),
        Position=UDim2.new(1,-36,0.5,-10),
        BackgroundColor3=Color3.fromRGB(40,20,60),Text="",AutoButtonColor=false})
    corner(btn,10)
    local knob = new("Frame",{Parent=btn,Size=UDim2.fromOffset(16,16),
        Position=UDim2.new(0,2,0.5,-8),
        BackgroundColor3=Color3.fromRGB(150,150,180)})
    corner(knob,8)
    local on = default
    local function set(v)
        on = v
        TweenService:Create(knob,TweenInfo.new(0.15),{
            Position = on and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8),
            BackgroundColor3 = on and Color3.fromRGB(200,140,255) or Color3.fromRGB(150,150,180)
        }):Play()
        TweenService:Create(btn,TweenInfo.new(0.15),{
            BackgroundColor3 = on and Color3.fromRGB(80,40,130) or Color3.fromRGB(40,20,60)
        }):Play()
        if callback then pcall(callback, on) end
    end
    set(default)
    btn.MouseButton1Click:Connect(function() set(not on) end)
    return row
end

local function makeSlider(parent,text,min,max,default,callback)
    local row = new("Frame",{Parent=parent,Size=UDim2.new(1,0,0,48),BackgroundTransparency=1})
    new("TextLabel",{Parent=row,Size=UDim2.new(1,0,0,18),BackgroundTransparency=1,
        Text=text,Font=Enum.Font.Gotham,TextSize=12,
        TextColor3=Color3.fromRGB(220,220,240),TextXAlignment=Enum.TextXAlignment.Left})
    local valueLbl = new("TextLabel",{Parent=row,Size=UDim2.new(1,0,0,18),
        BackgroundTransparency=1,Text=tostring(default),Font=Enum.Font.GothamBold,
        TextSize=12,TextColor3=Color3.fromRGB(180,120,255),
        TextXAlignment=Enum.TextXAlignment.Right})
    local bar = new("TextButton",{Parent=row,Size=UDim2.new(1,0,0,6),
        Position=UDim2.new(0,0,0,26),
        BackgroundColor3=Color3.fromRGB(40,20,60),Text="",AutoButtonColor=false})
    corner(bar,3)
    local fill = new("Frame",{Parent=bar,Size=UDim2.new(0,0,1,0),
        BackgroundColor3=Color3.fromRGB(139,92,246),BorderSizePixel=0})
    corner(fill,3)
    local knob = new("Frame",{Parent=bar,Size=UDim2.fromOffset(12,12),
        Position=UDim2.new(0,-6,0.5,-6),
        BackgroundColor3=Color3.fromRGB(200,150,255),BorderSizePixel=0})
    corner(knob,6)
    local value = default
    local function setValue(v)
        v = math.clamp(v,min,max)
        value = v
        local pct = (v-min)/(max-min)
        fill.Size = UDim2.new(pct,0,1,0)
        knob.Position = UDim2.new(pct,-6,0.5,-6)
        valueLbl.Text = tostring(math.floor(v))
        if callback then pcall(callback, v) end
    end
    setValue(default)
    local drag = false
    bar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch then drag = true end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch then drag = false end
    end)
    UIS.InputChanged:Connect(function(inp)
        if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement
        or inp.UserInputType == Enum.UserInputType.Touch) then
            local pct = math.clamp((inp.Position.X - bar.AbsolutePosition.X)
                / bar.AbsoluteSize.X,0,1)
            setValue(min + pct*(max-min))
        end
    end)
    return row
end

local function makeButton(parent,text,callback)
    local btn = new("TextButton",{Parent=parent,Size=UDim2.new(1,0,0,32),
        BackgroundColor3=Color3.fromRGB(60,30,100),
        Text=text,Font=Enum.Font.GothamMedium,TextSize=13,
        TextColor3=Color3.fromRGB(220,200,255),AutoButtonColor=false})
    corner(btn,6)
    stroke(btn,Color3.fromRGB(139,92,246),1,0.5)
    btn.MouseButton1Click:Connect(function() pcall(callback) end)
    return btn
end

local function makeScroll(parent)
    local sf = new("ScrollingFrame",{Parent=parent,Size=UDim2.fromScale(1,1),
        BackgroundTransparency=1,CanvasSize=UDim2.new(0,0,0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,
        ScrollBarThickness=3,
        ScrollBarImageColor3=Color3.fromRGB(139,92,246)})
    new("UIListLayout",{Parent=sf,Padding=UDim.new(0,6),
        SortOrder=Enum.SortOrder.LayoutOrder})
    new("UIPadding",{Parent=sf,PaddingTop=UDim.new(0,10),
        PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10),
        PaddingBottom=UDim.new(0,10)})
    return sf
end

--=================== TOAST ===================
local function toast(msg)
    local t = new("TextLabel",{Parent=GUI,Size=UDim2.fromOffset(300,40),
        Position=UDim2.new(0.5,-150,1,-60),
        BackgroundColor3=Color3.fromRGB(30,15,50),Text=msg,
        Font=Enum.Font.Gotham,TextSize=14,
        TextColor3=Color3.fromRGB(200,150,255),
        BackgroundTransparency=1,TextTransparency=1,ZIndex=100})
    corner(t,8)
    stroke(t,Color3.fromRGB(139,92,246),1,0.4)
    TweenService:Create(t,TweenInfo.new(0.3),
        {BackgroundTransparency=0.1,TextTransparency=0}):Play()
    task.delay(2,function()
        TweenService:Create(t,TweenInfo.new(0.3),
            {BackgroundTransparency=1,TextTransparency=1}):Play()
        task.wait(0.4); t:Destroy()
    end)
end

--==============================================================
--                        ADMIN SECTION
--==============================================================
local AdminSec = Sections["Admin"]
local AdminBG = new("Frame",{Parent=AdminSec,Size=UDim2.fromScale(1,1),
    BackgroundColor3=Color3.fromRGB(10,5,20),BorderSizePixel=0})
local adminGrad = new("UIGradient",{Parent=AdminBG,
    Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(25,5,50)),
        ColorSequenceKeypoint.new(0.5,Color3.fromRGB(70,25,120)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(25,5,50)),
    })})
task.spawn(function()
    while AdminBG.Parent do
        adminGrad.Offset = Vector2.new(math.sin(tick()*0.6)*0.4, 0)
        task.wait(0.03)
    end
end)

new("TextLabel",{Parent=AdminSec,Size=UDim2.new(1,-40,0,20),
    Position=UDim2.new(0,20,0.5,-60),BackgroundTransparency=1,
    Text="✦ ADMIN ✦",Font=Enum.Font.GothamBold,TextSize=14,
    TextColor3=Color3.fromRGB(200,180,255)})

local AdminText = new("TextLabel",{Parent=AdminSec,Size=UDim2.new(1,-40,0,60),
    Position=UDim2.new(0,20,0.5,-30),BackgroundTransparency=1,
    Text="LIONEL TIẾN MẠNH",Font=Enum.Font.GothamBlack,
    TextSize=36,TextColor3=Color3.fromRGB(220,170,255),
    TextTransparency=1})
local textGrad = new("UIGradient",{Parent=AdminText,
    Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(255,100,200)),
        ColorSequenceKeypoint.new(0.5,Color3.fromRGB(170,100,255)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(100,200,255)),
    })})
local textStroke = new("UIStroke",{Parent=AdminText,Thickness=2,
    Color=Color3.fromRGB(180,100,255),Transparency=1})

task.spawn(function()
    while AdminText.Parent do
        textGrad.Rotation = (textGrad.Rotation + 1) % 360
        task.wait(0.03)
    end
end)

local function playAdminReveal()
    AdminText.TextTransparency = 1
    AdminText.TextSize = 14
    textStroke.Transparency = 1
    TweenService:Create(AdminText,
        TweenInfo.new(0.9,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),
        {TextTransparency=0,TextSize=36}):Play()
    TweenService:Create(textStroke,
        TweenInfo.new(1.5,Enum.EasingStyle.Quart),
        {Transparency=0.2}):Play()
end

--==============================================================
--                       PLAYER SECTION
--==============================================================
local PlayerScroll = makeScroll(Sections["Player"])

makeSlider(PlayerScroll,"🏃 Speed (WalkSpeed)",16,1000,16,function(v)
    S.speed = v
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = v end
end)

makeSlider(PlayerScroll,"🦘 Jump (JumpPower)",50,1000,50,function(v)
    S.jump = v
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.UseJumpPower = true; hum.JumpPower = v end
end)

makeToggle(PlayerScroll,"🛡️ Bất tử (Godmode)",false,function(v) S.god = v end)
makeToggle(PlayerScroll,"🦋 Bay (Double-tap Space)",false,function(v)
    S.flyEnabled = v
    if not v and S.flying then S.flying = false end
end)
makeToggle(PlayerScroll,"🚪 Noclip",false,function(v) S.noclip = v end)
makeToggle(PlayerScroll,"🕳️ Under (chui 2m dưới đất)",false,function(v) S.under = v end)
makeToggle(PlayerScroll,"🔫 Wallbang (Xeno: tắt)",false,function(v) S.wallbang = v end)
makeToggle(PlayerScroll,"♾️ Bỏ qua nạp đạn",false,function(v) S.infAmmo = v end)
makeToggle(PlayerScroll,"👻 Tàng hình",false,function(v) S.invis = v end)
makeToggle(PlayerScroll,"🎯 Bắn/Đánh siêu xa",false,function(v) S.longHit = v end)

makeButton(PlayerScroll,"📍 Tele tới player gần nhất (2m)",function()
    if not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart") then return end
    local best, bestD = nil, math.huge
    local myPos = LP.Character.HumanoidRootPart.Position
    for _,p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local d = (hrp.Position - myPos).Magnitude
                if d < bestD then best, bestD = p, d end
            end
        end
    end
    if best then
        LP.Character.HumanoidRootPart.CFrame = best.Character.HumanoidRootPart.CFrame * CFrame.new(0,0,2)
        toast("Đã tele tới "..best.Name)
    end
end)

makeButton(PlayerScroll,"🌀 Thu gom người chơi lại gần",function()
    if not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart") then return end
    local myCF = LP.Character.HumanoidRootPart.CFrame
    for _,p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.CFrame = myCF * CFrame.new(math.random(-2,2),0,math.random(-2,2))
            end
        end
    end
    toast("Đã thu gom người chơi!")
end)

--==============================================================
--                        ESP SECTION
--==============================================================
local ESPScroll = makeScroll(Sections["ESP"])

makeToggle(ESPScroll,"👁 Tổng ESP",false,function(v) S.espMaster = v end)
makeToggle(ESPScroll,"📦 ESP Box",false,function(v) S.espBox = v end)
makeSlider(ESPScroll,"📏 Box Size",1,30,10,function(v) S.boxSize = v end)
makeSlider(ESPScroll,"🌫 Box Opacity",0,100,100,function(v) S.boxOpacity = v end)
makeToggle(ESPScroll,"📏 ESP Line",false,function(v) S.espLine = v end)

local lineRow = new("Frame",{Parent=ESPScroll,Size=UDim2.new(1,0,0,32),BackgroundTransparency=1})
local linePosNames = {"Top","Center","Bottom"}
local linePosKeys  = {"top","center","bottom"}
local lineBtns = {}
for i=1,3 do
    local b = new("TextButton",{Parent=lineRow,Size=UDim2.new(0.32,-2,1,0),
        Position=UDim2.new((i-1)*0.33,0,0,0),
        BackgroundColor3=Color3.fromRGB(40,20,60),Text=linePosNames[i],
        Font=Enum.Font.Gotham,TextSize=12,
        TextColor3=Color3.fromRGB(220,220,240),AutoButtonColor=false})
    corner(b,6)
    lineBtns[i] = b
    b.MouseButton1Click:Connect(function()
        S.linePos = linePosKeys[i]
        for j,bb in ipairs(lineBtns) do
            TweenService:Create(bb,TweenInfo.new(0.15),{
                BackgroundColor3 = (j==i) and Color3.fromRGB(80,40,130) or Color3.fromRGB(40,20,60)
            }):Play()
        end
    end)
end

makeToggle(ESPScroll,"❤️ ESP Máu",false,function(v) S.espHealth = v end)
makeToggle(ESPScroll,"📝 ESP Tên",false,function(v) S.espName = v end)
makeToggle(ESPScroll,"🌈 Chams (viền cầu vồng)",false,function(v) S.chams = v end)

--==============================================================
--                        AIM SECTION
--==============================================================
local AimScroll = makeScroll(Sections["Aim"])

makeToggle(AimScroll,"🎯 Aim Head",false,function(v) S.aimHead = v end)
makeToggle(AimScroll,"🎯 Aim Body",false,function(v) S.aimBody = v end)
makeToggle(AimScroll,"🎯 Aim Scape (Root)",false,function(v) S.aimScape = v end)
makeToggle(AimScroll,"💫 Magic Bullet (Xeno: tắt)",false,function(v) S.magicBullet = v end)
makeSlider(AimScroll,"⭕ FOV Size",50,600,150,function(v) S.fovSize = v end)
makeSlider(AimScroll,"🌫 FOV Opacity",0,100,100,function(v) S.fovOpacity = v end)

--==============================================================
--                    TAB SWITCHING
--==============================================================
local function switchTab(name)
    for n,sec in pairs(Sections) do sec.Visible = (n==name) end
    for n,btn in pairs(Tabs) do
        TweenService:Create(btn,TweenInfo.new(0.2),{
            BackgroundColor3 = (n==name) and Color3.fromRGB(80,30,140) or Color3.fromRGB(22,12,40)
        }):Play()
        btn.TextColor3 = (n==name) and Color3.fromRGB(255,220,255) or Color3.fromRGB(200,200,220)
    end
    if name == "Admin" then playAdminReveal() end
end

for name,btn in pairs(Tabs) do
    btn.MouseButton1Click:Connect(function() switchTab(name) end)
end
switchTab("Player")

--==============================================================
--              FEATURE HELPERS (SAFE)
--==============================================================
local function getTarget()
    local best, bestDist = nil, math.huge
    local center = Cam.ViewportSize / 2
    for _,p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local part
                if S.aimHead then part = p.Character:FindFirstChild("Head")
                elseif S.aimBody then part = p.Character:FindFirstChild("UpperTorso") or p.Character:FindFirstChild("Torso")
                elseif S.aimScape then part = p.Character:FindFirstChild("HumanoidRootPart")
                end
                if part then
                    local sp, onScreen = Cam:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local d = (Vector2.new(sp.X,sp.Y) - center).Magnitude
                        if d < S.fovSize and d < bestDist then
                            best, bestDist = part, d
                        end
                    end
                end
            end
        end
    end
    return best
end

--==============================================================
--                     LOOPS (SAFE)
--==============================================================
-- Godmode
task.spawn(function()
    while true do
        task.wait(0.1)
        if S.god and LP.Character then
            local hum = LP.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
        end
    end
end)

-- Noclip + Invisible + InfAmmo + LongHit
RunService.Heartbeat:Connect(function()
    if not LP.Character then return end

    if S.noclip then
        for _,v in ipairs(LP.Character:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = false end
        end
    end

    if S.invis then
        for _,v in ipairs(LP.Character:GetDescendants()) do
            if v:IsA("BasePart") then v.Transparency = 1 end
            if v:IsA("Decal") or v:IsA("Texture") then v.Transparency = 1 end
        end
    end

    if S.infAmmo then
        local tool = LP.Character:FindFirstChildOfClass("Tool")
        if tool then
            for _,v in ipairs(tool:GetDescendants()) do
                pcall(function()
                    if (v:IsA("IntValue") or v:IsA("NumberValue")) and
                       (v.Name:lower():find("ammo") or v.Name:lower():find("clip") or v.Name:lower():find("mag")) then
                        if v.Value < 999 then v.Value = 999 end
                    end
                end)
            end
        end
    end

    if S.longHit then
        local tool = LP.Character:FindFirstChildOfClass("Tool")
        if tool then
            for _,v in ipairs(tool:GetDescendants()) do
                pcall(function()
                    if v:IsA("NumberValue") and
                       (v.Name:lower():find("range") or v.Name:lower():find("distance") or v.Name:lower():find("reach")) then
                        v.Value = 1000
                    end
                end)
            end
        end
    end
end)

-- Under (Xeno-safe: dùng raycast mới)
RunService.Heartbeat:Connect(function()
    if not (S.under and LP.Character) then return end
    local hrp = LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    pcall(function()
        local params = RaycastParams.new()
        params.FilterDescendantsInstances = {LP.Character}
        params.FilterType = Enum.RaycastFilterType.Exclude
        local result = WS:Raycast(hrp.Position, Vector3.new(0,-100,0), params)
        if result then
            hrp.CFrame = CFrame.new(result.Position - Vector3.new(0,2,0))
        end
    end)
end)

-- Fly
local flyBV, flyBG = nil, nil
local function startFly()
    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp then return end
    if hum then hum.PlatformStand = true end
    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e5,1e5,1e5)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = hrp
    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(1e5,1e5,1e5)
    flyBG.P = 3000; flyBG.D = 200
    flyBG.Parent = hrp
    S.flying = true
end
local function stopFly()
    S.flying = false
    if flyBV then flyBV:Destroy(); flyBV = nil end
    if flyBG then flyBG:Destroy(); flyBG = nil end
    if LP.Character then
        local hum = LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end
end

local lastSpace = 0
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Space and S.flyEnabled then
        local now = tick()
        if now - lastSpace < 0.3 then
            if S.flying then stopFly() else startFly() end
        end
        lastSpace = now
    end
end)

RunService.RenderStepped:Connect(function()
    if not (S.flying and flyBV and flyBG and LP.Character) then return end
    local dir = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir += Cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= Cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= Cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir += Cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0,1,0) end
    if dir.Magnitude > 0 then dir = dir.Unit end
    flyBV.Velocity = dir * 80
    flyBG.CFrame = Cam.CFrame
end)

LP.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = S.speed
        hum.UseJumpPower = true
        hum.JumpPower  = S.jump
    end
end)

--==============================================================
--                     ESP (XENO-SAFE)
--==============================================================
-- Xeno có Drawing nhưng nhiều property khác → test từng property
local function testDrawing()
    local ok = pcall(function()
        local sq = Drawing.new("Square")
        sq.Visible = false
        sq.Color = Color3.new(1,1,1)
        sq.Transparency = 1
        sq.Thickness = 1
        sq.Filled = false
        sq.Size = Vector2.new(10,10)
        sq.Position = Vector2.new(0,0)
        sq:Remove()
        return true
    end)
    return ok
end

local hasDrawing = testDrawing()
print("[Phantom Hub] Drawing support:", hasDrawing)

local espCache = {}

local function makeESPObj()
    local o = {}
    pcall(function()
        o.box = Drawing.new("Square")
        o.box.Visible = false
    end)
    pcall(function()
        o.name = Drawing.new("Text")
        o.name.Visible = false
    end)
    pcall(function()
        o.health = Drawing.new("Square")
        o.health.Visible = false
        o.hpbg = Drawing.new("Square")
        o.hpbg.Visible = false
    end)
    pcall(function()
        o.line = Drawing.new("Line")
        o.line.Visible = false
    end)
    return o
end

local function getESP(p)
    if not espCache[p] then espCache[p] = makeESPObj() end
    return espCache[p]
end

if hasDrawing then
    RunService.RenderStepped:Connect(function()
        pcall(function()
            for _,p in ipairs(Players:GetPlayers()) do
                local d = getESP(p)
                local hide = true
                local char = p.Character
                if S.espMaster and p ~= LP and char then
                    local head = char:FindFirstChild("Head")
                    local hrp  = char:FindFirstChild("HumanoidRootPart")
                    local hum  = char:FindFirstChildOfClass("Humanoid")
                    if head and hrp and hum and hum.Health > 0 then
                        local top, on1 = Cam:WorldToViewportPoint(head.Position + Vector3.new(0,0.5,0))
                        local bot, on2 = Cam:WorldToViewportPoint(hrp.Position - Vector3.new(0,3,0))
                        if on1 or on2 then
                            hide = false
                            local height = math.abs(bot.Y - top.Y)
                            local width  = height * 0.5 * (S.boxSize / 10)
                            local x, y = top.X - width/2, top.Y

                            if d.box then
                                d.box.Visible = S.espBox
                                d.box.Size = Vector2.new(width, height)
                                d.box.Position = Vector2.new(x, y)
                                d.box.Color = Color3.fromRGB(180,120,255)
                                d.box.Thickness = 1
                                d.box.Transparency = S.boxOpacity/100
                            end

                            if d.name then
                                d.name.Visible = S.espName
                                d.name.Text = p.Name
                                d.name.Size = 13
                                d.name.Center = true
                                d.name.Outline = true
                                d.name.OutlineColor = Color3.fromRGB(0,0,0)
                                d.name.Color = Color3.fromRGB(220,180,255)
                                d.name.Position = Vector2.new(top.X, top.Y-18)
                            end

                            if S.espHealth then
                                local hp = hum.Health/hum.MaxHealth
                                if d.hpbg then
                                    d.hpbg.Visible = true
                                    d.hpbg.Size = Vector2.new(3,height)
                                    d.hpbg.Position = Vector2.new(x-6,y)
                                    d.hpbg.Color = Color3.fromRGB(30,10,40)
                                    d.hpbg.Filled = true
                                end
                                if d.health then
                                    d.health.Visible = true
                                    d.health.Size = Vector2.new(3,height*hp)
                                    d.health.Position = Vector2.new(x-6, y + height*(1-hp))
                                    d.health.Color = Color3.fromRGB(80,255,80):Lerp(Color3.fromRGB(255,80,80),1-hp)
                                    d.health.Filled = true
                                end
                            else
                                if d.health then d.health.Visible = false end
                                if d.hpbg then d.hpbg.Visible = false end
                            end

                            if d.line then
                                d.line.Visible = S.espLine
                                if S.espLine then
                                    local vs = Cam.ViewportSize
                                    local origin
                                    if S.linePos == "top" then origin = Vector2.new(vs.X/2, 0)
                                    elseif S.linePos == "bottom" then origin = Vector2.new(vs.X/2, vs.Y)
                                    else origin = Vector2.new(vs.X/2, vs.Y/2) end
                                    d.line.From = origin
                                    d.line.To = Vector2.new(top.X, top.Y)
                                    d.line.Color = Color3.fromRGB(180,120,255)
                                    d.line.Thickness = 1
                                end
                            end
                        end
                    end
                end
                if hide then
                    if d.box then d.box.Visible = false end
                    if d.name then d.name.Visible = false end
                    if d.health then d.health.Visible = false end
                    if d.hpbg then d.hpbg.Visible = false end
                    if d.line then d.line.Visible = false end
                end
            end
        end)
    end)

    Players.PlayerRemoving:Connect(function(p)
        local d = espCache[p]
        if d then
            for _,dr in pairs(d) do pcall(function() dr:Remove() end) end
            espCache[p] = nil
        end
    end)
end

--=================== CHAMS ===================
local chamsHL = {}
RunService.Heartbeat:Connect(function()
    pcall(function()
        local hue = (tick()*0.4) % 1
        for p,hl in pairs(chamsHL) do
            if hl and hl.Parent then
                hl.FillColor    = Color3.fromHSV(hue,1,1)
                hl.OutlineColor = Color3.fromHSV((hue+0.5)%1,1,1)
            end
        end
        for _,p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                if S.chams then
                    if not chamsHL[p] or not chamsHL[p].Parent then
                        local hl = Instance.new("Highlight")
                        hl.FillColor = Color3.fromRGB(255,100,200)
                        hl.OutlineColor = Color3.fromRGB(150,100,255)
                        hl.FillTransparency = 0.35
                        hl.OutlineTransparency = 0
                        hl.Adornee = p.Character
                        hl.Parent = p.Character
                        chamsHL[p] = hl
                    else
                        chamsHL[p].Adornee = p.Character
                    end
                else
                    if chamsHL[p] then chamsHL[p]:Destroy(); chamsHL[p] = nil end
                end
            end
        end
    end)
end)

--==============================================================
--                     AIM (XENO-SAFE)
--==============================================================
local fovCircle
if hasDrawing then
    pcall(function()
        fovCircle = Drawing.new("Circle")
        fovCircle.Visible = false
        fovCircle.Thickness = 1
        fovCircle.NumSides = 60
        fovCircle.Filled = false
        fovCircle.Color = Color3.fromRGB(180,120,255)

        RunService.RenderStepped:Connect(function()
            local active = S.aimHead or S.aimBody or S.aimScape
            fovCircle.Visible = active
            if active then
                fovCircle.Position = Cam.ViewportSize / 2
                fovCircle.Radius = S.fovSize
                fovCircle.Transparency = S.fovOpacity/100
            end
        end)
    end)
end

-- Camera aimbot (giữ chuột phải)
RunService.RenderStepped:Connect(function()
    if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    and (S.aimHead or S.aimBody or S.aimScape) then
        local target = getTarget()
        if target then
            Cam.CFrame = CFrame.new(Cam.CFrame.Position, target.Position)
        end
    end
end)

-- KHÔNG dùng hookmetamethod / hookfunction trên Xeno
-- Magic Bullet + Wallbang đã bị tắt ở UI (đánh dấu "Xeno: tắt")

--==============================================================
--                          END
--==============================================================
toast("👻 Phantom Hub (Xeno-safe) đã load!")
