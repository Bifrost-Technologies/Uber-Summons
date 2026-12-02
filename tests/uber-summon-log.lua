local now,clock=1000,0;local raid=false;local sent={};local frames={};local secret={}
local localChat={};DEFAULT_CHAT_FRAME={AddMessage=function(_,message)localChat[#localChat+1]=message end}
issecretvalue=function(v)return v==secret end
GetServerTime=function()return now end;GetTime=function()return clock end
GetNormalizedRealmName=function()return 'Realm'end
IsInGroup=function()return true end;IsInRaid=function()return raid end
GetNumSubgroupMembers=function()return 1 end;GetNumGroupMembers=function()return 2 end
local names={player='Provider-Realm',party1='Alice-Realm',raid1='Provider-Realm',raid2='Alice-Realm',NPC='Alice-Realm'}
local guids={player='Me',party1='Alice',raid1='Me',raid2='Alice',NPC='Alice'}
GetUnitName=function(u)return names[u]end;UnitGUID=function(u)return guids[u]end
SendChatMessage=function(message,channel)sent[#sent+1]={message=message,channel=channel}end
ERR_TRADE_COMPLETE='Trade complete.';GetTargetTradeMoney=function()return 50000 end;GetPlayerTradeMoney=function()return 0 end
local W={};function W:SetScript(k,f)self.scripts[k]=f end
function W:Show()self.shown=true end;function W:IsShown()return self.shown end;function W:Hide()self.shown=false end
function W:SetText(s)self.text=s end;function W:GetStringHeight()return 200 end
function W:SetAttribute(k,v)self.attributes[k]=v end
function W:GetAttribute(k)return self.attributes[k]end
function W:GetCenter()return 500,400 end
function W:ClearAllPoints()end
function W:SetEnabled(v)self.enabled=v end
function W:RegisterForClicks()end
for _,k in ipairs({'RegisterEvent','SetSize','SetPoint','SetFrameStrata','SetClampedToScreen','SetMovable','EnableMouse','SetBackdrop','SetBackdropColor','SetTextColor','RegisterForDrag','SetJustifyH','SetJustifyV','SetScrollChild','SetHeight'})do W[k]=function()end end
function W:CreateFontString()return setmetatable({scripts={}},{__index=W})end
CreateFrame=function(_,_,parent)local f=setmetatable({scripts={},attributes={},parent=parent},{__index=W});frames[#frames+1]=f;return f end
UIParent=CreateFrame();UISpecialFrames={};SlashCmdList={UBER=function()end}
local U={online=true,db={active={id='900-1',status='READY'},inbox={['Alice-Realm:800-1']={sender='Alice-Realm',request='800-1',camp='900-1',status='Accepted',quote='700-1'}},quotes={['700-1']={role='DRIVER',receipts={D=10000}}}}};Uber=U
function U.NameKey(s)if not s then return ''end;return s:lower()..(s:find('-',1,true)and ''or '-realm')end
function U:Show()self.frame=self.frame or CreateFrame();self.frame:Show()end
function U:CheckOwnInbox()return true end
local serial=0;function U:Evidence(kind,order,subject)serial=serial+1;return {kind=kind,order=order,subject=subject,id='e'..serial,at=now}end
assert(loadfile('Uber/SummonLog.lua'))()
local O=U.summonLog
local function cast(event,id,target)
 if event=='UNIT_SPELLCAST_SENT'then O:Cast(event,'player',target or 'Alice-Realm',id,698)else O:Cast(event,'player',id,698)end
end
cast('UNIT_SPELLCAST_SENT','cast1');assert(#O.queue==0,'request alone does not announce a summoned ticket')
cast('UNIT_SPELLCAST_START','cast1');now=1010;clock=10;cast('UNIT_SPELLCAST_SUCCEEDED','cast1');cast('UNIT_SPELLCAST_SUCCEEDED','cast1')
local row=O:DB().orders[1]
assert(row.ticket=='800-1'and row.ritualAt==1010 and #O:DB().orders==1,'actual booking ticket, timestamp and cast deduplication')
O:Flush();assert(#sent==1 and sent[1].channel=='PARTY'and sent[1].message:find('ticket 800-1',1,true),'ticket shown for actual ritual success')
assert(sent[1].message:find('arrival unconfirmed',1,true),'cast is not claimed as delivery')
local e=U:Evidence('SUMMON_CAST','900-1','Alice-Realm');e.castGUID='cast1';O:ProcessEvidence()
now=1020;clock=20
local arrive=U:Evidence('DELIVERY_CORROBORATED','900-1','Alice-Realm');arrive.castID=e.id;arrive.arrivalAt=now
O:ProcessEvidence();assert(row.arrivedAt==1020 and row.status:find('corroborated',1,true),'existing validated Uber arrival evidence updates private log')
O:Flush();assert(#sent==2 and sent[2].message:find('summon successful (arrival reported)',1,true))
O.pendingEvidence={arrive};O:ProcessEvidence();assert(#O.queue==0,'arrival duplicate does not announce again')
-- Native trades are private receipts and never change authoritative quote payment flags.
O:Trade('TRADE_SHOW');O:Trade('TRADE_ACCEPT_UPDATE',1,1);O:Trade('TRADE_CLOSED');assert(#O:DB().payments==0)
O:Trade('UI_INFO_MESSAGE',0,ERR_TRADE_COMPLETE);O:Trade('CHAT_MSG_SYSTEM',ERR_TRADE_COMPLETE)
assert(#O:DB().payments==1 and O:DB().payments[1].orderID==row.id and O.receivedByOrder[row.id]==50000)
assert(U.db.quotes['700-1'].receipts.D==10000,'trade receipt cannot mutate Uber billing authority')
assert(#O.queue==0 and #localChat==1 and localChat[1]:find('Trade confirmed',1,true),'native trade confirmation is a private addon alert only')
clock=clock+3;O:Flush();assert(#sent==2,'payment never uses party/raid chat')
assert(not localChat[1]:find('50000',1,true)and not localChat[1]:find('5g',1,true),'confirmation omits amount')
local before=#sent;O:Show();assert(O.frame:IsShown()and #sent==before,'private UI does not broadcast')
U:Show();assert(U.summonLogButton,'Uber home exposes its own log button')
U.db.quotes['700-1'].receipts.D=20000;U:CheckOwnInbox();assert(row.mailReceived==20000)
local privateCount=#localChat;U:CheckOwnInbox()
assert(#O.queue==0 and #localChat==privateCount,'same ticket payment is not privately repeated on mail rescan')
O:DB().paymentNotices={};U.db.quotes['700-1'].receipts.D=30000;U:CheckOwnInbox()
assert(#O.queue==0 and localChat[#localChat]:find('mail confirmed',1,true),'mail confirmation is local only')
O.queue={}
U.db.quotes={};assert(row.mailReceived==30000,'observed native mail receipt preserved after quote cleanup')
O:DB().paymentNotices={};GetTargetTradeMoney=function()return 0 end;GetPlayerTradeMoney=function()return 70000 end
O:Trade('TRADE_SHOW');O:Trade('TRADE_ACCEPT_UPDATE',1,1);O:Trade('CHAT_MSG_SYSTEM',ERR_TRADE_COMPLETE)
assert(#O.queue==0,'outgoing-only money cannot announce payment received')
GetTargetTradeMoney=function()return 50000 end;GetPlayerTradeMoney=function()return 0 end
local receipts=#O:DB().payments;local alertsBeforeCancel=#localChat
O:Trade('TRADE_SHOW');O:Trade('TRADE_ACCEPT_UPDATE',1,1);O:Trade('TRADE_REQUEST_CANCEL');O:Trade('CHAT_MSG_SYSTEM',ERR_TRADE_COMPLETE)
assert(#O.queue==0 and #O:DB().payments==receipts and #localChat==alertsBeforeCancel,'cancelled trade never announces a payment privately or publicly')
for _,m in ipairs(sent)do assert(#m.message<=240 and not m.message:find('gold',1,true)and not m.message:find('50000',1,true)and not m.message:lower():find('payment',1,true),'public status has no payment/history')end
-- No invented booking for unmatched or ambiguous recipients.
U.online=false;cast('UNIT_SPELLCAST_SENT','walkup','Alice-Realm');cast('UNIT_SPELLCAST_SUCCEEDED','walkup')
local walkup=O:DB().orders[2];assert(not walkup.ticket,'offline/unbooked ritual is a walk-up, not an existing Uber ticket')
clock=clock+3;O:Flush();assert(sent[#sent].message:find('Uber summon attempt #',1,true))
-- Failed attempts warn once and never increase successful summons.
U.online=true;local successes=O:SuccessfulCount();local notices=#localChat
cast('UNIT_SPELLCAST_SENT','failed');cast('UNIT_SPELLCAST_START','failed');cast('UNIT_SPELLCAST_FAILED','failed')
cast('UNIT_SPELLCAST_INTERRUPTED','failed');cast('UNIT_SPELLCAST_SUCCEEDED','failed')
assert(O:SuccessfulCount()==successes and #localChat==notices+1,'failed cast warns once and late success never counts')
assert(O.queue[#O.queue].message:find('summon was canceled',1,true));O.queue={}
O:Announce(row,'summon arrival reported');raid=true;clock=clock+3;before=#sent;O:Flush();assert(#sent==before)
O:Announce(row,'summon arrival reported');O:Flush();assert(sent[#sent].channel=='RAID')
-- Existing guild history is imported privately, once, with no fabricated Uber tickets.
local queued=#O.queue;local logged=#O:DB().orders
U.serviceCastTarget={guid='different-cast',target='Alice-Realm'}
cast('UNIT_SPELLCAST_SUCCEEDED','unknown')
local unknown=O:DB().orders[#O:DB().orders]
assert(#O.queue==queued and #O:DB().orders==logged+1 and not unknown.recipientKnown,'unidentified success is private; stale target never guessed')
O:Announce(unknown,'summon arrival reported');assert(#O.queue==queued,'unknown arrival is also silent')
U.serviceCastTarget={guid='cached-native',target='Alice-Realm'}
cast('UNIT_SPELLCAST_SUCCEEDED','cached-native')
assert(O:DB().orders[#O:DB().orders].recipientKnown and #O.queue==queued+1,'same-cast native SENT evidence resolves recipient')
U.serviceCastTarget=nil;O.queue={}
cast('UNIT_SPELLCAST_START','late-sent');cast('UNIT_SPELLCAST_SENT','late-sent','Alice-Realm');cast('UNIT_SPELLCAST_SUCCEEDED','late-sent')
assert(O:DB().orders[#O:DB().orders].recipientKnown and #O.queue==1,'late native SENT can identify the existing cast')
O.queue={}
-- Existing guild history is imported privately, once, with no fabricated Uber tickets.
-- Recover the actual native casting/channel target when SENT has no recipient.
UnitCastingInfo=function()return 'Ritual','Ritual',1,0,10000,false,'native-target',false,698 end
UnitSpellTargetName=function()return 'Alice-Realm'end
cast('UNIT_SPELLCAST_SENT','native-target','');cast('UNIT_SPELLCAST_START','native-target')
UnitSpellTargetName=function()return 'Wrong-New-Target'end
cast('UNIT_SPELLCAST_SUCCEEDED','native-target')
assert(O:DB().orders[#O:DB().orders].name=='Alice-Realm'and #O.queue==1,'actual casting recipient cached and announcement retained after target switch')
assert(O.queue[1].message:find('Alice-Realm',1,true)and O.queue[1].message:find('800-1',1,true),'correct name and actual ticket announced')
O.queue={};UnitCastingInfo=function()return nil end
UnitChannelInfo=function()return 'Ritual','Ritual',1,0,10000,false,false,698 end
UnitSpellTargetName=function()return 'Alice-Realm'end
cast('UNIT_SPELLCAST_CHANNEL_START','native-channel');cast('UNIT_SPELLCAST_SUCCEEDED','native-channel')
assert(#O.queue==1 and O.queue[1].message:find('Alice-Realm',1,true),'channel target also restores normal announcement')
O.queue={};UnitSpellTargetName=function()return secret end
cast('UNIT_SPELLCAST_CHANNEL_START','restricted-channel');cast('UNIT_SPELLCAST_SUCCEEDED','restricted-channel');assert(#O.queue==0,'restricted target cannot be guessed')
UnitChannelInfo=nil;UnitCastingInfo=nil;UnitSpellTargetName=nil
cast('UNIT_SPELLCAST_SUCCEEDED','sent-after-success');assert(#O.queue==0)
cast('UNIT_SPELLCAST_SENT','sent-after-success','Alice-Realm');cast('UNIT_SPELLCAST_SENT','sent-after-success','Alice-Realm')
assert(#O.queue==1 and O.queue[1].message:find('Alice-Realm',1,true),'late recipient identification publishes named announcement once')
O.queue={}
-- Existing guild history is imported privately, once, with no fabricated Uber tickets.
TranquilitySummonLedgerDB={orders={{id=1,name='Old-Realm',status='Ritual succeeded; arrival unconfirmed',ritualAt=900,attempts={{at=890,status='Requested'}}}},payments={{name='Old-Realm',received=30000,given=0,at=905,orderID=1}}}
local legacy=TranquilitySummonLedgerDB;local count=#O:DB().orders;O:ImportLegacy();O:ImportLegacy()
assert(#O:DB().orders==count+1 and #legacy.orders==1,'legacy import is idempotent and preserves original data')
local old=O:DB().orders[#O:DB().orders];assert(old.legacyID==1 and old.ticket==nil and old.ritualAt==900)
assert(O.receivedByOrder[old.id]==30000,'legacy receipt re-linked privately')
-- Uber's own secure click binds the selected native unit when cast events omit names.
UnitClass=function()return 'Warlock','WARLOCK'end;IsPlayerSpell=function()return true end
InCombatLockdown=function()return false end
UnitExists=function()return true end;UnitIsConnected=function()return true end;UnitIsDeadOrGhost=function()return false end
RegisterStateDriver=function(button)assert(button.parent==UIParent,'secure button remains separate from ordinary UI')end
UnregisterStateDriver=function()end
O.queue={};U.serviceCastTarget=nil;O:ShowSummonControls()
assert(O.summonFrame:IsShown()and O.castButton.parent==UIParent)
O.riderButtons[1].scripts.OnClick();O.castButton.scripts.PreClick(nil,nil,false)
assert(O.castButton:GetAttribute('type')=='spell'and O.intent.name=='Alice-Realm','physical secure click supplies intended recipient')
UnitExists=function()return false end;O:PrepareSummon()
assert(O.castButton:GetAttribute('type')=='spell','distant group members remain summonable using roster identity')
cast('UNIT_SPELLCAST_SENT','uber-click','');clock=clock+5;cast('UNIT_SPELLCAST_SUCCEEDED','uber-click')
assert(#O.queue==1 and O.queue[1].message:find('Alice-Realm',1,true),'own Uber button announces correct name without SENT/active target APIs')
names.raid2='Replacement-Realm';O:PrepareSummon();assert(O.castButton:GetAttribute('type')==nil,'recycled raid slot cannot silently change the chosen recipient')
names.raid2='Alice-Realm';O:CloseSummonButton();assert(not O.castButton:IsShown()and O.intent==nil,'close cancels pending binding')
-- A distant raid member with no GUID must not block everyone else's announcements.
guids.raid2=nil;O.queue={};assert(O:Context()~=nil,'readable native names suffice for distant raid context')
O:Announce(row,'ritual cast; arrival unconfirmed');assert(#O.queue==1)
-- Normal spell/action-bar casting snapshots the selected group target without any panel.
O.queue={};O.intent=nil;U.serviceCastTarget=nil;UnitSpellTargetName=nil;UnitCastingInfo=nil;UnitChannelInfo=nil
names.target='Alice-Realm';guids.target='Alice'
UnitIsUnit=function(a,b)return a=='target'and b=='raid2'end
cast('UNIT_SPELLCAST_SENT','selected-normal','')
names.target='Changed-Realm';guids.target='Changed';UnitIsUnit=function()return false end
cast('UNIT_SPELLCAST_START','selected-normal');cast('UNIT_SPELLCAST_SUCCEEDED','selected-normal')
assert(#O.queue==1 and O.queue[1].message:find('Alice-Realm',1,true),'selected recipient captured at initiation survives target switch with no panel')
O.queue={};U.serviceCastTarget=nil
cast('UNIT_SPELLCAST_SENT','nongroup','');cast('UNIT_SPELLCAST_SUCCEEDED','nongroup')
assert(#O.queue==0,'non-group selection is not attributed to a summon')
names.target='Alice-Realm';guids.target=nil
UnitIsUnit=function(a,b)return a=='target'and b=='raid2'end
cast('UNIT_SPELLCAST_CHANNEL_START','selected-channel');cast('UNIT_SPELLCAST_SUCCEEDED','selected-channel')
assert(#O.queue==1 and O.queue[1].message:find('Alice-Realm',1,true),'channel-start target works when SENT and GUID are unavailable')
-- Automatic start/success flow without opening any controls or recipient-side addon.
O.queue={};O.casts={};U.serviceCastTarget=nil
local nearby=false;UnitInRange=function()return nearby,true end
local summonStatus=0;C_IncomingSummon={IncomingSummonStatus=function()return summonStatus end}
cast('UNIT_SPELLCAST_SENT','auto-near','');cast('UNIT_SPELLCAST_START','auto-near')
assert(#O.queue==1 and O.queue[1].message:find('summoning now',1,true),'announce at cast start, not after completion')
cast('UNIT_SPELLCAST_SUCCEEDED','auto-near');assert(#O.queue==1,'cast end does not duplicate start announcement')
local successfulBefore=O:SuccessfulCount();nearby=true;O:CheckCompletions()
assert(O:SuccessfulCount()==successfulBefore+1,'only observed success increases summon count')
assert(#O.queue==2 and O.queue[2].message:find('summon successful (nearby arrival observed)',1,true),'far-to-near transition announces success')
O:CheckCompletions();assert(#O.queue==2 and O:SuccessfulCount()==successfulBefore+1,'arrival success counted and announced only once')
O.queue={};O.casts={};U.serviceCastTarget=nil;nearby=true
cast('UNIT_SPELLCAST_SENT','already-here','');cast('UNIT_SPELLCAST_SUCCEEDED','already-here');O:CheckCompletions()
assert(#O.queue==1,'already-nearby rider is not a new arrival')
O.queue={};O.casts={};U.serviceCastTarget=nil;nearby=false;summonStatus=0
cast('UNIT_SPELLCAST_SENT','accepted-native','');cast('UNIT_SPELLCAST_START','accepted-native');cast('UNIT_SPELLCAST_SUCCEEDED','accepted-native')
summonStatus=2;O:CheckCompletions()
assert(#O.queue==2 and O.queue[2].message:find('summon successful (accepted)',1,true),'native acceptance transition announces success')
nearby=true;O:CheckCompletions();assert(#O.queue==2,'acceptance and later proximity do not duplicate success')
O.queue={};U.serviceCastTarget=nil
cast('UNIT_SPELLCAST_SENT','ritual-self-payload','Provider-Realm')
assert(O:DB().orders[#O:DB().orders].name=='Alice-Realm','selected group member wins over ritual self-target payload')
-- STOP may precede SUCCEEDED; wait before reporting cancellation.
O.queue={};O.casts={};U.serviceCastTarget=nil
local countBefore=O:SuccessfulCount();local noticesBefore=#localChat
cast('UNIT_SPELLCAST_SENT','stop-success','Alice-Realm');cast('UNIT_SPELLCAST_START','stop-success');cast('UNIT_SPELLCAST_STOP','stop-success')
assert(#localChat==noticesBefore,'STOP alone waits for the terminal event')
cast('UNIT_SPELLCAST_SUCCEEDED','stop-success')
assert(not O.casts['stop-success'].row.cancelledAt and O:SuccessfulCount()==countBefore,'ritual success still waits for arrival')
cast('UNIT_SPELLCAST_SENT','stop-cancel','Alice-Realm');cast('UNIT_SPELLCAST_START','stop-cancel');cast('UNIT_SPELLCAST_CHANNEL_STOP','stop-cancel')
local stopped=O.casts['stop-cancel'].row
clock=clock+11
for _,frame in ipairs(frames)do if frame.scripts.OnUpdate then frame.scripts.OnUpdate(frame,1)end end
assert(stopped.cancelledAt and #localChat==noticesBefore+1 and O:SuccessfulCount()==countBefore,'stopped cast warns after grace period without increasing count')
-- Local cancellation warnings remain available with group chat disabled.
O:DB().chat=false;O.queue={};noticesBefore=#localChat
cast('UNIT_SPELLCAST_SENT','quiet-cancel','Alice-Realm');cast('UNIT_SPELLCAST_INTERRUPTED','quiet-cancel')
assert(#localChat==noticesBefore+1 and #O.queue==0,'chat OFF preserves local warning only')
print('PASS: Uber summon tickets, private timestamps/trades, validated arrival evidence and guild-ledger migration')
