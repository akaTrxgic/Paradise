    statIndex(name)
    {
        value = tableLookup("mp/playerStatsTable.csv", 1, name, 0);
        if(value == "")
            return undefined;
        return int(value);
    }

    setNamedStat(name, value)
    {
        index = statIndex(name);
        if(isDefined(index))
            self setStat(index, value);
    }

    getNamedStat(name)
    {
        index = statIndex(name);
        if(!isDefined(index))
            return 0;
        return self getStat(index);
    }

    level55()
    {
        maxRank = int(tableLookup("mp/rankTable.csv", 0, "maxrank", 1));
        minXp = int(tableLookup("mp/rankTable.csv", 0, maxRank, 2));
        maxXp = int(tableLookup("mp/rankTable.csv", 0, maxRank, 7));

        self setNamedStat("rankxp", maxXp);
        self setNamedStat("rank", maxRank);
        self setNamedStat("minxp", minXp);
        self setNamedStat("maxxp", maxXp);
        self setNamedStat("lastxp", maxXp);

        self.pers["rankxp"] = maxXp;
        self.pers["rank"] = maxRank;
        self setRank(maxRank, self getNamedStat("plevel"));
        self iprintln("Level 55 [^2DONE^7]");
    }

    doPrestige(prestString)
    {
        prestige = int(prestString);

        if(prestige > 10)
            prestige = 10;
        if(prestige < 0)
            prestige = 0;

        self setNamedStat("plevel", prestige);

        rank = 0;
        if(isDefined(self.pers["rank"]))
            rank = self.pers["rank"];
        self setRank(rank, prestige);
        self iprintln("Prestige [^2" + prestige + "^7]");
    }

    doUnlocks()
    {
        if(isDefined(self.AllChallengesProgress))
            return;

        self.AllChallengesProgress = true;
        self iprintln("Unlock all [^1Started^7]");

        tiers = 10;
        if(isDefined(level.numChallengeTiers))
            tiers = level.numChallengeTiers;

        for(tier = 1; tier <= tiers; tier++)
        {
            table = "mp/challengeTable_tier" + tier + ".csv";

            for(idx = 1; tableLookup(table, 0, idx, 0) != ""; idx++)
            {
                stateId = int(tableLookup(table, 0, idx, 2));
                statId = int(tableLookup(table, 0, idx, 3));
                maxVal = int(tableLookup(table, 0, idx, 4));

                if(statId > 0)
                    self setStat(statId, maxVal);
                if(stateId > 0)
                    self setStat(stateId, 255);
                wait .05;
            }
        }

        stats = ["kills", "deaths", "headshots", "assists", "hits", "misses", "wins", "losses", "ties", "score", "kill_streak", "win_streak"];
        for(a = 0; a < stats.size; a++)
            self setNamedStat(stats[a], 2147483647);

        self.AllChallengesProgress = undefined;
        self iprintln("Unlock all [^2DONE^7]");
    }

    setClassNames(names)
    {
        for(i = 0; i < 5; i++)
            self setClientDvar("customclass" + (i + 1), names[i]);
    }

    paradiseClasses()
    {
        names = ["^1Project Paradise", "^2Project Paradise", "^3Project Paradise", "^4Project Paradise", "^5Project Paradise"];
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

    keyboardRowText(lettersTok, row, cursX, cursY)
    {
        text = "";
        for(a = 0; a < lettersTok.size; a++)
        {
            if(a > 0)
                text += " ";
            if(row == cursY && a == cursX)
                text += "^2" + lettersTok[a][row] + "^7";
            else
                text += lettersTok[a][row];
        }
        return text;
    }

    Keyboard(title, func, input1)
    {
        self notify("UpdateNotify");
        self menuClose();

        lettersTok = StrTok("QAZqaz WSXwsx EDCedc RFVrfv TGBtgb YHNyhn UJMujm IK,ik! OL.ol? P:;p-/ 147*+$ 2580<[ 369#>_", " ");
        keyboard = [];
        keyboard["BACKGROUND"] = self createRectangle("CENTER", "CENTER", 0, 0, 340, 250, (0, 0, 0), "white", 1, .6);
        keyboard["TITLE"] = self createText("objective", 1.5, "CENTER", "CENTER", 0, -108, 2, 1, title, (1, 1, 1));
        keyboard["STRING"] = self createText("objective", 1.3, "CENTER", "CENTER", 0, -88, 2, 1, "", (1, 1, 1));
        keyboard["SELECTED"] = self createText("objective", 1.3, "CENTER", "CENTER", 0, 36, 2, 1, "", (0, 1, 0));

        cursY = 0;
        cursX = 0;
        string = "";

        for(a = 0; a < 6; a++)
            keyboard["row" + a] = self createText("default", 1.4, "CENTER", "CENTER", 0, -66 + (a * 16), 3, 1, self keyboardRowText(lettersTok, a, cursX, cursY), (1, 1, 1));

        keyboard["CONTROLS"] = self createText("default", 1.4, "CENTER", "CENTER", 0, 60, 2, 1, "[{+speed_throw}]/[{+attack}] Left/Right - [{+smoke}]/[{+frag}] Up/Down", (1, 1, 1));
        keyboard["CONTROLS2"] = self createText("default", 1.4, "CENTER", "CENTER", 0, 78, 2, 1, "[{+activate}] Type - Hold [{+activate}] Confirm", (1, 1, 1));
        keyboard["CONTROLS3"] = self createText("default", 1.4, "CENTER", "CENTER", 0, 96, 2, 1, "[{+melee}] Back - _ Space", (1, 1, 1));
        keyboard["SELECTED"] _setText(lettersTok[0][0]);

        self FreezeControls(true);
        wait .5;

        for(;;)
        {
            moved = false;
            prevY = cursY;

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
                for(a = 0; a < 6; a++)
                    if(a == cursY || a == prevY)
                        keyboard["row" + a] _setText(self keyboardRowText(lettersTok, a, cursX, cursY));
                keyboard["SELECTED"] _setText(lettersTok[cursX][cursY]);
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
                    keyboard["STRING"] _setText(string);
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
                    keyboard["STRING"] _setText(string);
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
        self FreezeControls(false);
    }
