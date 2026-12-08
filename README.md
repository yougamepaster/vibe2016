# vibe2016: a script made to make it feel like you're playing roblox in 2k16 again :)

the script basically makes it's entire own overlay, which helps to make it more modular

the script is based off [scotdotwtf's 2016 remastered script](https://github.com/scotdotwtf/lua-projects/tree/main/project%202016%3A%20Remastered)

also it has quite a bunch of issues, if you encounter any please tell me

# known issues:
* send friend request is available in playerlist even if you select yourself
* backpack and hotbar becoming unusable in some games
* topbarapp doesn't gets hidden in some of the games, possibly executor-dependent issue?

# configuration

paste this into the top of your executor's editor
```lua
--// config settings
getgenv().config = {
    old_console  = true,
    old_plist    = true,
    old_graphics = true,
    legacy_chat  = true,
    dev          = true,
}
getgenv().theme = "Classic 2016" -- Options: "Classic 2016", "Midnight", "Synapse X", "Cyberpunk"
getgenv().mods = { fps_counter = false, built_in_silentre = false, c00l_mode = false }
```

# loadstring:
```lua
loadstring(game:HttpGet('https://raw.githubusercontent.com/yougamepaster/vibe2016/refs/heads/main/vibe2016.lua'))()
```
