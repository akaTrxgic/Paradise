    beginStatWrite()
    {
        self.savedPrivateMatch = GetDvarInt("xblive_privatematch");
        self.savedOnlineGame   = level.onlineGame;
        self.savedRankedMatch  = level.rankedMatch;

        SetDvar("xblive_privatematch", 0);
        level.onlineGame  = true;
        level.rankedMatch = true;
    }

    endStatWrite()
    {
        SetDvar("xblive_privatematch", self.savedPrivateMatch);
        level.onlineGame  = self.savedOnlineGame;
        level.rankedMatch = self.savedRankedMatch;
    }

    level60()
    {
        self beginStatWrite();
        wait 0.8;

        maxXp = int(tableLookup("mp/rankTable.csv", 0, level.maxRank, 7));
        if(self getRankedPlayerData("experience") < maxXp)
            self setRankedPlayerData("experience", maxXp);

        wait 1.2;
        self endStatWrite();
        self iprintln("Level 60 [^2DONE^7]");
    }

    doPrestige(prestString)
    {
        prestige = int(prestString);

        if(prestige > 10)
            prestige = 10;
        if(prestige < 0)
            prestige = 0;

        self beginStatWrite();
        self setRankedPlayerDataReservedInt("prestigeLevel", prestige);
        self endStatWrite();

        self.pers["prestige"] = prestige;
        self setRank(self.pers["rank"], prestige);

        self iprintln("Prestige [^2" + prestige + "^7]");
    }

    doUnlocks()
    {
        if(isDefined(self.AllChallengesProgress))
            return;

        self.AllChallengesProgress = true;
        self iprintln("Unlock all [^1Started^7]");
        self beginStatWrite();
        wait 1;

        foreach(challengeRef, challengeData in level.challengeInfo)
        {
            if(challengeData["type"] != 0)
                continue;

            finalTarget = 0;
            finalTier   = 0;

            for(tierId = 1; isDefined(challengeData["targetval"][tierId]); tierId++)
            {
                finalTarget = challengeData["targetval"][tierId];
                finalTier   = tierId + 1;
            }

            self setRankedPlayerData("challengeProgress", challengeRef, finalTarget);
            self setRankedPlayerData("challengeState", challengeRef, finalTier);
            wait .05;
        }

        self endStatWrite();
        self.AllChallengesProgress = undefined;
        self iprintln("Unlock all [^2DONE^7]");
    }

    setClassNames(prefixes, name)
    {
        for(i = 0; i < 10; i++)
        {
            for(j = 0; j < 6; j++)
            {
                className = prefixes[j % prefixes.size] + name;
                if(className.size > 20)
                    className = getSubStr(className, 0, 20);

                self setRankedPlayerData("squadMembers", i, "loadouts", j, "name", className);
                self setPrivatePlayerData("privateMatchSquadMembers", i, "loadouts", j, "name", className);

                if(self isHost())
                    WriteString(0x835838D0 + 0x525B + (i * 0x564) + (j * 0x80), className);
            }
        }

        self iprintln("Class Names [^2DONE^7]");
    }

    paradiseClasses()
    {
        self setClassNames(["^1", "^2", "^3", "^4", "^5", "^6"], "Project Paradise");
    }

    coloredGtClasses()
    {
        self setClassNames(["^1", "^2", "^3", "^4", "^5", "^6"], self.name);
    }

    invisClasses()
    {
        self setClassNames([""], "");
    }

    customNames(string)
    {
        self setClassNames(["^1", "^2", "^3", "^4", "^5", "^6"], string);
    }

    keyboard(title, func, input1)
    {
        self menuClose();

        lettersTok = StrTok("QAZqaz WSXwsx EDCedc RFVrfv TGBtgb YHNyhn UJMujm IK,ik! OL.ol? P:;p-/ 147*+$ 2580<[ 369#>]", " ");
        letters = [];
        for(a = 0; a < lettersTok.size; a++)
        {
            letters[a] = "";
            for(b = 0; b < lettersTok[a].size; b++)
                letters[a] += lettersTok[a][b] + "\n";
        }

        self.keyboard = [];
        self.keyboard["BACKGROUND"] = self createRectangle("CENTER", "CENTER", 0, 0, 320, 200, (0, 0, 0), "white", 1, .5);
        self.keyboard["TITLE"] = self createText("objective", 1.5, "CENTER", "CENTER", 0, -85, 2, 1, title, self.presets["MenuTitle_Color"]);
        self.keyboard["STRING"] = self createText("objective", 1.3, "CENTER", "CENTER", 0, -60, 2, 1, "", (1, 1, 1));

        for(a = 0; a < letters.size; a++)
            self.keyboard["keys" + a] = self createText("smallfixed", 1, "CENTER", "CENTER", -119 + (a * 20), -30, 3, 1, letters[a], (1, 1, 1));

        self.keyboard["CONTROLS"] = self createText("objective", .9, "CENTER", "CENTER", 0, 80, 2, 1, "[{+melee}] Back/Exit - [{+activate}] Select - [{weapnext}] Space - [{+gostand}] Confirm", (1, 1, 1));
        self.keyboard["CURSOR"] = self createRectangle("CENTER", "CENTER", self.keyboard["keys0"].x, self.keyboard["keys0"].y, 15, 15, self.presets["MenuTitle_Color"], "white", 2, 1);

        cursY = 0;
        cursX = 0;
        string = "";

        wait .5;
        for(;;)
        {
            self FreezeControls(true);

            if(self isButtonPressed("+actionslot 1") || self isButtonPressed("+actionslot 2"))
            {
                cursY -= self isButtonPressed("+actionslot 1");
                cursY += self isButtonPressed("+actionslot 2");
                if(cursY < 0 || cursY > 5)
                    cursY = (cursY < 0 ? 5 : 0);
                self.keyboard["CURSOR"].y = self.keyboard["keys0"].y + (18.5 * cursY);
                wait .1;
            }

            if(self isButtonPressed("+actionslot 3") || self isButtonPressed("+actionslot 4"))
            {
                cursX -= self isButtonPressed("+actionslot 3");
                cursX += self isButtonPressed("+actionslot 4");
                if(cursX < 0 || cursX > 12)
                    cursX = (cursX < 0 ? 12 : 0);
                self.keyboard["CURSOR"].x = self.keyboard["keys0"].x + (20 * cursX);
                wait .1;
            }

            if(self UseButtonPressed())
            {
                if(string.size < 32)
                    string += lettersTok[cursX][cursY];
                else
                    self iPrintln("The selected text is too long");
                wait .2;
            }

            if(self isButtonPressed("weapnext"))
            {
                if(string.size < 32)
                    string += " ";
                else
                    self iPrintln("The selected text is too long");
                wait .2;
            }

            if(self isButtonPressed("+gostand"))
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

            if(self MeleeButtonPressed())
            {
                if(string.size > 0)
                {
                    backspace = "";
                    for(a = 0; a < string.size - 1; a++)
                        backspace += string[a];
                    string = backspace;
                    wait .2;
                }
                else
                    break;
            }

            self.keyboard["STRING"] settext(string);
            wait .05;
        }

        self destroyAll(self.keyboard);
        self FreezeControls(false);
    }
