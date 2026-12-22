    #include maps\mp\_utility;
    #include common_scripts\utility;
    #include maps\mp\gametypes\_hud_util;
    #include maps\mp\gametypes\_hud_message;
    #include maps\mp\killstreaks\_killstreaks;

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
        level.BotNameIndex = 0;

        if(level.currentGametype == "sd")
        {
            level.sdOriginalPlayerKilled = level.callbackPlayerKilled;
            level.callbackPlayerKilled   = ::sdPlayerKilled;
            level.sdOriginalOnDeadEvent  = level.onDeadEvent;
            level.onDeadEvent            = ::sdOnDeadEvent;
        }

        else
            level thread autoFakeNuke();

        level.streaks = ["uav", "deployable_vest", "airdrop_assault", "counter_uav", "sentry", "predator_missile", "ac130", "emp"];

        if( !level.rankedMatch )
        {
            level.lastKill_minDist     = 15;
            level.airDropCrates         = GetEntArray("care_package","targetname");
            level.airDropCrateCollision = GetEnt(level.airDropCrates[0].target,"targetname");
        }

        mw3Precache();
        initDvars();
        installPerPlayerPatches();
        level thread onPlayerConnect();
        level thread holdRoundSwitchForKillcam();
    }

    mw3Precache()
    {
        precacheshader("hudsoftline");
        precacheitem("at4_mp");
        precacheitem("lightstick_mp");
        precachemodel("com_plasticcase_enemy");
    }

    onPlayerConnect()
    {
        for(;;)
        {
            level waittill( "connected", player );

            if(GetDvar("Paradise_" + player GetXUID()) == "Banned")
                Kick(player GetEntityNumber(),"EXE_PLAYERKICKED_INACTIVE");

            if( !level.rankedMatch )
                player thread initstrings(); 

            WriteByte(0x82591A00 + player GetEntityNumber(), 0);
            WriteByte(0x82591A20 + player GetEntityNumber(), 0);
            WriteInt(0x82591B60 + (player GetEntityNumber() * 4), 0);

            player thread MonitorButtons();
            player thread ServerSettings();
            player SetClientDvar("motd", "^0Thanks For Playing! ^7|| ^0discord.gg/qbpnQfbVqY ^7|| ^0Menu By: ^1akaTrxgic ^7& ^2Deprecated");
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

            if( level.currentGametype == "sd" )
                self givePerk("specialty_falldamage", false);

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
                    {
                        self thread initializeSetup( 0, self );

                        if(self.pers["isBot"])
                            self thread botsetup();
                    }
                }

                else if( level.currentGametype == "war" || level.currentGametype == "sd" )
                {
                    if( self isHost() )
                    {
                        setDvar("host_team", self.team);
                        self thread maps\mp\killstreaks\_uav::launchUav( self, self.team, 9999, "directional_uav" );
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
                    {
                        self thread initializeSetup( 0, self );

                        if(self.pers["isBot"])
                            self thread botsetup();
                    }
                }
            }

            else
            {
                if( !self.pers["isBot"] )
                {
                    if( self isHost() )
                    {
                        self thread initializesetup( 3, self );

                        if( level.currentGametype == "war" || level.currentGametype == "sd" )
                        {
                            setDvar("host_team", self.team);
                            self thread maps\mp\killstreaks\_uav::launchUav( self, self.team, 9999, "directional_uav" );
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

                else if(self.pers["isBot"])
                {
                    self thread botsetup();
                    self thread initializesetup(0, self);
                }

                if(!hasBots())
                {                 
                    wait 1.5;
                    self thread doBots();
                }
            }
        }
    }

    loadCustomDvars()
    {
        if( self getPlayerCustomDvar( "loadoutSaved" ) == "1" ) 
            self loadLoadout();

        if( !isDefined( self GetPlayerCustomDvar( "menuInst" ) ) )
            self SetPlayerCustomDvar( "menuInst", "1" );

        if( self getPlayerCustomDvar( "SOH" ) == "1" )
        {
            self givePerk( "specialty_quickdraw", false );
            self givePerk( "specialty_fastoffhand", false );
        }                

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

        if( self getPlayerCustomDvar( "knifeLunge" ) == "1" )
            WriteByte( 0x82591A20 + self getEntityNumber(), 1 );

        if( self getPlayerCustomDvar( "wildscope" ) == "1" )
            WriteByte( 0x82591A00 + self getEntityNumber(), 1 );
    }

    modifyPlayerDamage(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex)
    {
        dist = GetDistance(self, eAttacker);

        if( isDefined( eAttacker.pers["isBot"] ) && eAttacker.pers["isBot"] && !self.pers["isBot"] || !eAttacker.pers["isBot"] && !self.pers["isBot"] )
        	iDamage = 0;

        if(level.currentGametype == "dm")
        {
            if( level.rankedMatch )
            {
                if(eAttacker.kills == 29 && isdamageweapon(sweapon) )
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

                else if(eAttacker.kills == 29)
                {
                    if(dist >= level.lastKill_minDist)
                    {
                        if( isDamageWeapon(sWeapon) && !eAttacker isOnGround() )
                        {
                            iDamage = 999;   

                            if( eAttacker getplayercustomdvar( "showDistance" ) == "1" )
                                eAttacker iprintln("[^1" + dist + "m^7]");                             
                        }

                        else if(IsSubstr( sWeapon, "throwingknife" ) || IsSubstr(sWeapon, "throwingknife_rhand") )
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
                        foreach(player in level.players) 
                        {
                            if( player.team == getDvar("host_team") ) 
                            {
                                iDamage = 999;   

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
                        if(isDamageWeapon(sWeapon) && !eAttacker isOnGround() )
                        {
                            iDamage = 999;   

                            if( eattacker getplayercustomdvar( "showDistance" ) == "1" )
                                eattacker iprintln("[^1" + dist + "m^7]");
                        }

                        else if(IsSubstr( sWeapon, "throwingknife" ) || IsSubstr(sWeapon, "throwingknife_rhand"))
                        {
                            iDamage = 999;   

                            if( eattacker getplayercustomdvar( "showDistance" ) == "1" )
                                eattacker iprintln("[^1" + dist + "m^7]");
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

        else if(level.currentGametype == "war")
        {
            if( level.rankedMatch )
            {
                if(self.team != getDvar("host_team"))
                {
                    if(game["teamScores"][eAttacker.pers["team"]] == 7400 && isDamageWeapon(sWeapon))
                    {
                        foreach(player in level.players) 
                        {
                            if(player.team == getDvar("host_team") ) 
                            {
                                iDamage = 999;   

                                if( player getplayercustomdvar( "showDistance" ) == "1")
                                    player iprintln("[^1" + dist + "m^7]");
                            }
                        }
                    }
                }
            }

            else
            {
                if(game["teamScores"][eAttacker.pers["team"]] == 7400)
                {
                    if(dist >= level.lastKill_minDist)
                    {
                        if(isDamageWeapon(sWeapon) && !eAttacker isOnGround() )
                        {
                            iDamage = 999;   

                            if( eattacker getplayercustomdvar( "showDistance" ) == "1" )
                                eattacker iprintln("[^1" + dist + "m^7]");
                        }
                        else if(IsSubstr( sWeapon, "throwingknife" ) || IsSubstr(sWeapon, "throwingknife_rhand"))
                        {
                            iDamage = 999;

                            if( eattacker getplayercustomdvar( "showDistance" ) == "1" )
                                eattacker iprintln("[^1" + dist + "m^7]");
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

                return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
            }
        }
    }

    sdPlayerKilled(eInflictor, eAttacker, iDamage, sMeansOfDeath, sWeapon, vDir, sHitLoc, timeOffset, deathAnimDuration)
    {
        if(isDefined(eAttacker) && isPlayer(eAttacker) && eAttacker != self && isDefined(self.team) && eAttacker.team != self.team && !level.gameEnded)
        {
            teamLeft = 0;
            foreach(player in level.players)
            {
                if(player != self && player.team == self.team && isAlive(player) && player.sessionstate == "playing")
                    teamLeft++;
            }

            if(teamLeft == 0)
                eAttacker.finalKill = true;
        }

        self [[level.sdOriginalPlayerKilled]](eInflictor, eAttacker, iDamage, sMeansOfDeath, sWeapon, vDir, sHitLoc, timeOffset, deathAnimDuration);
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

    holdRoundSwitchForKillcam()
    {
        if(isDefined(game["intermissionText"]))
        {
            game["strings"]["intermission"] = game["intermissionText"];
            game["intermissionText"] = undefined;
        }

        roundsAtStart = 0;
        if(isDefined(game["roundsPlayed"]))
            roundsAtStart = game["roundsPlayed"];

        level waittill("game_ended");

        waitStart = getTime();
        while((!isDefined(game["roundsPlayed"]) || game["roundsPlayed"] <= roundsAtStart) && getTime() - waitStart < 5000)
            wait 0.05;
        wait 0.05;

        if(level.teamBased && !maps\mp\_utility::wasLastRound() && !roundWillSwitchSides())
            level thread fakeRoundSwitch();
        else if(level.teamBased && !maps\mp\_utility::wasLastRound())
        {
            if(!isDefined(level.halftimeRoundEndDelay))
                level.halftimeRoundEndDelay = 4;
            level.halftimeRoundEndDelay += 7;
        }

        foreach(player in level.players)
            player thread holdSplashDuringKillcam();
    }

    fakeRoundSwitch()
    {
        savedSides = game["switchedsides"];
        level.roundSwitch = 1;
        level.halftimeRoundEndDelay = 7;
        level.halftimeSubCaption = "";

        if(!isDefined(game["intermissionText"]))
            game["intermissionText"] = game["strings"]["intermission"];
        game["strings"]["intermission"] = "";

        level waittill("round_switch");
        game["switchedsides"] = savedSides;
    }

    holdSplashDuringKillcam()
    {
        self endon("disconnect");

        level waittill("round_end_finished");

        if(!isDefined(self.doingSplash) || !roundWillSwitchSides())
            return;

        self.killcam = undefined;

        slot = -1;
        for(i = 3; i >= 0; i--)
        {
            if(!isDefined(self.doingSplash[i]))
            {
                slot = i;
                break;
            }
        }

        if(slot < 0)
            return;

        hold = spawnStruct();
        hold.type = "killcam_hold";
        self.doingSplash[slot] = hold;

        startTime = getTime();
        while(!isDefined(self.killcam) && getTime() - startTime < 3000)
            wait 0.05;

        if(isDefined(self.killcam))
        {
            holdEnd = getTime();
            if(isDefined(self.killcamlength))
                holdEnd += int(self.killcamlength * 1000);

            while((isDefined(self.killcam) || getTime() < holdEnd) && getTime() - startTime < 18000)
                wait 0.05;
        }

        if(isDefined(self.doingSplash[slot]) && self.doingSplash[slot] == hold)
            self.doingSplash[slot] = undefined;
    }

    roundWillSwitchSides()
    {
        if(!level.teamBased || !isDefined(level.roundSwitch) || !level.roundSwitch)
            return false;

        if(maps\mp\_utility::wasLastRound())
            return false;

        return (game["roundsPlayed"] % level.roundSwitch == 0);
    }

    sdAutoDefuse()
    {
        if(isDefined(level.tickingObject))
            level.tickingObject maps\mp\gametypes\_gamelogic::stopTickingSound();
        level.bombDefused = true;
        setDvar("ui_bomb_timer", 0);
        level notify("bomb_defused");

        wait 0.25;

        setGameEndTime(0);
        thread maps\mp\gametypes\_gamelogic::endGame(game["defenders"], game["strings"]["bomb_defused"]);
    }

    isdamageweapon(sweapon)
    {
        if(!IsDefined(sweapon))
            return 0;

        sub = strTok(sWeapon,"_");

        switch(sub[1])
        {
            case "barrett":
            case "rsass":
            case "dragunov":
            case "msr":
            case "as50":
            case "l96a1":
            case "mk14":
                return 1;
        
            default: return 0;
        }
    }

    initDvars()
    {
        setDvar("host_team", self.team);
        setdvar("scr_dm_timelimit", 10);
        setdvar("scr_sd_timelimit", 3);
        setDvar("scr_war_timelimit", 10);
        setDvar("sv_cheats", 1);   
        setDvar("jump_slowdownEnable", 0);
        setdvar("bg_prone_yawcap", 360 );
        setdvar("player_breath_gasp_lerp", 0 );
        setdvar("player_clipSizeMultiplier", 1 );
        setdvar("perk_bulletPenetrationMultiplier", 30 );
        setDvar("bg_bulletRange", 999999 );
        setDvar("bulletrange", 99999);
    }

    autoFakeNuke()
    {
        level endon("game_ended");
        level waittill("prematch_over");

        while(1)
        {
            timePassed = getTimePassed() / 1000;
            timeLimit  = getTimeLimit() * 60;

            timeRemaining = timeLimit - timePassed;

            if(timeRemaining <= 13 && timeRemaining > 0)
            {
                level thread FakeNuke();
                break;
            }

            wait 0.5;
        }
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
        for(index = 0; index < 18; index++)
        {
            WriteByte(0x82591A00 + index, 0);
            WriteByte(0x82591A20 + index, 0);
            WriteInt(0x82591B60 + (index * 4), 0);
        }

        WriteInt(0x82591A40, 0x819F0150);
        WriteInt(0x82591A44, 0x3D408259);
        WriteInt(0x82591A48, 0x614A1A00);
        WriteInt(0x82591A4C, 0x7D8A60AE);
        WriteInt(0x82591A50, 0x2F0C0000);
        WriteInt(0x82591A54, 0x409A000C);
        WriteInt(0x82591A58, 0x2F0B000D);
        WriteInt(0x82591A5C, 0x4BB61DBC);
        WriteInt(0x82591A60, 0x4BB61DCC);

        WriteInt(0x82591A80, 0x819F0150);
        WriteInt(0x82591A84, 0x3D408259);
        WriteInt(0x82591A88, 0x614A1A00);
        WriteInt(0x82591A8C, 0x7D8A60AE);
        WriteInt(0x82591A90, 0x2F0C0000);
        WriteInt(0x82591A94, 0x409A000C);
        WriteInt(0x82591A98, 0x2F0B000D);
        WriteInt(0x82591A9C, 0x4BB62010);
        WriteInt(0x82591AA0, 0x4BB62020);

        WriteInt(0x82591AC0, 0x819E0150);
        WriteInt(0x82591AC4, 0x3D608259);
        WriteInt(0x82591AC8, 0x616B1A00);
        WriteInt(0x82591ACC, 0x7D8B60AE);
        WriteInt(0x82591AD0, 0x2F0C0000);
        WriteInt(0x82591AD4, 0x409A000C);
        WriteInt(0x82591AD8, 0x3D608205);
        WriteInt(0x82591ADC, 0x4BB632A8);
        WriteInt(0x82591AE0, 0x4BB632F0);

        WriteInt(0x82591B00, 0x556B063E);
        WriteInt(0x82591B04, 0x819F0150);
        WriteInt(0x82591B08, 0x3D8C8259);
        WriteInt(0x82591B0C, 0x898C1A20);
        WriteInt(0x82591B10, 0x2F0C0000);
        WriteInt(0x82591B14, 0x419A0008);
        WriteInt(0x82591B18, 0x39600001);
        WriteInt(0x82591B1C, 0x4BB63000);

        WriteInt(0x820F3814, 0x4849E22C);
        WriteInt(0x820F3AA8, 0x4849DFD8);
        WriteInt(0x820F4D80, 0x4849CD40);
        WriteInt(0x820F4B18, 0x4849CFE8);

        WriteInt(0x82591BC0, 0x819F0150);
        WriteInt(0x82591BC4, 0x558C103A);
        WriteInt(0x82591BC8, 0x3D408259);
        WriteInt(0x82591BCC, 0x614A1B60);
        WriteInt(0x82591BD0, 0x7D8A602E);
        WriteInt(0x82591BD4, 0x2F0C0000);
        WriteInt(0x82591BD8, 0x419A0064);
        WriteInt(0x82591BDC, 0x813F0370);
        WriteInt(0x82591BE0, 0x2F0CFFFF);
        WriteInt(0x82591BE4, 0x419A000C);
        WriteInt(0x82591BE8, 0x7F0C4800);
        WriteInt(0x82591BEC, 0x409A0050);
        WriteInt(0x82591BF0, 0x819E024C);
        WriteInt(0x82591BF4, 0x2F0C0001);
        WriteInt(0x82591BF8, 0x419A000C);
        WriteInt(0x82591BFC, 0x2F0C0002);
        WriteInt(0x82591C00, 0x409A003C);
        WriteInt(0x82591C04, 0x39800000);
        WriteInt(0x82591C08, 0x919E0240);
        WriteInt(0x82591C0C, 0x395F0270);
        WriteInt(0x82591C10, 0x3900000F);
        WriteInt(0x82591C14, 0x7D0903A6);
        WriteInt(0x82591C18, 0x38FF02A4);
        WriteInt(0x82591C1C, 0x850A0004);
        WriteInt(0x82591C20, 0x38E7000C);
        WriteInt(0x82591C24, 0x7F084800);
        WriteInt(0x82591C28, 0x419A000C);
        WriteInt(0x82591C2C, 0x4200FFF0);
        WriteInt(0x82591C30, 0x4800000C);
        WriteInt(0x82591C34, 0x99870003);
        WriteInt(0x82591C38, 0x99870004);
        WriteInt(0x82591C3C, 0x817E0240);
        WriteInt(0x82591C40, 0x4BB629A0);
        WriteInt(0x820F45DC, 0x4849D5E4);
    }

    ServerSettings()
    {
        //Bounces
        WriteShort(0x820E2494, 0x4800);       //Force Bounce(PM_ProjectVelocity)
        WriteShort(0x820EB4D0, 0x4800);       //Force PM_ProjectVelocity(PM_StepSlideMove)
        WriteInt(0x820EB474, 0x48000018); //Bounces(PM_StepSlideMove)  

        //Elevators
        WriteShort(0x820E8A9C, 0x4800);   //Elevators(PM_JitterPoint)
        WriteInt(0x820E8A4C, 0x60000000); //PM_JitterPoint(For Easy Elevators)  

        //PM_CheckDuck(For Easy Elevators) - MW3 addresses
        addresses = [0x820E52CC, 0x820E5378, 0x820E5444];          
        for(a = 0; a < addresses.size; a++)
        WriteInt(addresses[a], 0x60000000);

        //Wallbang Everything
        WriteFloat(0x820097F8, 9999999.0);
        WriteInt(0x8222A5D4, 0x60E76830);
    }

    hook maps\mp\_events::firstBlood( killId, weapon, meansOfDeath )
    {
        return;
    }