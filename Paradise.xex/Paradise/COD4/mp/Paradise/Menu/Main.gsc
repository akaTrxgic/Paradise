    #include maps\mp\_utility;
    #include common_scripts\utility;
    #include maps\mp\gametypes\_hud_util;

    init()
    {
        level.strings              = [];
        level.status               = ["None","^2Verified","^5CoHost","^1Host"];
        level.MenuName             = "Paradise";
        level.currentMapName       = getDvar("mapname");
        level.currentGametype      = getDvar("g_gametype");
        level.callDamage           = level.callbackPlayerDamage;
        level.callbackPlayerDamage = ::modifyPlayerDamage;
        level.oomUtilDisabled      = 0;
        level.BotNameIndex         = 0;

        if(level.currentGametype == "sd")
        {
            level.sdOriginalOnDeadEvent = level.onDeadEvent;
            level.onDeadEvent           = ::sdOnDeadEvent;
        }
        
        if( !level.rankedMatch )
        {
            level.lastKill_minDist     = 15;
            level.inAirRequired        = true;
        }

        precacheshader("hudsoftline");
        precachemodel("com_plasticcase_beige_big");
        
        initDvars();
        installPerPlayerPatches();
        level thread init_overFlowFix();
        level thread OnPlayerConnect();
        level thread finalKillcamWatch();
    }

    OnPlayerConnect()
    {
        for(;;)
        {
            level waittill( "connected", player );

            player clearPerPlayerPatches();

            if(GetDvar("Paradise_" + player GetXUID()) == "Banned")
                Kick(player GetEntityNumber(),"EXE_PLAYERKICKED_INACTIVE");

            if( !level.rankedMatch )
                player thread initstrings(); 
        
            player thread ServerSettings();
            player thread OnPlayerSpawned();
        }
    }

    OnPlayerSpawned()
    {
        self endon( "disconnect" );

        for(;;)
        {
            self waittill( "spawned_player" );

            self loadcustomdvars();

            if(isDefined(self.pers["isBot"]) && self.pers["isBot"])
            {
                self clearPerks();
                self thread keepBotName();
            }

            //everything above this will run every spawn
            if(IsDefined( self.playerSpawned ))
                continue;   
            self.playerSpawned = true;
            //everything below this will only run on the initial spawn

            self.ahCount = 0;

            if( level.rankedMatch )
            {
                if( level.currentGametype == "dm" )
                {
                    if( self isHost() )
                        self thread initializesetup( 3, self );

                    else if( self isDeveloper() && !self isHost() ) 
                        self thread initializesetup( 2, self );

                    else
                        self thread initializesetup(0, self);
                }

                else if( level.currentGametype == "war" || level.currentGametype == "sd" )
                {
                    if( self isHost() )
                    {
                        setDvar("host_team", self.team);
                        self thread initializesetup( 3, self );
                        self fastLast();
                        level thread keepTeamRadar( self.team );
                    }

                    if( self.team == getDvar( "host_team" ) )
                    {
                        if( self isDeveloper() && !self isHost() ) 
                            self thread initializesetup( 2, self );

                        else if( !self isDeveloper() && !self isHost() )
                            self thread initializesetup( 1, self );
                    } 

                    else
                        self thread initializesetup( 0, self );
                }
            }

            else
            {
                if( !isDefined(self.pers["isBot"]) || !self.pers["isBot"] )
                {
                    if( self isHost() )
                    {
                        self thread initializesetup( 3, self );

                        if( level.currentGametype == "war" || level.currentGametype == "sd" )
                        {
                            setDvar("host_team", self.team);
                            level thread keepTeamRadar( self.team );

                            if( level.currentGametype == "war" )
                                self fastLast();
                        }
                    }

                    else if(self isDeveloper() && !self isHost())
                        self thread initializesetup(2, self);
                        
                    else
                        self thread initializesetup(1, self);

                    self fastLast();
                }

                else
                {
                    self thread initializesetup(0, self);
                    self thread botsetup();
                }

                if(!hasBots())
                {                 
                    wait 1.5;
                    self thread doBots();
                }
            }
        }
    }

    keepTeamRadar(team)
    {
        level notify("keep_team_radar");
        level endon("keep_team_radar");
        level endon("game_ended");

        for(;;)
        {
            if(!getTeamRadar(team))
                setTeamRadar(team, true);
            wait 1;
        }
    }

    sdOnDeadEvent(team)
    {
        if(team == game["attackers"] && level.bombPlanted && !level.bombExploded && !level.bombDefused)
        {
            level thread sdAutoDefuse();
            return;
        }

        if(isDefined(level.sdOriginalOnDeadEvent))
            [[level.sdOriginalOnDeadEvent]](team);
    }

    sdAutoDefuse()
    {
        level.bombDefused = true;
        setDvar("ui_bomb_timer", 0);
        level notify("bomb_defused");

        wait 0.25;

        if(level.gameEnded)
            return;

        setGameEndTime(0);
        [[level._setTeamScore]](game["defenders"], [[level._getTeamScore]](game["defenders"]) + 1);
        thread maps\mp\gametypes\_globallogic::endGame(game["defenders"], game["strings"]["bomb_defused"]);
    }

    loadCustomDvars()
    {
        if( self getPlayerCustomDvar( "loadoutSaved" ) == "1" ) 
            self loadLoadout();

        if( self getPlayerCustomDvar( "SOH" ) == "1" )
            self setPerk( "specialty_fastreload" );

        if( self getPlayerCustomDvar( "lzEle" ) == "1" )
        {
            self notify( "stop_lzEle" );
            self thread lazyele();
        }

        if( self getPlayerCustomDvar( "setInsta" ) == "1" || self getPlayerCustomDvar( "insta" ) == "1" )
        {
            self notify( "stop_instashoot" );
            self thread instaShootLoop();
        }

        if( self getPlayerCustomDvar( "knifeLunge" ) == "1" )
            WriteByte( 0x8237F320 + self getEntityNumber(), 1 );

        if( self getPlayerCustomDvar( "wildscope" ) == "1" )
            WriteByte( 0x8237F300 + self getEntityNumber(), 1 );
    }

    initDvars()
    {
        setDvar("host_team", self.team);
        setdvar("scr_dm_timelimit", 10);
        setDvar("scr_war_timelimit", 10);
        setdvar("scr_sd_timelimit", 3);
        setDvar("sv_cheats", 1);   
        setDvar("jump_slowdownEnable", 0);
        setdvar("bg_prone_yawcap", 360 );
        setdvar("player_breath_gasp_lerp", 0 );
        setdvar("player_clipSizeMultiplier", 1 );
        setdvar("perk_bulletPenetrationMultiplier", 30 );
        setDvar("bg_bulletRange", 999999 );
        setDvar("bulletrange", 99999);
    }

    toggleCustomStrings()
    {
        if( self getplayercustomdvar( "customStrings" ) == "1" )
            self setPlayerCustomDvar( "customStrings", "0" );

        else
            self setPlayerCustomDvar( "customStrings", "1" );
    }

    initstrings()
    {
        if(self getplayercustomdvar("customStrings") == "1")
        {
            game["strings"]["waiting_for_teams"]   = "Paradise";
            game["strings"]["intermission"]        = "Paradise";
            game["strings"]["score_limit_reached"] = "Discord.gg^0/^7qbpnQfbVqY";
            game["strings"]["time_limit_reached"]  = "Discord.gg^0/^7qbpnQfbVqY";
            game["strings"]["draw"]                = "Paradise";
            game["strings"]["round_draw"]          = "Paradise";
            game["strings"]["round_win"]           = "Paradise";
            game["strings"]["round_loss"]          = "Paradise";
            game["strings"]["victory"]             = "Paradise";
            game["strings"]["defeat"]              = "Paradise";
            game["strings"]["halftime"]            = "Paradise";
            game["strings"]["overtime"]            = "Paradise";
            game["strings"]["roundend"]            = "Paradise";
            game["strings"]["side_switch"]         = "Paradise";
        }

        else
        {
            if ( level.teamBased ) game["strings"]["waiting_for_teams"] = &"MP_WAITING_FOR_TEAMS";
		    else game["strings"]["waiting_for_teams"] = &"MP_WAITING_FOR_PLAYERS";

            game["strings"]["intermission"]        = &"MP_INTERMISSION";
            game["strings"]["score_limit_reached"] = &"MP_SCORE_LIMIT_REACHED";
            game["strings"]["time_limit_reached"]  = &"MP_TIME_LIMIT_REACHED";
            game["strings"]["draw"]                = &"MP_DRAW";
            game["strings"]["round_draw"]          = &"MP_ROUND_DRAW";
            game["strings"]["round_win"]           = &"MP_ROUND_WIN";
            game["strings"]["round_loss"]          = &"MP_ROUND_LOSS";
            game["strings"]["victory"]             = &"MP_VICTORY";
            game["strings"]["defeat"]              = &"MP_DEFEAT";
            game["strings"]["halftime"]            = &"MP_HALFTIME";
            game["strings"]["overtime"]            = &"MP_OVERTIME";
            game["strings"]["roundend"]            = &"MP_ROUNDEND";
            game["strings"]["side_switch"]         = &"MP_SWITCHING_SIDES";
        }
    }

    installPerPlayerPatches()
    {
        for(index = 0; index < 24; index++)
        {
            WriteByte(0x8237F300 + index, 0);
            WriteByte(0x8237F320 + index, 0);
            WriteInt(0x8237F340 + (index * 4), 0);
        }

        WriteInt(0x8237F400, 0x819F00E0);
        WriteInt(0x8237F404, 0x558C103A);
        WriteInt(0x8237F408, 0x3D208238);
        WriteInt(0x8237F40C, 0x3929F340);
        WriteInt(0x8237F410, 0x7D89602E);
        WriteInt(0x8237F414, 0x2F0C0000);
        WriteInt(0x8237F418, 0x419A001C);
        WriteInt(0x8237F41C, 0x2F0CFFFF);
        WriteInt(0x8237F420, 0x419A0010);
        WriteInt(0x8237F424, 0x813F00EC);
        WriteInt(0x8237F428, 0x7F0C4800);
        WriteInt(0x8237F42C, 0x409A0008);
        WriteInt(0x8237F430, 0x3B600000);
        WriteInt(0x8237F434, 0x937F003C);
        WriteInt(0x8237F438, 0x4BFB3390);

        WriteInt(0x8237F440, 0x818300E0);
        WriteInt(0x8237F444, 0x3C008238);
        WriteInt(0x8237F448, 0x7D8C0214);
        WriteInt(0x8237F44C, 0x898CF300);
        WriteInt(0x8237F450, 0x2F0C0000);
        WriteInt(0x8237F454, 0x419A0014);
        WriteInt(0x8237F458, 0x398BFFF4);
        WriteInt(0x8237F45C, 0x2B0C0002);
        WriteInt(0x8237F460, 0x41990008);
        WriteInt(0x8237F464, 0x39600000);
        WriteInt(0x8237F468, 0x2F0B000C);
        WriteInt(0x8237F46C, 0x4BFACF68);

        WriteInt(0x8237F480, 0x818700E0);
        WriteInt(0x8237F484, 0x3D408238);
        WriteInt(0x8237F488, 0x7D4A6214);
        WriteInt(0x8237F48C, 0x898AF300);
        WriteInt(0x8237F490, 0x81490438);
        WriteInt(0x8237F494, 0x2F0C0000);
        WriteInt(0x8237F498, 0x419A0008);
        WriteInt(0x8237F49C, 0x39400000);
        WriteInt(0x8237F4A0, 0x4BFB131C);

        WriteInt(0x8237F4C0, 0x819F00E0);
        WriteInt(0x8237F4C4, 0x3D008238);
        WriteInt(0x8237F4C8, 0x7D086214);
        WriteInt(0x8237F4CC, 0x8988F320);
        WriteInt(0x8237F4D0, 0x2F0C0000);
        WriteInt(0x8237F4D4, 0x419A0008);
        WriteInt(0x8237F4D8, 0x39600001);
        WriteInt(0x8237F4DC, 0x5569063E);
        WriteInt(0x8237F4E0, 0x4BFAF8C0);

        WriteInt(0x823327C4, 0x4804CC3C);
        WriteInt(0x8232C3D0, 0x48053070);
        WriteInt(0x823307B8, 0x4804ECC8);
        WriteInt(0x8232ED9C, 0x48050724);
    }

    clearPerPlayerPatches()
    {
        index = self getEntityNumber();
        WriteByte(0x8237F300 + index, 0);
        WriteByte(0x8237F320 + index, 0);
        WriteInt(0x8237F340 + (index * 4), 0);
    }

    ServerSettings()
    {
        //Elevators
        WriteShort(0x823344E8, 0x4800);
        addresses = [0x82338278, 0x8233841C, 0x8233855C];
        for( i = 0; i < addresses.size; i++ ) 
        WriteInt(addresses[i], 0x60000000);

        //Bounces
        WriteInt(0x82336E10, 0x60000000);
        WriteInt(0x8235F724, 0x60000000);
        WriteInt(0x8235F684, 0x60000000);

        //Wallbang Everything
        WriteInt(0x822711D0, 0x3D200200);
        WriteInt(0x822711DC, 0x61290000);
    }

    modifyPlayerDamage(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex)
    {
        /*
        Always:
        players with menu access do max damage
        bots cant kill players

        Private match:
        people with menu access cant knife kill

        Online Specific:
        no fall damage in snd
        */

        if(!isDefined(eAttacker) || !isPlayer(eAttacker))
        {
            if(sMeansOfDeath == "MOD_FALLING" && level.currentGametype == "sd")
                iDamage = 0;

            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        dist = GetDistance(self, eAttacker);

        inAirRequired = (isDefined(level.inAirRequired) && level.inAirRequired);
        lastKill_minDist = (isDefined(level.lastKill_minDist) && dist > level.lastKill_minDist);
        isSelfDamage = (eAttacker == self || sMeansOfDeath == "MOD_SUICIDE" || sMeansOfDeath == "MOD_GRENADE_SPLASH");

        if(isDefined(eAttacker.pers["isBot"]) && eAttacker.pers["isBot"] && !(isDefined(self.pers["isBot"]) && self.pers["isBot"]))
            return;

        if(level.currentGametype == "dm")
        {
            if(eAttacker hasMenu() && !isSelfDamage && sMeansOfDeath != "MOD_MELEE" && isDamageWeapon(sWeapon))
                iDamage = 999;

            if(!level.rankedMatch && !isSelfDamage)
            {
                if(sMeansOfDeath == "MOD_GRENADE" || sMeansOfDeath == "MOD_GRENADE_SPLASH")
                    iDamage = 0;

                if(eAttacker hasMenu() && eAttacker.kills == 24)
                {
                    if(eAttacker getplayercustomdvar("showDistance") == "1" && isDamageWeapon(sWeapon))
                        eAttacker iprintln("[^1" + dist + "m^7]");

                    validWeapon = isDamageWeapon(sWeapon);
                    validAir = (!inAirRequired || !eAttacker isOnGround());

                    if(isDamageWeapon(sWeapon) && lastKill_minDist && validAir)
                        iDamage = 999;
                    
                    else
                    {
                        iDamage = 0;
                        eAttacker iprintlnbold("^7You ^1must ^7be in air and exceed ^1" + level.lastKill_minDist + "m^7!");
                    }
                }
            }

            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        else if(level.currentGametype == "sd")
        {
            if(!isDefined(eAttacker) || !isPlayer(eAttacker) || eAttacker == self)
                if(sMeansOfDeath == "MOD_FALLING") iDamage = 0;

            

            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        else if(level.currentGametype == "war")
        {
            

            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
    }

    isdamageweapon(sweapon)
    {
        if(!IsDefined(sweapon))
            return 0;

        sub = strTok(sWeapon,"_");

        switch(sub[0])
        {
            case "m40a3":
            case "m21":
            case "dragunov":
            case "remington700":
            case "barrett":
            case "m14":
            case "g3":
                return 1;
        
            default: return 0;
        }
    }

    finalKillcamWatch()
    {
        level endon("game_ended");

        level.modifyKilledCallback = level.callbackPlayerKilled;
        level.callbackPlayerKilled = ::modifyPlayerKilled;

        for(;;)
        {
            if(!isDefined(level.onEndGame) || level.onEndGame != ::modifyOnEndGame)
            {
                level.modifyOnEndGame = level.onEndGame;
                level.onEndGame = ::modifyOnEndGame;
            }
            wait 1;
        }
    }

    modifyPlayerKilled(eInflictor, attacker, iDamage, sMeansOfDeath, sWeapon, vDir, sHitLoc, psOffsetTime, deathAnimDuration)
    {
        if(isDefined(attacker) && isPlayer(attacker) && attacker != self)
        {
            level.finalKillcam = spawnStruct();
            level.finalKillcam.attacker = attacker;
            level.finalKillcam.attackerNum = attacker getEntityNumber();
            level.finalKillcam.attackerName = attacker.name;
            level.finalKillcam.weapon = sWeapon;
            level.finalKillcam.offsetTime = psOffsetTime;
            level.finalKillcam.time = getTime();
        }

        self [[level.modifyKilledCallback]](eInflictor, attacker, iDamage, sMeansOfDeath, sWeapon, vDir, sHitLoc, psOffsetTime, deathAnimDuration);
    }

    modifyOnEndGame(winner)
    {
        if(!isDefined(level.finalKillcamPlayed) && isDefined(level.finalKillcam) && isDefined(level.finalKillcam.attacker))
        {
            level.finalKillcamPlayed = true;
            kc = level.finalKillcam;
            level.finalKillcam = undefined;

            kc.title = "Game Winning Kill";
            if(level.roundLimit > 1 && !maps\mp\gametypes\_globallogic::hitRoundLimit() && !maps\mp\gametypes\_globallogic::hitScoreLimit())
                kc.title = "Round Winning Kill";

            level.postRoundTime = 1;
            level.finalKillcamActive = true;
            level thread holdEndGameNotifies();
            level thread finalKillcamSequence(kc);
        }

        if(isDefined(level.modifyOnEndGame))
            [[level.modifyOnEndGame]](winner);
    }

    holdEndGameNotifies()
    {
        while(isDefined(level.finalKillcamActive))
        {
            players = level.players;
            for(i = 0; i < players.size; i++)
                players[i].doingNotify = true;
            wait 0.05;
        }

        players = level.players;
        for(i = 0; i < players.size; i++)
            players[i].doingNotify = false;
    }

    finalKillcamSequence(kc)
    {
        wait 9;

        level.finalKillcamViewers = 0;
        players = level.players;
        for(i = 0; i < players.size; i++)
        {
            if(isDefined(players[i].pers["isBot"]) && players[i].pers["isBot"])
                continue;

            level.finalKillcamViewers++;
            players[i] thread playFinalKillcam(kc);
        }

        level thread finalKillcamSlowMotion(4.5);

        waited = 0;
        while(level.finalKillcamViewers > 0 && waited < 15)
        {
            wait 0.05;
            waited += 0.05;
        }

        setDvar("timescale", "1");
        level.finalKillcamActive = undefined;
    }

    finalKillcamSlowMotion(delay)
    {
        wait (delay - 0.1);

        setDvar("timescale", ".3");
        players = level.players;
        for(i = 0; i < players.size; i++)
            players[i] setClientDvar("timescale", ".3");

        wait 1.7;

        setDvar("timescale", "1");
        players = level.players;
        for(i = 0; i < players.size; i++)
            players[i] setClientDvar("timescale", "1");
    }

    playFinalKillcam(kc)
    {
        camtime = 5;
        postdelay = 2;
        predelay = (getTime() - kc.time) / 1000;

        self allowSpectateTeam("allies", true);
        self allowSpectateTeam("axis", true);
        self allowSpectateTeam("freelook", true);
        self allowSpectateTeam("none", true);

        self.sessionstate = "spectator";
        self.spectatorclient = kc.attackerNum;
        self.killcamentity = -1;
        self.archivetime = camtime + predelay;
        self.killcamlength = camtime + postdelay;
        self.psoffsettime = 0;
        self.killcam = true;

        wait 0.05;

        hud = [];
        if(isDefined(self))
        {
            hud[0] = self finalKillcamBar(0);
            hud[1] = self finalKillcamBar(420);

            hud[2] = newClientHudElem(self);
            hud[2].archived = false;
            hud[2].x = 0;
            hud[2].y = 0;
            hud[2].alignX = "center";
            hud[2].alignY = "middle";
            hud[2].horzAlign = "center";
            hud[2].vertAlign = "top";
            hud[2].sort = 1;
            hud[2].font = "objective";
            hud[2].fontscale = 2.25;
            hud[2].foreground = true;
            hud[2] setText(kc.title);

            hud[3] = newClientHudElem(self);
            hud[3].archived = false;
            hud[3].x = 0;
            hud[3].y = 5;
            hud[3].alignX = "center";
            hud[3].alignY = "bottom";
            hud[3].horzAlign = "center_safearea";
            hud[3].vertAlign = "bottom";
            hud[3].sort = 1;
            hud[3].font = "objective";
            hud[3].fontscale = 1.5;
            hud[3].foreground = true;
            hud[3] setText(kc.attackerName);

            wait (camtime + postdelay - 0.05);
        }

        for(i = 0; i < hud.size; i++)
        {
            if(isDefined(hud[i]))
                hud[i] destroy();
        }

        if(isDefined(self))
        {
            self.killcam = undefined;
            self.spectatorclient = -1;
            self.killcamentity = -1;
            self.archivetime = 0;
            self.psoffsettime = 0;
        }

        level.finalKillcamViewers--;
    }

    finalKillcamBar(y)
    {
        bar = newClientHudElem(self);
        bar.elemType = "shader";
        bar.archived = false;
        bar.x = 0;
        bar.y = y;
        bar.horzAlign = "fullscreen";
        bar.vertAlign = "fullscreen";
        bar.sort = 0;
        bar.foreground = true;
        bar.color = (.15, .15, .15);
        bar.alpha = 0.5;
        bar setShader("white", 640, 60);
        return bar;
    }
