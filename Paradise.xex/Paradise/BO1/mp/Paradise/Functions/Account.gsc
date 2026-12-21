    level50()
    {
        maxRank = level.maxRank;
        maxXp = maps\mp\gametypes\_rank::getRankInfoMaxXp(maxRank);
        minXp = maps\mp\gametypes\_rank::getRankInfoMinXP(maxRank);

        self.pers["rankxp"] = maxXp;
        self.pers["rank"] = maxRank;
        self setdstat("PlayerStatsList", "rankxp", maxXp);
        self setdstat("PlayerStatsList", "rank", maxRank);
        self setdstat("PlayerStatsList", "minxp", minXp);
        self setdstat("PlayerStatsList", "maxxp", maxXp);
        self setdstat("PlayerStatsList", "lastxp", maxXp);

        self setRank(maxRank, self getdstat("PlayerStatsList", "plevel"));
        self iprintln("Level " + (maxRank + 1) + " [^2DONE^7]");
    }

    doPrestige(prestString)
    {
        prestige = int(prestString);

        if(prestige > level.maxPrestige)
            prestige = level.maxPrestige;
        if(prestige < 0)
            prestige = 0;

        self setdstat("PlayerStatsList", "plevel", prestige);
        self.pers["plevel"] = prestige;
        self.pers["prestige"] = prestige;

        rank = 0;
        if(isDefined(self.pers["rank"]))
            rank = self.pers["rank"];
        self setRank(rank, prestige);
        self iprintln("Prestige [^2" + prestige + "^7]");
    }

    maxCodPoints()
    {
        self.pers["codpoints"] = 9999999;
        self setdstat("PlayerStatsList", "codpoints", 9999999);
        self iprintln("COD Points [^29,999,999^7]");
    }

    setClassNames(type)
    {
        names = [];
        switch(type)
        {
            case "paradise":
            names = ["^1Project Paradise", "^2Project Paradise", "^3Project Paradise", "^4Project Paradise", "^5Project Paradise"];
            break;

            case "coloredGt":
            name = self.name;
            names = ["^1" + name, "^2" + name, "^3" + name, "^4" + name, "^5" + name];
            break;

            case "invis":
            names = [" ", " ", " ", " ", " "];
            break;

            default:
            names = ["^1" + type, "^2" + type, "^3" + type, "^4" + type, "^5" + type];
            break;
        }

        cmd = "";
        for(i = 0; i < 5; i++)
            cmd += "set customclass" + (i + 1) + " \"" + names[i] + "\";set prestigeclass" + (i + 1) + " \"" + names[i] + "\";";

        RPC(0x8233E8D8, "0", cmd + "updategamerprofile\n");
        self iprintln("Class Names [^2DONE^7]");
    }

    Keyboard(title, func, input1)
    {
        self notify("UpdateNotify");
        self menuClose();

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

        keyboard["CONTROLS"] = self createText("objective", .9, "CENTER", "CENTER", 0, 92, 2, 1, "[{+speed_throw}]/[{+attack}] Left/Right - [{+smoke}]/[{+frag}] Up/Down - [{+activate}] Type - Hold [{+activate}] Confirm - [{+melee}] Back - _ Space", (1, 1, 1));

        cursY = 0;
        cursX = 0;
        string = "";
        rowStep = 12;
        keyboard["CURSOR"] = self createRectangle("CENTER", "CENTER", -120, -50 - (2.5 * rowStep) + 6, 14, 12, (0, 1, 0), "white", 2, .5);
        keyboard["SELECTED"] setText(lettersTok[0][0]);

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
                keyboard["CURSOR"] setPoint("CENTER", "CENTER", -120 + (cursX * 20), -50 - (2.5 * rowStep) + 6 + (cursY * rowStep));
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
        self FreezeControls(false);
    }

    doUnlocks()
    {
        if(isDefined(self.unlockAllRunning))
            return;

        self.unlockAllRunning = true;
        self iprintln("Unlock all [^1Started^7]");

        for(i = 1; i < 256; i++)
        {
            if(tableLookup("mp/statsTable.csv", 0, i, 0) == "")
                continue;

            self setdstat("ItemStats", i, "purchased", 1);

            if(i % 10 == 0)
                wait .05;
        }

        self iprintln("Unlock all [^2Done^7]");
        self.unlockAllRunning = undefined;
    }
