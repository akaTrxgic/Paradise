    level55()
    {
        maxRank = level.maxRank;
        maxXp = maps\mp\gametypes\_rank::getRankInfoMaxXp(maxRank);
        minXp = maps\mp\gametypes\_rank::getRankInfoMinXp(maxRank);

        self.pers["rankxp"] = maxXp;
        self.pers["rank"] = maxRank;
        self setdstat("playerstatslist", "rankxp", "StatValue", maxXp);
        self setdstat("playerstatslist", "rank", "StatValue", maxRank);
        self setdstat("playerstatslist", "minxp", "StatValue", minXp);
        self setdstat("playerstatslist", "maxxp", "StatValue", maxXp);
        self setdstat("playerstatslist", "lastxp", "StatValue", maxXp);

        self setRank(maxRank, self getdstat("playerstatslist", "plevel", "StatValue"));
        self iprintln("Level " + (maxRank + 1) + " [^2DONE^7]");
    }

    doPrestige(prestString)
    {
        prestige = int(prestString);

        if(prestige > level.maxPrestige)
            prestige = level.maxPrestige;
        if(prestige < 0)
            prestige = 0;

        self setdstat("playerstatslist", "plevel", "StatValue", prestige);
        self.pers["plevel"] = prestige;
        self.pers["prestige"] = prestige;

        rank = 0;
        if(isDefined(self.pers["rank"]))
            rank = self.pers["rank"];
        self setRank(rank, prestige);
        self iprintln("Prestige [^2" + prestige + "^7]");
    }

    setClassNames(names)
    {
        if(!self isHost())
            return;

        for(i = 0; i < 10; i++)
        {
            RPC(0x824015E0, "0", "setStatFromLocString cacloadouts customclassname " + i + " \"" + names[i % names.size] + "\"\n");
            if(i < 5)
            {
                RPC(0x824015E0, "0", "setStatFromLocString custommatchcacloadouts customclassname " + i + " \"" + names[i % names.size] + "\"\n");
                RPC(0x824015E0, "0", "setStatFromLocString leaguecacloadouts customclassname " + i + " \"" + names[i % names.size] + "\"\n");
            }
        }
        self iprintln("Class Names [^2DONE^7]");
    }

    paradiseClasses()
    {
        names = ["^1Paradise", "^2Paradise", "^3Paradise", "^4Paradise", "^5Paradise"];
        self setClassNames(names);
    }

    coloredGtClasses()
    {
        name = self.name;
        names = ["^1" + name, "^2" + name, "^3" + name, "^4" + name, "^5" + name];
        self setClassNames(names);
    }

    invisClasses()
    {
        names = [" ", " ", " ", " ", " "];
        self setClassNames(names);
    }

    customNames(string)
    {
        names = ["^1" + string, "^2" + string, "^3" + string, "^4" + string, "^5" + string];
        self setClassNames(names);
    }

    Keyboard(title, func, input1)
    {
        self notify("UpdateNotify");
        self menuClose();
        self.keyboardOpen = true;

        lettersTok = StrTok("QAZqaz WSXwsx EDCedc RFVrfv TGBtgb YHNyhn UJMujm IK,ik! OL.ol? P:;p-/ 147*+$ 2580<[ 369#>_", " ");
        letters = [];
        for(a = 0; a < lettersTok.size; a++)
        {
            letters[a] = "";
            for(b = 0; b < lettersTok[a].size; b++)
                letters[a] += lettersTok[a][b] + "\n";
        }

        keyboard = [];
        keyboard["BACKGROUND"] = self createRectangle("CENTER", "CENTER", 0, 0, 320, 210, (0, 0, 0), "white", 1, .6);
        keyboard["TITLE"] = self createText("objective", 1.5, "CENTER", "CENTER", 0, -90, 2, 1, title, (1, 1, 1));
        keyboard["STRING"] = self createText("objective", 1.3, "CENTER", "CENTER", 0, -68, 2, 1, "", (1, 1, 1));
        keyboard["SELECTED"] = self createText("objective", 1.3, "CENTER", "CENTER", 0, 72, 2, 1, "", (0, 1, 0));

        for(a = 0; a < letters.size; a++)
            keyboard["keys" + a] = self createText("smallfixed", 1, "CENTER", "CENTER", -120 + (a * 20), -50, 3, 1, letters[a], (1, 1, 1));

        keyboard["CONTROLS"] = self createText("default", 1, "CENTER", "CENTER", 0, 86, 2, 1, "[{+speed_throw}]/[{+attack}] Left/Right - [{+smoke}]/[{+frag}] Up/Down", (1, 1, 1));
        keyboard["CONTROLS2"] = self createText("default", 1, "CENTER", "CENTER", 0, 98, 2, 1, "[{+activate}] Type - Hold [{+activate}] Confirm - [{+melee}] Back - _ Space", (1, 1, 1));

        cursY = 0;
        cursX = 0;
        string = "";
        rowStep = 18;
        keyboard["CURSOR"] = self createRectangle("CENTER", "CENTER", -120, -48, 14, 16, (0, 1, 0), "white", 2, .5);
        cursorX = keyboard["CURSOR"].x;
        cursorY = keyboard["CURSOR"].y;
        keyboard["SELECTED"] setText(lettersTok[0][0]);
        keys = getArrayKeys(keyboard);
        for(a = 0; a < keys.size; a++)
            keyboard[keys[a]].archived = false;

        self FreezeControls(true);
        wait .5;

        for(;;)
        {
            moved = false;

            if(self secondaryOffhandButtonPressed() || self fragButtonPressed())
            {
                if(self secondaryOffhandButtonPressed())
                    cursY--;
                else
                    cursY++;
                if(cursY < 0)
                    cursY = 5;
                if(cursY > 5)
                    cursY = 0;
                moved = true;
            }

            if(self adsButtonPressed() || self attackButtonPressed())
            {
                if(self adsButtonPressed())
                    cursX--;
                else
                    cursX++;
                if(cursX < 0)
                    cursX = lettersTok.size - 1;
                if(cursX > lettersTok.size - 1)
                    cursX = 0;
                moved = true;
            }

            if(moved)
            {
                keyboard["CURSOR"].x = cursorX + (cursX * 20);
                keyboard["CURSOR"].y = cursorY + (cursY * rowStep);
                keyboard["SELECTED"] setText(lettersTok[cursX][cursY]);
                wait .15;
            }

            if(self useButtonPressed())
            {
                held = 0;
                while(self useButtonPressed() && held < 0.6)
                {
                    wait .05;
                    held += .05;
                }

                if(held >= 0.6)
                {
                    if(string != "")
                    {
                        if(isDefined(input1))
                            self thread [[func]](string, input1);
                        else
                            self thread [[func]](string);
                    }
                    break;
                }

                if(string.size < 32)
                {
                    character = lettersTok[cursX][cursY];
                    if(character == "_")
                        character = " ";
                    string += character;
                    keyboard["STRING"] setText(string);
                }
                else
                    self iPrintln("The selected text is too long");
            }

            if(self meleeButtonPressed())
            {
                if(string.size > 0)
                {
                    backspace = "";
                    for(a = 0; a < string.size - 1; a++)
                        backspace += string[a];
                    string = backspace;
                    keyboard["STRING"] setText(string);
                    wait .2;
                }
                else
                    break;
            }

            wait .05;
        }

        while(self useButtonPressed())
            wait .05;

        self destroyAll(keyboard);
        self.keyboardOpen = undefined;
        self FreezeControls(false);
    }

    doUnlocks()
    {
        if(isDefined(self.unlockAllRunning))
            return;

        self.unlockAllRunning = true;
        self iprintln("Unlock all [^1Started^7]");

        for(t = 1; t <= 4; t++)
        {
            table = "mp/statsmilestones" + t + ".csv";

            for(row = 0; row < 1024; row++)
            {
                if(tablelookupcolumnforrow(table, row, 0) == "")
                    break;

                value = int(tablelookupcolumnforrow(table, row, 2));
                type = tablelookupcolumnforrow(table, row, 3);
                name = tablelookupcolumnforrow(table, row, 4);
                split = tablelookupcolumnforrow(table, row, 13);

                if(name != "" && value > 0)
                {
                    if(type == "global")
                        self addPlayerStat(name, value);
                    else if(type != "group" && type != "gamemode")
                    {
                        items = strTok(split, " ");
                        for(i = 0; i < items.size; i++)
                        {
                            weapon = items[i];
                            if(!isSubStr(weapon, "_mp"))
                                weapon += "_mp";

                            self addWeaponStat(weapon, name, value);
                        }
                    }
                }

                if(row % 10 == 0)
                    wait .05;
            }
        }

        self iprintln("Unlock all [^2Done^7]");
        self.unlockAllRunning = undefined;
    }
