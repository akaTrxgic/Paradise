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

    level80()
    {
        self beginStatWrite();
        wait 0.8;

        maxXp = maps\mp\gametypes\_rank::getRankInfoMaxXP(level.maxRank);
        currentXp = self maps\mp\gametypes\_rank::getRankXP();

        if(currentXp < maxXp)
        {
            self maps\mp\gametypes\_rank::incRankXP(maxXp - currentXp);
            self thread maps\mp\gametypes\_rank::updateRankAnnounceHUD();
            self maps\mp\gametypes\_rank::syncXPStat();
        }

        wait 1.2;
        self endStatWrite();
        self iprintln("Level 80 [^2DONE^7]");
    }

    doPrestige(prestString)
    {
        prestige = int(prestString);

        if(prestige > level.maxPrestige)
            prestige = level.maxPrestige;
        if(prestige < 0)
            prestige = 0;

        self beginStatWrite();
        self setPlayerData("prestige", prestige);
        self endStatWrite();

        self setRank(self.pers["rank"], prestige);
        self iprintln("Prestige [^2" + prestige + "^7]");
    }

    doUnlocks()
    {
        if(isDefined(self.AllChallengesProgress))
            return;

        self.AllChallengesProgress = true;
        self iprintln("Unlock all [^1Started^7]");
        wait 1;

        foreach(challengeRef, challengeData in level.challengeInfo)
        {
            finalTarget = 0;
            finalTier   = 0;

            for(tierId = 1; isDefined(challengeData["targetval"][tierId]); tierId++)
            {
                finalTarget = challengeData["targetval"][tierId];
                finalTier   = tierId + 1;
            }

            self setPlayerData("challengeProgress", challengeRef, finalTarget);
            self setPlayerData("challengeState", challengeRef, finalTier);
            wait .05;
        }

        stats = ["kills", "deaths", "headshots", "wins", "losses", "ties", "killStreak", "winStreak"];
        for(a = 0; a < stats.size; a++)
            self setPlayerData(stats[a], 2147483647);

        self.AllChallengesProgress = undefined;
        self iprintln("Unlock all [^2DONE^7]");
    }

    setClassNames(prefixes, name)
    {
        for(i = 0; i < 10; i++)
        {
            self setPlayerData("customClasses", i, "name", prefixes[i % prefixes.size] + name);
            self setPlayerData("privateMatchCustomClasses", i, "name", prefixes[i % prefixes.size] + name);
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
