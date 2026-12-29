-- Lines for the Master (Maxwell) and Charlie. Pure data: add lines freely.
-- Drawn by scripts/widgets/surajs_master.lua, sent from modmain.lua.
-- The bubble is plain text, so no asterisks for emphasis.

local Dialogue = {}

Dialogue.SPEAKERS = {
    MAXWELL = "maxwell",   -- Smug game master, taunting but fair
    CHARLIE = "charlie",   -- Cryptic, dangerous, whispers
}

-- Pools of lines per category. The first word is who's speaking.
Dialogue.LINES = {
    -- Player joined / world load
    intro = {
        {speaker = "maxwell", text = "Ah. Another guest. Try not to die too quickly."},
        {speaker = "maxwell", text = "Welcome to the game. The rules? You'll learn them. The hard way."},
        {speaker = "maxwell", text = "Oh good, fresh meat. I was getting bored."},
        {speaker = "charlie", text = "...we've been waiting..."},
        {speaker = "maxwell", text = "You again? I had just got the bloodstains out."},
        {speaker = "maxwell", text = "Roll for initiative. Oh, you didn't bring dice. Pity."},
        {speaker = "maxwell", text = "House rules: I make them, you suffer them."},
        {speaker = "charlie", text = "...mind the dark. It minds you..."},
    },

    -- Boss event warning (mini-tier, dusk before)
    boss_warning_mini = {
        {speaker = "maxwell", text = "Something stirs in the woods tonight. Sleep lightly."},
        {speaker = "maxwell", text = "I'd sharpen a spear if I were you. Tomorrow's guests are... rough."},
        {speaker = "maxwell", text = "Dawn brings teeth and bark. Be ready, or be lunch."},
        {speaker = "maxwell", text = "I've invited a guest. I neglected to mention you're the entertainment."},
        {speaker = "maxwell", text = "Sixty seconds. I'd stretch first."},
    },

    -- Boss event warning (big bad, dusk before)
    boss_warning_bigbad = {
        {speaker = "maxwell", text = "Hmm. The dice rolled poorly for you tonight. Very poorly."},
        {speaker = "maxwell", text = "Some things are better left sleeping. Yet here we are."},
        {speaker = "charlie", text = "...you should run... but where would you go..."},
        {speaker = "maxwell", text = "I'd offer a wager, but the house always wins this one."},
        {speaker = "maxwell", text = "Oh, this one. I'd forgotten this one. You won't."},
        {speaker = "maxwell", text = "One minute. Do write something nice for your gravestone."},
    },

    -- Boss arrived (morning of)
    boss_arrived = {
        {speaker = "maxwell", text = "Ah. Right on schedule. Try to make it interesting."},
        {speaker = "maxwell", text = "The curtain rises. Don't disappoint your audience."},
        {speaker = "maxwell", text = "Smile. It can smell fear, but it finds confidence confusing."},
        {speaker = "maxwell", text = "I do love an entrance."},
    },

    -- Boss defeated
    boss_defeated = {
        {speaker = "maxwell", text = "Lucky. Take your spoils before I change my mind."},
        {speaker = "maxwell", text = "Hm. Better than I expected. I almost feel cheated."},
        {speaker = "charlie", text = "...one less in my garden..."},
        {speaker = "maxwell", text = "I had money on the other fellow."},
        {speaker = "maxwell", text = "Fine. FINE. Take the loot. I'll be adjusting the odds."},
    },

    -- Player died
    player_died = {
        {speaker = "maxwell", text = "And so another piece leaves the board."},
        {speaker = "maxwell", text = "Tsk. Were you even trying?"},
        {speaker = "charlie", text = "...rest now..."},
        {speaker = "maxwell", text = "Was that your plan, or merely what happened?"},
        {speaker = "maxwell", text = "I'd call it tragic, but I was laughing."},
        {speaker = "maxwell", text = "The good news: you've stopped being hungry."},
    },

    -- Treasure hunt fired
    treasure_hint = {
        {speaker = "maxwell", text = "I've left a little something out there. Find it before nightfall, hm?"},
        {speaker = "maxwell", text = "A gift. Don't say I never did anything for you."},
        {speaker = "maxwell", text = "X marks the spot. I've eaten the map, though."},
        {speaker = "maxwell", text = "Treasure! Guarded by nothing but distance and my poor intentions."},
    },

    -- Day milestone (every 10 days)
    day_milestone = {
        {speaker = "maxwell", text = "Still alive? Impressive. Or perhaps just stubborn."},
        {speaker = "maxwell", text = "Ten more sunrises. The forest is starting to remember your face."},
        {speaker = "maxwell", text = "Ten more days. At this rate I shall have to learn your name."},
        {speaker = "maxwell", text = "I've raised the difficulty in your honour. You're welcome."},
    },

    -- Generic / fallback
    generic = {
        {speaker = "maxwell", text = "Carry on, then. The shadows are watching."},
        {speaker = "charlie", text = "..."},
        {speaker = "maxwell", text = "Don't mind me. Just rearranging the things that will hurt you."},
    },
}

-- Pick a random line for a category. Falls back to "generic" if the
-- requested category is empty or missing.
function Dialogue.Pick(category)
    local pool = Dialogue.LINES[category]
    if not pool or #pool == 0 then
        pool = Dialogue.LINES.generic
    end
    return pool[math.random(#pool)]
end

return Dialogue
