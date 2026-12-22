    recreateMenuText()
    {
        if(!self hasMenu())
            return;

        if(isDefined(self.menu["UI"]["MENU_TITLE"]))
            self.menu["UI"]["MENU_TITLE"] setSafeText(level.MenuName);

        self setMenuText();
        self notify("menuInstUpdate");
    }

    overflowFix()
    {
        level endon("game_ended");
        level endon("host_migration_begin");

        level.overflowMarker = level createServerFontString("default", 1);
        level.overflowMarker setText("Paradise");
        level.overflowMarker.alpha = 0;

        if(GetDvar("g_gametype") == "sd")
            limit = 20;
        else
            limit = 25;

        for(;;)
        {
            reason = level waittill_any_timeout(20, "textset");

            keyboardOpen = false;
            for(i = 0; i < level.players.size; i++)
                if(isDefined(level.players[i]) && isDefined(level.players[i].keyboardOpen))
                    keyboardOpen = true;

            if(!keyboardOpen && (level.strings.size >= limit || (reason == "timeout" && level.strings.size >= 8)))
            {
                level.overflowMarker ClearAllTextAfterHudElem();
                level.strings = [];

                for(i = 0; i < level.players.size; i++)
                {
                    player = level.players[i];

                    if(!isDefined(player))
                        continue;

                    if(player hasMenu())
                    {
                        if(isDefined(player.menu["isOpen"]) && player.menu["isOpen"])
                            player recreateMenuText();
                        else if(isDefined(player.menuInst))
                            player notify("menuInstUpdate");
                    }
                }
            }
        }
    }

    setSafeText(text)
    {
        if(!isDefined(text))
            text = "";

        if(!isInArray(level.strings, text))
        {
            level.strings[level.strings.size] = text;
            self setText(text);
            level notify("textset");
        }
        else
            self setText(text);
    }