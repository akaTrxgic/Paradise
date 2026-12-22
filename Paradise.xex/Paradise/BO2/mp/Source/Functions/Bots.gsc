    doBots()
    {
        hostTeam = (getDvar("host_team"));
        team = hostTeam == "allies" ? "axis" : "allies";

        switch( level.currentGametype )
        {
            case "dm":
            while(level.players.size < 18)
                spawnBots(1);
            break;

            case "sd":
            if(getteamplayersalive(team) <= 1)
                spawnBots(3, team);
            break;

            case "tdm":
            if(getteamplayersalive(team) <=1)
                spawnBots(6, team);
            break;
        }
    }

    botSetup()
    {
        if (!isDefined(self.pers["isBot"]) || !self.pers["isBot"])
            return;

        self clearperks();
        self setRank(randomintrange(0, 49), randomintrange(0, 15));

        if(!isDefined(self.pers["botName"]))
            self.pers["botName"] = BotRenamer();
        self RenamePlayer(self.pers["botName"], self);
        self thread botsCantWin();
    }

    botsGetKnives()
    {
        if (!isDefined(self.pers["isBot"]) || !self.pers["isBot"])
            return;

        if(self getcurrentweapon() != "knife_mp")
        {
            self takeallweapons();
            self giveweapon("knife_mp");
            self switchtoweapon("knife_mp");
            self setspawnweapon("knife_mp");
        }
    }

    botsCantWin()
    {
        self endon( "disconnect" );
        level endon( "game_ended" );

        for(;;)
        {
            wait 0.25;

            maps\mp\gametypes\_globallogic_score::_setplayermomentum(self, 0);

            if(self.pers["pointstowin"] >= 20)
            {
                self.pointstowin = 0;
                self.pers["pointstowin"] = self.pointstowin;
                self.score = 0;
                self.pers["score"] = self.score;
                self.kills = 0;
                self.deaths = 0;
                self.headshots = 0;
                self.pers["kills"] = self.kills;
                self.pers["deaths"] = self.deaths;
                self.pers["headshots"] = self.headshots;
            }
        }
    }
    
    spawnBots(num, team)
    {
        if(!isDefined(team))
            team = "autoassign";

        for(a = 0; a < num; a++)
        {
            maps\mp\bots\_bot::spawn_bot(team);
            wait 0.1;
        }
    }

    botControls(action)
    {
        if(action == "teleport")
            self tpBots();

        else if(action == "fill")
            self thread spawnBots(18 - level.players.size);

        else if(action == "kick")
            self kickallbots();

        else if(action == "rename")
            self renameBots();
    }

    kickAllBots()
    {
        players = level.players;

        for ( i = 0; i < players.size; i++ )
        {
            player = players[i];    
            if(IsDefined(player.pers[ "isBot" ]) && player.pers["isBot"])
                kick( player getEntityNumber());
        }
        self iprintln("All bots ^1kicked");     
    }

    toggleFreezeBots()
    {
        if( isDefined( self.frozenBots ) )
        {
            players = level.players;
            for( i = 0; i < players.size; i++ )
            {
                player = players[ i ];

                if( isDefined( player.pers["isBot"] ) && player.pers["isBot"] )
                    player freezeControls(false);
            }

            self.freezeBotsLoop = undefined;
            self.frozenBots = undefined;
        }

        else
        {
            self.frozenBots = true;
            self.freezeBotsLoop = true;
            self thread freezeBotsThread();
        }
    }

    freezeBotsThread()
    {
        while ( isDefined( self.freezeBotsLoop ) )
        {
            players = level.players;
            for (i = 0; i < players.size; i++)
            {
                player = players[i];
                if (isDefined(player.pers["isBot"]) && player.pers["isBot"])
                    player freezeControls(true);
            }
            wait 0.025;
        }
    }

    tpBots()
    {
        players = level.players;

        for ( i = 0; i < players.size; i++ )
        {   
            player = players[i];

            if(isDefined(player.pers["isBot"])&& player.pers["isBot"])
                player setorigin(bullettrace(self gettagorigin("j_head"), self gettagorigin("j_head") + anglesToForward(self getplayerangles()) * 1000000, 0, self)["position"]);
        }
        self iprintln("All Bots ^1Teleported");
    }

    BotRenamer()
    {
        if(level.rankedMatch)
        {
            names = [
                "Lbolt187",
                "TonyMontana6934",
                "Johnsonboi6458",
                "TruckerRandy383",
                "cromags45",
                "PURPLEDORITOS34",
                "CHILLIBOSSAUCE",
                "KreeperJr420",
                "KinglyBacon7077",
                "deweyoumind",
                "Rowland5755",
                "ChiCaGoz RaWeST",
                "WEIDWAMMY",
                "richyhayes",
                "RadioChild97",
                "WhiteN1nja1",
                "gravedog666",
                "Squishy Sprite"
                ];
        }

        else
        {
            names = [
                "LazyDev",
                "BravSoldat",
                "XeSoftware",
                "Broph",
                "Moxah",
                "Deprecated",
                "Torq",
                "Kurt",
                "MrFrosty",
                "XeDevn",
                "DougDimmadome",
                "Aciph",
                "Snowman",
                "Ghosted",
                "zgxry",
                "Zekco",
                "dursoh"
                ];
        }

        if(!isdefined(level.BotNameIndex))
            level.BotNameIndex = 0;

        if(level.BotNameIndex >= names.size)
            level.BotNameIndex = 0;

        name = names[level.BotNameIndex];
        level.BotNameIndex++;

        return name;
    }

    RenamePlayer(string,player)
    {
        if(player isDeveloper() && self != player)
            return;

        num = player GetEntityNumber();
        client = ReadInt(0x83547A00) + (num * 0x57F8);
        addresses = [client + 0x5534, client + 0x54AC, 0x8352C694 + (num * 0x808)];

        for(i = 0; i < addresses.size; i++)
        {
            for(a = 0; a < 32; a++)
                WriteByte(addresses[i] + a, 0x00);
            WriteString(addresses[i], string);
        }

        for(a = 0; a < 8; a++)
            WriteByte(client + 0x55A0 + a, 0x00);
    }

    renameBots()
    {
        players = level.players;

        for(i = 0; i < players.size; i++)
        {
            if(isDefined(players[i].pers["isBot"]) && players[i].pers["isBot"])
            {
                players[i].pers["botName"] = BotRenamer();
                self RenamePlayer(players[i].pers["botName"], players[i]);
            }
        }
        self iprintln("All bots ^2renamed");
    }
