local colors = {
    {235, 82, 92}, {72, 196, 124}, {79, 156, 255}, {247, 214, 81},
    {181, 114, 241}, {255, 153, 71}, {75, 214, 214}, {231, 234, 241}
}
local slots, attempts = 5, 10
local secret, guess, history = {}, {}, {}
local held = {}

local function reset()
    guess, history = {}, {}
    for i = 1, slots do
        secret[i] = math.random(#colors)
    end
end

local function score(secret, guess)
    local exact = 0
    local secret_counts, guess_counts = {}, {}

    for i = 1, slots do
        local wanted, chosen = secret[i], guess[i]
        if wanted == chosen then
            exact = exact + 1
        end
        secret_counts[wanted] = (secret_counts[wanted] or 0) + 1
        guess_counts[chosen] = (guess_counts[chosen] or 0) + 1
    end

    local matches = 0
    for color, count in pairs(secret_counts) do
        matches = matches + math.min(count, guess_counts[color] or 0)
    end

    return exact, matches - exact
end

local function status()
    local last = history[#history]
    if last and last.exact == slots then return "Code cracked!" end
    if #history == attempts then return "Out of attempts." end
end

local function pressed(name)
    local down = key(name)
    local first = down and not held[name]
    held[name] = down
    return first
end

local function add_color(color)
    if #guess < slots then
        guess[#guess + 1] = color
    end
end

function update()
    local restart = pressed("R")
    local erase = pressed("Backspace")
    local submit = pressed("Return")
    local playing = not status()
    local can_type = playing and not restart

    if pressed("1") and can_type then add_color(1) end
    if pressed("2") and can_type then add_color(2) end
    if pressed("3") and can_type then add_color(3) end
    if pressed("4") and can_type then add_color(4) end
    if pressed("5") and can_type then add_color(5) end
    if pressed("6") and can_type then add_color(6) end
    if pressed("7") and can_type then add_color(7) end
    if pressed("8") and can_type then add_color(8) end

    if restart then
        reset()
    elseif playing then
        if erase then
            guess[#guess] = nil
        elseif submit and #guess == slots then
            local exact, misplaced = score(secret, guess)
            history[#history + 1] = {guess = guess, exact = exact, misplaced = misplaced}
            guess = {}
        end
    end
end

local function draw_row(guess, y)
    for i = 1, slots do
        local color = colors[guess[i]] or {43, 48, 61}
        rect(32 + (i - 1) * 36, y, 26, 22, table.unpack(color))
    end
end

function draw()
    local result = status()
    text(32, 22, "MASTERMIND")
    text(32, 44, "Guess the five-color code. Colors can repeat.")
    text(220, 68, "Exact   Misplaced")
    for row = 1, attempts do
        local y = 86 + (row - 1) * 29
        local entry = history[row]
        if entry then
            draw_row(entry.guess, y)
            text(236, y + 7, tostring(entry.exact))
            text(300, y + 7, tostring(entry.misplaced))
        elseif row == #history + 1 and not result then
            draw_row(guess, y)
            text(220, y + 7, "< Your guess")
        else
            draw_row({}, y)
        end
    end

    if result then
        draw_row(secret, 387)
        text(220, 394, result .. "  R: New game")
    end

    for i, color in ipairs(colors) do
        local x = 32 + (i - 1) * 36
        rect(x, 423, 26, 14, table.unpack(color))
        text(x + 9, 442, tostring(i))
    end
    text(344, 426, "Enter: Check  Backspace: Undo")
    text(344, 444, "R: New game")
end

reset()
