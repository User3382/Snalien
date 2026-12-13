local screenW = 1280     --hie
local screenH = 720

local variety = 5

function offscreen(obj, size)
    return obj.x > screenW + size or
        obj.x + obj.w < 0 - size or
        obj.y > screenH + size or
        obj.y + obj.h < 0 - size
end

function AABBcollision(obj1, obj2)
    return obj1.x + obj1.w > obj2.x and
        obj2.x + obj2.w > obj1.x and
        obj1.y + obj1.h > obj2.y and
        obj2.y + obj2.h > obj1.y
end

local crosshair = {}

local tiles = 48
local cols = math.ceil(screenW / tiles) + 10
local rows = math.ceil(screenH / tiles) + 10

local map = {}
local quads = {}

local mx = love.mouse.getX()
local my = love.mouse.getY()

local scale = 1

local Hdeathsfx = {}
local Adeathsfx = {}


function makepatch(top, left, h, w)
    local bottom = top + h - 1
    local right = left + w - 1

    if left - 1 < 1 then return end
    if right + 1 > cols then return end
    if top - 1 < 1 then return end
    if bottom + 1 > rows then return end

    for row = top, bottom do
        for col = left, right do
            map[row][col] = 6
        end
    end

    for col = left, right do
        map[top - 1][col] = 2
        map[bottom + 1][col] = 5
    end

    for row = top, bottom do
        map[row][left - 1] = 3
        map[row][right + 1] = 4
    end
end

local peopleimg = {}

local drawable = {}


function SpawnNormal()
    for i = 1, normal, 1 do
        local angle = love.math.random() * 2 * math.pi

        local sheep = {
            x = love.math.random(100, screenW - 100),
            y = love.math.random(100, screenH - 100),
            w = 22,
            h = 30,

            movecd = love.math.random(1, 5),
            movespeed = 50,
            movetime = love.math.random(1, 3),
            ix = math.cos(angle),
            iy = math.sin(angle),
            ctrl = false,
            flipx = 0,
            flipy = 0,
            isalien = false,
            img = love.math.random(1, variety),
            isbuilding = false,
            isdummy = false,
            isinfected = false,

            deathsfx = love.math.random(1, #Hdeathsfx)
        }

        table.insert(drawable, sheep)
    end
end

function SpawnAlien()
    for i = 1, totalalien, 1 do
        local angle = love.math.random() * 2 * math.pi

        local sheep = {
            x = love.math.random(100, screenW - 100),
            y = love.math.random(100, screenH - 100),
            w = 22,
            h = 30,

            movecd = love.math.random(1, 5),
            movespeed = 50,
            movetime = love.math.random(1, 3),
            ix = math.cos(angle),
            iy = math.sin(angle),
            flashcd = love.math.random(3, 6),
            flashtime = love.math.random(500, 1000) / 1000,
            flash = false,
            isalien = true,
            img = love.math.random(1, variety),
            isbuilding = false,
            isdummy = false,
            isboss = false,
            isUFO = false,

            deathsfx = love.math.random(1, #Adeathsfx)
        }

        table.insert(drawable, sheep)
    end

    for i = 1, boss, 1 do 
        local angle = love.math.random() * 2 * math.pi

        local boss = {
            x = love.math.random(100, screenW - 100),
            y = love.math.random(100, screenH - 100),
            w = 30,
            h = 40,

            movecd = love.math.random(1, 2),
            movespeed = 50,
            movetime = love.math.random(1, 5),
            ix = math.cos(angle),
            iy = math.sin(angle),
            flashcd = love.math.random(3, 6),
            flashtime = love.math.random(500, 1000) / 1000,
            flash = false,
            isalien = true,
            img = minibossimg,
            isbuilding = false,
            isdummy = false,
            isboss = true,
            infectcd = 0.001,
            infectnum = 0,
            firstfive = true,
            isUFO = false,
            
            deathsfx = love.math.random(1, #Adeathsfx)

        }

        table.insert(drawable, boss)
    end

    for i = 1, UFOnum , 1 do 

        local Engineers = 3

        local UFO = {

            x = love.math.random(100, screenW - 100),
            y = love.math.random(100, screenH - 100),
            w = 128,
            h = 72,

            movecd = love.math.random(25,50)/100,
            movespeed = 450,
            movetime = love.math.random(8, 15),
            ix = math.cos(love.math.random() * 2 * math.pi),
            iy = math.sin(love.math.random() * 2 * math.pi),
            flashcd = love.math.random(3, 6),
            flashtime = love.math.random(500, 1000) / 1000,
            flash = false,
            isalien = true,
            img = UFOimg,
            isbuilding = false,
            isdummy = false,
            isboss = false,
            isUFO = true,
            engineers = 0,
            maxengineer = 3,
            showline = false,
            showlinecd = 1.5,
            showlinetime = 0.2,
            showbeam = false,
            showbeamcd = 5,
            
            deathsfx = love.math.random(1, #Adeathsfx)
        }

        for i = 1, Engineers do
            local angle = love.math.random() * 2 * math.pi

            local engineers = {
            x = love.math.random(100, screenW - 100),
            y = love.math.random(100, screenH - 100),
            w = 22,
            h = 30,
            
            movecd = love.math.random(25,50)/100,
            movespeed = 250,
            movetime = love.math.random(8, 15),
            ix = math.cos(angle),
            iy = math.sin(angle),
            flashcd = love.math.random(3, 6),
            flashtime = love.math.random(500, 1000) / 1000,
            flash = false,
            isalien = true,
            img = engineerimg,
            isbuilding = false,
            isdummy = false,
            isboss = false,
            isUFO = false,
            isengineer = true,
            ufo = UFO,

            deathsfx = love.math.random(1, #Adeathsfx)
            }
            table.insert(drawable, engineers)
            UFO.engineers = UFO.engineers +1
        end
        table.insert(drawable, UFO)
    end
end


local currentcrank = 1    -----------------------------------
crankstats = {
    { cranknum = 1,  crankreq = 0.01 , totalalien = 33, normal = 64, totalbuilding = 0, boss = 0, UFO = 0},
    { cranknum = 2,  crankreq = 0.44, totalalien = 30, normal = 100, totalbuilding = 1, boss = 0, UFO = 0},
    { cranknum = 3,  crankreq = 0.76 , totalalien = 27, normal = 136, totalbuilding = 1, boss = 0, UFO = 0},
    { cranknum = 4,  crankreq = 1.2 , totalalien = 24, normal = 172, totalbuilding = 2, boss = 0, UFO = 0},
    { cranknum = 5,  crankreq = 1.6 , totalalien = 21, normal = 208, totalbuilding = 3, boss = 1, UFO = 0},
    { cranknum = 6,  crankreq = 1.96, totalalien = 18, normal = 244, totalbuilding = 3, boss = 2, UFO = 0},
    { cranknum = 7,  crankreq = 2.35 , totalalien = 15, normal = 240, totalbuilding = 3, boss = 1, UFO = 1},
    { cranknum = 8,  crankreq = 2.75 , totalalien = 12, normal = 270, totalbuilding = 3, boss = 1, UFO = 2},
    { cranknum = 9,  crankreq = 3.12 , totalalien = 9, normal = 280, totalbuilding = 4, boss = 3, UFO = 3},
    { cranknum = 10, crankreq = 3.52, totalalien = 6, normal = 270, totalbuilding = 4, boss = 4, UFO = 3},
    { cranknum = 11, crankreq = 3.98 , totalalien = 3, normal = 290, totalbuilding = 5, boss = 5, UFO = 4},
    {cranknum = 12, crankreq = 0, totalalien = 0, normal = 500, totalbuilding = 9, boss = 0, UFO = 0}
}

local totalbuilding = crankstats[currentcrank].totalbuilding     ---- dont put too much

local buildings = {}

function MakeBuilding()
    for i = 1, totalbuilding do
        local attempts = 0
        local overlap = false
        local building

        repeat
            overlap = false
            attempts = attempts + 1
            building = {
                x = love.math.random(100, screenW - 100),
                w = 128,
                img = love.math.random(1, #buildings),
                y = love.math.random(256, screenH - 256),                     --- change this too btw
                isbuilding = true
            }

            local height = buildings[building.img]:getHeight()*2
            building.h = height

            for i, p in ipairs(drawable) do
                if p.isbuilding and AABBcollision(building, p) then
                    overlap = true
                end
            end
        until not overlap or attempts > 50

        if not overlap then
            table.insert(drawable, building)

        end
    end
end

local crank = {}

local graves = {}

function restart()
    inmenu = true

    shoot = false
    life = 2
    showstats = false
    gameover = false
    kills = 0
    crankshow = false
    currentcrank = 1
    ufokills = 0
    humanskilled = 0
    bosskills = 0 
    time = 0
    wintime = 0
    shotsmiss =0
    totalshot = 0
    
    crank.angle = -1
end


function love.load()
    font = love.graphics.newFont(100)
    ont = love.graphics.newFont(20)

    totalalien = crankstats[currentcrank] .totalalien    -----
    normal = crankstats[currentcrank].normal
    boss = crankstats[currentcrank].boss    ------ max 1500, least 200
    UFOnum = crankstats[currentcrank].UFO

    love.graphics.setDefaultFilter("nearest", "nearest")

    canvas = love.graphics.newCanvas(screenW, screenH)

    bgm = love.audio.newSource("Game Jam BGM.wav", "stream")
    bgm:setLooping(true)
    bgm:setVolume(0.4)
    bgm:play()

    alienflash = love.graphics.newImage("AlienFlash.png")

    restartalien = love.graphics.newImage("RestartDummy.png")
    spawnedrestart = false

    minibossimg = love.graphics.newImage("MiniBoss.png")
    minionimg = love.graphics.newImage("Minionflash.png")

    shootsfx = love.audio.newSource("SnipeShootSFX.wav", "static")
    crosshair.img = love.graphics.newImage("SimpleCrossHair.png")
    
    UFOimg = love.graphics.newImage("UFO.png")
    engineerimg = love.graphics.newImage("Enginner.png")

    heart = love.graphics.newImage("Heart.png")

    tilesimg = love.graphics.newImage("Grass Tileset.png")

    Winscreenimg = love.graphics.newImage("Winscreen.png")

    quads[1] = love.graphics.newQuad(0, 0, 16, 16, tilesimg)       -- grass
    quads[2] = love.graphics.newQuad(32, 0, 16, 16, tilesimg)      -- top dirt
    quads[3] = love.graphics.newQuad(16, 16, 16, 16, tilesimg)     -- left dirt
    quads[4] = love.graphics.newQuad(48, 16, 16, 16, tilesimg)     -- right dirt
    quads[5] = love.graphics.newQuad(32, 32, 16, 16, tilesimg)     -- bottom dirt
    quads[6] = love.graphics.newQuad(32, 16, 16, 16, tilesimg)     -- dirt

    for row = 1, rows, 1 do
        map[row] = {}
        for col = 1, cols do
            map[row][col] = 1
        end
    end

    makepatch(3, 4, 5, 6)
    makepatch(10, 10, 2, 3)
    makepatch(23, 23, 4, 3)
    makepatch(20, 5, 4, 4)
    makepatch(6, 23, 6, 8)

    peopleimg[1] = love.graphics.newImage("Red Guy.png")
    peopleimg[2] = love.graphics.newImage("Orange Guy.png")
    peopleimg[3] = love.graphics.newImage("Mcd Guy.png")
    peopleimg[4] = love.graphics.newImage("Drool Guy.png")
    peopleimg[5] = love.graphics.newImage("Blondie.png")

    buildings[1] = love.graphics.newImage("GreenHouse.png")
    buildings[2] = love.graphics.newImage("PinkHouse.png")
    buildings[3] = love.graphics.newImage("SmallBluehouse.png")
    buildings[4] = love.graphics.newImage("SmallRedHouse.png")

    Hdeathsfx[1] = love.audio.newSource("Asughh-H.wav", "static")
    Hdeathsfx[2] = love.audio.newSource("BroYouShotTheWrongPerson-H.wav", "static")
    Hdeathsfx[3] = love.audio.newSource("EnriqueYouNincompoop-H.wav", "static")
    Hdeathsfx[4] = love.audio.newSource("OhHellNahEnrique-H.wav", "static")

    Adeathsfx[1] = love.audio.newSource("Beep-A.wav", "static")
    Adeathsfx[2] = love.audio.newSource("BeepBeepBoop-A.wav", "static")
    Adeathsfx[3] = love.audio.newSource("Dametocacita-A.wav", "static")
    Adeathsfx[4] = love.audio.newSource("ImAnAlienBro.wav", "static")
    Adeathsfx[5] = love.audio.newSource("Whydidyoukillme-A.wav", "static")
    

    crank.imgcrankarrow = love.graphics.newImage("AlienCrankArrow.png")
    crank.x = screenW / 2
    crank.y = screenH / 2
    crank.scale = 5
    crank.ox = crank.imgcrankarrow:getWidth() / 2
    crank.oy = crank.imgcrankarrow:getHeight() / 2
    crank.imgcrankwheel = love.graphics.newImage("AlienCrank.png")
    crank.angle = -math.pi / 2
    crank.stopbuffer = 0.25

    graveimg = love.graphics.newImage("GraveStone.png")
    goo = love.graphics.newImage("Goo.png")

    logo = love.graphics.newImage("SnalienLogo.png")

    pressanywhereflash = 0.5
    pressanywhereshow = 0.5
    visible = false

    SpawnNormal()
    SpawnAlien()
    MakeBuilding()

    inmenu = true

    shoot = false
    life = 2
    showstats = false
    gameover = false

    time = 0
    kills = 0
    bosskills = 0
    ufokills = 0
    wintime =0

    humanskilled = 0

    crankshow = false  

    totalshot = 0
    shotsmiss = 0
    
    crank.angle = -1
end


function Crank()

    totalalien = crankstats[currentcrank].totalalien
    normal = crankstats[currentcrank].normal
    totalbuilding = crankstats[currentcrank].totalbuilding
    boss = crankstats[currentcrank].boss
    UFOnum = crankstats[currentcrank].UFO

    drawable = {}
    SpawnAlien()
    SpawnNormal()
    MakeBuilding()
    kills = 0
    crankshow = true
    crankwait = 0.25
    spawnedrestart = false
    bosskills = 0
    ufokills = 0
    if currentcrank == 11 then
        life = 3
    else
        life = 2
    end
    
    won = false
end

function love.update(dt)

    mx = (love.mouse.getX() - love.graphics.getWidth() / 2) / scale + screenW / 2
    my = (love.mouse.getY() - love.graphics.getHeight() / 2) / scale + screenH / 2
    
    crosshair.x = mx
    crosshair.y = my

    if inmenu then
         time = 0
    else
        time = time + dt
    end

    if won then
        inmenu = false
        love.mouse.setVisible(true)
        if wintime == 0 then
            wintime = time
        end
    end

    if currentcrank >= 12 then
        won = true
    end

    if not inmenu and not won then
        love.mouse.setVisible(false)
    else
        love.mouse.setVisible(true)
        graves = {}
        pressanywhereflash = pressanywhereflash - dt
        if pressanywhereflash <=0 then
            visible = true
            pressanywhereshow = pressanywhereshow - dt
            if pressanywhereshow < 0 then
                visible = false
                pressanywhereflash = 0.5
                pressanywhereshow = 0.5
            end
        end
    end

    if gameover then
        if not spawnedrestart then
            local angle = love.math.random() * 2 * math.pi
            local dummy = {img = restartalien,
                            x = screenW/2,
                            y = screenH/2,
                            w = 64,
                            h = 64,
                            movecd = love.math.random(1,1),
                            movespeed = 50,
                            movetime = love.math.random(1, 3),
                            ix = math.cos(angle),
                            iy = math.sin(angle),
                            ctrl = false,
                            flipx = 0,
                            flipy = 0,
                            isalien = false,
                            isbuilding = false,
                            isdummy = true
        }
            table.insert(drawable, dummy)
            spawnedrestart = true
        end
    end

    if crankshow then
        if crankwait > 0 then
            crankwait = crankwait - dt
        else
            for i, e in ipairs(crankstats) do
                if currentcrank == e.cranknum and crank.angle <= e.crankreq then
                    if currentcrank == 1 then
                        crank.angle = crank.angle + dt * 2    --0,5
                    else
                        crank.angle = crank.angle + dt * 0.5    --0,5
                    end
                end

                if currentcrank == e.cranknum and crank.angle >= e.crankreq then
                    crank.stopbuffer = crank.stopbuffer - dt
                    if crank.stopbuffer <= 0 then
                        crank.stopbuffer = 0.25
                        crankshow = false
                    end
                end
            end
        end
    end

    if kills >= 3  and bosskills >= boss and ufokills >= UFOnum then
        currentcrank = currentcrank + 1
        Crank()
    end

    for i, e in ipairs(drawable) do
        if e.isbuilding == false then
            if e.isalien then
                e.flashcd = e.flashcd - dt
                if e.flashcd <= 0 then
                    e.flash = true
                    if e.flashtime > 0 then
                        e.flashtime = e.flashtime - dt
                    else
                        e.flash = false
                        e.flashcd = love.math.random(3, 6)
                        e.flashtime = love.math.random(100, 250) / 1000
                    end
                end
            end

            e.movecd = e.movecd - dt
            if e.movecd <= 0 then
                e.movetime = e.movetime - dt
                if e.movetime > 0 then
                    if offscreen(e, 20) then
                        local centerx = screenW / 2
                        local centery = screenH / 2

                        local dx = love.math.random(10, screenW - 10)
                        local dy = love.math.random(10, screenH - 10)

                        e.x = dx
                        e.y = dy     -- bugged? yes i know but its kinda better LOL
                    else
                        e.x = e.x + e.ix * e.movespeed * dt
                        e.y = e.y + e.iy * e.movespeed * dt
                    end
                else
                    e.angle = love.math.random() * 2 * math.pi
                    e.movecd = love.math.random(2, 4)
                    e.movetime = love.math.random(1, 3)
                    e.ix = math.cos(e.angle)
                    e.iy = math.sin(e.angle)
                end
            end
        end
    end

    for i, p in ipairs(drawable) do

        if p.isboss and not p.isbuilding  then
            if p.infectnum <= 3 then
                p.infectcd = p.infectcd - dt
                if p.infectcd <=0 then
                    for a, e in ipairs(drawable) do
                        if p.infectnum <= 3 then
                            if p.x + p.w + 50 > e.x and
                                e.x + e.w > p.x - 50 and
                                p.y + p.h + 50> e.y and ------ range is 50x50
                                e.y + e.h > p.y - 50 and 
                                not e.isalien and not e.isbuilding and not e.isinfected then
                                    
                                e.isinfected = true
                                e.boss = p
                                p.infectnum = p.infectnum +1 
                                
                                p.infectcd = 5 -----------------------------------------
                                break
                            end
                        end
                    end
                end
            else
                p.infectcd = 3
            end
        end
    end

    for i, e in ipairs(drawable) do
        if not e.isbuilding then
            if not e.isalien and e.isinfected then
                if not (e.boss.x + e.boss.w + 150 > e.x and
                            e.x + e.w > e.boss.x - 150 and
                            e.boss.y + e.boss.h + 150> e.y and
                            e.y + e.h > e.boss.y - 150) then 
                            
                            local ex = e.boss.x - e.x
                            local ey = e.boss.y - e.y
                        
                            local angle = math.atan2(ey, ex)
                            e.movecd = 0.001
                            e.ix = math.cos(angle)
                            e.iy = math.sin(angle)                  

                            end
            end
        end
    end

    for i, p in ipairs(drawable) do
            if not p.isbuilding then
                if p.isengineer then
                    p.ufo.showlinecd = p.ufo.showlinecd - dt
                    if p.ufo.showlinecd <=0 then
                        p.ufo.showlinetime = p.ufo.showlinetime - dt
                        if p.ufo.showlinetime>0 then
                            p.ufo.showline = true
                        else
                            p.ufo.showline = false
                            p.ufo.showlinecd = 1.5
                            p.ufo.showlinetime = 0.5
                        end
                    end
                end
            end
    end

    table.sort(drawable, function(a, b)
        if a.isUFO then
            return false
        elseif  b.isUFO then
            return true
        else
            return (a.y + a.h) < (b.y + b.h)
        end
    end)
end


function makegravestone(obj, img, r)
    local grave = {
        r = r,
        img = img,
        x = obj.x,
        y = obj.y,
        scale = 2
    }
    table.insert(graves, grave)
end

function love.keypressed(key)
    if key == "tab" then
        if showstats then
            showstats = false
        else
            showstats = true
        end
    end
    
end

function love.mousepressed(x, y, button)
    if button == 1 then
        if not inmenu and not won then
            totalshot = totalshot +1
            shootsfx:stop()
            shootsfx:play()
            shoot = true

            local top = 0

            for i, e in ipairs(drawable) do
                if e.x + e.w > mx and
                    e.y + e.h > my and
                    my > e.y and
                    mx > e.x then
                    top = i
                end
            end

            if top ~= 0 then
                
                if drawable[top].isalien == true and not drawable[top].isboss and not drawable[top].isUFO and not drawable[top].isengineer then
                    makegravestone(drawable[top], goo, love.math.random(1,100))
                    kills = kills + 1
                    
                    local audio = Adeathsfx[drawable[top].deathsfx]
                    audio:setVolume(1.5)
                    audio:play()
                    table.remove(drawable, top)

                elseif drawable[top].isboss and not drawable[top].isUFO then
                    if drawable[top].infectnum <= 0 then
                        bosskills = bosskills +1

                        local audio = Adeathsfx[drawable[top].deathsfx]
                        audio:setVolume(1.5)
                        audio:play()
                        table.remove(drawable, top)
                    end
                elseif drawable[top] .isinfected then
                    drawable[top].boss.infectcd = drawable[top].boss.infectcd + 0.4
                    drawable[top].boss.infectnum = drawable[top].boss.infectnum - 1
                    local audio = Adeathsfx[drawable[top].deathsfx]
                    audio:setVolume(1.5)
                    audio:play()
                    table.remove(drawable, top)
                elseif drawable[top].isUFO then
                    if drawable[top].engineers <=0 then
                        local audio = Adeathsfx[drawable[top].deathsfx]
                        audio:setVolume(1.5)
                        audio:play()
                        ufokills = ufokills + 1
                        table.remove(drawable, top)
                    end

                elseif drawable[top].isengineer then

                    drawable[top].ufo.engineers = drawable[top].ufo.engineers - 1
                    local audio = Adeathsfx[drawable[top].deathsfx]
                    audio:setVolume(1.5)
                    audio:play()
                    table.remove(drawable, top)
                    
                elseif drawable[top].isdummy and not drawable[top].isbuilding then
                    gameover = false
                    inmenu = true
                    restart()
                elseif drawable[top].isbuilding == false then

                    local audio = Hdeathsfx[drawable[top].deathsfx]
                    audio:setVolume(1.5)
                    audio:play()

                    life = life - 1
                    humanskilled = humanskilled +1
                    makegravestone(drawable[top], graveimg)
                    table.remove(drawable, top)
                    if life <= 0 then
                        gameover = true
                    end
                elseif drawable[top].isbuilding then
                    shotsmiss = shotsmiss +1
                end
            else
                shotsmiss = shotsmiss +1
            end
        elseif won then

            gameover = false
            inmenu = true
            restart()
            won = false
            
        else
            inmenu = false
            Crank()
        end
    end
end

function love.draw()
    if gameover then
        for i = #drawable, 1, -1 do
            if not drawable[i].isdummy then
                table.remove(drawable, i)
            end
        end
    end

    love.graphics.setCanvas(canvas)
    love.graphics.clear()

    love.graphics.setBackgroundColor(0.1, 0.1, 0.1)

    love.graphics.setLineWidth(3)

    love.graphics.setColor(0.8, 0.8, 0.8)

    for row = 1, rows do
        for col = 1, cols do
            local tile = map[row][col]
            local x = (col - 1) * tiles
            local y = (row - 1) * tiles

            love.graphics.draw(tilesimg, quads[tile], x, y, 0, 3, 3)
        end
    end


    for i, p in ipairs(graves) do
            love.graphics.draw(p.img, p.x, p.y, p.r, p.scale, p.scale)
    end

    for i, p in ipairs(drawable) do
        if p.isbuilding == false and p.isdummy == false then
            local img = peopleimg[p.img]
            love.graphics.setColor(0.8, 0.8, 0.8)

            if p.isalien == true and not  p.isboss and not p.isUFO and not p.isengineer then
                if p.flash == true then
                    img = alienflash
                end
            elseif p.isalien and p.isboss then
                img = p.img
            elseif p.isinfected then
                img = minionimg
                love.graphics.setColor(0,1,0)
                love.graphics.line(p.x + p.w/2,p.y + p.h/2, p.boss.x + p.boss.w/2, p.boss.y +p.boss.h/2)
                love.graphics.setColor(1,1,1)
            elseif p.isUFO then
                img = p.img
            elseif p.isengineer  then
                img = p.img
                if p.ufo.showline then
                    love.graphics.setColor(1,1,1,0.3)
                    love.graphics.line(p.x + p.w/2, p.y + p.h/2, p.ufo.x + p.ufo.w/2, p.ufo.y + p.ufo.h /2)
                    love.graphics.setColor(1,1,1,1)
                end
            end
            
            love.graphics.draw(img, p.x, p.y, 0, 2, 2)
        elseif p.isbuilding then
            local img = buildings[p.img]
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(img, p.x, p.y, 0, 2, 2)
        end

        if p.isdummy and not p.isbuilding then
            love.graphics.draw(p.img, p.x, p.y, 0, 2,2)
        end
    end


    love.graphics.setColor(1, 1, 1)


    love.graphics.setColor(1, 1, 1)
    if not inmenu and not won  then
        love.graphics.draw(crosshair.img, mx, my, 0, 4, 4, crosshair.img:getWidth() / 2, crosshair.img:getHeight() / 2)
    end



        if not inmenu and not won   then
            love.graphics.setFont(ont)

            local aliens = 0

            for i, p in ipairs(drawable) do
                if p.isalien == true then
                    aliens = aliens + 1
                end
            end
        
            love.graphics.setColor(1,1,1,0.7)
            love.graphics.print(kills .. "/" .. 3, 100, 7, 0, 2, 2)
            love.graphics.draw(alienflash, 170,10,0,2,2 )

            if boss > 0 then
                love.graphics.print(bosskills .. "/" ..  boss, 220, 7,0, 2,2)
                love.graphics.draw(minibossimg, 290, 7, 0, 2,2 )
            end

            if UFOnum >0 then
                love.graphics.print(ufokills .. "/" .. UFOnum, 340, 7, 0, 2,2)
                love.graphics.draw(UFOimg, 420, 10, 0, 1,1)
            end

            love.graphics.print(life, 1175, 7, 0, 2,2)
            love.graphics.draw(heart, 1200, 7,0, 4,4 )
            
            local min = math.floor(time/60)
            local sec = math.floor(time%60 + 0.5)

            love.graphics.printf(min .. ":" .. sec , 0 + 30, 7, screenW/2.5, "center", 0, 2.5,2.5)

            love.graphics.print("Level : " .. currentcrank, 100, 50, 0, 2,2)

            love.graphics.setFont(font)
            love.graphics.setColor(1,1,1)
        end
    

    if crankshow then
        love.graphics.draw(crank.imgcrankwheel, crank.x, crank.y, 0, crank.scale, crank.scale, crank.ox, crank.oy)
        love.graphics.draw(crank.imgcrankarrow, crank.x, crank.y, crank.angle, crank.scale, crank.scale, crank.ox,
            crank.oy)
    end

    if inmenu or won then
        love.graphics.setFont(ont)
        if inmenu then
            love.graphics.draw(logo, screenW / 2, screenH / 2, 0, 5, 5, logo:getWidth() / 2, logo:getHeight() / 2)
        end
        
        if visible and inmenu then
            love.graphics.printf("Click Anywhere To Start", 0, screenH / 2 + 100,screenW, "center")
        elseif visible and won then
            love.graphics.printf("Click Anywhere To Continue",0, screenH - 50 ,screenW, "center")
        end
    end

    love.graphics.setFont(ont)

    if won then
        love.graphics.draw(Winscreenimg, 0, 0, 0 , 2,2) ---screenW *8/10, screenH*8/10

        love.graphics.setColor(0,0,0)
        local min = math.floor(wintime/60)
        local sec = math.floor(wintime%60 + 0.5)
-----
        love.graphics.print(min .. ":" .. sec ,950,  300, 0 ,2,2 )
        love.graphics.print(humanskilled, 950, 340, 0,2,2)
        love.graphics.print(life, 950, 380, 0,2,2)
        if totalshot >0 then
            love.graphics.print(math.floor(100 - (shotsmiss/totalshot) * 100) .. "%" , 950, 460, 0,2,2)
        end
        ----------------press anywhere to continue flash 
    end
    love.graphics.setColor(0,0,0,1)

    if not gameover then
        if currentcrank == 1 and not inmenu  then
            love.graphics.printf("Click to Shoot\nKill the fake humans." ,0, screenH/1 - 70 ,screenW/1, "center",0,1,1 )
        elseif currentcrank == 5 then
            love.graphics.printf("Kill The Minions First." ,0, screenH/1 -70 ,screenW/1, "center",0,1,1 )
        elseif currentcrank == 7 then
            love.graphics.printf("Wait For Them To Stop." ,0, screenH/1 -70 ,screenW/1, "center",0,1,1 )
        end
    else
        love.graphics.printf("Shoot Me To Restart" ,0, screenH/1 -70 ,screenW/1, "center",0,1,1 )
    end

    love.graphics.setColor(1,1,1)

    love.graphics.setCanvas()

    scale = math.min(love.graphics.getHeight() / screenH, love.graphics.getWidth() / screenW)

    love.graphics.draw(canvas, love.graphics.getWidth() / 2, love.graphics.getHeight() / 2, 0, scale, scale, screenW / 2,
        screenH / 2)
end

----- 1. 0.01
---2. 0.44
---3. 0.76
---4. 1.2
---5. 1.6
---6. 1.96
---7. 2.35
---8. 2.75
---9. 3.12
---10. -2.76
---11. - 2.3
