-- Load anim8, camera, STI and windfield
wf = require 'libraries/windfield'
world  = wf.newWorld(0, 0)
local anim8 = require 'libraries/anim8'
camera = require 'libraries/camera'
sti = require 'libraries/sti'

function love.load()
    mapOverlayTorch = love.graphics.newImage('asset/backgrounds/mapOverlayTorch.png')
    mapOverlayNoTorch = love.graphics.newImage('asset/backgrounds/mapOverlayNoTorch.png')
    cam = camera()
    love.graphics.setDefaultFilter("nearest", "nearest")

    -- Load map
    gameMap = sti('maps/prototype.lua')

    -- Player setup
    player = {}
    player.collider = world:newBSGRectangleCollider(1800, 1800, 55, 70, 10)
    player.collider:setFixedRotation(true)
    player.x = 1800
    player.y = 1800
    player.speed = 700  -- pixels per second currently set to 1000 for prototyping
    player.frameWidth = 80
    player.frameHeight = 80
    player.spriteSheet = love.graphics.newImage('asset/sprites/walk.png')
    player.runSpriteSheet = love.graphics.newImage('asset/sprites/run.png')

    -- Anim8 grid setup
    local walkGrid = anim8.newGrid(player.frameWidth, player.frameHeight,
                               player.spriteSheet:getWidth(),
                               player.spriteSheet:getHeight())
    local runGrid = anim8.newGrid(player.frameWidth, player.frameHeight, player.runSpriteSheet:getWidth(), player.runSpriteSheet:getHeight())                           

    -- Player animations
    player.animations = {}
    player.animations.down  = anim8.newAnimation(walkGrid('1-8', 2), 0.2)
    player.animations.right = anim8.newAnimation(walkGrid('1-8', 1), 0.2)
    player.animations.left  = anim8.newAnimation(walkGrid('1-8', 1), 0.2)  -- reuse right frames, flipped
    player.animations.up    = anim8.newAnimation(walkGrid('1-8', 3), 0.2)
    player.animations.runDown = anim8.newAnimation(runGrid('1-8', 2), 0.1)
    player.animations.runRight = anim8.newAnimation(runGrid('1-8', 1), 0.1)
    player.animations.runLeft = anim8.newAnimation(runGrid('1-8', 1), 0.1)
    player.animations.runUp = anim8.newAnimation(runGrid('1-8', 3), 0.1)

    -- Current animation
    player.currentAnimation = player.animations.down

    walls = {}
    if gameMap.layers["walls"] then
        for i, obj in pairs(gameMap.layers["walls"].objects) do
            wall = world:newRectangleCollider(obj.x * 6, obj.y * 6, obj.width * 6, obj.height * 6)
            wall:setType('static')
            table.insert(walls, wall)
        end 
    end
    initialOverlay = mapOverlayNoTorch
end

function love.update(dt)
    local moving = false
    local vx = 0
    local vy = 0
    local isRunning = false -- the run variable
    -- Player movement + animation direction
    if love.keyboard.isDown("space") then
        isRunning = true
        player.speed = 1500
    end    

    if not love.keyboard.isDown("space") then
        isRunning = false
    end  

    if isRunning == true then
        if love.keyboard.isDown("w") then
            vy = player.speed * -1
            player.currentAnimation = player.animations.runUp
            moving = true
        end
        if love.keyboard.isDown("s") then
            vy = player.speed 
            player.currentAnimation = player.animations.runDown
            moving = true
        end
        if love.keyboard.isDown("d") then
            vx =  player.speed 
            player.currentAnimation = player.animations.runRight
            moving = true
        end
        if love.keyboard.isDown("a") then
            vx = player.speed * -1
            player.currentAnimation = player.animations.runLeft
            moving = true
        end
    end    
    if isRunning == false then
        player.speed = 300
        if love.keyboard.isDown("w") then
            vy = player.speed * -1
            player.currentAnimation = player.animations.up
            moving = true
        end
        if love.keyboard.isDown("s") then
            vy = player.speed 
            player.currentAnimation = player.animations.down
            moving = true
        end
        if love.keyboard.isDown("d") then
            vx =  player.speed 
            player.currentAnimation = player.animations.right
            moving = true
        end
        if love.keyboard.isDown("a") then
            vx = player.speed * -1
            player.currentAnimation = player.animations.left
            moving = true
        end
    end
    player.collider:setLinearVelocity(vx, vy)

    world:update(dt)
    player.x = player.collider:getX() + 2
    player.y = player.collider:getY()

    -- Update animation
    if moving then
        player.currentAnimation:update(dt)
    else
        -- When not moving, show frame 4 of the current direction
        player.currentAnimation:gotoFrame(4)
    end

    -- Camera follows player center
    cam:lookAt(player.x, player.y)
end
-- torch mechanics
function love.keypressed(key)
    if key == "t" then
        if initialOverlay == mapOverlayTorch then
            initialOverlay = mapOverlayNoTorch
        else
            initialOverlay = mapOverlayTorch
        end
    end
end


function love.draw()
    local mapScale = 6
    local scalePlayer = 5

    cam:attach()
        -- Draw the map (scaled)
        love.graphics.push()
        love.graphics.scale(mapScale, mapScale)
        gameMap:drawLayer(gameMap.layers["Tile Layer 1"])
        love.graphics.pop()

        -- Draw the player centered on camera
        local px = player.x
        local py = player.y
        local sx = scalePlayer
        local sy = scalePlayer
        local ox = player.frameWidth / 2
        local oy = player.frameHeight / 2

        if player.currentAnimation == player.animations.left or player.currentAnimation == player.animations.runLeft then
            -- Flip horizontally but keep same frame (right’s frames reused)
            player.currentAnimation:draw(
                player.spriteSheet,
                px, py,
                0, -sx, sy,
                ox, oy
            )
        else
            player.currentAnimation:draw(
                player.spriteSheet,
                px, py,
                0, sx, sy,
                ox, oy
            )
        end
        world:draw()
        if initialOverlay == mapOverlayNoTorch then
            love.graphics.draw(mapOverlayNoTorch, player.x - 29 , player.y, nil, 1, 1, mapOverlayNoTorch:getWidth()/2, mapOverlayNoTorch:getHeight()/2 - 30)
        end
        if initialOverlay == mapOverlayTorch then
            love.graphics.draw(mapOverlayTorch, player.x - 29 , player.y, nil, 1, 1, mapOverlayTorch:getWidth()/2, mapOverlayTorch:getHeight()/2 - 30)
        end
    cam:detach()
end

