--         const img = document.querySelector('#ss');
trace.log("INIT")

local virtualX = 0
local virtualY = 0

local img = gurt.select("img")
trace.log(img:getAttribute("src"))

--         img.addEventListener('load', () => {
--             console.log('Image loaded');
--         }); 

-- img:on("load", function()
--     trace.log("LOAD")
--     setTimeout(function()
--         trace.log("TIMEOUT")
--         img:setAttribute("src", "https://gurt.starnumber.lol/screenshot?_=" .. Time.now())
--     end, 15)
-- end)

setInterval(function()
    trace.log("INTERVAL")
    img:setAttribute("src", "https://gurt.starnumber.lol/screenshot?_=" .. Time.now())
end, 200)

--         const keys = ['w', 'a', 's', 'd', 'space'];
img:on("click", function(event)
    trace.log("CLICK")
    local body = {
        event = "click",
        x = event.x,
        y = event.y,
        type = "input"
    }
    local bodyString = JSON.stringify(body)
    trace.log(bodyString)
    fetch("https://gurt.starnumber.lol/input?type=input&event=click", {
        method = "POST",
        body = bodyString
    })
end)

--         -- img.addEventListener('click', (e) => {
--         --     const body = { event: 'click', x: e.clientX, y: e.clientY, type: 'input' };
--         --     fetch('http:--localhost:3000/input', {
--         --         method: 'POST',
--         --         headers: {
--         --             'Content-Type': 'application/json'
--         --         },
--         --         body: JSON.stringify(body)
--         --     });
--         -- });

gurt.body:on('keydown', function(event)

    if event.key == 'C' then
        -- send rightdown
        local body = {
            event = "rightdown",
            type = "input"
        }
        local bodyString = JSON.stringify(body)
        trace.log(bodyString)
        fetch("https://gurt.starnumber.lol/input?type=input&event=rightdown", {
            method = "POST",
            body = bodyString
        })
    else
        local body = {
            event = "keydown",
            key = event.key,
            type = "input"
        }
        trace.log("KEYDOWN")
        local bodyString = JSON.stringify(body)
        trace.log(bodyString)
        fetch("https://gurt.starnumber.lol/input?type=input&event=keydown&key=" .. event.key, {
            method = "POST",
            body = bodyString
        })
    end

end)

gurt.body:on('keyup', function(event)
    if event.key == 'C' then
        -- send rightdown
        local body = {
            event = "rightup",
            type = "input"
        }
        local bodyString = JSON.stringify(body)
        trace.log(bodyString)
        fetch("https://gurt.starnumber.lol/input?type=input&event=rightup", {
            method = "POST",
            body = bodyString
        })
    else
        local body = {
            event = "keyup",
            key = event.key,
            type = "input"
        }
        local bodyString = JSON.stringify(body)
        trace.log(bodyString)
        fetch("https://gurt.starnumber.lol/input?type=input&event=keyup&key=" .. event.key, {
            method = "POST",
            body = bodyString
        })
    end

end)
local lastX = 0
local lastY = 0
local timer = Time.timer()

img:on('mousemove', function(event)
    trace.log(Time.now())
    local x = event.x - img.position.x
    local y = event.y - img.position.y
    if lastX ~= x or lastY ~= y then
        if timer:elapsed() > .150 then
            trace.log('Mouse at: ' .. x .. ', ' .. y)
            fetch("https://gurt.starnumber.lol/input?type=input&event=mousemove&x=" .. x .. "&y=" .. y, {
                method = "POST"
            })
            lastX = x
            lastY = y
            timer:reset()
            trace.log("RESET STUFF")
        else
            trace.log('Time passed: ' .. (timer:elapsed()))
        end
    else
        trace.log('Mouse at: ' .. x .. ', ' .. y)
        trace.log('Last pos: ' .. lastX .. ', ' .. lastY)
    end

    -- lastmouseMove = now
    -- Event properties: x, y, deltaX, deltaY
end)

img:on('mousedown', function(event)
    local body = {
        event = "mousedown",
        type = "input"
    }
    local bodyString = JSON.stringify(body)
    trace.log(bodyString)
    fetch("https://gurt.starnumber.lol/input?type=input&event=mousedown", {
        method = "POST",
        body = bodyString
    })
    -- Event properties: x, y, deltaX, deltaY
end)

img:on('mouseup', function(event)
    trace.log('Mouse up at: ' .. event.x .. ', ' .. event.y)
    local body = {
        event = "mouseup",
        type = "input"
    }
    local bodyString = JSON.stringify(body)
    trace.log(bodyString)
    fetch("https://gurt.starnumber.lol/input?type=input&event=mouseup", {
        method = "POST",
        body = bodyString
    })
end)

--     const classicraft = document.querySelector('#classicraft')
--     classicraft.addEventListener('click', () => {
--         setTimeout(() => {
--             const body = { event: 'keyup', key: 'c', type: 'input' };
--             fetch('http:--localhost:3000/navigate', {
--                 method: 'POST',
--                 headers: {
--                     'Content-Type': 'application/json'
--                 },
--                 body: JSON.stringify({ url: 'https:--classic.minecraft.net/' })
--             });
--         }, 100)
--     });

local classic_minecraft = gurt.select("#classicraft")
classic_minecraft:on("click", function()
    setTimeout(function()
        local body = {
            event = "keyup",
            key = "c",
            type = "input"
        }
        local bodyString = JSON.stringify(body)
        trace.log(bodyString)
        fetch("https://gurt.starnumber.lol/navigate?to=" .. urlEncode("https://classic.minecraft.net/"), {
            method = "POST",
            body = bodyString
        })
    end, 100)
end)

local geofs = gurt.select("#geofs")
geofs:on("click", function()
    setTimeout(function()
        local body = {
            event = "keyup",
            key = "c",
            type = "input"
        }
        local bodyString = JSON.stringify(body)
        trace.log(bodyString)
        fetch("https://gurt.starnumber.lol/navigate?to=" .. urlEncode("https://www.geo-fs.com/"), {
            method = "POST",
            body = bodyString
        })
    end, 100)
end)

local doom = gurt.select("#doom")
doom:on("click", function()
    setTimeout(function()
        local body = {
            event = "keyup",
            key = "c",
            type = "input"
        }
        local bodyString = JSON.stringify(body)
        trace.log(bodyString)
        fetch("https://gurt.starnumber.lol/navigate?to=" .. urlEncode("https://diekmann.github.io/wasm-fizzbuzz/doom/"),
            {
                method = "POST",
                body = bodyString
            })
    end, 100)
end)

local sortthecourt = gurt.select("#sortthecourt")
sortthecourt:on("click", function()
    setTimeout(function()
        local body = {
            event = "keyup",
            key = "c",
            type = "input"
        }
        local bodyString = JSON.stringify(body)
        trace.log(bodyString)
        fetch("https://gurt.starnumber.lol/navigate?to=" .. urlEncode("https://graebor.itch.io/sort-the-court"), {
            method = "POST",
            body = bodyString
        })
    end, 100)
end)
--     const stickman_hook = document.querySelector('#stickman_hook')
--     stickman_hook.addEventListener('click', () => {
--         setTimeout(() => {
--             const body = { event: 'keyup', key: 'c', type: 'input' };
--             fetch('http:--localhost:3000/navigate', {
--                 method: 'POST',
--                 headers: {
--                     'Content-Type': 'application/json'
--                 },
--                 body: JSON.stringify({ url: 'https:--poki.com/it/g/stickman-hook' })
--             });
--         }, 100)
--     });

--     const geofs = document.querySelector('#geofs')
--     geofs.addEventListener('click', () => {
--         setTimeout(() => {
--             const body = { event: 'keyup', key: 'c', type: 'input' };
--             fetch('http:--localhost:3000/navigate', {
--                 method: 'POST',
--                 headers: {
--                     'Content-Type': 'application/json'
--                 },
--                 body: JSON.stringify({ url: 'https:--geo-fs.com/' })
--             });
--         }, 100)
--     });

--     const sortTheCourt = document.querySelector('#sortthecourt')
--     sortTheCourt.addEventListener('click', () => {
--         setTimeout(() => {
--             const body = { event: 'keyup', key: 'c', type: 'input' };
--             fetch('http:--localhost:3000/navigate', {
--                 method: 'POST',
--                 headers: {
--                     'Content-Type': 'application/json'
--                 },
--                 body: JSON.stringify({ url: 'https:--poki.com/en/g/sort-the-court' })
--             });
--         }, 100)
--     });
