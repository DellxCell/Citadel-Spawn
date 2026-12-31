-- Citadel Spawn: what is seen while this map loads, made with Survival Map Studio 1.0.0: pictures in
-- place of the game's movie, the three cards with what to do, and the words at the top left.
-- No file of the launcher or the game is changed. While the game shows its loading screen for a match
-- of this map, the pictures are laid over the movie, below all else that is on it, and what the cards
-- show is written anew. They go with the loading screen. The words are given to the game where it
-- asks for them: the scoreboard and the end of the match have them too.
do
local G=_G
local GUARD="SMS_CITADEL_67_LOADING"
if rawget(G,GUARD) then return end
local C=rawget(G,"CLUA")
local hash=type(C)=="table" and C.PushXHash or rawget(G,"xhash")
if type(hash)~="function" then return end
local A={passed=0,given={},place={}}
rawset(G,GUARD,A)

local MAP="zm_sat_ztron4"
-- The settings that say it is played, with what each is then.
local PLAYED={{"0x58c986d5afe9fa0e","sms_citadel_67"}}
-- Each picture, and the part of it that is seen: from the left, from the top and how much of it, at
-- first and at last.
local SLIDES={{"sms_citadel_67_loading_1",0,0.04,0.92,0.08,0.04,0.92},{"sms_citadel_67_loading_2",0,0.04,0.92,0.08,0.04,0.92},{"sms_citadel_67_loading_3",0,0.04,0.92,0.08,0.04,0.92},{"sms_citadel_67_loading_4",0,0.04,0.92,0.08,0.04,0.92},{"sms_citadel_67_loading_5",0.04,0.04,0.92,0,0,1}}
-- For how many milliseconds each is there, and how long the next one takes to come through.
local EACH,FADE=3500,800
-- The cards from left to right: picture, title and words; what is false stays as the game has it.
local CARDS={}
-- The words at the top left, as it is played: standard, cursed, with the Mayhem relic. The small line,
-- the big one, and whether the round stays behind the small one; what is false is the game's.
local HEADS={{"CITADEL SPAWN | SURVIVAL","SURVIVAL",true},{"CITADEL SPAWN | CURSED SURVIVAL","CURSED SURVIVAL",true},{"CITADEL SPAWN | MISTER PEEKS MAYHEM","MISTER PEEKS MAYHEM",true}}
-- The game's own titles, by which it is known which card is which.
local TITLES={["KILL ZOMBIES"]=1,UPGRADE=2,EXFIL=3}

local function log(message)
    local K=rawget(G,"KRONOS")
    if A.said==message or type(K)~="table" or type(K.log)~="function" then return end
    A.said=message
    pcall(K.log,"citadel_67: loading: "..message)
end
-- (What gives nothing at all back is no value to `type`.)
local function get(o,k)
    if o==nil then return nil end
    local ok,v=pcall(function() return o[k] end)
    if ok and v~=nil then return v end
    ok,v=pcall(function() return o[hash(k)] end)
    return ok and v or nil
end
local function call(o,k,...)
    local f,v=get(o,k),nil
    if type(f)=="function" then v=f(o,...) end
    return v
end
-- What has to be there.
local function must(o,k,...)
    local f=get(o,k)
    if type(f)~="function" then error("no "..k,0) end
    return f(o,...)
end
local function plain_call(o,k,...)
    local f,v=get(o,k),nil
    if type(f)=="function" then v=f(...) end
    return v
end
local function dvar_text(name)
    local get_text=get(rawget(G,"Dvar"),"0x254084d7ca2317bb")
    local push=type(C)=="table" and C.PushXHashDvar
    if type(get_text)~="function" or type(push)~="function" then return nil end
    local ok,value=pcall(function() return get_text(push(name)) end)
    if ok and type(value)=="string" then return value end
end
-- A match of this map, and no other one: the same place may be loaded for one of the game's own.
local function ours()
    if plain_call(rawget(G,"Engine"),"InFrontend")~=false then return false end
    if dvar_text("mapname")~=MAP and dvar_text("ui_mapname")~=MAP then return false end
    for _,one in ipairs(PLAYED) do
        local place=dvar_text(one[1])
        if place==one[2].."_mayhem" or place==one[2].."_continue" then place=one[2] end
        if place==one[2] then return true end
    end
    return false
end
local function screen()
    local manager=plain_call(get(rawget(G,"LUI"),"LoadingScreenManager"),"0x862bc1029dcfe464")
    return manager and get(manager,"_loadingScreen")
end
local function clock()
    local t=plain_call(rawget(G,"Engine"),"0x06991337ae950f99")
    return type(t)=="number" and t or nil
end
A.pictures={}
local function picture(name)
    if A.pictures[name]==nil then
        local ok,m=pcall(function() return rawget(G,"RegisterMaterial")(C.PushXHashAsset(name)) end)
        if not ok or m==nil then error("the picture "..name.." is not there",0) end
        A.pictures[name]=m
    end
    return A.pictures[name]
end

-- ---- The pictures. ----
local function layer(over)
    local new=get(get(rawget(G,"LUI"),"UIImage"),"new")
    if type(new)~="function" then error("no pictures can be shown",0) end
    local e=new()
    must(e,"SetAnchorsAndPosition",0,0,0,0,0,0,0,0)
    pcall(call,e,"SetHandleMouse",false)
    pcall(call,e,"setFocusable",false)
    must(e,"addElementAfter",over)
    return {image=e}
end
-- The slide `k`, `part` of its time over, as strong as `alpha`.
local function show(l,k,part,alpha)
    if l.slide~=k then must(l.image,"setImage",picture(SLIDES[k][1]),0);l.slide=k end
    local s=SLIDES[k]
    local function at(n) return s[n]+(s[n+3]-s[n])*part end
    local x,y,size=at(2),at(3),at(4)
    must(l.image,"SetUMin",x,0);must(l.image,"SetUMax",x+size,0)
    must(l.image,"SetVMin",y,0);must(l.image,"SetVMax",y+size,0)
    if l.alpha~=alpha then must(l.image,"SetAlpha",alpha,0);l.alpha=alpha end
end
local function draw()
    local n=#SLIDES
    local k,t=math.floor(A.passed/EACH)%n+1,A.passed%EACH
    -- A slide goes on moving while the next one comes through.
    local whole=EACH+(n>1 and FADE or 0)
    if n>1 and t<FADE and A.passed>=EACH then
        show(A.below,(k-2)%n+1,(t+EACH)/whole,1)
        show(A.above,k,t/whole,t/FADE)
    else
        show(A.below,k,t/whole,1)
        if A.above.alpha~=0 then show(A.above,k,t/whole,0) end
    end
end
local function put_up(on)
    for _,s in ipairs(SLIDES) do picture(s[1]) end
    local movie=get(on,"0x4bb93bee689a4d0e") or call(on,"getFirstChild")
    if not movie then return end
    A.below=layer(movie)
    A.above=layer(A.below.image)
    A.passed,A.began=0,clock()
    draw()
    log("the pictures are shown")
end
local function take_down()
    for _,l in pairs({A.above,A.below}) do pcall(call,l.image,"closeTree") end
    A.above,A.below=nil,nil
end

-- ---- The cards. ----
local function card(e)
    local title,words,image=get(e,"0x3a506cb501761960"),get(e,"0x0cc44970c8397929"),get(e,"0x2ab612888528489a")
    if type(get(title,"setText"))=="function" and type(get(words,"setText"))=="function" and type(get(image,"setImage"))=="function" then
        return {title=title,words=words,image=image}
    end
end
local function cards(on)
    local found,line,first={},{on},1
    while first<=#line and first<=2048 do
        local c=card(line[first])
        if c then found[#found+1]=c end
        local e=call(line[first],"getFirstChild")
        first=first+1
        while e and #line<2048 do
            line[#line+1]=e
            local after=call(e,"getNextSibling")
            if after==e then break end
            e=after
        end
    end
    return found
end
-- What it shows now is what it was given, in the game's own way (titles are in capitals).
local function write(e,text)
    if not text then return end
    local is=call(e,"getText")
    if A.given[e]~=nil and is==A.given[e] then return end
    call(e,"setText",text)
    A.given[e]=call(e,"getText") or text
    return true
end
local function dress(on)
    local all=cards(on)
    if #all~=3 then return end
    local by={}
    for _,c in ipairs(all) do
        if A.place[c.title]==nil then
            local is=call(c.title,"getText")
            A.place[c.title]=type(is)=="string" and TITLES[string.upper(is)] or false
        end
        local k=A.place[c.title]
        if k then by[k]=c end
    end
    -- In another language they are taken as they stand there.
    if not(by[1] and by[2] and by[3]) then by=all end
    for k,c in ipairs(by) do
        local with=CARDS[k]
        local anew=write(c.title,with[2])
        anew=write(c.words,with[3]) or anew
        if with[1] and (anew or A.given[c.image]==nil) then
            call(c.image,"setImage",picture(with[1]),0)
            A.given[c.image]=true
        end
    end
    log("the cards are shown")
    return true
end

-- ---- The words at the top left. ----
-- (What the game gives for a name begins with one of these.)
local PLAIN,NAME="\31","\30"
local function digits(value)
    local ok,s=pcall(tostring,value)
    s=ok and string.lower(s):match("#x(%x+)")
    if not s then return nil end
    -- (The first of seventeen says what kind it is.)
    if #s==17 then s=s:sub(2) end
    return (s:gsub("^0+",""))
end
local function same(value,name)
    local ok,as=pcall(C.PushXHashAsset,name)
    if not ok or value==nil then return false end
    if value==as then return true end
    local a,b=digits(value),digits(as)
    return a~=nil and a==b
end
local function mode()
    local ok,v=pcall(plain_call,rawget(G,"Game"),"0xc99ee7ec93255cc0")
    return ok and v or nil
end
local function way()
    if A.mayhem then return 3 end
    for _,one in ipairs(PLAYED) do
        if dvar_text(one[1])==one[2].."_mayhem" then A.mayhem=true;return 3 end
    end
    if not same(mode(),"zm_rb_r_mod_survival") then return 1 end
    -- (Kronos knows whether the relic is on. While it loads it is not always sure.)
    local csm=rawget(G,"CSM_MAYHEM_P1")
    local ok,on=pcall(function() return csm.presentation.active(false) end)
    if ok and on==true then A.mayhem=true;return 3 end
    return 2
end
local function head()
    if #HEADS~=3 or not ours() then return nil end
    return HEADS[way()]
end
local function small_line(own,is)
    local out=PLAIN..NAME..own[1]..PLAIN
    local round=own[3] and is:match("^.*| (.*)$")
    return round and out.." | "..round or out
end
-- A function of the game's, with one of ours before it.
local function before(owner,k,make)
    if type(owner)~="table" then return end
    local slot=k
    if type(rawget(owner,slot))~="function" then slot=hash(k) end
    local was=rawget(owner,slot)
    if type(was)~="function" then log("no "..k);return end
    local with=make(was)
    owner[slot]=with
    return with
end
local function put_words()
    -- "The map | the mode | the round": the only text of the game's that is made of these.
    before(rawget(G,"Engine"),"Localize",function(was) return function(...)
        local key,name,how=...
        if type(name)~="string" or type(how)~="string" or digits(key)~="733f6b92d30e99a9" then return was(...) end
        local ok,own=pcall(head)
        if not ok or not own then return was(...) end
        if own[1] then
            local is=was(...)
            return type(is)=="string" and small_line(own,is) or is
        end
        -- The big line is not said in the small one.
        if own[2] and A.named and how==PLAIN..own[2] then return was(key,name,A.named,select(4,...)) end
        return was(...)
    end end)
    local types=rawget(G,"GameType")
    for _,k in ipairs({"0x615ea1db2da9249a","0xf03119e99e61a759"}) do
        before(types,k,function(was) return function(...)
            local ok,own=pcall(head)
            if not ok or not own or not own[2] then return was(...) end
            local is=was(...)
            if type(is)=="string" and is~="" and is~=PLAIN..own[2] then A.named=is end
            return PLAIN..own[2]
        end end)
    end
    local named=before(types,"0x5c034961620dbc3c",function(was) return function(which,...)
        local ok,own=pcall(head)
        if not ok or not own or not own[2] then return was(which,...) end
        local now=A.mayhem and same(which,"zm_rb_rh_mod")
        if not now and digits(which)~=digits(mode()) then return was(which,...) end
        local is=was(which,...)
        if type(is)=="string" and is~="" and is~=PLAIN..own[2] then A.named=is end
        return PLAIN..own[2]
    end end)
    -- Kronos asks for Mayhem's name by itself.
    local csm=rawget(G,"CSM_MAYHEM_P1")
    local p=type(csm)=="table" and rawget(csm,"presentation")
    if named and type(p)=="table" and type(p.nativeDisplay)=="function" then p.nativeDisplay=named end
end
-- What the loading screen was given before.
local function say_words()
    local own=head()
    if not own then return end
    local there=get(get(rawget(G,"_DataSources"),"0x08a94a07b5502cf8"),"0xc3bfe3a4fe4c13f6")
    for k,part in ipairs({"0xf5ced6ff17d687b0","0x42fcacdec5194143"}) do
        local model=own[k] and get(there,part)
        local is=model and call(model,"GetValue",0)
        if type(is)=="string" and is~="" and not is:find(own[k],1,true) then
            call(model,"SetValue",0,k==1 and small_line(own,is) or PLAIN..own[2])
        end
    end
    if not A.told then
        A.told=true
        log("the words at the top are those for "..({"standard","cursed survival","mayhem"})[way()])
    end
end

-- ---- While it loads. ----
local function step(waited)
    local on=ours() and screen() or nil
    local now=clock()
    if on~=A.on then
        if A.below then take_down() end
        A.on,A.cards_at,A.given,A.place=on,0,{},{}
        if on then A.seen=true end
        if on and #SLIDES>0 then
            local ok,why=pcall(put_up,on)
            if not ok then take_down();log("the game's movie stays: "..tostring(why)) end
        end
    elseif A.below then
        A.passed=now and A.began and now>=A.began and now-A.began or A.passed+waited
        local ok,why=pcall(draw)
        if not ok then take_down();log("the game's movie is back: "..tostring(why)) end
    end
    if #HEADS==3 then
        A.words_at=(A.words_at or 0)-waited
        if A.words_at<=0 then
            A.words_at=100
            local ok,why=pcall(say_words)
            if not ok then log("the words at the top stay: "..tostring(why)) end
        end
    end
    if on and #CARDS==3 then
        A.cards_at=A.cards_at-waited
        if A.cards_at<=0 then
            local ok,done=pcall(dress,on)
            if not ok then log("the cards stay: "..tostring(done)) end
            A.cards_at=ok and done and 500 or 200
        end
    end
    A.waited=(A.waited or 0)+waited
    if A.below then return 16 end
    -- Soon after the match is there nothing is left to do but to look now and then.
    return (on or not A.seen and A.waited<90000) and 100 or 1000
end
local function start()
    local r=plain_call(rawget(G,"LUI"),"GetRoot")
    local e=r and plain_call(get(rawget(G,"LUI"),"UIElement"),"new")
    if not e then return end
    pcall(call,e,"SetHandleMouse",false)
    pcall(call,e,"setFocusable",false)
    must(r,"addElement",e)
    A.timer=e
    local function again(waited)
        local ok,after=pcall(step,waited)
        if not ok then
            if A.below then take_down() end
            log("it stops: "..tostring(after))
            return
        end
        local w=call(e,"Wait",after)
        if w then w.onComplete=function() again(after) end end
    end
    again(0)
end
if plain_call(rawget(G,"Engine"),"InFrontend")==false then
    if #HEADS==3 then
        local ok,why=pcall(put_words)
        if not ok then log("the words at the top stay: "..tostring(why)) end
    end
    local ok,why=pcall(start)
    if not ok then log("not started: "..tostring(why)) end
end
end
