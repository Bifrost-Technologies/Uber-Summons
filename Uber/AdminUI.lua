local U=Uber
local function stamp(t)return date and date("%Y-%m-%d %H:%M",t)or tostring(t)end
local function label(f,text,x,y,w,h,big)
 local t=f:CreateFontString(nil,"OVERLAY",big and "GameFontNormalLarge"or "GameFontHighlightSmall");t:SetPoint("TOPLEFT",x,y);t:SetSize(w,h or 26);t:SetJustifyH("LEFT");t:SetJustifyV("TOP");t:SetText(text);return t
end
local function button(f,text,x,y,w,fn)
 local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate");if Uber.StyleButton then Uber:StyleButton(b)end;b:SetPoint("TOPLEFT",x,y);b:SetSize(w,30);b:SetText(text);b:SetScript("OnClick",fn);return b
end
local function edit(f,text,x,y,w,max)
 local e=CreateFrame("EditBox",nil,f,"InputBoxTemplate");e:SetPoint("TOPLEFT",x,y);e:SetSize(w,28);e:SetAutoFocus(false);e:SetMaxLetters(max or 70);e:SetText(text or "");e:SetScript("OnEscapePressed",function(s)s:ClearFocus()end);e:SetScript("OnEnterPressed",function(s)s:ClearFocus()end);return e
end
local function modal(name,w,h,title)
 local f=CreateFrame("Frame",name,UIParent,"BackdropTemplate");f:SetSize(w,h);f:SetPoint("CENTER");f:SetFrameStrata("FULLSCREEN_DIALOG");f:SetClampedToScreen(true);f:EnableMouse(true)
 f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=16});f:SetBackdropColor(.015,.035,.085,1)
 label(f,title,24,-20,w-90,32,true):SetTextColor(.30,.65,1);button(f,"X",w-52,-14,30,function()f:Hide()end)
 f:SetMovable(true);f:RegisterForDrag("LeftButton");f:SetScript("OnDragStart",f.StartMoving);f:SetScript("OnDragStop",f.StopMovingOrSizing)
 table.insert(UISpecialFrames,name);return f
end
function U:ShowSchedule()
 if not self.scheduleFrame then
  local f=modal("UberReservations",780,610,"UBER · ADVANCE RESERVATIONS");self.scheduleFrame=f
  self.scheduleDriver=label(f,"",24,-64,730,70)
  label(f,"Requested time · your computer's local time · up to 30 days ahead",24,-144,730)
  self.scheduleInput=edit(f,"",24,-180,370,16);label(f,"YYYY-MM-DD HH:MM",410,-185,320)
  button(f,"Use requested time",24,-224,350,function()
   local at=self:ParseBookingTime(self.scheduleInput:GetText())
   if at==false then self:Notice("Enter a real future date/time, at least 5 minutes and at most 30 days ahead.");return end
   self.bookingTime=at;self:Notice(at and "Advance time selected: "..stamp(at)..". Send your request from Book a summon."or "Immediate request selected. Driver must be live.");f:Hide()
  end)
  button(f,"Book now instead",400,-224,350,function()self.bookingTime=nil;f:Hide();self:Refresh()end)
  label(f,"Offline requests remain on this character until you are online together. They are NOT delivered, accepted or paid until acknowledged. Prices may change before the driver quotes. Published hours are informational; wait for confirmation.",24,-274,730,66)
  self.reservationLabel=label(f,"",24,-356,730,140)
  button(f,"Previous",24,-520,165,function()self.reservationPage=math.max(1,(self.reservationPage or 1)-1);self:Refresh()end)
  button(f,"Next",206,-520,165,function()self.reservationPage=(self.reservationPage or 1)+1;self:Refresh()end)
  button(f,"Cancel local reservation",390,-520,360,function()if self.reservationSelected then self:CancelReservation(self.reservationSelected)end;self:Refresh()end)
 end
 self.scheduleFrame:Show();self:Refresh()
end
function U:ShowAudit()
 if not self.auditFrame then
  local f=modal("UberAudit",900,680,"UBER · RECEIPTS & DELIVERY TIMELINE");self.auditFrame=f
  label(f,"Local observations and remote reports are labeled separately. Character names and timestamps are retained. No private chat or keystrokes are recorded. Last 2,000 audit events retained per character.",24,-64,850,58)
  self.auditFilter=edit(f,"",24,-130,570,100)
  button(f,"Filter by character / order",620,-130,250,function()self.auditPage=1;self:Refresh()end)
  self.auditLines=label(f,"",24,-182,845,350)
  button(f,"Previous records",24,-550,270,function()self.auditPage=math.max(1,(self.auditPage or 1)-1);self:Refresh()end)
  button(f,"Next records",314,-550,270,function()self.auditPage=(self.auditPage or 1)+1;self:Refresh()end)
  button(f,"Inspect my open mailbox",604,-550,270,function()self:CheckOwnInbox();self:Refresh()end)
  label(f,"A cast is not delivery. Automatic delivery requires party + cast + matching customer travel. Summons additionally need a matching native summon offer. Remote reports can be modified by their sender; unavailable evidence remains unconfirmed.",24,-606,845,52)
 end
 self.auditFrame:Show();self:Refresh()
end
local show=U.Show
function U:Show()
 show(self)
 if not self.adminEntry then
  local v=self.views["Recruitment"]
  -- Replace the old configurable-dispatcher controls with a single fixed-founder flow.
  for _,child in ipairs({v:GetChildren()})do child:Hide()end
  for _,region in ipairs({v:GetRegions()})do region:Hide()end
  label(v,"Become an Uber provider",12,-4,850,38,true):SetTextColor(.30,.65,1)
  label(v,"Creator: "..self.FOUNDER..". Anyone can provide summons as a level 30+ Warlock or portals as a level 50+ Mage. No application is required.",12,-54,850,68)
  label(v,"Warlock: level 30+ for summons. Mage: level 50+ for portals.",12,-146,850)
  label(v,"Bring the reagents and spells required by the game. Opening service does not cast spells.",12,-184,850,38)
  button(v,"Open provider desk",12,-232,410,function()self:Tab('Driver desk')end)
  button(v,"Refresh providers",450,-232,410,function()self:RefreshProvider()end)
  label(v,"Open Driver desk and use Open / close my service. Updated clients discover eligible providers through native guild and group channels.",12,-292,850,64)
  self.adminEntry=true -- Public builds contain no creator controls.
  button(v,"My receipts & delivery timeline",450,-382,410,function()self:ShowAudit()end)
  label(v,"Player-operated travel · Native addon messages · No chat input interception",12,-450,850,36)
  button(self.views["Book a summon"],"Schedule ahead / offline reservations",12,-494,865,function()self:ShowSchedule()end)
  button(self.views["Drivers"],"Receipts & delivery timeline",12,-502,865,function()self:ShowAudit()end)
  -- These invisible legacy references are still used by the shared refresh renderer.
  self.dispatcher:SetText(self.FOUNDER);self.dispatcher:Disable()
 end
 self:Refresh()
end
local refresh=U.Refresh
function U:Refresh()
 refresh(self);if not self.db then return end
 if self.locationLabel and self:ProviderLive(self.db.provider)then
  local p=self.providerPositions and self.providerPositions[self.NameKey(self.db.provider)]
  if p and GetServerTime()-p.updated<=90 then
   local info=C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(p.map)
   self.locationLabel:SetText((info and info.name or "Map "..p.map).." · "..("%.1f, %.1f"):format(p.x*100,p.y*100).."\nLive service position · updated "..(GetServerTime()-p.updated).."s ago\nOpen the world map to view the provider.")
  end
 end
 if self.orderDetail and self.selected then
  local r=self.db.inbox[self.selected]
  if r then self.orderDetail:SetText((self.orderDetail:GetText()or "")..(r.scheduledAt and "\nReserved: "..stamp(r.scheduledAt).." (local time)"or "")..(r.delivery and "\n"..r.delivery or ""))end
 end
 if self.scheduleFrame and self.scheduleFrame:IsShown()then
  local p=self:ProviderPolicy(self.db.provider)
  self.scheduleDriver:SetText(self.db.provider.." · "..(self:ProviderLive(self.db.provider)and "LIVE"or "OFFLINE — advance requests only").."\nHours: "..p.hours.."\nSelected time: "..(self.bookingTime and stamp(self.bookingTime)or "Now"))
  local list={};for id,r in pairs(self:Reservations())do list[#list+1]=id end;table.sort(list)
  self.reservationPage=math.min(self.reservationPage or 1,math.max(1,#list));self.reservationSelected=list[self.reservationPage]
  local r=self.reservationSelected and self:Reservations()[self.reservationSelected]
  self.reservationLabel:SetText(r and ("Reservation "..self.reservationPage.." / "..#list.."\n"..r.provider.." · "..r.destination.."\n"..stamp(r.scheduledAt).."\n"..r.status)or "No saved offline reservations.")
 end
 if self.auditFrame and self.auditFrame:IsShown()then
  local entries={};local filter=self.auditFilter:GetText():lower()
  for i=#(self.db.audit or {}),1,-1 do local e=self.db.audit[i];local text=stamp(e.at).." · "..e.kind.." · "..e.source.."\n"..e.subject.." · "..e.detail
   if filter==""or text:lower():find(filter,1,true)then entries[#entries+1]=text end
  end
  self.auditPage=math.min(self.auditPage or 1,math.max(1,math.ceil(#entries/5)));local lines={}
  for i=(self.auditPage-1)*5+1,math.min(#entries,self.auditPage*5)do lines[#lines+1]=entries[i]end
  self.auditLines:SetText("Page "..self.auditPage.." · "..#entries.." events\n\n"..(#lines>0 and table.concat(lines,"\n\n")or "No matching records."))
 end
end
