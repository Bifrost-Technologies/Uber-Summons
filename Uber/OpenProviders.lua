-- Open provider enrollment; no creator authority is granted by this profile.
local U=Uber
local function now()return GetServerTime()end
local function public(v)if issecretvalue and issecretvalue(v)then return end;return v end
local function integer(n,max)return type(n)=='number'and n==n and n>=0 and n<=max and n%1==0 end
function U:ProviderEligible(class,level)
 return integer(level,255)and ((class=='WARLOCK'and level>=30)or(class=='MAGE'and level>=50))or false
end
function U:LocalProvider()
 local ok,_,class=pcall(UnitClass,'player')
 local good,level=false,nil
 if type(UnitLevel)=='function'then good,level=pcall(UnitLevel,'player')end
 class=ok and public(class)or nil;level=good and public(level)or nil
 return self:ProviderEligible(class,level),class,level
end
function U:OpenProviderDB()
 self.db.openProviders=type(self.db.openProviders)=='table'and self.db.openProviders or {}
 if self.openProviderCache~=self.db.openProviders then
  local count=0
  for k,r in pairs(self.db.openProviders)do
   if type(r)~='table'or type(r.name)~='string'or #r.name==0 or #r.name>100 or r.name:find('[%c|]')or
    self.NameKey(r.name)~=k or not self:ProviderEligible(r.class,r.level)or not integer(r.at,9999999999)or
    r.at>now()+10 or now()-r.at>604800 or count>=200 then self.db.openProviders[k]=nil
   else count=count+1 end
  end
  self.openProviderCache=self.db.openProviders
 end
 return self.db.openProviders
end
local function blocked(self,who)
 local policy=self.db.providerPolicies and self.db.providerPolicies[self.NameKey(who)]
 return type(policy)=='table'and(policy.state=='BANNED'or policy.state=='REMOVED')
end
function U:Approved(who)
 if not self.db or type(who)~='string'or blocked(self,who)then return false end
 if self.NameKey(who)==self.NameKey(GetUnitName('player',true))then local eligible=self:LocalProvider();return eligible end
 local r=self:OpenProviderDB()[self.NameKey(who)]
 return type(r)=='table'and self:ProviderEligible(r.class,r.level)and integer(r.at,9999999999)and
  r.at<=now()+10 and now()-r.at<=604800 or false
end
local driverClass=U.DriverClass
function U:DriverClass(who)
 if self.NameKey(who)==self.NameKey(GetUnitName('player',true))then local _,class=self:LocalProvider();return class end
 local r=self:OpenProviderDB()[self.NameKey(who)]
 return type(r)=='table'and self:ProviderEligible(r.class,r.level)and r.class or driverClass(self,who)
end
function U:ProviderDirectory()
 local list,seen={},{}
 local filters=self.DriverFilters and self:DriverFilters()
 local function add(name)
  if type(name)=='string'and self:Approved(name)and(self:ProviderFilter()=='ALL'or self:CanQueueDriver(name))then
   local class=self:DriverClass(name)
   local allowed=not filters or ((not filters.onlineOnly or self:ProviderLive(name)==true)and
    ((class=='WARLOCK'and filters.warlock)or(class=='MAGE'and filters.mage)))
   local id=self.NameKey(name);if allowed and not seen[id]then seen[id]=true;list[#list+1]=name end
  end
 end
 add(GetUnitName('player',true))
 for _,r in pairs(self:OpenProviderDB())do if type(r)=='table'then add(r.name)end end
 table.sort(list,function(a,b)
  local liveA,liveB=self:ProviderLive(a)==true,self:ProviderLive(b)==true
  if liveA~=liveB then return liveA end
  return a<b
 end)
 self.lastDirectoryCount=#list;return list
end
function U:ActiveDrivers()
 local list={}
 for _,who in ipairs(self:ProviderDirectory())do if self:ProviderLive(who)then list[#list+1]=who end end
 return list
end
local background=U.IsBackgroundPacket
function U:IsBackgroundPacket(kind)return kind=='PROVIDER1'or background(self,kind)end
-- Announce identity before scope/presence/status packets that require eligibility.
-- Use the existing bounded queue, reachability/backoff and native channel controls.
local send=U.Send
local identityKinds={H3=true,S=true,SCOPE1=true,SCOPE2=true,Q3=true,LOCATION4=true}
function U:Send(parts,target,channel)
 if type(parts)=='table'and identityKinds[parts[1]]then
  local eligible,class,level=self:LocalProvider()
  if eligible then
   -- Consecutive scope/presence messages share one identity packet per endpoint.
   self.providerSent=self.providerSent or {}
   local endpoint=(channel or 'WHISPER')..':'..(target or '')
   local previous=self.providerSent[endpoint]
   if not previous or now()-previous.at>=15 or previous.level~=level or previous.class~=class then
    local n=0;for k,r in pairs(self.providerSent)do if now()-r.at>90 then self.providerSent[k]=nil else n=n+1 end end
    if n>=200 and not self.providerSent[endpoint]then return false end
    if not self:Send({'PROVIDER1',class,tostring(level),tostring(now())},target,channel)then return false end
    self.providerSent[endpoint]={at=now(),level=level,class=class}
   end
  end
 end
 return send(self,parts,target,channel)
end
local receive=U.Receive
function U:Receive(text,sender,channel)
 if type(text)=='string'and text:match('^PROVIDER1|')then
  local class,levelText,stamp=text:match('^PROVIDER1|([A-Z]+)|(%d+)|(%d+)$')
  local level,at=tonumber(levelText),tonumber(stamp)
  if not class or not self:ProviderEligible(class,level)or not integer(at,9999999999)or at>now()+10 or now()-at>90 then return end
  local rows=self:OpenProviderDB();local key=self.NameKey(sender);local old=rows[key]
  if type(old)=='table'and integer(old.at,9999999999)and at<old.at then return end
  local count=0
  for k,r in pairs(rows)do
   if type(r)~='table'or not self:ProviderEligible(r.class,r.level)or not integer(r.at,9999999999)or now()-r.at>604800 then rows[k]=nil else count=count+1 end
  end
  if not rows[key]and count>=200 then return end
  -- Only the native sender is enrolled; packets contain no subject name.
  rows[key]={name=sender,class=class,level=level,at=at}
  self:Refresh();return
 end
 return receive(self,text,sender,channel)
end
local discover=U.DiscoverDrivers
function U:DiscoverDrivers(force)
 local result=discover(self,force)
 if result then
  local _,realm=self:Network()
  for _,who in ipairs(self:ProviderDirectory())do
   if self.NameKey(who)~=self.NameKey(GetUnitName('player',true))and self:PeerReachable(who)and #self.queue<70 then self:Send({'HELLO3',realm},who)end
  end
 end
 return result
end
local refresh=U.Refresh
function U:Refresh(...)
 refresh(self,...)
 if self.driverHeader then
  self.driverHeader:SetText((self.online and 'SERVICE OPEN'or'SERVICE CLOSED')..'  |  '..
   (self:Approved(GetUnitName('player',true))and 'Eligible provider'or'Requires level 30+ Warlock or level 50+ Mage'))
 end
end
local tick=U.Tick
function U:Tick(...)
 if self.db and self.online and not self:Approved(GetUnitName('player',true))then self:OpenService()end
 return tick(self,...)
end
local events=CreateFrame('Frame');events:RegisterEvent('PLAYER_LEVEL_UP');events:RegisterEvent('PLAYER_ENTERING_WORLD')
events:SetScript('OnEvent',function()if U.db then U:Refresh()end end)
