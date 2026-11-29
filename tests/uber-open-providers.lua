local checks=0
local function check(v,m)assert(v,m);checks=checks+1 end
local clock,current=100000,'Lock-Realm'
local characters={['Lock-Realm']={class='WARLOCK',level=29},['Mage-Realm']={class='MAGE',level=49},['Rider-Realm']={class='ROGUE',level=60}}
local clients={}
local W={};setmetatable(W,{__index=function()return function()end end})
function W:SetScript(k,v)self.scripts[k]=v end
function W:RegisterEvent(k)self.events[k]=true end
function W:SetText(v)self.text=v end;function W:GetText()return self.text or ''end
function W:Show()self.shown=true end;function W:Hide()self.shown=false end;function W:IsShown()return self.shown==true end
function W:SetShown(v)self.shown=v end
function W:CreateFontString()return CreateFrame()end;W.CreateTexture=W.CreateFontString
CreateFrame=function()return setmetatable({scripts={},events={}},{__index=W})end
UIParent=CreateFrame();UISpecialFrames={};SlashCmdList={};unpack=unpack or table.unpack
StaticPopupDialogs={}
GetServerTime=function()return clock end;GetTime=function()return clock end
GetUnitName=function(unit)return unit=='player'and current or nil end
GetRealmName=function()return 'Realm'end;GetNormalizedRealmName=GetRealmName
GetRealmID=function()return 1 end;GetCurrentRegion=function()return 1 end
UnitFactionGroup=function()return 'Alliance'end
UnitClass=function()return '',characters[current].class end
UnitLevel=function()return characters[current].level end
IsInGuild=function()return true end;IsInGroup=function()return false end;IsInRaid=IsInGroup
InCombatLockdown=function()return false end
C_ChatInfo={RegisterAddonMessagePrefix=function()return true end}
local function make(name)
 current=name;UberDB={};UberSummonLogDB=nil
 for _,file in ipairs(UBER_RUNTIME_FILES or {'Uber','Orders','Drivers','Presence','Billing','Administration','Reservations','Delivery','Interface','Roster','ServiceUI','AdminUI','NetworkStats','Notifications','RealmScope','SummonHelpers','PhaseKeepers','ServicePreferences','SummonLog','PeerDiscovery','OpenProviders','Protocol'})do
  assert(loadfile('Uber/'..file..'.lua'))()
 end
 local u=Uber;u:Init();clients[name]=u;return u
end
local lock=make('Lock-Realm');local mage=make('Mage-Realm');local rider=make('Rider-Realm')
local function activate(name)current=name;Uber=clients[name]end
local function pump()
 for round=1,200 do
  local changed=false
  for sender,u in pairs(clients)do
   local packet=table.remove(u.queue,1)
   if packet then changed=true
    for name,recipient in pairs(clients)do
     if packet.channel=='GUILD'or recipient.NameKey(name)==recipient.NameKey(packet.target)then activate(name);recipient:Receive(packet.text,sender,packet.channel)end
    end
   end
  end
  if round%4==0 then clock=clock+1 end
  if not changed then return end
 end
 error('network did not settle')
end
activate('Lock-Realm')
check(not lock:OpenService(),'level 29 Warlock rejected')
characters[current].level=30
check(lock:OpenService()and lock.online,'level 30 Warlock opens with no approval')
check(lock.db.drivers[lock.NameKey(current)]==nil,'no fake creator approval inserted')
pump();activate('Rider-Realm')
check(rider:Approved('Lock-Realm')and rider:DriverClass('Lock-Realm')=='WARLOCK','new rider learns unreviewed provider')
check(rider:CanBookDriver('Lock-Realm')and rider:ProviderLive('Lock-Realm'),'identity precedes scope and live presence')
check(#rider:ActiveDrivers()==1,'provider appears in active directory')
check(not rider:OpenService(),'level 60 Rogue rejected')
activate('Mage-Realm');check(not mage:OpenService(),'level 49 Mage rejected')
characters[current].level=50
check(mage:OpenService()and mage.online,'level 50 Mage opens without application')
pump();activate('Rider-Realm')
check(rider:DriverClass('Mage-Realm')=='MAGE'and rider:CanBookDriver('Mage-Realm'),'Mage class and scope discovered')
check(#rider:ActiveDrivers()==2,'both eligible providers listed')
check(rider:DriverFilters().availableToMe and rider:DriverFilters().onlineOnly,'origin default availability and online filters preserved')
rider:SetDriverFilter({warlock=false})
check(#rider:ProviderDirectory()==1 and rider:DriverClass(rider:ProviderDirectory()[1])=='MAGE','origin class filter applies to newly enrolled providers')
rider:SetDriverFilter({warlock=true,mage=false})
check(#rider:ProviderDirectory()==1 and rider:DriverClass(rider:ProviderDirectory()[1])=='WARLOCK','Warlock-only filter works after late eligibility override')
rider:SetDriverFilter({warlock=false})
check(#rider:ProviderDirectory()==0 and rider.lastDirectoryCount==0,'empty-filter hint count remains accurate')
rider:SetDriverFilter('RESET')
local lockPeer=rider.peers[rider.NameKey('Lock-Realm')];lockPeer.online=false
check(#rider:ProviderDirectory()==1,'origin online-only filter excludes closed providers')
rider:SetDriverFilter({onlineOnly=false})
check(#rider:ProviderDirectory()==2 and rider:ProviderDirectory()[1]=='Mage-Realm','origin online-first ordering preserved with offline provider visible')
lockPeer.online=true;rider:SetDriverFilter('RESET')
local nativeRealm=GetNormalizedRealmName
GetNormalizedRealmName=function()return 'Realm 1 PvP'end
check(rider:ScopeMatches({realm='Realm 2 PvP',faction='Alliance',region=1}),'origin same-ruleset shard matching retained')
check(not rider:ScopeMatches({realm='Realm 2 Normal',faction='Alliance',region=1}),'different rulesets remain incompatible')
check(not rider:ScopeMatches({realm='Realm 2 PvP',faction='Horde',region=1}),'same ruleset cannot bypass faction gate')
GetNormalizedRealmName=nativeRealm
rider.db.provider='Lock-Realm'
check(rider:Request('Stormwind',nil,{party=1}),'new rider can book open provider')
pump();activate('Lock-Realm')
local requestFound=false;for _,r in pairs(lock.db.inbox)do if r.sender=='Rider-Realm'then requestFound=true end end
check(requestFound,'provider receives request through existing protocol')
activate('Rider-Realm')
local function packet(text,sender,channel)rider:Receive(text,sender or 'Bad-Realm',channel or 'WHISPER')end
packet('PROVIDER1|MAGE|49|'..clock);check(not rider:Approved('Bad-Realm'),'underlevel remote claim rejected')
packet('PROVIDER1|ROGUE|60|'..clock);check(not rider:Approved('Bad-Realm'),'wrong remote class rejected')
packet('PROVIDER1|MAGE|50|'..(clock-91));check(not rider:Approved('Bad-Realm'),'stale advertisement rejected')
packet('PROVIDER1|MAGE|50|'..(clock+11));check(not rider:Approved('Bad-Realm'),'future advertisement rejected')
packet('PROVIDER1|MAGE|50|'..clock..'|Victim-Realm');check(not rider:Approved('Victim-Realm'),'cannot enroll a third-party subject')
packet('PROVIDER1|MAGE|50|'..clock,'Bad-Realm','CHANNEL');check(not rider:Approved('Bad-Realm'),'unsupported channel rejected')
packet('PROVIDER1|MAGE|50|'..clock);check(rider:Approved('Bad-Realm'),'valid native sender profile accepted')
check(not rider:CanBookDriver('Bad-Realm'),'profile alone does not grant scope/bookability')
check(rider.ManageProvider==nil and not rider:IsDispatcher(),'eligibility never grants admin')
local saved=rider.db.openProviders[rider.NameKey('Bad-Realm')]
packet('PROVIDER1|WARLOCK|30|'..(clock-1));check(rider.db.openProviders[rider.NameKey('Bad-Realm')]==saved,'older profile cannot overwrite class')
rider.db.providerPolicies[rider.NameKey('Bad-Realm')]={state='BANNED'}
check(not rider:Approved('Bad-Realm'),'explicit moderation preserved')
for i=1,205 do packet('PROVIDER1|WARLOCK|30|'..clock,'Provider'..i..'-Realm')end
local count=0;for _ in pairs(rider.db.openProviders)do count=count+1 end
check(count==200,'remote profile cache bounded at 200')
clock=clock+604801;check(not rider:Approved('Lock-Realm'),'expired profile no longer authorizes provider')
activate('Lock-Realm');characters[current].level=-1
check(not lock:Approved(current),'unknown native level fails closed')
characters[current].level=30
local secret={};issecretvalue=function(v)return v==secret end
characters[current].level=secret;check(not lock:Approved(current),'restricted level fails closed')
characters[current].level=30
lock:Show();check(lock.driverHeader.text:find('Eligible provider',1,true),'provider desk uses eligibility language')
check(lock.db.providerPolicies[lock.NameKey(current)]==nil,'enrollment does not create billing/moderation policy')
lock.online=false;lock.serviceStartupApplied=nil
lock:ServicePreferences().remember=true;lock:ServicePreferences().open=false
lock:ApplyStartupService();check(not lock.online,'remembered closed service is preserved for eligible provider')
lock.serviceStartupApplied=nil;lock:ServicePreferences().remember=false
lock:ApplyStartupService();check(lock.online,'eligible unreviewed provider can use existing login availability')
lock.db.openProviders={broken=true,evil={name='Other-Realm',class='MAGE',level=60,at=clock}}
check(next(lock:OpenProviderDB())==nil,'malformed and mismatched saved profiles are repaired')
print('PASS: '..checks..' full-manifest open-provider eligibility, discovery, booking and protocol checks')
