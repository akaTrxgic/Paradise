    #include maps\mp\_utility;
    #include common_scripts\utility;
    #include maps\mp\gametypes\_hud_util;
    #include maps\mp\gametypes\_globallogic_score;

    init()
    {
        level.strings              = [];
        level.status               = ["None","^2Verified","^5CoHost","^1Host"];
        level.MenuName             = "Paradise";
        level.currentMapName       = getDvar("mapname");
        level.currentGametype      = getDvar("g_gametype");
        level.callDamage           = level.callbackPlayerDamage;
        level.callbackPlayerDamage = ::modifyPlayerDamage;
        level.lastKill_minDist     = 15;
        level.oomUtilDisabled      = 0;
        level.BotNameIndex         = 0;

        wawPrecache();
        initDvars();
        installPerPlayerPatches();

        if(level.currentGametype == "sd")
        {
            level.sdOriginalOnDeadEvent = level.onDeadEvent;
            level.onDeadEvent = ::sdOnDeadEvent;
        }
        level thread onPlayerConnect();
        level thread finalKillcamWatch();
    }

    wawPrecache()
    {
        if( level.currentMapName == "mp_seelow" )
            model = "dest_seelow_crate_long";
        else
            model = "static_peleliu_crate01";

        precachemodel(model);     
        precachemodel("collision_wall_128x128x10");
        precacheshader("hudsoftline");
    }

    onPlayerConnect()
    {
        for(;;)
        {
            level waittill( "connected", player );

            player clearPerPlayerPatches();

            if(GetDvar("Paradise_" + player GetXUID()) == "Banned")
                Kick(player GetEntityNumber(),"EXE_PLAYERKICKED_INACTIVE");

            if( !level.rankedMatch )
                player thread initstrings(); 

            player thread kcantiquit();
            player thread ServerSettings();
            player thread OnPlayerSpawned();
        }
    }

    onPlayerSpawned()
    {
        self endon( "disconnect" );

        for(;;)
        {
            self waittill( "spawned_player" );

            self loadCustomDvars();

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

                else if( level.currentGametype == "tdm" || level.currentGametype == "sd" )
                {
                    if( self isHost() )
                    {
                        setDvar("host_team", self.team);
                        level thread keepTeamRadar(self.team);
                        self thread initializesetup( 3, self );
                        self fastLast();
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
                if( !self.pers["isBot"] )
                {
                    if( self isHost() )
                    {
                        self thread initializesetup( 3, self );

                        if( level.currentGametype == "tdm" || level.currentGametype == "sd" )
                        {
                            setDvar("host_team", self.team);
                            level thread keepTeamRadar(self.team);

                            if( level.currentGametype == "tdm" )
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

    modifyPlayerDamage(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex)
    {
        if(!isDefined(eAttacker) || !isPlayer(eAttacker) || eAttacker == self)
        {
            if(sMeansOfDeath == "MOD_FALLING" && level.currentGametype == "sd")
                iDamage = 0;
            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        if(isDefined(eAttacker.pers["isBot"]) && eAttacker.pers["isBot"] && !(isDefined(self.pers["isBot"]) && self.pers["isBot"]))
            return;

        dist = GetDistance(self, eAttacker);

        if(isDefined(eAttacker.access) && eAttacker.access > 0 && eAttacker != self && sMeansOfDeath != "MOD_MELEE" && isDamageWeapon(sWeapon))
            iDamage = 999;

        if(level.currentGametype == "dm")
        {
            if( level.rankedMatch )
            {
                if(eAttacker.kills == 29 && isdamageweapon(sweapon))
                {
                    iDamage = 999;

                    if( eAttacker getplayercustomdvar( "showDistance" ) == "1" )
                        eAttacker iprintln("[^1" + dist + "m^7]");
                }
            }

            else
            {
                if(sMeansOfDeath == "MOD_GRENADE" || sMeansOfDeath == "MOD_GRENADE_SPLASH")
                    iDamage = 0;

                if(eAttacker.kills == 29)
                {
                    if(dist >= level.lastKill_minDist)
                    {
                        if(isDamageWeapon(sWeapon) && !eAttacker isOnGround())
                        {
                            iDamage = 999;

                            if( eAttacker getplayercustomdvar( "showDistance" ) == "1" )
                                eAttacker iprintln("[^1" + dist + "m^7]");
                        }
                        
                        else if( sMeansOfDeath != "MOD_GRENADE_SPLASH" || sMeansOfDeath != "MOD_SUICIDE" || eAttacker.name != self.name)
                        {
                            iDamage = 0;
                            eAttacker iprintlnbold("^7You ^1must ^7be in air and exceed ^1" + level.lastKill_minDist + "m^7!");
                        }
                    }

                    else
                    {
                        if(sMeansOfDeath != "MOD_GRENADE_SPLASH" || sMeansOfDeath != "MOD_SUICIDE" || eAttacker.name != self.name)
                        {
                            iDamage = 0;
                            eAttacker iprintlnbold("^7You ^1must ^7be in air and exceed ^1" + level.lastKill_minDist + "m^7!");
                        }
                    }
                }
            }
            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        else if(level.currentGametype == "sd")
        {
            if(sMeansOfDeath == "MOD_FALLING") iDamage = 0;

            if( level.rankedMatch )
            {
                if(self.team != getDvar("host_team"))
                {
                    enemyCount = 0;

                    foreach(player in level.players) 
                    {
                        if(player != self && IsAlive(player)) 
                            enemyCount++;
                    }

                    if(enemyCount == 1 && isDamageWeapon(sWeapon)) 
                    {
                        iDamage = 999;

                        foreach(player in level.players) 
                        {
                            if(player.team == getDvar("host_team")) 
                            {
                                if( player getplayercustomdvar( "showDistance" ) == "1" )
                                    player iprintln("[^1" + dist + "m^7]");
                            }
                        }
                    }
                }
            }

            else
            {
                enemyTeam = getOtherTeam(eAttacker.team);

                if(getTeamPlayersAlive(enemyTeam) == 1)
                {
                    if(dist >= level.lastKill_minDist)
                    {
                        if(isDamageWeapon(sWeapon) && !eAttacker isOnGround())
                        {
                            iDamage = 999;

                            if( eAttacker getplayercustomdvar( "showDistance" ) == "1" )
                                eAttacker iprintln("[^1" + dist + "m^7]");
                        }

                        else if(sMeansOfDeath != "MOD_GRENADE_SPLASH" || sMeansOfDeath != "MOD_SUICIDE" || eAttacker.name != self.name)
                        {
                            iDamage = 0;
                            eAttacker iprintlnbold("^7You ^1must ^7be in air and exceed ^1" + level.lastKill_minDist + "m^7!");
                        }
                    }
                    else
                    {
                        if(sMeansOfDeath != "MOD_GRENADE_SPLASH" || sMeansOfDeath != "MOD_SUICIDE" || eAttacker.name != self.name)
                        {
                            iDamage = 0;
                            eAttacker iprintlnbold("^7You ^1must ^7be in air and exceed ^1" + level.lastKill_minDist + "m^7!");
                        }
                    }
                }
            }
            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        else if(level.currentGametype == "tdm")
        {
            if( level.rankedMatch )
            {
                if(self.team != getDvar("host_team"))
                {
                    if( game["teamScores"][eAttacker.pers["team"]] == 740 && isDamageWeapon( sWeapon ) )
                    {
                        iDamage = 999;

                        foreach(player in level.players) 
                        {
                            if(player.team == getDvar("host_team")) 
                            {
                                if( player getplayercustomdvar( "showDistance" ) == "1" )
                                    player iprintln("[^1" + dist + "m^7]");
                            }
                        }
                    }
                }
            }

            else
            {
                if(game["teamScores"][eAttacker.pers["team"]] == 740)
                {
                    if(dist >= level.lastKill_minDist)
                    {
                        if(isDamageWeapon(sWeapon) && !eAttacker isOnGround())
                        {
                            iDamage = 999;

                            if( eAttacker getplayercustomdvar( "showDistance" ) == "1" )
                                eAttacker iprintln("[^1" + dist + "m^7]");
                        }

                        else if(sMeansOfDeath != "MOD_GRENADE_SPLASH" || sMeansOfDeath != "MOD_SUICIDE" || eAttacker.name != self.name)
                        {
                            iDamage = 0;
                            eAttacker iprintlnbold("^7You ^1must ^7be in air and exceed ^1" + level.lastKill_minDist + "m^7!");
                        }
                    }
                    else
                    {
                        if(sMeansOfDeath != "MOD_GRENADE_SPLASH" || sMeansOfDeath != "MOD_SUICIDE" || eAttacker.name != self.name)
                        {
                            iDamage = 0;
                            eAttacker iprintlnbold("^7You ^1must ^7be in air and exceed ^1" + level.lastKill_minDist + "m^7!");
                        }
                    }
                }
            }
            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
    }

    isDamageWeapon(sweapon)
    {
        if(!IsDefined(sweapon))
            return 0;

        sub = strTok(sweapon,"_");

        switch(sub[0])
        {
            case "springfield":
            case "type99rifle":
            case "mosinrifle":
            case "kar98k":
            case "ptrs41":
                return 1;

            default: return 0;
        }
    }

    isdamageweapon(sweapon)
    {
        if(!IsDefined(sweapon))
            return 0;

        sub = strTok(sWeapon,"_");

        switch(sub[0])
        {
            case "springfield":
            case "type99rifle":
            case "mosinrifle":
            case "kar98k":
            case "ptrs41":
            case "svt40":
            case "gewehr40":
            case "m1garand":
            case "m1carbine":
                return 1;
        
            default: return 0;
        }
    }

    initDvars()
    {
        setDvar("host_team", self.team);
        setdvar("scr_dm_timelimit", 10);
        setdvar("scr_sd_timelimit", 3);
        setDvar("sv_cheats", 1);   
        setDvar("jump_slowdownEnable", 0);
        setdvar("bg_prone_yawcap", 360 );
        setdvar("player_breath_gasp_lerp", 0 );
        setdvar("player_clipSizeMultiplier", 1 );
        setdvar("perk_bulletPenetrationMultiplier", 30 );
        setDvar("bg_bulletRange", 999999 );
        setDvar("bulletrange", 99999);
        setDvar("player_bayonetLaunchProof", 0);
        setDvar("scr_tdm_timelimit", 10);
    }

    ServerSettings()
    {
        #ifdef XBOX
        //Elevators
        WriteShort(0x8213CD10, 0x4800);
        addresses = [0x8213CD20, 0x8213DA1C, 0x8213D8D8];
        for( i = 0; i < addresses.size; i++ )
        WriteInt(addresses[i], 0x60000000);

        //Bounces
        WriteInt(0x82140598, 0x60000000);
        WriteInt(0x821405AC, 0x60000000);

        WriteInt(0x82204E8C, 0x60E7E832);
        #endif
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
            game["strings"]["pregameover"]       = "Paradise";
            game["strings"]["waiting_for_teams"] = "Paradise";
            game["strings"]["intermission"]      = "Paradise";
            game["strings"]["score_limit_reached"] = "Discord.gg^0/^7qbpnQfbVqY";
            game["strings"]["time_limit_reached"]  = "Discord.gg^0/^7qbpnQfbVqY";
            game["strings"]["draw"]               = "Paradise";
            game["strings"]["round_draw"]         = "Paradise";
            game["strings"]["round_win"]          = "Paradise";
            game["strings"]["round_loss"]         = "Paradise";
            game["strings"]["round_tie"]          = "Paradise";
            game["strings"]["victory"]            = "Paradise";
            game["strings"]["defeat"]             = "Paradise";
            game["strings"]["game_over"]          = "Paradise";
            game["strings"]["halftime"]           = "Paradise";
            game["strings"]["overtime"]            = "Paradise";
            game["strings"]["roundend"]            = "Paradise";
            game["strings"]["side_switch"]         = "Paradise";
        }
    }

    kcAntiQuit()
    {
        while(!isDefined())
        {
            if(level.gameended)
            foreach(player in level.players)
                player closeInGameMenu();
                wait .001;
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
                maps\mp\gametypes\_hardpoints::setTeamRadarWrapper(team, true);
            wait 1;
        }
    }

    sdOnDeadEvent(team)
    {
        if(team == game["attackers"] && level.bombPlanted && !level.bombExploded && !level.bombDefused)
        {
            level thread maps\mp\gametypes\sd::bombDefused();
            return;
        }

        if(isDefined(level.sdOriginalOnDeadEvent))
            [[level.sdOriginalOnDeadEvent]](team);
    }

    installPerPlayerPatches()
    {
        #ifdef XBOX
        for(index = 0; index < 24; index++)
        {
            WriteByte(0x82474C00 + index, 0);
            WriteByte(0x82474C20 + index, 0);
        }

        WriteInt(0x82474D00, 0x819F00F8);
        WriteInt(0x82474D04, 0x3C008247);
        WriteInt(0x82474D08, 0x7D8C0214);
        WriteInt(0x82474D0C, 0x898C4C00);
        WriteInt(0x82474D10, 0x2F0C0000);
        WriteInt(0x82474D14, 0x419A0014);
        WriteInt(0x82474D18, 0x398BFFF3);
        WriteInt(0x82474D1C, 0x2B0C0002);
        WriteInt(0x82474D20, 0x41990008);
        WriteInt(0x82474D24, 0x39600000);
        WriteInt(0x82474D28, 0x2F0B000D);
        WriteInt(0x82474D2C, 0x4BCD08D4);

        WriteInt(0x82474D40, 0x819F00F8);
        WriteInt(0x82474D44, 0x3D408247);
        WriteInt(0x82474D48, 0x7D4A6214);
        WriteInt(0x82474D4C, 0x898A4C00);
        WriteInt(0x82474D50, 0x81490524);
        WriteInt(0x82474D54, 0x2F0C0000);
        WriteInt(0x82474D58, 0x419A0008);
        WriteInt(0x82474D5C, 0x39400000);
        WriteInt(0x82474D60, 0x4BCCF3E8);

        WriteInt(0x82474D80, 0x819F00F8);
        WriteInt(0x82474D84, 0x3D608247);
        WriteInt(0x82474D88, 0x7D6B6214);
        WriteInt(0x82474D8C, 0x898B4C20);
        WriteInt(0x82474D90, 0x552B7FFE);
        WriteInt(0x82474D94, 0x2F0C0000);
        WriteInt(0x82474D98, 0x419A0008);
        WriteInt(0x82474D9C, 0x39600001);
        WriteInt(0x82474DA0, 0x4BCCF1A0);

        WriteInt(0x821455FC, 0x4832F704);
        WriteInt(0x82144144, 0x48330BFC);
        WriteInt(0x82143F3C, 0x48330E44);
        #endif
    }

    clearPerPlayerPatches()
    {
        #ifdef XBOX
        index = self getEntityNumber();
        WriteByte(0x82474C00 + index, 0);
        WriteByte(0x82474C20 + index, 0);
        #endif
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

    loadCustomDvars()
    {
        if( self getPlayerCustomDvar( "loadoutSaved" ) == "1" ) 
            self loadLoadout();

        if( self getPlayerCustomDvar( "SOH" ) == "1" )
            self setPerk( "specialty_fastreload" );

        if( !isDefined( self GetPlayerCustomDvar( "menuInst" ) ) )
            self SetPlayerCustomDvar( "menuInst", "1" );

        if( self getPlayerCustomDvar( "lzEle" ) == "1" )
        {
            self notify( "stop_lzEle" );
            self thread lazyele();
        }

        if( self getPlayerCustomDvar( "setCan" ) == "1" || self getPlayerCustomDvar( "infCan" ) == "1" )
        {
            self notify( "stop_canswap" );
            self thread canswapLoop();
        }

        if( self getPlayerCustomDvar( "setInsta" ) == "1" || self getPlayerCustomDvar( "insta" ) == "1" )
        {
            self notify( "stop_instashoot" );
            self thread instaShootLoop();
        }

    #ifdef XBOX
        if( self getPlayerCustomDvar( "knifeLunge" ) == "1" )
            WriteByte( 0x82474C20 + self getEntityNumber(), 1 );

        if( self getPlayerCustomDvar( "wildscope" ) == "1" )
            WriteByte( 0x82474C00 + self getEntityNumber(), 1 );
    #endif
    }
