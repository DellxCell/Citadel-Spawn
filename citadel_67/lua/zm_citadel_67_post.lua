-- Citadel Spawn: its rows in the Survival menu, made with Survival Map Studio 1.0.0.
-- No file of the launcher or the game is changed. After each time the launcher has written its
-- rows, two of them (solo and squad) are copied under this map's name. Starting one runs the
-- launcher's own start; the setting that says which place is played then carries this map's name,
-- and the map's script (scripts/zm_citadel_67.gsc) goes by that.
-- A match of it is saved into a file of its own ("Save & Quit" below).
-- What it does is noted in poi_reg.log as "lua: citadel_67: ...".
do
local G=_G
local GUARD="SMS_CITADEL_67"
local old=rawget(G,GUARD)
if type(old)=="table" and old.installed then return end
local C=rawget(G,"CLUA")
local hash=type(C)=="table" and C.PushXHash or rawget(G,"xhash")
if type(hash)~="function" then return end

local A={installed=false,logged={},publishing=false,card_sources={}}
rawset(G,GUARD,A)

local function log(message)
    local K=rawget(G,"KRONOS")
    if type(K)=="table" and type(K.log)=="function" and pcall(K.log,"citadel_67: "..message) then return end
    local debug_print=rawget(G,"DebugPrint")
    if type(debug_print)=="function" then pcall(debug_print,"citadel_67: "..message) end
end
local function once(key,message)
    if A.logged[key]~=message then A.logged[key]=message;log(message) end
end

local OWNER="citadel_67"
local TITLE="Citadel Spawn"
local DESC="The Citadel has fallen, and the dead have claimed its square. How long can you last? Spin the box, pack your weapon and pray the next round isn't Vermin."
local IMAGE="sms_citadel_67_card"
local MAP="zm_sat_ztron4"
-- The map the launcher's rows below start: the same, or another one where it has no row for this.
local FROM="zm_sat_ruby"
local POI_KEY,POI="0x58c986d5afe9fa0e","sms_citadel_67"
local CARD_PREFIX=OWNER.."_card_"
-- id: our row; source: the launcher's row whose start runs; menu: the row ours is written beside.
local ROWS={{id=1000043862,source=1000000010,menu=1000000010},{id=1000043863,source=1000000011,menu=1000000011}}
-- And in the menu of Cursed Survival.
ROWS[3]={id=1000143862,source=1000000070,menu=1000000070}
ROWS[4]={id=1000143863,source=1000000071,menu=1000000071}
local SOURCE={}
for _,spec in ipairs(ROWS) do SOURCE[spec.id]=spec.source end
local BASE="frontEnd.playlists.category"
-- The fields of a row in the launcher's list.
local FIELDS={"name","desc","mapName","subCategoryName","image","index","minPlayerSize","maxPlayerSize",
    "minPartySize","maxPartySize","timeLimit","scoreLimit","numRounds","isNew","isFeatured","gamemodekey",
    "xpScale","weaponXpScale","battlePassXpScale","isLimitedTime","ID","playMenuRef","tags","missionName",
    "startTime","endTime","isTimerHidden","isOneParty","isRestrictF2P","isCasualQuickplay",
    "isZMSurvivalPlaylist","ZMCursedTierMin","ZMCursedTierMax","isOpen","isPersistentLobby","isExternal",
    "attestationPolicy"}

local unpack=rawget(G,"unpack") or table.unpack
local function slot(t,s)
    if type(t)~="table" then return end
    local v=rawget(t,s);if v~=nil then return v,s end
    local k=hash(s);v=rawget(t,k);if v~=nil then return v,k end
end
local function member(t,s)
    local v=slot(t,s);if v~=nil then return v end
    if type(t)~="table" and type(t)~="userdata" then return end
    local ok;ok,v=pcall(function() return t[s] end)
    if ok and v~=nil then return v end
    ok,v=pcall(function() return t[hash(s)] end);if ok then return v end
end
local function path(t,...)
    for i=1,select("#",...) do t=member(t,select(i,...));if t==nil then return end end
    return t
end
local function pack(...) return {n=select("#",...),...} end
local function copy(t)
    local out={};for k,v in pairs(t) do out[k]=v end;return out
end
local function put(t,name,value)
    local _,key=slot(t,name)
    rawset(t,key or hash(name),value)
end
local function pair(c,p) return tostring(c)..":"..tostring(p) end
local function hook(owner,name,make)
    local original,key=slot(owner,name)
    if type(original)~="function" then error("missing original hook: "..name) end
    local replacement=make(original)
    rawset(owner,key,replacement)
    if rawget(owner,key)~=replacement then error("original table rejected hook: "..name) end
end
local function mine(entry) return type(entry)=="table" and entry.category_ref==OWNER end

local function dvar_text(name)
    local get=slot(rawget(G,"Dvar"),"0x254084d7ca2317bb")
    local push=type(C)=="table" and C.PushXHashDvar
    if type(get)~="function" or type(push)~="function" then return nil end
    local ok,value=pcall(function() return get(push(name)) end)
    if ok and type(value)=="string" then return value end
end
local function in_frontend()
    local f=slot(rawget(G,"Engine"),"InFrontend")
    if type(f)~="function" then return nil end
    local ok,value=pcall(f)
    if ok and type(value)=="boolean" then return value end
end
-- Whether the match that runs is one of this map: by our start, else by the script's own rule.
local function our_match()
    if in_frontend()~=false then return false end
    local launcher=rawget(G,"LUMEN_ZM_LOCAL_START")
    local request=type(launcher)=="table" and rawget(launcher,"request") or nil
    if type(request)=="table" and request.studio_map==OWNER then return true end
    local place=dvar_text(POI_KEY)
    if place==POI.."_continue" then place=POI end
    if place==POI.."_mayhem" then place=POI end
    return place==POI and (dvar_text("ui_mapname")==MAP or dvar_text("mapname")==MAP)
end

-- With the launcher's "Carry Forward" on, this map and what is loaded with it have more effects (4,021)
-- than the game can number (3,999): it breaks the start off with "Disconnected due to transmission error".
-- The launcher says by this setting whether that is on; then the match isn't started, and it is said why.
local function no_room()
    if MAP=="zm_sat_ztron4" and dvar_text("kronos_cfwd")=="1" then
        return TITLE.." can't be played while Carry Forward is on. Turn it off in the Kronos launcher, then start the game again."
    end
end

-- A copy of the launcher's record with our place; its own is not changed.
local function our_record(record,place)
    place=place or POI
    if type(record)~="table" or record.map~=FROM or type(record.configuration)~="table" then
        error("unexpected launcher record")
    end
    local result=copy(record);local configuration={};local found=0
    for i,entry in ipairs(record.configuration) do
        configuration[i]=entry
        if type(entry)=="table" and entry.key==POI_KEY then
            local changed=copy(entry);changed.value=place;configuration[i]=changed;found=found+1
        end
    end
    -- (The map whose row this is has a place of its own there: ours is in it now.)
    if record.asset~="sat_zm_rb_survival"
        and record.asset~="zm_rb_r_mod_survival" and record.asset~="sat_zm_rb_r_mod_survival"
    then error("unexpected record of "..FROM) end
    result.map=MAP
    if found~=1 then error("expected one place setting in the record, found "..found) end
    result.configuration=configuration;result.poi=place
    return result
end
-- The launcher names the map by a command for solo and by a step of its own for squads. This map
-- needs the step for both; every other step stays.
local function our_steps(request)
    if type(request.steps)~="table" then error("launcher steps unavailable") end
    local steps=copy(request.steps);local found=0
    for i,step in ipairs(request.steps) do
        if type(step)=="table" and step.command=="ui_mapname "..FROM then
            local replacement=copy(step)
            replacement.command=nil;replacement.kind="party_map"
            steps[i]=replacement;found=found+1
        elseif type(step)=="table" and step.kind=="party_map" then found=found+1 end
    end
    if found~=1 then error("expected exactly one launcher map step, got "..found) end
    return steps
end

-- The map's name on the loading screen and in the match.
local function name_hook(key,by_map)
    if A[key] then return end
    local mapinfo=rawget(G,"MapInfo")
    local original,at=slot(mapinfo,key)
    if type(original)~="function" then return end
    local replacement=function(...)
        local result=pack(original(...))
        if type(result[1])=="string" and result[1]~="" and (not by_map or (...)==MAP) and our_match() then
            once(key,"name shown: "..TITLE);result[1]=TITLE
        end
        return unpack(result,1,result.n)
    end
    rawset(mapinfo,at,replacement)
    A[key]=rawget(mapinfo,at)==replacement
end

-- Its checkpoint in the launcher's list of saved games, with a card of its own beside those of the game's
-- maps. Dead Ops Arcade itself has one save there, of another mode: the launcher holds a card against that
-- one's setting before it does anything with it, so ours always says what stands there. The match's script
-- lists the checkpoint in kronos_bo6_var, which the launcher keeps when the game is closed.
local SAVED_KEY,LIST_KEY="0xc6699114a2aa48cd","kronos_bo6_var"
local SAVED={s={mode="zm_rb_survival",name="Survival",row=1000043862}}
SAVED.c={mode="zm_rb_r_mod_survival",name="Cursed Survival",row=1000143862}
SAVED.m={mode="zm_rb_r_mod_survival",name="Mr. Peeks Mayhem",row=1000143862}
local function saved_letter()
    for name,letter,map in string.gmatch(dvar_text(LIST_KEY) or "","([^;=]+)=(%a)%.(%w+)") do
        if name==POI and "zm_sat_"..map==MAP and SAVED[letter] then return letter end
    end
end
local function saved_row(letter)
    local launcher=rawget(G,"LUMEN_ZM_LOCAL_START")
    local resolve=type(launcher)=="table" and launcher.resolveSavedGame
    if type(resolve)~="function" then return nil end
    local ok,record=pcall(resolve,FROM,SAVED[letter].mode)
    if not ok or type(record)~="table" then return nil end
    record=copy(record);record.label=SAVED[letter].name
    local function picture(stem)
        if not stem or type(C.PushXHashAsset)~="function" then return nil end
        local named,value=pcall(C.PushXHashAsset,stem);if named then return value end
    end
    local fixed={icon=picture("sms_citadel_67_save"),background=picture(IMAGE),mapValue=MAP}
    return setmetatable({map=MAP,record=record,label=TITLE.." - "..record.label,studio_checkpoint=OWNER,letter=letter},{
        __index=function(_,name)
            if name=="gt" then return tostring(dvar_text(SAVED_KEY)) end
            return fixed[name]
        end,
        __newindex=function(row,name,value) if fixed[name]==nil then rawset(row,name,value) end end})
end
-- Going on with it is a start of our row, as a click on it would be, with the place that says so.
local function go_on(k,entry,controller)
    local function refuse(message)
        log(message)
        if type(k.saveError)=="function" then k.saveError(message) end
        return false
    end
    if in_frontend()~=true then return refuse("Return to the Zombies menu before going on with "..TITLE..".") end
    local full=no_room();if full then return refuse(full) end
    if saved_letter()~=entry.letter then return refuse("This saved game has changed. Open Continue Saved Game again.") end
    local state=rawget(G,"LUMEN_ZM_LOCAL_START")
    local play=slot(rawget(G,"Playlist"),"DoPlaylistId")
    local set=slot(rawget(G,"Dvar"),"0x1e3cb005036e0c0f") or slot(rawget(G,"Dvar"),"SetDvarString")
    if not A.installed or type(state)~="table" or type(play)~="function" or type(set)~="function" then
        return refuse(TITLE.." is not in the menu yet. Try again in a moment.")
    end
    if rawget(state,"request")~=nil or rawget(k,"nativeResume")~=nil then return refuse("A match is already being started.") end
    pcall(set,C.PushXHashDvar("ui_mapname"),MAP)
    -- The launcher counts its steps by a timer on the menu that is open now.
    local was,root=rawget(state,"host"),slot(rawget(G,"Engine"),"0x3ee6f69fea944b13")
    if type(root)=="function" then
        local ok,host=pcall(root);if ok and host~=nil then state.host=host end
    end
    state.controller=type(controller)=="number" and controller or state.controller or 0
    state.context=true;state.menu="confirmation"
    A.going_on=entry.letter
    local ok,why=pcall(play,SAVED[entry.letter].row,state.controller)
    A.going_on=nil
    local request=rawget(state,"request")
    if ok and type(request)=="table" and request.studio_map==OWNER then
        log("going on with the checkpoint: "..entry.label)
        return true
    end
    if request==nil then state.host=was end
    return refuse("The saved match of "..TITLE.." could not be started."..(ok and "" or " "..tostring(why)))
end
local function checkpoint_card()
    local k=rawget(G,"KRONOS_RETAIL_K1")
    if type(k)~="table" or A.card_owner==k then return end
    for _,name in ipairs({"savedEntries","resumeEntry"}) do
        if type(rawget(k,name))~="function" then return end
    end
    hook(k,"savedEntries",function(original)
        return function(...)
            local result=pack(original(...))
            local rows,letter=result[1],k.enabled and in_frontend()==true and saved_letter()
            local row=type(rows)=="table" and letter and saved_row(letter)
            if row then
                local at=#rows+1
                for index,entry in ipairs(rows) do
                    if type(entry)=="table" and entry.map==MAP then at=index+1 end
                end
                table.insert(rows,at,row)
                once("saved","checkpoint listed: "..row.label)
            end
            return unpack(result,1,result.n)
        end
    end)
    -- When the launcher fills the list again it looks for the row that was chosen by its map and mode.
    -- Dead Ops Arcade's own save and other maps of ours have the same.
    if type(rawget(k,"selectRetailSave"))=="function" then
        A.chosen={}
        hook(k,"selectRetailSave",function(original)
            return function(controller,index,...)
                local screen=rawget(k,"retailSaveHooks")
                local rows=type(screen)=="table" and type(screen.rows)=="table" and screen.rows[controller]
                local row,was=type(rows)=="table" and rows[index],A.chosen[controller]
                if row and was and screen.preparing and row.map==was.map and row.label~=was.label then
                    for other,entry in ipairs(rows) do
                        if entry.label==was.label then index,row=other,entry end
                    end
                end
                local result=pack(original(controller,index,...))
                if result[1]==true then A.chosen[controller]=row and {map=row.map,label=row.label} or nil end
                return unpack(result,1,result.n)
            end
        end)
    end
    hook(k,"resumeEntry",function(original)
        return function(entry,controller,...)
            if type(entry)=="table" and rawget(entry,"studio_checkpoint")==OWNER then return go_on(k,entry,controller) end
            return original(entry,controller,...)
        end
    end)
    A.card_owner=k
    log("checkpoint in the saved games")
end

-- Arcade checkpoints use the mod's own store and never go through the native save dispatch.
local function arcade_checkpoint_hooks()
    local k=rawget(G,"KRONOS_RETAIL_K1")
    if type(k)~="table" or type(rawget(k,"dispatchSave"))~="function" then return end
    local csm=rawget(G,"CSM_MAYHEM_P1")
    if A.checkpoint_owner==k and (type(csm)~="table" or A.checkpoint_csm==csm) then
        if A.checkpoint_watch then pcall(A.checkpoint_watch) end
        return
    end
    local ready,request,done=POI.."_save",POI.."_checkpoint_request",POI.."_checkpoint_done"
    local function active()
        local place=dvar_text(POI_KEY)
        if place==POI.."_continue" then place=POI end
        if place==POI.."_mayhem" then place=POI end
        return in_frontend()==false and place==POI
            and (dvar_text("ui_mapname")==MAP or dvar_text("mapname")==MAP)
    end
    local function write(name,value)
        local set=slot(rawget(G,"Dvar"),"0x1e3cb005036e0c0f") or slot(rawget(G,"Dvar"),"SetDvarString")
        local push=type(C)=="table" and C.PushXHashDvar
        if type(set)~="function" or type(push)~="function" then return false end
        pcall(set,push(name),value)
        return dvar_text(name)==value
    end
    local function refuse(message)
        log(message)
        if type(k.saveError)=="function" then k.saveError(message) end
        return false
    end
    local function finish()
        if not active() then A.checkpoint_pending=false;return end
        if dvar_text(done)~="1" then return end
        if not write(done,"0") then return end
        A.checkpoint_pending=false
        local event=slot(rawget(G,"Engine"),"0x76055c55456f05df")
        local ok,result=false,nil
        log("Arcade checkpoint confirmed")
        if type(event)=="function" then ok,result=pcall(event,"end_game",1) end
        if ok and result~=false then
            local flag=slot(rawget(G,"Dvar"),"0xf2414681ecab880f")
            if type(flag)=="function" then pcall(flag,C.PushXHashDvar("0xbe9a1a5090f1172b"),1) end
            log("Arcade checkpoint saved; end game sent")
        else
            refuse("Your checkpoint is saved. Quit the match: it is in the saved games.")
        end
    end
    local function watch()
        if not active() then return end
        local ui=rawget(G,"LUI")
        local root=ui.GetRoot()
        local node=A.checkpoint_node
        if node and node:getParent()==root then return end
        node=ui.UIElement.new()
        root:addElement(node)
        A.checkpoint_node=node
        local function tick()
            if not active() or A.checkpoint_node~=node then return end
            pcall(finish)
            if A.checkpoint_pending then
                A.checkpoint_ticks=(A.checkpoint_ticks or 0)+1
                if A.checkpoint_ticks>=50 then
                    A.checkpoint_pending=false
                    refuse("The match did not confirm the checkpoint.")
                end
            end
            node:Wait(200).onComplete=tick
        end
        node:Wait(200).onComplete=tick
    end
    local function begin()
        if dvar_text(ready)~="1" then return refuse("Save and Quit is available in a solo match after the round starts.") end
        if A.checkpoint_pending then return false end
        if not pcall(watch) then return refuse("The checkpoint menu is unavailable.") end
        if not write(request,"1") then return refuse("The checkpoint request could not be sent.") end
        A.checkpoint_pending=true
        A.checkpoint_ticks=0
        local close=path(rawget(G,"LUI"),"FlowManager","RequestCloseAllMenus")
        if type(close)=="function" then pcall(close) end
        return true
    end
    if type(csm)=="table" and A.checkpoint_csm~=csm and type(rawget(csm,"requestCheckpointSave"))=="function" then
        hook(csm,"requestCheckpointSave",function(original)
            return function(...)
                if active() then return begin() end
                return original(...)
            end
        end)
        A.checkpoint_csm=csm
    end
    if A.checkpoint_owner==k then return end
    if type(rawget(k,"saveContextReady"))=="function" then
        hook(k,"saveContextReady",function(original)
            return function(...)
                if active() then return dvar_text(ready)=="1" end
                return original(...)
            end
        end)
    end
    hook(k,"dispatchSave",function(original)
        return function(...)
            if active() then return begin() end
            return original(...)
        end
    end)
    A.checkpoint_owner=k
    A.checkpoint_watch=watch
    pcall(watch)
    log("Arcade checkpoint controls ready")
end
-- The launcher readies a start of Cursed Survival, for the Mayhem relic and for saving, and it
-- only knows its own places: it is told the one whose row is started. In the match a script of the
-- map's own (its name ends in "_cursed") does the same.
local function setting(name)
    -- (As Kronos reads it: one that is not there is nothing, and not an empty one.)
    local there=slot(rawget(G,"Dvar"),"0xe1fab6d9a30481f8") or slot(rawget(G,"Dvar"),"DvarExists")
    if type(there)=="function" then
        local ok,yes=pcall(function() return there(C.PushXHashDvar(name)) end)
        if not ok or yes==false then return nil end
    end
    return dvar_text(name)
end
-- In Mayhem Kronos shows its name and Tier III instead of Cursed Survival's: in the lobby for a start it
-- gave a ticket to, which it does only just before the match, and only for a place of its own.
local function tell_mayhem(csm)
    local state=rawget(G,"LUMEN_ZM_LOCAL_START")
    local request=type(state)=="table" and rawget(state,"request")
    local as=type(request)=="table" and request.studio_map==OWNER and request.studio_as
    local shown=rawget(csm,"presentation")
    if not as or not as.mayhem or type(shown)~="table" or in_frontend()~=true then return end
    local load,ticket=setting("0x89cdd504cc46b123"),shown.ticket
    if type(ticket)~="table" or ticket.request~=request or ticket.load~=load or ticket.mrp~=true then
        shown.ticket={request=request,map=MAP,load=load,mrp=true}
    end
    -- And on the loading screen and in the match by two settings.
    local engine=rawget(G,"Engine")
    local exec=slot(engine,"0xeb81a5136c5503e4") or slot(engine,"ExecNow")
    if type(exec)=="function" and (dvar_text("0xc275a6196ec42d5f")~="1" or dvar_text("0x7bc9dcdec9171781")~=MAP) then
        pcall(exec,"set #x3c275a6196ec42d5f \"1\"",0);pcall(exec,"set #x37bc9dcdec9171781 \""..MAP.."\"",0)
    end
end
local function cursed_hook()
    local csm=rawget(G,"CSM_MAYHEM_P1")
    if type(csm)~="table" or A.csm==csm then return end
    local original=rawget(csm,"prepare")
    if type(original)~="function" then return end
    rawset(csm,"prepare",function(request,...)
        if type(request)~="table" or request.studio_map~=OWNER or request.resume then return original(request,...) end
        local reset=rawget(csm,"reset")
        if type(reset)=="function" then pcall(reset) end
        pcall(tell_mayhem,csm)
        return true
    end)
    local again,poll=rawget(csm,"reset"),rawget(csm,"poll")
    if type(again)=="function" then
        rawset(csm,"reset",function(...)
            local result=pack(again(...))
            pcall(tell_mayhem,csm)
            return unpack(result,1,result.n)
        end)
    end
    if type(poll)=="function" then
        rawset(csm,"poll",function(...)
            pcall(tell_mayhem,csm)
            return poll(...)
        end)
    end
    A.csm=csm
end
-- The lobby shows the player's operator and asks how rare their look is. With Carry Forward off the game
-- still knows the operators of Black Ops 6, but none of their looks: asked about one it stops with an
-- error, and the player is back in the menu. Then the look counts as a common one, and so does a weapon
-- or anything else that is asked about here and is not in the game.
local function looks_hook()
    local loot=rawget(G,"LOOT")
    if type(loot)~="table" or A.looks==loot then return end
    local original,key=slot(loot,"0xf49ee81ce6ffac61")
    local common=member(member(loot,"Rarity"),"COMMON")
    if type(original)~="function" or common==nil then return end
    rawset(loot,key,function(kind,item,...)
        local result=pack(pcall(original,kind,item,...))
        if result[1] then return unpack(result,2,result.n) end
        local what=tostring(kind).." "..tostring(item)
        once("look "..what,"not in the game now, shown as a common one: "..what)
        return common
    end)
    A.looks=loot
end
local function early_hooks()
    pcall(arcade_checkpoint_hooks)
    pcall(checkpoint_card)
    pcall(cursed_hook)
    pcall(looks_hook)
    pcall(name_hook,"0x615ea1db2da9249a",false)
    pcall(name_hook,"0x5c034961620dbc3c",true)
end
early_hooks()

local function install()
    if A.installed then return true end
    if rawget(G,GUARD)~=A then return false end
    local state=rawget(G,"LUMEN_ZM_LOCAL_START")
    local catalogue=type(state)=="table" and rawget(state,"catalogue")
    if type(catalogue)~="table" or type(catalogue.by_id)~="table" or type(catalogue.by_pair)~="table"
        or type(catalogue.publish)~="function" then
        return false
    end
    local engine,lobby,playlist=rawget(G,"Engine"),rawget(G,"Lobby"),rawget(G,"Playlist")
    local play_menu=rawget(G,"PLAY_MENU")
    local constructor=member(member(rawget(G,"LUI"),"DataSourceInGlobalModel"),"new")
    local frontend=slot(engine,"InFrontend")
    local party_id=member(member(lobby,"PartyUIData"),"PLAYLIST_ID")
    local required={{lobby,"0x10ee58fa8f81e28a"},{playlist,"DoPlaylistId"},{playlist,"0x2d93afc74cfe7ce0"},
        {lobby,"0xbe6e03a0292da533"},{play_menu,"0x15b97d8cf426b333"},
        {play_menu,"0x9ae1e225e2dd2df4"},{play_menu,"0x2792b7f52ad7cc62"}}
    for _,item in ipairs(required) do
        if type((slot(item[1],item[2])))~="function" then
            once("install","not installed: "..item[2].." is unavailable");return false
        end
    end
    if type(constructor)~="function" or type(frontend)~="function" or party_id==nil then
        once("install","not installed: model, frontend or party ID is unavailable");return false
    end

    local function read(p)
        local ds=constructor(p);local get=member(ds,"GetValue")
        if type(get)~="function" then error("global model reader unavailable") end
        return get(ds,0)
    end
    local function write(p,value)
        if value==nil then return end
        local ds=constructor(p);local set=member(ds,"SetValue")
        if type(set)~="function" then error("global model writer unavailable") end
        set(ds,0,value)
    end
    local function forget(current)
        local by_pair,key=catalogue.by_pair,pair(current.category,current.playlist_index)
        if by_pair[key]==current then by_pair[key]=nil end
    end

    local function publish_row(spec)
        local by_id,by_pair=catalogue.by_id,catalogue.by_pair
        local source,start,current=by_id[spec.menu],by_id[spec.source],by_id[spec.id]
        local function whole(entry) return type(entry)=="table" and not mine(entry) and type(entry.row)=="table" end
        if not whole(source) or type(source.metadata)~="table" or not whole(start) then
            if mine(current) then by_id[spec.id]=nil;forget(current) end
            once("row"..spec.id,"row "..spec.id.." waiting for the launcher's "..spec.menu.." and "..spec.source)
            return
        end
        if current~=nil and not mine(current) then
            once("row"..spec.id,"row "..spec.id.." is taken by another entry; not added")
            return
        end
        local prefix=source.prefix
        local n=read(prefix..".count")
        if type(n)~="number" or n<0 or n>512 or n%1~=0 then error("invalid row count at "..tostring(prefix)) end
        local at
        for p=0,n-1 do
            if read(prefix..".ID."..p)==spec.id then
                if at~=nil then error("duplicate row "..spec.id) end
                at=p
            end
        end
        local card_ref=CARD_PREFIX..spec.id
        local source_ref=start.row.playMenuRef
        if source_ref==nil or source_ref==card_ref then error("source card unavailable") end
        A.card_sources[card_ref]=source_ref
        if at~=nil and current~=nil and current.prefix==prefix and current.playlist_index==at
            and current.template_id==source.template_id and current.category==source.category
            and read(prefix..".name."..at)==TITLE and read(prefix..".playMenuRef."..at)==card_ref then
            return
        end
        local position=at or n
        local row={}
        for _,field in ipairs(FIELDS) do row[field]=source.row[field] end
        row.ID=spec.id;row.index=position;row.name=TITLE;row.desc=DESC;row.playMenuRef=card_ref
        row.mapName=start.row.mapName or FROM;row.image=IMAGE or start.row.image or source.row.image
        local metadata=copy(source.metadata)
        put(metadata,"ID",spec.id);put(metadata,"name",TITLE);put(metadata,"desc",DESC)
        put(metadata,"playMenuRef",card_ref)
        for _,field in ipairs(FIELDS) do
            if field~="ID" then write(prefix.."."..field.."."..position,row[field]) end
        end
        write(prefix..".lumenLocalOwner."..position,OWNER)
        write(prefix..".ID."..position,spec.id)
        if position>=n then write(prefix..".count",position+1) end
        if mine(current) then forget(current) end
        local entry={id=spec.id,source_id=spec.source,menu_id=spec.menu,template_id=source.template_id,
            category=source.category,playlist_index=position,template_index=source.template_index,
            source_category=source.source_category,prefix=prefix,row=row,metadata=metadata,
            maps=start.maps or source.maps,category_ref=OWNER}
        by_id[spec.id]=entry
        by_pair[pair(source.category,position)]=entry
        if type(catalogue.unavailable_pairs)=="table" then
            catalogue.unavailable_pairs[pair(source.category,position)]=nil
        end
        once("row"..spec.id,"row "..spec.id.." written at "..tostring(prefix).." #"..position)
    end
    local function publish(base)
        if base~=BASE or A.publishing or frontend()~=true then return end
        A.publishing=true
        local ok,why=pcall(function() for _,spec in ipairs(ROWS) do publish_row(spec) end end)
        A.publishing=false
        if not ok then once("publish","publish failed: "..tostring(why)) else A.logged.publish=nil end
    end

    -- The launcher's questions about maps go by its own row numbers. While it is asked about one
    -- of ours, ours carries the number of the row it was copied from.
    local function shielded(list,key_of,rows)
        return function(original)
            return function(...)
                local entries=catalogue[list];local key=key_of(...);local entry=entries[key]
                if not mine(entry) then return original(...) end
                local proxy=copy(entry);proxy.id=entry.source_id;entries[key]=proxy
                local result=pack(pcall(original,...))
                if catalogue[list][key]==proxy then catalogue[list][key]=entry end
                if not result[1] then error(result[2],0) end
                return unpack(result,2,result.n)
            end
        end
    end

    local function select_playlist(controller,id)
        local ds=path(rawget(G,"_DataSources"),"0xf71428806887f67d","0x1ccae3b6ef72f533","0xe14ec899fcdc838f")
        local set=member(ds,"SetValue")
        if type(set)~="function" then error("playlist selection source unavailable") end
        slot(lobby,"0xbe6e03a0292da533")(party_id,id)
        set(ds,controller,id)
    end

    -- The card of the launcher's row, with this map's name and description.
    hook(play_menu,"0x15b97d8cf426b333",function(original)
        return function(ref,...)
            local source_ref=A.card_sources[ref]
            if source_ref==nil then return original(ref,...) end
            local card=original(source_ref,...)
            if type(card)~="table" and type(card)~="userdata" then return card end
            return setmetatable({studio_card=OWNER},{__index=function(_,key) return card[key] end})
        end
    end)
    for key,text in pairs({["0x9ae1e225e2dd2df4"]=TITLE,["0x2792b7f52ad7cc62"]=DESC}) do
        hook(play_menu,key,function(original)
            return function(card,...)
                if type(card)=="table" and rawget(card,"studio_card")==OWNER then return text end
                return original(card,...)
            end
        end)
    end

    -- What a start of ours is shown as, from the click on. The lobby's own map and mode are what they were
    -- before until the launcher comes to them, some seconds later.
    local function start_of(id,controller)
        local as={row=id,asset="sat_zm_rb_survival"}
        as.shown="sat_zm_rb_survival"
        if id==1000143862 or id==1000143863 then
            as.asset="zm_rb_r_mod_survival";as.shown=as.asset
            if A.going_on then as.mayhem=A.going_on=="m"
            else
                local getter=slot(rawget(G,"ZMRELIC"),"0xd2720f9b536bb057")
                local ok,chosen=false,nil
                if type(getter)=="function" then ok,chosen=pcall(getter,controller) end
                as.mayhem=ok and chosen==true
            end
            if as.mayhem then as.shown="zm_rb_rh_mod" end
        end
        return as
    end
    -- The start of ours that is under way, if there is one.
    local function our_start()
        if A.starting then return A.starting end
        local request=state.request
        if type(request)=="table" and request.studio_map==OWNER then return request.studio_as end
        -- The lobby of a saved match.
        local k=rawget(G,"KRONOS_RETAIL_K1");local resume=type(k)=="table" and rawget(k,"nativeResume")
        if type(resume)=="table" and resume.studio_save==OWNER then
            if A.resumed~=resume then
                A.resumed=resume
                A.resumed_as={row=ROWS[1].id,asset=resume.asset,shown=resume.asset}
            end
            return A.resumed_as
        end
    end

    -- The header above the lobby has the name of the launcher's row. It asks for that by the row's number;
    -- where it stands there already, it is written anew.
    if type((slot(playlist,"0xcf9235692c85c724")))=="function" then
        hook(playlist,"0xcf9235692c85c724",function(original)
            return function(id,...)
                local result=pack(original(id,...))
                local as=our_start()
                if as and id==SOURCE[as.row] and type(result[1])=="table" then
                    result[1]=copy(result[1])
                    put(result[1],"name",TITLE);put(result[1],"desc",DESC)
                end
                return unpack(result,1,result.n)
            end
        end)
    end
    local function text_of(element)
        local get=member(element,"getText")
        if type(get)~="function" then return nil end
        local ok,text=pcall(get,element)
        if ok and type(text)=="string" and text~="" then return text end
    end
    local function plain(text) return string.upper((string.gsub(text,"^%c+",""))) end
    local labels={}
    local function restore_labels()
        for _,label in ipairs(labels) do
            pcall(function() if text_of(label.element)==label.now then label.element:setText(label.was) end end)
        end
        labels={}
    end
    local function write_labels(root,source)
        local entry,names=catalogue.by_id[source],{}
        if type(entry)~="table" then return end
        for _,of in pairs({row=entry.row,metadata=entry.metadata}) do
            local name=member(of,"name")
            if type(name)=="string" and name~="" and plain(name)~=plain(TITLE) then names[plain(name)]=true end
        end
        if next(names)==nil then return end
        local queue,seen,first={root},{},1
        while first<=#queue and first<=6000 do
            local element=queue[first];first=first+1
            local text=text_of(element)
            if text and names[plain(text)] then
                local now=text==string.upper(text) and string.upper(TITLE) or TITLE
                if pcall(function() element:setText(now) end) then
                    labels[#labels+1]={element=element,was=text,now=now}
                    once("header","name written over \""..plain(text).."\"")
                end
            end
            local down=member(element,"getFirstChild")
            local ok,child=false,nil
            if type(down)=="function" then ok,child=pcall(down,element) end
            while ok and child and not seen[child] do
                seen[child]=true;queue[#queue+1]=child
                local on=member(child,"getNextSibling")
                if type(on)~="function" then break end
                ok,child=pcall(on,child)
            end
        end
    end
    local function follow_start(as)
        local ui=rawget(G,"LUI")
        local get,make=member(ui,"GetRoot"),path(ui,"UIElement","new")
        if type(get)~="function" or type(make)~="function" then return end
        local root=get();if root==nil then return end
        local node=A.lobby_node
        if not node or node:getParent()~=root then node=make();root:addElement(node);A.lobby_node=node end
        A.following=as
        local ticks=0
        local function tick()
            if A.following~=as or A.lobby_node~=node then return end
            if our_start()~=as or in_frontend()~=true then A.following=nil;restore_labels();return end
            pcall(write_labels,root,SOURCE[as.row])
            ticks=ticks+1
            node:Wait(ticks<30 and 100 or 250).onComplete=tick
        end
        restore_labels()
        tick()
    end

    hook(playlist,"DoPlaylistId",function(original)
        return function(id,...)
            local source,place=SOURCE[id],POI
            if not source or not mine(catalogue.by_id[id]) then return original(id,...) end
            local full=no_room()
            if full then
                log("start "..id.." refused: "..full)
                local popup=slot(slot(rawget(G,"LUI"),"FlowManager"),"RequestErrorPopup")
                if type(popup)=="function" then pcall(popup,state.scope or state.controller or 0,TITLE,full) end
                return
            end
            if A.going_on then place=POI.."_continue" end
            local controller=state.scope or state.controller or 0
            local as=start_of(id,controller)
            local ok,why=pcall(select_playlist,controller,source)
            if not ok then once("start","start not redirected: "..tostring(why));return end
            local before=state.request
            A.starting=as
            local result=pack(pcall(original,source,...))
            A.starting=nil
            if not result[1] then error(result[2],0) end
            local request=state.request
            if type(request)=="table" and request~=before and request.id==source then
                -- (A checkpoint knows itself whether it is one of Mayhem.)
                if as.mayhem and not A.going_on then place=POI.."_mayhem" end
                local changed,record=pcall(our_record,request.record,place)
                if changed then
                    local routed,steps=pcall(our_steps,request)
                    if routed then request.steps=steps else changed,record=false,steps end
                end
                if changed then
                    request.record=record;request.studio_map=OWNER;request.studio_as=as
                    log("start "..id.." by the launcher's "..source.." with place "..place..", shown as "..as.shown)
                    pcall(follow_start,as)
                    local csm=rawget(G,"CSM_MAYHEM_P1")
                    if type(csm)=="table" then pcall(tell_mayhem,csm) end
                else
                    -- No match rather than one on another map: the launcher finds that the map isn't set, and says so.
                    request.record={map="not "..MAP,configuration={}};request.steps={{kind="start"}}
                    log("start "..id.." failed: "..tostring(record))
                end
            else
                pcall(select_playlist,controller,id)
                log("start "..id.." was not scheduled by the launcher")
            end
            return unpack(result,2,result.n)
        end
    end)

    -- The lobby's game type, as its mode line reads it.
    local function lobby_gametype(controller)
        local online=slot(rawget(G,"CONDITIONS"),"0x112586a3f4fb490e")
        if type(online)=="function" then
            local ok,yes=pcall(online)
            if ok and yes then
                local ds=path(rawget(G,"DataSources"),"frontEnd","lobby","gameType")
                local get=member(ds,"GetValue")
                if type(get)=="function" then
                    local got,value=pcall(get,ds,controller)
                    if got then return value end
                end
            end
        end
        local current=slot(lobby,"0xcfc38819ea2193ba")
        if type(current)=="function" then
            local got,value=pcall(current)
            if got then return value end
        end
    end
    local function start_type(value,as)
        local asset=as.asset
        if value==nil or type(asset)~="string" then return false end
        if value==asset or tostring(value)==asset then return true end
        local text=string.lower(tostring(value))
        local push=type(C)=="table" and C.PushXHashAsset
        if type(push)=="function" then
            local ok,h=pcall(push,asset)
            if ok and h~=nil then
                if value==h or tostring(h)==tostring(value) then return true end
                local digits=string.match(string.lower(tostring(h)),"(%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x)$")
                if digits and string.sub(text,-#digits)==digits then return true end
            end
        end
        return false
    end
    if type((slot(play_menu,"0x38eb2c388629179b")))=="function" then
        hook(play_menu,"0x38eb2c388629179b",function(original)
            return function(controller,...)
                local as=our_start()
                if as then
                    local card=slot(play_menu,"0x15b97d8cf426b333")(CARD_PREFIX..as.row)
                    if card~=nil then return card end
                end
                return original(controller,...)
            end
        end)
    end
    local mp=rawget(G,"MP")
    if type((slot(mp,"0xa781132808ca573a")))=="function" then
        hook(mp,"0xa781132808ca573a",function(original)
            return function(controller,...)
                local result=pack(original(controller,...))
                if our_start() and type(result[1])=="string" then result[1]=TITLE end
                return unpack(result,1,result.n)
            end
        end)
    end
    -- The lobby's picture. If ours can't be had, the game's stays.
    local function card_picture()
        if A.card_picture~=nil then return A.card_picture end
        local asset=rawget(G,"xhashasset") or (type(C)=="table" and C.PushXHashAsset)
        local register=rawget(G,"RegisterMaterial")
        if type(asset)~="function" or type(register)~="function" then return nil end
        local named,value=pcall(asset,IMAGE)
        if not named or value==nil then return nil end
        local made,why=pcall(register,value)
        if not made then once("picture","lobby picture unavailable: "..tostring(why));return nil end
        A.card_picture=value
        return value
    end
    if type((slot(lobby,"0xd09afe8ce7a0ee8a")))=="function" then
        hook(lobby,"0xd09afe8ce7a0ee8a",function(original)
            return function(...)
                local result=pack(original(...))
                if our_start() then
                    if type(result[1])=="string" then result[1]=TITLE end
                    local picture=card_picture()
                    if picture~=nil then
                        result[2]=picture
                        if result.n<2 then result.n=2 end
                    end
                end
                return unpack(result,1,result.n)
            end
        end)
    end
    hook(playlist,"0x2d93afc74cfe7ce0",shielded("by_pair",function(category,index) return pair(category,index) end,true))
    for key,rows in pairs({["0x3ea93feae1aa4d9e"]=false,["0xda449b9851cf679e"]=true}) do
        if type((slot(playlist,key)))=="function" then hook(playlist,key,shielded("by_id",function(id) return id end,rows)) end
    end
    hook(lobby,"0x10ee58fa8f81e28a",function(original)
        return function(base,...)
            local result=pack(original(base,...))
            publish(base)
            return unpack(result,1,result.n)
        end
    end)
    local utils=rawget(G,"PlaylistUtils")
    if type((slot(utils,"0xeda10385e76d30fe")))=="function" then
        hook(utils,"0xeda10385e76d30fe",function(original)
            return function(...)
                local result=pack(original(...))
                publish(BASE)
                return unpack(result,1,result.n)
            end
        end)
    end
    -- When the party changes, the launcher makes its rows anew just before the list of maps is
    -- built. Ours are made before that too, and the list is built again if the rows changed.
    local function templates()
        local key=""
        for _,spec in ipairs(ROWS) do
            local source=catalogue.by_id[spec.menu]
            key=key..tostring(type(source)=="table" and source.template_id or "none")..";"
        end
        return key
    end
    if type((slot(lobby,"0x0abec982187838da")))=="function" then
        hook(lobby,"0x0abec982187838da",function(original)
            return function(...)
                local args=pack(...)
                publish(BASE)
                local before=templates()
                local result=pack(original(unpack(args,1,args.n)))
                if templates()~=before then
                    publish(BASE)
                    result=pack(original(unpack(args,1,args.n)))
                end
                return unpack(result,1,result.n)
            end
        end)
    end
    -- The mode's name in the lobby: ours, also while the lobby still has the one from before.
    for _,key in ipairs({"0x5c034961620dbc3c","0x8d19ab25b06cfdec","0xb306c7a7fa2e9fd8"}) do
        local game_type=rawget(G,"GameType")
        if type((slot(game_type,key)))=="function" then
            hook(game_type,key,function(original)
                return function(value,...)
                    local as=our_start()
                    if as and value~=nil and (start_type(value,as) or value==lobby_gametype(state.controller or 0)) then
                        local got,asset=pcall(function() return C.PushXHashAsset(as.shown) end)
                        if got and asset~=nil then return original(asset,...) end
                    end
                    return original(value,...)
                end
            end)
        end
    end
    A.installed=true
    log("in the menu, launcher "..tostring(rawget(state,"version")))
    publish(BASE)
    return true
end

local function try_install()
    local ok,result=pcall(install)
    if not ok then once("install","install failed: "..tostring(result));return false end
    return result
end
local K=rawget(G,"KRONOS")
if type(K)=="table" and type(K.onRequire)=="function" then
    K.onRequire(function()
        early_hooks()
        if not A.installed then try_install() end
    end)
end
if not try_install() then once("wait","waiting for the Kronos launcher") end
end
