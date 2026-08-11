-- fucking script v8.1 — Madium v2 fix (wait for services)
wait(1)
local p,u,w,r,l,m,h
p=game:GetService("Players")
u=game:GetService("UserInputService")
w=game:GetService("Workspace")
r=game:GetService("RunService")
l=p.LocalPlayer
m=l:GetMouse()
h=w.CurrentCamera

local S={ESP=true,ESPD=5000,AIM=true,AIMF=180,AIMS=0.12,AIMP="Head",AIMV=true,KA=false,KAR=15,KAS=0.1,AS=true,REP=true,REPR=30}
local E={}local T={}local LH=0
local function CE(pl)if E[pl]then return end;local c=pl.Character;if not c then return end;local hd=c:FindFirstChild("Head");if not hd then return end;local bg=Instance.new("BillboardGui",hd);bg.Size=UDim2.new(0,200,0,28);bg.StudsOffset=Vector3.new(0,2.5,0);bg.AlwaysOnTop=true;local nm=Instance.new("TextLabel",bg);nm.Size=UDim2.new(1,0,0,13);nm.Position=UDim2.new(0,0,0,-13);nm.BackgroundTransparency=1;nm.TextColor3=Color3.new(1,1,1);nm.TextStrokeTransparency=0.5;nm.Text=pl.Name;nm.Font=Enum.Font.SourceSansBold;nm.TextSize=12;local ds=Instance.new("TextLabel",bg);ds.Size=UDim2.new(1,0,0,11);ds.BackgroundTransparency=1;ds.TextColor3=Color3.new(0.8,0.8,0.8);ds.TextStrokeTransparency=0.5;ds.Text="0s";ds.Font=Enum.Font.SourceSans;ds.TextSize=10;E[pl]={B=bg,D=ds}end
local function RE(pl)if E[pl]then E[pl].B:Destroy();E[pl]=nil end end
local function UE()for _,pl in ipairs(p:GetPlayers())do if pl==l then RE(pl)elseif S.ESP and pl.Character and l.Character then local pr=pl.Character:FindFirstChild("HumanoidRootPart");local mr=l.Character:FindFirstChild("HumanoidRootPart");if pr and mr then local d=(mr.Position-pr.Position).Magnitude;if d<=S.ESPD then CE(pl);if E[pl]then E[pl].B.Enabled=true;E[pl].D.Text=math.floor(d).."s"end else if E[pl]then E[pl].B.Enabled=false end end end else if E[pl]then E[pl].B.Enabled=false end end end end
local function UT()for _,t in ipairs(T)do pcall(function()t:Destroy()end)end;T={};if not S.ESP then return end;if not l.Character then return end;local mr=l.Character:FindFirstChild("HumanoidRootPart");if not mr then return end;for _,pl in ipairs(p:GetPlayers())do if pl~=l and pl.Character then local pr=pl.Character:FindFirstChild("HumanoidRootPart");if pr and(mr.Position-pr.Position).Magnitude<=S.ESPD then local a0=Instance.new("Attachment",mr);local a1=Instance.new("Attachment",pr);local b=Instance.new("Beam",mr);b.Attachment0=a0;b.Attachment1=a1;b.Color=ColorSequence.new(Color3.new(1,0.3,0.3));b.Width0=0.05;b.Width1=0.05;b.FaceCamera=true;table.insert(T,b)end end end end
local function IV(pt)local o=h.CFrame.Position;local d=(pt.Position-o).Unit*1000;local r=Ray.new(o,d);local ht=w:FindPartOnRayWithIgnoreList(r,{l.Character});return ht and ht:IsDescendantOf(pt.Parent)end
local function GC()local cl=nil;local sd=S.AIMF;for _,pl in ipairs(p:GetPlayers())do if pl~=l and pl.Character then local pt=pl.Character:FindFirstChild(S.AIMP)or pl.Character:FindFirstChild("Head");if pt then local sp,on=h:WorldToViewportPoint(pt.Position);if on then local d=(Vector2.new(sp.X,sp.Y)-Vector2.new(m.X,m.Y)).Magnitude;if d<sd then if not S.AIMV or IV(pt)then sd=d;cl=pl end end end end end end;return cl end
local function AS()if not S.AIM then return end;local t=GC();if t and t.Character then local pt=t.Character:FindFirstChild(S.AIMP)or t.Character:FindFirstChild("Head");if pt then h.CFrame=h.CFrame:Lerp(CFrame.new(h.CFrame.Position,pt.Position),S.AIMS)end end end
local function KS()if not S.KA then return end;if tick()-LH<S.KAS then return end;local ch=l.Character;if not ch then return end;local mr=ch:FindFirstChild("HumanoidRootPart");if not mr then return end;for _,pl in ipairs(p:GetPlayers())do if pl~=l and pl.Character then local pr=pl.Character:FindFirstChild("HumanoidRootPart");local ph=pl.Character:FindFirstChild("Head");if pr and ph and(mr.Position-pr.Position).Magnitude<=S.KAR then local op=mr.CFrame;mr.CFrame=pr.CFrame*CFrame.new(0,0,2);local tool=ch:FindFirstChildOfClass("Tool");if tool and tool:FindFirstChild("Handle")then pcall(function()firetouchinterest(tool.Handle,ph,0)firetouchinterest(tool.Handle,ph,1)end)end;mr.CFrame=op;LH=tick();break end end end end
local function AN()if not S.AS then return end;local ch=l.Character;if not ch then return end;local hm=ch:FindFirstChildOfClass("Humanoid");if hm then hm:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false)hm:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,false)end end
local function AR()if not S.REP then return end;local ch=l.Character;if not ch then return end;local mr=ch:FindFirstChild("HumanoidRootPart");if not mr then return end;for _,obj in ipairs(w:GetDescendants())do if obj:IsA("BasePart")and obj.Name:lower():find("gen")then if(mr.Position-obj.Position).Magnitude<=S.REPR then local pp=obj:FindFirstChildOfClass("ProximityPrompt");if pp then pcall(function()fireproximityprompt(pp)end)end;local cd=obj:FindFirstChildOfClass("ClickDetector");if cd then pcall(function()fireclickdetector(cd)end)end end end end end

local cg=pcall(function()return game:GetService("CoreGui")end)and game:GetService("CoreGui")or l.PlayerGui
local sg=Instance.new("ScreenGui",cg);sg.Name="FS"
local mn=Instance.new("Frame",sg);mn.Size=UDim2.new(0,320,0,220);mn.Position=UDim2.new(0,120,0,100);mn.BackgroundColor3=Color3.fromRGB(15,15,20);mn.BorderSizePixel=0
local hd=Instance.new("Frame",mn);hd.Size=UDim2.new(1,0,0,26);hd.BackgroundColor3=Color3.fromRGB(8,8,12);hd.BorderSizePixel=0
local ht=Instance.new("TextLabel",hd);ht.Text="fucking script";ht.Size=UDim2.new(0,130,1,0);ht.Position=UDim2.new(0,8,0,0);ht.BackgroundTransparency=1;ht.TextColor3=Color3.fromRGB(220,220,230);ht.Font=Enum.Font.SourceSansBold;ht.TextSize=12;ht.TextXAlignment=Enum.TextXAlignment.Left
local cb=Instance.new("TextButton",hd);cb.Text="X";cb.Size=UDim2.new(0,24,0,24);cb.Position=UDim2.new(1,-26,0,1);cb.BackgroundTransparency=1;cb.TextColor3=Color3.fromRGB(180,180,180);cb.Font=Enum.Font.SourceSansBold;cb.TextSize=14;cb.MouseButton1Click:Connect(function()mn.Visible=false end)
local dg=false;local ds=nil;local sp=nil
hd.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then dg=true;ds=i.Position;sp=mn.Position end end)
u.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then dg=false end end)
u.InputChanged:Connect(function(i)if dg and i.UserInputType==Enum.UserInputType.MouseMovement then local d=i.Position-ds;mn.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)end end)
local sf=Instance.new("ScrollingFrame",mn);sf.Size=UDim2.new(1,-14,1,-34);sf.Position=UDim2.new(0,7,0,30);sf.BackgroundTransparency=1;sf.BorderSizePixel=0;sf.ScrollBarThickness=2;sf.ScrollBarImageColor3=Color3.fromRGB(40,40,50);sf.CanvasSize=UDim2.new(0,0,0,500)
local li=Instance.new("UIListLayout",sf);li.Padding=UDim.new(0,5)
local function TG(label,get,set)
 local f=Instance.new("Frame",sf);f.Size=UDim2.new(1,0,0,22);f.BackgroundTransparency=1
 local lb=Instance.new("TextLabel",f);lb.Text=label;lb.Size=UDim2.new(0,160,1,0);lb.Position=UDim2.new(0,2,0,0);lb.BackgroundTransparency=1;lb.TextColor3=Color3.fromRGB(200,200,210);lb.Font=Enum.Font.SourceSans;lb.TextSize=11;lb.TextXAlignment=Enum.TextXAlignment.Left
 local tg=Instance.new("Frame",f);tg.Size=UDim2.new(0,30,0,15);tg.Position=UDim2.new(1,-34,0,3);tg.BackgroundColor3=get()and Color3.fromRGB(130,100,255)or Color3.fromRGB(50,50,60);tg.BorderSizePixel=0
 local cr=Instance.new("UICorner",tg);cr.CornerRadius=UDim.new(1,0)
 local dt=Instance.new("Frame",tg);dt.Size=UDim2.new(0,11,0,11);dt.Position=get()and UDim2.new(0,17,0,2)or UDim2.new(0,2,0,2);dt.BackgroundColor3=Color3.fromRGB(255,255,255);dt.BorderSizePixel=0
 local dc=Instance.new("UICorner",dt);dc.CornerRadius=UDim.new(1,0)
 local tb=Instance.new("TextButton",tg);tb.Size=UDim2.new(1,0,1,0);tb.BackgroundTransparency=1;tb.Text=""
 tb.MouseButton1Click:Connect(function()local nv=not get();set(nv);tg.BackgroundColor3=nv and Color3.fromRGB(130,100,255)or Color3.fromRGB(50,50,60);dt.Position=nv and UDim2.new(0,17,0,2)or UDim2.new(0,2,0,2)end)
end
local function SL(label,get,set,min,max,sfx)
 local f=Instance.new("Frame",sf);f.Size=UDim2.new(1,0,0,32);f.BackgroundTransparency=1
 local v=get();local dv=math.floor(v*100+0.5)/100
 local lb=Instance.new("TextLabel",f);lb.Text=label;lb.Size=UDim2.new(0,80,0,12);lb.Position=UDim2.new(0,2,0,0);lb.BackgroundTransparency=1;lb.TextColor3=Color3.fromRGB(200,200,210);lb.Font=Enum.Font.SourceSans;lb.TextSize=11;lb.TextXAlignment=Enum.TextXAlignment.Left
 local vl=Instance.new("TextLabel",f);vl.Text=dv..(sfx or"");vl.Size=UDim2.new(0,45,0,12);vl.Position=UDim2.new(1,-49,0,0);vl.BackgroundTransparency=1;vl.TextColor3=Color3.fromRGB(130,100,255);vl.Font=Enum.Font.SourceSansSemibold;vl.TextSize=10;vl.TextXAlignment=Enum.TextXAlignment.Right
 local bg=Instance.new("Frame",f);bg.Size=UDim2.new(1,-6,0,5);bg.Position=UDim2.new(0,3,0,17);bg.BackgroundColor3=Color3.fromRGB(40,40,50);bg.BorderSizePixel=0
 local bc=Instance.new("UICorner",bg);bc.CornerRadius=UDim.new(1,0)
 local fl=Instance.new("Frame",bg);fl.Size=UDim2.new((v-min)/(max-min),0,1,0);fl.BackgroundColor3=Color3.fromRGB(130,100,255);fl.BorderSizePixel=0
 local fc=Instance.new("UICorner",fl);fc.CornerRadius=UDim.new(1,0)
 local sl=false;local sb=Instance.new("TextButton",bg);sb.Size=UDim2.new(1,0,1,8);sb.Position=UDim2.new(0,0,0,-1);sb.BackgroundTransparency=1;sb.Text=""
 sb.MouseButton1Down:Connect(function()sl=true end)
 u.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then sl=false end end)
 u.InputChanged:Connect(function(i)if sl and i.UserInputType==Enum.UserInputType.MouseMovement then local r=math.clamp((i.Position.X-bg.AbsolutePosition.X)/bg.AbsoluteSize.X,0,1);local nv=min+r*(max-min);nv=math.floor(nv*100+0.5)/100;nv=math.clamp(nv,min,max);set(nv);vl.Text=nv..(sfx or"");fl.Size=UDim2.new((nv-min)/(max-min),0,1,0)end end)
end
TG("Aimbot",function()return S.AIM end,function(v)S.AIM=v end)
SL("FOV",function()return S.AIMF end,function(v)S.AIMF=v end,10,360,"°")
SL("Smooth",function()return S.AIMS end,function(v)S.AIMS=v end,0.01,1,"")
TG("Visibility Check",function()return S.AIMV end,function(v)S.AIMV=v end)
TG("ESP",function()return S.ESP end,function(v)S.ESP=v end)
SL("ESP Distance",function()return S.ESPD end,function(v)S.ESPD=v end,100,10000,"s")
TG("Kill Aura",function()return S.KA end,function(v)S.KA=v end)
SL("KA Range",function()return S.KAR end,function(v)S.KAR=v end,1,50,"s")
SL("KA Speed",function()return S.KAS end,function(v)S.KAS=v end,0.01,1,"s")
TG("Anti Stun",function()return S.AS end,function(v)S.AS=v end)
TG("Auto Repair",function()return S.REP end,function(v)S.REP=v end)
SL("Repair Range",function()return S.REPR end,function(v)S.REPR=v end,5,100,"s")

u.InputBegan:Connect(function(i,g)if not g and i.KeyCode==Enum.KeyCode.RightControl then mn.Visible=not mn.Visible end end)

for _,pl in ipairs(p:GetPlayers())do if pl~=l then CE(pl)end end
p.PlayerAdded:Connect(function(pl)if pl~=l then CE(pl)end end)
p.PlayerRemoving:Connect(RE)
r.RenderStepped:Connect(function()pcall(UE)pcall(UT)pcall(AS)end)
r.Heartbeat:Connect(function()pcall(KS)pcall(AN)pcall(AR)end)

print("fucking script v8.1 loaded | RCtrl | potato.cc")
