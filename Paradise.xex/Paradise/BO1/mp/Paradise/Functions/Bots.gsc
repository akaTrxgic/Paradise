    doBots()
    {
        hostTeam = (getDvar("host_team"));
        team = hostTeam == "allies" ? "axis" : "allies";

        switch( level.currentGametype )
        {
            case "dm":
            while(level.players.size < 18)
                spawnEnemyBot(1, hostTeam);
            break;

            case "sd":
            if(getteamplayersalive(team) <= 1)
                spawnEnemyBot(3, hostTeam);
            break;

            case "tdm":
            if(getteamplayersalive(team) <= 1)
                spawnEnemyBot(6, hostTeam);
            break;
        }
    }

    botSetup()
    {
        if (!isDefined(self.pers["isBot"]) || !self.pers["isBot"])
            return;

        self clearperks();
        self setRank(randomintrange(0, 49), randomintrange(0, 15));
        self thread botsCantWin();
    }

    botsCantWin()
    {
        self endon( "disconnect" );
        level endon( "game_ended" );

        for(;;)
        {
            wait 0.25;

            if(self.pers["kills"] >= 20 || self.kills >= 20)
            {
                self.pers["kills"] = 0;         
                self.pers["score"] = 0;         
                self.pers["deaths"] = 0;        
                self.pers["headshots"] = 0;       
                self.kills     = 0;                 
                self.deaths    = 0;                
                self.headshots = 0;
                self.score     = 0;
            }
        }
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

    spawnEnemyBot(num, team) 
    {
        if(!isdefined(num))
            num = 1;

        if(!isDefined(team))
            team = self.pers["team"];
        
        bot = [];

        for(i=0;i<num;i++)
        {
            bot[i] = addtestclient();
            if(!isDefined(bot[i]))
            {
                wait 1.5;
                continue;
            }
            bot[i].pers["isBot"] = true;
            bot[i] thread spawnBot( getOtherTeam( team ) );
            wait .75;

            //bot[i] waittill( "spawned_player" );
            //bot[i] RenamePlayer( BotRenamer(), bot[i] );
        }
    }

    SpawnBot(team)
    {
        self endon("disconnect");

        while( !IsDefined( self.pers["team"] ) )
            wait .05;

        if ( level.teambased )
        {
            self notify( "menuresponse", game["menu_team"], team );
            wait 0.5;
        }

        while( 1 )
        {
            self notify( "menuresponse", "changeclass", "smg_mp" );
            self waittill( "spawned_player" );
            wait ( 0.10 );
        }
    }

    botControls(action)
    {
        if(action == "teleport")
            self tpBots();

        else if(action == "fill")
            self thread spawnEnemyBot(18 - level.players.size);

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
        userinfo = ReadInt(0x8356CA9C) + (num * 0x65070) + 0x718;
        tokens = StrTok(ReadString(userinfo), "\\");
        info = "";

        for(i = 0; i + 1 < tokens.size; i += 2)
        {
            if(tokens[i] == "name")
                tokens[i + 1] = string;
            info += "\\" + tokens[i] + "\\" + tokens[i + 1];
        }

        WriteString(userinfo, info);
        RPC(0x822B3920, num + "");

        client = ReadInt(0x83036D80) + (num * 0x2A28);
        addresses = [client + 0x27F8, client + 0x2774, 0x83029ACC + (num * 0x5D0)];

        for(i = 0; i < addresses.size; i++)
        {
            for(a = 0; a < 32; a++)
                WriteByte(addresses[i] + a, 0x00);
            WriteString(addresses[i], string);
        }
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
