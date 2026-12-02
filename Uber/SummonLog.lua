local U=Uber
local A={}
function A:Public(v)if not(issecretvalue and issecretvalue(v))then return v end end
function A:Read(fn,...)if type(fn)~='function'then return end;local ok,v=pcall(fn,...);if ok then return self:Public(v)end end
function A:Allowed()return U.db~=nil end
function A:Require()return self:Allowed()end
function A:Key(name)return U.NameKey(name)end
local O={queue={},casts={},page=1,pendingEvidence={},byEvidence={}};U.summonLog=O
local function read(fn,...)return A:Read(fn,...)end
local function text(v)v=A:Public(v);return type(v)=='string'and #v<=100 and v~=''and not v:find('[%c|]')and v or nil end
local function number(v,lo,hi)return type(v)=='number'and v==v and v>=lo and v<=hi end
local function epoch()return read(GetServerTime)or read(time)or 0 end
local function clock()return GetTime()end
local function key(name)return A:Key(name)end
function O:DB()
 if self.db then return self.db end
 local db=UberSummonLogDB
 if type(db)~='table'then db={recovered=db};UberSummonLogDB=db end
 for _,field in ipairs({'orders','payments'})do if type(db[field])~='table'then db['legacy_'..field]=db[field];db[field]={}end end
 local maximum=0;self.index={}
 for _,row in ipairs(db.orders)do if type(row)=='table'and number(row.id,1,1e12)and row.id%1==0 then
  self.index[row.id]=row;maximum=math.max(maximum,row.id)
  if row.status=='Queued'then row.status='Not resumed after reload'
  elseif row.status=='Requested'or row.status=='Casting'then row.status='Result unconfirmed (reload)'end
 end end
 self.receivedByOrder={}
 for _,payment in ipairs(db.payments)do if type(payment)=='table'and number(payment.orderID,1,1e12)and number(payment.received,0,1e14)then self.receivedByOrder[payment.orderID]=(self.receivedByOrder[payment.orderID]or 0)+payment.received end end
 db.nextID=math.max(number(db.nextID,1,1e12)and db.nextID%1==0 and db.nextID or 1,maximum+1)
 db.chat=db.chat~=false;db.schema=1;self.db=db;return db
end
function O:New(name,guid,status)
 local db=self:DB();local row={id=db.nextID,name=text(name)or 'Unknown recipient',recipientKnown=text(name)~=nil,guid=text(guid),status=status or 'Queued',queuedAt=epoch(),attempts={}}
 db.nextID=db.nextID+1;db.orders[#db.orders+1]=row;self.index[row.id]=row;return row
end
function O:MatchTicket(row)
 local active=U.db and U.db.active
 if not U.online or type(active)~='table'or active.status=='COMPLETE'or active.status=='CANCELLED'then return end
 local match,count=nil,0
 for id,r in pairs(U.db.inbox or {})do
  if type(r)=='table'and text(r.sender)and key(r.sender)==key(row.name)and (r.camp==active.id or r.join==active.id)and
   r.status~='Cancelled'and text(r.request)and #r.request<=40 and r.request:match('^[%d%-]+$')then
   match={row=r,id=id};count=count+1
  end
 end
 if count==1 then
  row.ticket=match.row.request;row.camp=active.id;row.inboxID=match.id;row.quote=match.row.quote
  local q=U.db.quotes and U.db.quotes[row.quote]
  if type(q)=='table'and q.role=='DRIVER'and type(q.receipts)=='table'and number(q.receipts.D,1,1e14)then row.mailReceived=q.receipts.D end
 end
end
function O:CaptureMailReceipts()
 local db=self:DB()
 for _,row in ipairs(db.orders)do if type(row)=='table'and text(row.quote)then
  local q=U.db and U.db.quotes and U.db.quotes[row.quote]
  if type(q)=='table'and q.role=='DRIVER'and type(q.receipts)=='table'and number(q.receipts.D,1,1e14)then
   local increased=q.receipts.D>(row.mailReceived or 0)
   row.mailReceived=q.receipts.D;row.mailObservedAt=epoch()
   if increased then self:PaymentNotice(row,'mail confirmed')end
  end
 end end
end
function O:ImportLegacy()
 local old=TranquilitySummonLedgerDB
 if type(old)~='table'or type(old.orders)~='table'then return end
 local db=self:DB();db.legacyMap=type(db.legacyMap)=='table'and db.legacyMap or {};db.legacyPayments=type(db.legacyPayments)=='table'and db.legacyPayments or {}
 for _,r in ipairs(old.orders)do
  if type(r)=='table'and number(r.id,1,1e12)and not db.legacyMap[r.id]then
   local row=self:New(r.name,r.guid,text(r.status)or 'Legacy result unconfirmed')
   row.legacyID=r.id;row.source='Imported guild history; no Uber ticket'
   for _,field in ipairs({'queuedAt','requestedAt','startedAt','ritualAt'})do if number(r[field],1,1e11)then row[field]=r[field]end end
   if type(r.attempts)=='table'then for _,attempt in ipairs(r.attempts)do if type(attempt)=='table'then
    local copy={status=text(attempt.status)or 'Unknown'}
    for _,field in ipairs({'at','ritualAt','endedAt'})do if number(attempt[field],1,1e11)then copy[field]=attempt[field]end end
    row.attempts[#row.attempts+1]=copy
   end end end
   db.legacyMap[r.id]=row.id
  end
 end
 if type(old.payments)=='table'then for i,p in ipairs(old.payments)do
  if type(p)=='table'and not db.legacyPayments[i]and text(p.name)and number(p.received,0,1e14)and number(p.given,0,1e14)then
   local receipt={name=p.name,received=p.received,given=p.given,at=p.at,source='Imported native trade receipt',orderID=db.legacyMap[p.orderID]}
   db.payments[#db.payments+1]=receipt;db.legacyPayments[i]=true
   if receipt.orderID then self.receivedByOrder[receipt.orderID]=(self.receivedByOrder[receipt.orderID]or 0)+receipt.received end
  end
 end end
end
function O:ProcessEvidence()
 local pending=self.pendingEvidence;self.pendingEvidence={}
 for _,e in ipairs(pending)do pcall(function()
  if e.kind=='SUMMON_CAST'then
   local cast=self.casts[e.castGUID]
   if cast and text(e.id)then self.byEvidence[e.id]=cast.row;cast.row.evidenceID=e.id end
  elseif e.kind=='DELIVERY_CORROBORATED'or e.kind=='PARTY_TRAVEL_CORROBORATED'then
   local row=self.byEvidence[e.castID]
   if row and not row.arrivedAt and text(e.subject)and key(row.name)==key(e.subject)and
    (not row.camp or row.camp==e.order)and number(e.arrivalAt,1,1e11)then
    row.arrivedAt=e.arrivalAt;row.status='Arrival corroborated by customer report';self:ConfirmSummon(row,'arrival reported')
   end
  end
 end)end
 -- Correlation expires with the native 180-second travel window; journal stays intact.
 for id,row in pairs(self.byEvidence)do if not row.ritualAt or epoch()-row.ritualAt>180 then self.byEvidence[id]=nil end end
end
function O:Context()
 if read(IsInGroup)~=true then return end
 local raid=read(IsInRaid)==true;local n=read(raid and GetNumGroupMembers or GetNumSubgroupMembers)
 if not number(n,1,40)then return end
 local ids={};local unresolved=false;local me=text(read(GetUnitName,'player',true))or text(read(UnitGUID,'player'));if not me then return end;ids[1]=me
 for i=1,n do
  local unit=(raid and 'raid'or 'party')..i
  local name=text(read(GetUnitName,unit,true))or (raid and text(read(GetRaidRosterInfo,i)))or text(read(UnitGUID,unit))
  if not name then name='slot-'..i;unresolved=true end
  ids[#ids+1]=name
 end
 table.sort(ids);local channel=raid and 'RAID'or 'PARTY'
 return channel,channel..':'..(unresolved and (self.groupRevision or 0)or 0)..':'..table.concat(ids,';')
end
function O:Announce(row,status)
 if row.recipientKnown~=true then self.announcementState='Recipient unavailable. Select a party/raid member before casting Ritual of Summoning.';return end
 if not self:DB().chat then self.announcementState='Order chat is switched OFF.';return end
 local channel,context=self:Context();if not channel or #self.queue>=20 then self.announcementState='Waiting for a valid party/raid or chat queue space.';return end
 local ref=row.ticket and ('ticket '..row.ticket)or ('summon attempt #'..row.id)
 local message=('[Uber %s] %s - %s'):format(ref,row.name,status)
 if #message<=240 then self.queue[#self.queue+1]={message=message,channel=channel,context=context};self.announcementState='Named update queued for '..channel;return true end
end
function O:PrivateNotice(message)
 if DEFAULT_CHAT_FRAME and type(DEFAULT_CHAT_FRAME.AddMessage)=='function'then
  pcall(DEFAULT_CHAT_FRAME.AddMessage,DEFAULT_CHAT_FRAME,'|cff4da6ffUber:|r '..message)
 end
end
function O:PaymentNotice(row,source)
 if not row or row.recipientKnown~=true then return end
 local db=self:DB();db.paymentNotices=type(db.paymentNotices)=='table'and db.paymentNotices or {}
 local ref=key(row.name)..':'..(row.ticket or ('walkup-'..row.id))
 if db.paymentNotices[ref]then return end
 db.paymentNotices[ref]=true
 self:PrivateNotice('Payment received from '..row.name..' ('..source..').')
end
function O:TradeNotice(receipt)
 if receipt.alerted then return end;receipt.alerted=true
 local message='Trade confirmed with '..receipt.name..'.'
 if receipt.received>0 then message=message..' Payment received.'end
 self:PrivateNotice(message)
end
function O:Flush()
 if #self.queue==0 or clock()<(self.nextSend or 0)then return end
 local packet=table.remove(self.queue,1);local channel,context=self:Context()
 if channel==packet.channel and context==packet.context and self:DB().chat then
  local send=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
  if send then local ok,result=pcall(send,packet.message,packet.channel);self.announcementState=ok and result~=false and ('Chat send attempted in '..packet.channel)or 'Native chat send failed; no automatic retry.'
  else self.announcementState='Native chat API unavailable.'end
  self.nextSend=clock()+2
 else self.announcementState='Group changed or chat switched off; queued update skipped.'
 end
end
function O:Recipient(target)
 target=text(target)
 if not target then return end
 local n=text(read(GetUnitName,target,true));if n then return n,text(read(UnitGUID,target))end
 local raid=read(IsInRaid)==true;local count=read(raid and GetNumGroupMembers or GetNumSubgroupMembers)
 if number(count,0,40)then for i=1,count do
  local unit=(raid and 'raid'or 'party')..i;local name=text(read(GetUnitName,unit,true))
  if name and key(name)==key(target)then return name,text(read(UnitGUID,unit))end
 end end
 return target
end
function O:ActiveCastRecipient(castID,spellID)
 local matches=false
 if type(UnitCastingInfo)=='function'then
  local v={pcall(UnitCastingInfo,'player')}
  if v[1]and text(A:Public(v[2]))and A:Public(v[10])==spellID then
   local guid=A:Public(v[8]);if type(guid)=='string'and guid~=castID then return end
   matches=true
  end
 end
 if not matches and type(UnitChannelInfo)=='function'then
  local v={pcall(UnitChannelInfo,'player')}
  matches=v[1]and text(A:Public(v[2]))~=nil and A:Public(v[9])==spellID
 end
 if matches then return text(read(UnitSpellTargetName,'player'))end
end
function O:SelectedRecipient()
 local name=text(read(GetUnitName,'target',true))or text(read(UnitName,'target'))
 local guid=text(read(UnitGUID,'target'))
 for _,member in ipairs(self:GroupMembers())do
  if read(UnitIsUnit,'target',member.unit)==true or guid and member.guid==guid or name and key(name)==key(member.name)then
   return member.name,member.guid
  end
 end
end
function O:Nearby(unit)
 if type(UnitPosition)=='function'then
  local a={pcall(UnitPosition,'player')};local b={pcall(UnitPosition,unit)}
  local x,y,instance=A:Public(a[2]),A:Public(a[3]),A:Public(a[5])
  local px,py,other=A:Public(b[2]),A:Public(b[3]),A:Public(b[5])
  if a[1]and b[1]and number(x,-1e7,1e7)and number(y,-1e7,1e7)and number(px,-1e7,1e7)and number(py,-1e7,1e7)and number(instance,0,1e7)and number(other,0,1e7)then
   return instance==other and (x-px)^2+(y-py)^2<=40^2
  end
 end
 if type(UnitInRange)=='function'then
  local ok,inRange,checked=pcall(UnitInRange,unit);inRange,checked=A:Public(inRange),A:Public(checked)
  if ok and checked==true and type(inRange)=='boolean'then return inRange end
 end
 local near=read(CheckInteractDistance,unit,4);if type(near)=='boolean'then return near end
end
function O:SummonStatus(unit)
 local status=read(C_IncomingSummon and C_IncomingSummon.IncomingSummonStatus,unit)
 if number(status,0,3)then return status end
end
function O:ArrivalBaseline(row)
 for _,member in ipairs(self:GroupMembers())do if key(member.name)==key(row.name)then
  row.rangeInitial=self:Nearby(member.unit);row.sawAway=row.rangeInitial==false;row.summonStatusBefore=self:SummonStatus(member.unit);return
 end end
end
function O:SuccessfulCount()
 local count=0
 for _,row in ipairs(self:DB().orders)do if type(row)=='table'and row.successHandled==true then count=count+1 end end
 return count
end
function O:CancelSummon(cast,reason)
 local row=cast.row
 if row.successHandled or row.cancelledAt then return end
 row.cancelledAt=epoch();row.status='Summon was canceled ('..reason..')'
 cast.finished=true;cast.deadline=clock()+180
 cast.attempt.status=row.status;cast.attempt.endedAt=row.cancelledAt
 self:PrivateNotice(row.status..': '..row.name..'.')
 self:Announce(row,'summon was canceled ('..reason..')')
end
function O:ConfirmSummon(row,reason)
 if row.successHandled or row.cancelledAt then return end
 row.successHandled=true;row.successAt=epoch();row.successEvidence=reason
 self:Announce(row,'summon successful ('..reason..')')
end
function O:CheckCompletions()
 local newest={}
 for _,cast in pairs(self.casts)do local row=cast.row
  if row.recipientKnown and row.ritualAt and not row.successHandled and not row.cancelledAt then
   local k=key(row.name);if not newest[k]or row.id>newest[k].id then newest[k]=row end
  end
 end
 if not next(newest)then return end
 local members={};for _,member in ipairs(self:GroupMembers())do members[key(member.name)]=member end
 for k,row in pairs(newest)do local member=members[k]
  if member and (not row.guid or not member.guid or row.guid==member.guid)and epoch()-row.ritualAt<=180 then
   local status=self:SummonStatus(member.unit)
   if row.summonStatusBefore~=nil and row.summonStatusBefore~=(Enum and Enum.SummonStatus and Enum.SummonStatus.Accepted or 2)and status==(Enum and Enum.SummonStatus and Enum.SummonStatus.Accepted or 2)then
    row.acceptedAt=epoch();row.status='Summon accepted (native group status)';self:ConfirmSummon(row,'accepted')
   else
    local near=self:Nearby(member.unit)
    if row.rangeInitial==nil and near==false then row.sawAway=true end
    if row.sawAway and near==true then row.arrivedAt=epoch();row.status='Nearby arrival observed; summon attribution inferred';self:ConfirmSummon(row,'nearby arrival observed')end
   end
  end
 end
end
function O:Cast(event,unit,a,b,c)
 if A:Public(unit)~='player'then return end
 local castID,spellID,target
 if event=='UNIT_SPELLCAST_SENT'then target,castID,spellID=a,b,c else castID,spellID=a,b end
 castID=text(castID);spellID=A:Public(spellID)
 if (spellID~=698 and spellID~=7720)or not castID then return end
 local existing=self.casts[castID]
 local selectedCapture=false
 if spellID==698 and (not existing or existing.row.recipientSource~='selected target')and
  (event=='UNIT_SPELLCAST_SENT'or event=='UNIT_SPELLCAST_START'or event=='UNIT_SPELLCAST_CHANNEL_START')then
  local name=self:SelectedRecipient()
  if name then target=name;selectedCapture=true;U.serviceCastTarget={target=name,guid=castID}end
 end
 local intent=self.intent
 if not text(target)and spellID==698 and intent and clock()<=intent.untilAt and (not intent.castID or intent.castID==castID)then
  local member=self:Member(intent.unit)
  if member and key(member.name)==key(intent.name)and (not intent.guid or not member.guid or intent.guid==member.guid)then
   target=intent.name;intent.castID=castID
   U.serviceCastTarget={target=intent.name,guid=castID}
  end
 end
 -- Reuse native SENT evidence only for this exact cast; never guess from current target.
 if not text(target)and type(U.serviceCastTarget)=='table'and A:Public(U.serviceCastTarget.guid)==castID then target=A:Public(U.serviceCastTarget.target)end
 if not text(target)and (event=='UNIT_SPELLCAST_START'or event=='UNIT_SPELLCAST_CHANNEL_START')then target=self:ActiveCastRecipient(castID,spellID)end
 local cast=self.casts[castID]
 if not cast then
  if event~='UNIT_SPELLCAST_SENT'and event~='UNIT_SPELLCAST_START'and event~='UNIT_SPELLCAST_CHANNEL_START'and event~='UNIT_SPELLCAST_SUCCEEDED'then return end
  local count,oldest,oldAt=0,nil,math.huge
  for id,live in pairs(self.casts)do count=count+1;if live.deadline<oldAt then oldest,oldAt=id,live.deadline end end
  if count>=32 and oldest then self.casts[oldest]=nil end
  local name,guid=self:Recipient(target)
  local row=self:New(name,guid,'Requested')
  row.nativeCastGUID=castID;row.recipientSource=selectedCapture and 'selected target'or 'native cast target';self:MatchTicket(row);self:ArrivalBaseline(row)
  if type(row.attempts)~='table'then row.attempts={}end
  local attempt={at=epoch(),status='Requested'};row.attempts[#row.attempts+1]=attempt;row.requestedAt=attempt.at;row.status='Requested'
  cast={row=row,attempt=attempt,deadline=clock()+180};self.casts[castID]=cast

 end
 local row,attempt=cast.row,cast.attempt
 if text(target)and (not row.recipientKnown or selectedCapture and row.recipientSource~='selected target')then
  local name,guid=self:Recipient(target)
  if name then
   if row.recipientKnown and key(row.name)~=key(name)then row.ticket,row.camp,row.inboxID,row.quote,row.mailReceived=nil,nil,nil,nil,nil end
   if selectedCapture then row.recipientSource='selected target'end
   row.name,row.guid,row.recipientKnown=name,guid,true;self:MatchTicket(row);self:ArrivalBaseline(row)
   if row.ritualAt and not row.arrivedAt and not row.ritualAnnounced then row.ritualAnnounced=self:Announce(row,'summoning now; arrival unconfirmed')or nil end
  end
 end
 if event=='UNIT_SPELLCAST_SUCCEEDED'and not cast.finished then
  cast.finished=true;cast.deadline=clock()+180;row.ritualAt=epoch();row.status='Ritual succeeded; arrival unconfirmed';attempt.status=row.status;attempt.ritualAt=row.ritualAt
  if not row.ritualAnnounced then row.ritualAnnounced=self:Announce(row,'summoning now; arrival unconfirmed')or nil end
 elseif (event=='UNIT_SPELLCAST_FAILED'or event=='UNIT_SPELLCAST_INTERRUPTED')and not cast.finished then
  self:CancelSummon(cast,event=='UNIT_SPELLCAST_FAILED'and 'failed'or 'interrupted')

 elseif not cast.finished and (event=='UNIT_SPELLCAST_START'or event=='UNIT_SPELLCAST_CHANNEL_START')then
  row.status='Casting';row.startedAt=epoch();attempt.status='Casting'
  if not row.ritualAnnounced then row.ritualAnnounced=self:Announce(row,'summoning now; arrival unconfirmed')or nil end
 elseif not cast.finished and (event=='UNIT_SPELLCAST_STOP'or event=='UNIT_SPELLCAST_CHANNEL_STOP')then
  row.status='Ritual ended; result unconfirmed';attempt.status=row.status;attempt.endedAt=epoch();cast.deadline=clock()+10
 end
end
function O:Trade(event,a,b)
 if event=='TRADE_SHOW'then
  self.trade={name=text(read(GetUnitName,'NPC',true)),guid=text(read(UnitGUID,'NPC')),opened=clock()}
 elseif event=='TRADE_REQUEST_CANCEL'then self.trade=nil
 elseif event=='TRADE_ACCEPT_UPDATE'and self.trade then
  a,b=A:Public(a),A:Public(b)
  self.trade.accepted=nil
  if (a==true or a==1)and (b==true or b==1)then
   local received,given=read(GetTargetTradeMoney),read(GetPlayerTradeMoney)
   if number(received,0,1e14)and received%1==0 and number(given,0,1e14)and given%1==0 then
    self.trade.received,self.trade.given,self.trade.accepted=received,given,true
   end
  end
 elseif event=='TRADE_CLOSED'and self.trade then self.trade.closed=clock()
 elseif self.trade and (event=='TRADE_MONEY_CHANGED'or event=='PLAYER_TRADE_MONEY'or event=='TRADE_TARGET_ITEM_CHANGED'or event=='TRADE_PLAYER_ITEM_CHANGED')then self.trade.accepted=nil
 elseif event=='UI_INFO_MESSAGE'or event=='CHAT_MSG_SYSTEM'then
  local message=A:Public(event=='UI_INFO_MESSAGE'and b or a)
  if type(ERR_TRADE_COMPLETE)~='string'or message~=ERR_TRADE_COMPLETE then return end
  local trade=self.trade;self.trade=nil
  if not trade or not trade.accepted or not trade.name or trade.closed and clock()-trade.closed>5 or not trade.closed and clock()-trade.opened>180 then return end
  if trade.received<=0 and trade.given<=0 then return end
  local receipt={name=trade.name,guid=trade.guid,received=trade.received,given=trade.given,at=epoch(),source='Confirmed native trade'}
  -- A unique recent matching order is an inferred link, never proof of purpose.
  local match,count=nil,0
  local db=self:DB()
  for i=#db.orders,1,-1 do local row=db.orders[i]
   if epoch()>0 and type(row)=='table'and text(row.name)and number(row.requestedAt,epoch()-900,epoch())and key(row.name)==key(trade.name)and
    (not trade.guid or not row.guid or trade.guid==row.guid)then match=row;count=count+1 end
  end
  if count==1 then
   receipt.orderID=match.id;receipt.link='Inferred from unique recent recipient'
   self.receivedByOrder[match.id]=(self.receivedByOrder[match.id]or 0)+trade.received
  end
  db.payments[#db.payments+1]=receipt
  self:TradeNotice(receipt)
 end
end
local function money(n)
 if not number(n,0,1e14)then return 'unknown'end
 return ('%dg %ds %dc'):format(math.floor(n/10000),math.floor(n/100)%100,n%100)
end
function O:Refresh()
 if not self.frame or not self.frame:IsShown()then return end
 local db=self:DB();local list=self.view=='Trades'and db.payments or db.orders
 local pages=math.max(1,math.ceil(#list/10));self.page=math.min(math.max(1,self.page),pages)
 local lines={}
 for i=#list-(self.page-1)*10,math.max(1,#list-self.page*10+1),-1 do local r=list[i]
  if type(r)=='table'then
   local at=r.arrivedAt or r.acceptedAt or r.ritualAt or r.requestedAt or r.queuedAt or r.at
   local stamp=number(at,1,1e11)and (read(date or (os and os.date),'%Y-%m-%d %H:%M:%S',at)or tostring(at))or 'Time unknown'
   if self.view=='Trades'then
    lines[#lines+1]=stamp..' | '..(text(r.name)or 'Unknown')..' | Received '..money(r.received)..' | Gave '..money(r.given)..'\n'..(text(r.source)or 'Unknown source')..(r.orderID and (' | Order #'..r.orderID..' (inferred link)')or ' | Unassigned trade')
   else
    local received=self.receivedByOrder[r.id]
    local ref=text(r.ticket)and ('Uber ticket '..r.ticket)or r.legacyID and ('Legacy #'..r.legacyID..' (no Uber ticket)')or ('Uber summon attempt #'..tostring(r.id))
    local payment=received and ('Trade received: '..money(received)..' (inferred link)')or 'Payment not recorded'
    if number(r.mailReceived,1,1e14)then payment=payment..' | Ticket mail receipt: '..money(r.mailReceived)end
    lines[#lines+1]=('%s | %s | %s\n%s: %s | %s'):format(ref,text(r.name)or 'Unknown',text(r.status)or 'Unknown',r.arrivedAt and 'Arrival evidence' or r.acceptedAt and 'Accepted' or r.ritualAt and 'Ritual cast' or r.requestedAt and 'Requested'or 'Queued',stamp,payment)
   end
  end
 end
 self.setList(#lines>0 and table.concat(lines,'\n\n')or 'No records yet. Only summons observed while this addon is loaded can be recorded.')
 self.status:SetText((self.view or 'Summons')..' | Page '..self.page..'/'..pages..' | Successful summons: '..self:SuccessfulCount()..' | Private history. Trade links are inferred.\n'..(self.announcementState or 'Order chat ready. Target a group member and cast Ritual of Summoning normally.'))
 if self.chatButton then self.chatButton:SetText(db.chat and 'Order chat: ON'or 'Order chat: OFF')end
end
local V={}
function V.Panel(name,title,w,h)
 local f=CreateFrame('Frame',name,UIParent,'BackdropTemplate');f:SetSize(w,h);f:SetPoint('CENTER');f:SetFrameStrata('DIALOG');f:SetClampedToScreen(true);f:SetMovable(true);f:EnableMouse(true)
 f:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=16});f:SetBackdropColor(.015,.035,.085,.98)
 local titleText=f:CreateFontString(nil,'OVERLAY','GameFontNormalLarge');titleText:SetPoint('TOPLEFT',24,-20);titleText:SetText(title);titleText:SetTextColor(.3,.65,1)
 local drag=CreateFrame('Frame',nil,f);drag:SetPoint('TOPLEFT');drag:SetSize(w-45,42);drag:EnableMouse(true);drag:RegisterForDrag('LeftButton');drag:SetScript('OnDragStart',function()f:StartMoving()end);drag:SetScript('OnDragStop',function()f:StopMovingOrSizing()end)
 local x=CreateFrame('Button',nil,f,'UIPanelCloseButton');x:SetPoint('TOPRIGHT',-4,-4);x:SetScript('OnClick',function()f:Hide()end);table.insert(UISpecialFrames,name);return f
end
function V.Label(f,text,x,y,w,h)
 local t=f:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');t:SetPoint('TOPLEFT',x,y);t:SetSize(w,h);t:SetJustifyH('LEFT');t:SetJustifyV('TOP');t:SetText(text);return t
end
function V.Button(f,text,x,y,w,fn)
 local b=CreateFrame('Button',nil,f,'UIPanelButtonTemplate');if Uber.StyleButton then Uber:StyleButton(b)end;b:SetPoint('TOPLEFT',x,y);b:SetSize(w,28);b:SetText(text);b:SetScript('OnClick',fn);return b
end
function V.ScrollText(f,x,y,w,h)
 local scroll=CreateFrame('ScrollFrame',nil,f,'UIPanelScrollFrameTemplate');scroll:SetPoint('TOPLEFT',x,y);scroll:SetSize(w,h)
 local body=CreateFrame('Frame',nil,scroll);body:SetSize(w-25,1600);scroll:SetScrollChild(body)
 local label=V.Label(body,'',0,0,w-30,1600)
 return function(text)label:SetText(text);if label.GetStringHeight then body:SetHeight(math.max(h,label:GetStringHeight()+10))end end
end
function O:Member(unit)
 local raidIndex=type(unit)=='string'and tonumber(unit:match('^raid(%d+)$'))
 local partyIndex=type(unit)=='string'and tonumber(unit:match('^party(%d+)$'))
 local raid=read(IsInRaid)==true;local n=read(raid and GetNumGroupMembers or GetNumSubgroupMembers);local index=raid and raidIndex or partyIndex
 if not index or not number(n,1,40)or index<1 or index>n then return end
 local roster={}
 if raidIndex and type(GetRaidRosterInfo)=='function'then roster={pcall(GetRaidRosterInfo,raidIndex)}end
 local name=text(read(GetUnitName,unit,true))or text(A:Public(roster[2]))or text(read(UnitName,unit))
 local connected,dead=read(UnitIsConnected,unit),read(UnitIsDeadOrGhost,unit)
 if connected==nil and roster[1]then connected=A:Public(roster[9])end
 if dead==nil and roster[1]then dead=A:Public(roster[10])end
 if name then return {name=name,unit=unit,guid=text(read(UnitGUID,unit)),connected=connected==true or connected==1,alive=dead==false or dead==0}end
end
function O:GroupMembers()
 local rows={};local raid=read(IsInRaid)==true;local n=read(raid and GetNumGroupMembers or GetNumSubgroupMembers)
 if number(n,1,40)then for i=1,n do
  local member=self:Member((raid and 'raid'or 'party')..i)
  if member and key(member.name)~=key(text(read(GetUnitName,'player',true))or '')then rows[#rows+1]=member end
 end end
 return rows
end
function O:PrepareSummon()
 if not self.castButton or read(InCombatLockdown)==true then return end
 local member=self.selectedUnit and self:Member(self.selectedUnit)
 if member and self.selectedName and key(member.name)~=key(self.selectedName)then member=nil end
 self.castButton:SetAttribute('type',nil)
 if member and member.connected and member.alive then
  self.castButton:SetAttribute('unit',member.unit);self.castButton:SetAttribute('spell',698);self.castButton:SetAttribute('type','spell')
  self.castButton:SetText('Summon '..member.name)
 else self.castButton:SetText('Select a connected rider')end
 self.castButton:SetEnabled(self.castButton:GetAttribute('type')=='spell')
end
function O:CloseSummonButton()
 self.intent=nil
 if not self.castButton then return end
 if read(InCombatLockdown)==true then self.closeSecureAfterCombat=true;return end
 if UnregisterStateDriver then pcall(UnregisterStateDriver,self.castButton,'visibility')end
 self.castButton:SetAttribute('type',nil);self.castButton:Hide();self.closeSecureAfterCombat=nil
end
function O:RefreshSummonControls()
 if not self.summonFrame or not self.summonFrame:IsShown()then return end
 local rows=self:GroupMembers();local pages=math.max(1,math.ceil(#rows/8));self.summonPage=math.min(self.summonPage or 1,pages)
 if self.selectedName then
  self.selectedUnit=nil
  for _,member in ipairs(rows)do if key(member.name)==key(self.selectedName)then self.selectedUnit=member.unit;break end end
 end
 for i,b in ipairs(self.riderButtons)do
  local member=rows[(self.summonPage-1)*8+i];b.member=member
  if member then b:SetText((self.selectedUnit==member.unit and '> 'or '')..member.name);b:Show()else b:Hide()end
 end
 self.summonInfo:SetText('Select a rider, then click Summon below. Each ritual needs a physical click. Page '..self.summonPage..'/'..pages)
 if read(InCombatLockdown)~=true and self.castButton then
  local x,y=self.summonFrame:GetCenter()
  if number(x,0,100000)and number(y,0,100000)then self.castButton:ClearAllPoints();self.castButton:SetPoint('CENTER',UIParent,'BOTTOMLEFT',x,y-180)end
  self:PrepareSummon()
 end
end
function O:ShowSummonControls()
 if read(InCombatLockdown)==true then self:Show();self.status:SetText('Open Summon rider after combat. The log stays closeable.');return end
 local class
 if UnitClass then local ok,_,c=pcall(UnitClass,'player');if ok then class=A:Public(c)end end
 if class~='WARLOCK'or read(IsPlayerSpell,698)~=true then self:Show();self.status:SetText('A warlock with Ritual of Summoning is required.');return end
 if not self.summonFrame then
  self.summonFrame=V.Panel('UberSummonRider','UBER / SUMMON RIDER',460,430)
  self.summonInfo=V.Label(self.summonFrame,'',22,-55,415,48);self.riderButtons={}
  for i=1,8 do
   local b=V.Button(self.summonFrame,'',22,-102-(i-1)*27,410,function()end);self.riderButtons[i]=b
   b:SetScript('OnClick',function()if b.member then self.selectedUnit,self.selectedName=b.member.unit,b.member.name;self:RefreshSummonControls()end end)
  end
  V.Button(self.summonFrame,'Previous',22,-330,195,function()self.summonPage=math.max(1,(self.summonPage or 1)-1);self:RefreshSummonControls()end)
  V.Button(self.summonFrame,'Next',237,-330,195,function()self.summonPage=(self.summonPage or 1)+1;self:RefreshSummonControls()end)
  self.summonFrame:SetScript('OnHide',function()pcall(self.CloseSummonButton,self)end)
  -- Separate UIParent secure button: no protected descendants in the ordinary window.
  local b=CreateFrame('Button','UberCastSummonRider',UIParent,'SecureActionButtonTemplate,UIPanelButtonTemplate');if Uber.StyleButton then Uber:StyleButton(b)end;self.castButton=b
  b:SetSize(410,32);b:RegisterForClicks('AnyUp','AnyDown');b:SetAttribute('useOnKeyDown',false)
  b:SetAttribute('checkselfcast',false);b:SetAttribute('checkfocuscast',false)
  b:SetScript('PreClick',function(_,_,down)
   if down or read(InCombatLockdown)==true then return end
   self:PrepareSummon()
   if b:GetAttribute('type')=='spell'then
    local member=self:Member(b:GetAttribute('unit'))
    if member then self.intent={name=member.name,guid=member.guid,unit=member.unit,untilAt=clock()+3}else b:SetAttribute('type',nil)end
   end
  end)
 end
 self.summonFrame:Show();self:RefreshSummonControls()
 if RegisterStateDriver then RegisterStateDriver(self.castButton,'visibility','[combat] hide; show')end
 self.castButton:Show()
end
function O:Show()
 if not A:Require()then return end
 if not self.frame then
  self.frame=V.Panel('UberSummonLog','UBER / PRIVATE SUMMON LOG',960,680)
  V.Label(self.frame,'Your summon log and payment details stay private. Times are local. Only the current Uber ticket/name and ritual/arrival status go to party/raid chat when enabled. Cast success alone does not prove arrival.',24,-56,900,52)
  local function button(label,x,width,fn)return V.Button(self.frame,label,x,-122,width,function()pcall(fn)end)end
  button('Summons',24,135,function()self.view='Summons';self.page=1;self:Refresh()end)
  button('Trades / payments',170,170,function()self.view='Trades';self.page=1;self:Refresh()end)
  button('Previous',350,120,function()self.page=math.max(1,self.page-1);self:Refresh()end)
  button('Next',480,120,function()self.page=self.page+1;self:Refresh()end)
  self.chatButton=button('Order chat',612,210,function()local db=self:DB();db.chat=not db.chat;if not db.chat then self.queue={}end;self:Refresh()end)
  button('Summon rider',828,108,function()self:ShowSummonControls()end)
  self.setList=V.ScrollText(self.frame,24,-175,890,400);self.status=V.Label(self.frame,'',24,-600,900,55)
 end
 self.frame:Show();self:Refresh()
end
SLASH_UBERSUMMONLOG1='/ubersummonlog'
SlashCmdList.UBERSUMMONLOG=function()pcall(O.Show,O)end
local slash=SlashCmdList.UBER
SlashCmdList.UBER=function(message)
 if type(message)=='string'and message:match('^%s*log%s*$')then pcall(O.Show,O)
 elseif type(message)=='string'and message:match('^%s*summon%s*$')then pcall(O.ShowSummonControls,O)else slash(message)end
end
local show=U.Show
function U:Show()
 show(self)
 if self.frame and not self.summonLogButton then
  self.summonLogButton=V.Button(self.frame,'Private summon log',454,-12,208,function()pcall(O.Show,O)end)
 end
end
local evidence=U.Evidence
function U:Evidence(...)
 local e=evidence(self,...)
 if type(e)=='table'and (e.kind=='SUMMON_CAST'or e.kind=='DELIVERY_CORROBORATED'or e.kind=='PARTY_TRAVEL_CORROBORATED')and #O.pendingEvidence<64 then O.pendingEvidence[#O.pendingEvidence+1]=e end
 return e
end
local checkInbox=U.CheckOwnInbox
function U:CheckOwnInbox(...)
 local result=checkInbox(self,...);pcall(O.CaptureMailReceipts,O);return result
end
local f=CreateFrame('Frame')
for _,event in ipairs({'PLAYER_LOGIN','GROUP_ROSTER_UPDATE','PLAYER_REGEN_ENABLED','UNIT_SPELLCAST_SENT','UNIT_SPELLCAST_START','UNIT_SPELLCAST_CHANNEL_START','UNIT_SPELLCAST_STOP','UNIT_SPELLCAST_CHANNEL_STOP','UNIT_SPELLCAST_SUCCEEDED','UNIT_SPELLCAST_FAILED','UNIT_SPELLCAST_INTERRUPTED','TRADE_SHOW','TRADE_ACCEPT_UPDATE','TRADE_CLOSED','TRADE_REQUEST_CANCEL','TRADE_MONEY_CHANGED','PLAYER_TRADE_MONEY','TRADE_PLAYER_ITEM_CHANGED','TRADE_TARGET_ITEM_CHANGED','UI_INFO_MESSAGE','CHAT_MSG_SYSTEM'})do pcall(f.RegisterEvent,f,event)end
f:SetScript('OnEvent',function(_,event,...)
 if not A:Allowed()then return end
 if event=='PLAYER_LOGIN'then pcall(O.ImportLegacy,O);return end
 if event=='GROUP_ROSTER_UPDATE'then O.groupRevision=(O.groupRevision or 0)+1;O.intent=nil;return end
 if event=='PLAYER_REGEN_ENABLED'then if O.closeSecureAfterCombat then pcall(O.CloseSummonButton,O)end;return end
 if event:find('^UNIT_SPELLCAST_')then pcall(O.Cast,O,event,...)else pcall(O.Trade,O,event,...)end
end)
local elapsed=0
f:SetScript('OnUpdate',function(_,dt)
 elapsed=elapsed+dt;if elapsed<1 then return end;elapsed=0
 pcall(function()
  if not A:Allowed()then O.queue={};O.trade=nil;O.casts={};if O.frame then O.frame:Hide()end;if O.summonFrame then O.summonFrame:Hide()end;return end
  for id,cast in pairs(O.casts)do if clock()>=cast.deadline then
   if not cast.finished and cast.row.status=='Ritual ended; result unconfirmed'then O:CancelSummon(cast,'cast stopped')
   elseif not cast.finished then cast.row.status='Result unconfirmed';cast.attempt.status=cast.row.status end
   O.casts[id]=nil
  end end
  if O.trade and (O.trade.closed and clock()-O.trade.closed>5 or clock()-O.trade.opened>180)then O.trade=nil end
  O:ProcessEvidence();O:CheckCompletions();O:Flush();O:Refresh();O:RefreshSummonControls()
 end)
end)
