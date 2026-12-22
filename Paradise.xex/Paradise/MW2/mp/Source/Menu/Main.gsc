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

        level.streaks = ["uav", "airdrop", "counter_uav", "airdrop_sentry_minigun", "predator_missile", "precision_airstrike", "harrier_airstrike", "helicopter", "airdrop_mega", "helicopter_flares", "stealth_airstrike", "helicopter_minigun", "ac130", "emp"];

        if( !level.rankedMatch )
        {
            level.lastKill_minDist     = 15;
            level.airDropCrates         = GetEntArray("care_package","targetname");
            level.airDropCrateCollision = GetEnt(level.airDropCrates[0].target,"targetname");
            PMColor();
        }

        precacheshader("hudsoftline");
        precacheitem("lightstick_mp");
        precacheitem("deserteaglegolden_mp");
        precacheitem("throwingknife_rhand_mp");
        precachemodel("com_plasticcase_enemy");
        initDvars();
        installPerPlayerPatches();
        ServerSettings();
        level thread onPlayerConnect();
    }

    OnPlayerConnect()
    {
        for(;;)
        {
            level waittill( "connected", player );

            if(GetDvar("Paradise_" + player GetXUID()) == "Banned")
                Kick(player GetEntityNumber(),"EXE_PLAYERKICKED_INACTIVE");

            if( !level.rankedMatch )
                player thread initstrings(); 

            WriteByte(0x823C7720 + player GetEntityNumber(), 0);
            WriteByte(0x823C7A20 + player GetEntityNumber(), 0);

            player thread MonitorButtons();
            player SetClientDvar("motd", "^0Thanks For Playing! ^7|| ^0discord.gg/qbpnQfbVqY ^7|| ^0Menu By: ^1akaTrxgic ^7& ^2Deprecated");
            player thread OnPlayerSpawned();
        }
    }

    OnPlayerSpawned()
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

                else if( level.currentGametype == "war" || level.currentGametype == "sd" )
                {
                    if( self isHost() )
                    {
                        setDvar("host_team", self.team);
                        self thread initializesetup( 3, self );
                        self thread maps\mp\killstreaks\_uav::launchUAV( self, self.team, 9999, false );

                        if( level.currentGametype == "war" )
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
                        self thread initializeSetup( 0, self );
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
                            self thread maps\mp\killstreaks\_uav::launchUAV( self, self.team, 9999, false );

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
                    setDvar("testClients_doAttack", 1);
                    setDvar("testClients_doCrouch", 0);
                    setDvar("testClients_doMove", 1);
                    setDvar("testClients_doReload", 1);
                    setDvar("testClients_watchKillcam",0);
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

    modifyPlayerDamage(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex)
    {
        if(!isDefined(eAttacker) || !isPlayer(eAttacker) || eAttacker == self)
        {
            if(sMeansOfDeath == "MOD_FALLING" && level.currentGametype == "sd")
                iDamage = 0;
            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        dist = GetDistance(self, eAttacker);

        if(eAttacker.pers["isBot"] && !self.pers["isBot"])
            return;

        if(isDefined(eAttacker.access) && eAttacker.access > 0 && eAttacker != self && sMeansOfDeath != "MOD_MELEE" && isDamageWeapon(sWeapon))
            iDamage = 999;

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

        return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
    }

    isBot(player)
    {
        return isDefined(player.pers["isBot"]) && player.pers["isBot"];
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

    sdAutoDefuse()
    {
        if(isDefined(level.tickingObject))
            level.tickingObject maps\mp\gametypes\_gamelogic::stopTickingSound();
        level.bombDefused = true;
        setDvar("ui_bomb_timer", 0);
        level notify("bomb_defused");

        wait 1.5;

        setGameEndTime(0);
        thread maps\mp\gametypes\_gamelogic::endGame(game["defenders"], game["strings"]["bomb_defused"]);
    }

    isDamageWeapon(sweapon)
    {
        if(!IsDefined(sweapon))
            return 0;

        sub = strTok(sweapon,"_");

        switch(sub[0])
        {
            case "cheytac":
            case "barrett":
            case "wa2000":
            case "m21":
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
            case "fal":
            case "cheytac":
            case "barrett":
            case "wa2000":
            case "m21":
                return 1;
        
            default: return 0;
        }
    }

    PMColor()
    {
        if(!isConsole())
            return;
        WriteString( 0xA50D9218, "^0Project Paradise" );
        setRGB(0xA50D90AC, 1.0, 0.4, 0.8); // Private Match Text - pink
        setRGB(0xA50D9294, 0.9, 0.3, 0.9); // Recommend Players Colour - pinkish purple
        setRGB(0xA50D9920, 0.8, 0.2, 0.9); // Map Name Colour - soft pink-purple
        setRGB(0xA50DA9E4, 0.7, 0.1, 0.95); // Line 1 - pink-purple
        setRGB(0xA50DBB78, 0.6, 0.0, 1.0); // Line 2 - violet
        setRGB(0xA50DEDA8, 0.45, 0.1, 1.0); // Rank Colour - blue-purple
        setRGB(0xA50DF0CC, 0.3, 0.2, 1.0);  // Score Colour - blue
        setRGB(0xA50D878C, 0.2, 0.3, 1.0);  // PM Cloud Colour 1 - blue
        setRGB(0xA50D8964, 0.4, 0.4, 1.0);  // PM Cloud Colour 2 - bluish
        setRGB(0xA50D85C0, 0.6, 0.5, 1.0);  // PM Cloud Colour 3 - blue-pink blend
        setRGB(0xA50D8B34, 0.8, 0.6, 1.0);  // Mock Up Glow 1 - light purple
        setRGB(0xA50D8D0C, 0.9, 0.7, 1.0);  // Mock Up Glow 2 - soft pink-purple
        setRGB(0xA50D8EDC, 1.0, 0.8, 1.0);  // Left Side Colour - pale pink
        // setRGB(0xA50D9754, 1.0, 0.7, 1.0); // Map Background - magenta (uncomment for full gradient)
        setRGB(0xA50DC314, 0.9, 0.4, 1.0);  // Change Map Text - magenta end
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

    autoFakeNuke()
    {
        level endon("game_ended");
        level waittill("prematch_over");

        while(1)
        {
            timePassed = getTimePassed() / 1000;
            timeLimit  = getTimeLimit() * 60;

            timeRemaining = timeLimit - timePassed;

            if(timeRemaining <= 3 && timeRemaining > 0)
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
            WriteByte(0x823C7720 + index, 0);
            WriteByte(0x823C7A20 + index, 0);
        }

        WriteInt(0x823C7740, 0x819F0104); 
        WriteInt(0x823C7744, 0x3D40823C);
        WriteInt(0x823C7748, 0x614A7720); 
        WriteInt(0x823C774C, 0x7D8A60AE);
        WriteInt(0x823C7750, 0x2F0C0000);
        WriteInt(0x823C7754, 0x409A000C);
        WriteInt(0x823C7758, 0x2F0B000D);
        WriteInt(0x823C775C, 0x4BD13D04);
        WriteInt(0x823C7760, 0x4BD13D14);

        WriteInt(0x823C7780, 0x819F0104);
        WriteInt(0x823C7784, 0x3D60823C); 
        WriteInt(0x823C7788, 0x616B7720);
        WriteInt(0x823C778C, 0x7D8B60AE);
        WriteInt(0x823C7790, 0x2F0C0000);
        WriteInt(0x823C7794, 0x409A000C);
        WriteInt(0x823C7798, 0x2F0A000D);
        WriteInt(0x823C779C, 0x4BD14088);
        WriteInt(0x823C77A0, 0x4BD14098);

        WriteInt(0x823C77C0, 0x819D0104); 
        WriteInt(0x823C77C4, 0x3D40823C); 
        WriteInt(0x823C77C8, 0x614A7720); 
        WriteInt(0x823C77CC, 0x7D8A60AE);
        WriteInt(0x823C77D0, 0x2C0C0000);
        WriteInt(0x823C77D4, 0x4082000C);
        WriteInt(0x823C77D8, 0x40990008);
        WriteInt(0x823C77DC, 0x4BD16E78);
        WriteInt(0x823C77E0, 0x4BD16E80);

        WriteInt(0x823C7A80, 0x9161FFF8);
        WriteInt(0x823C7A84, 0x819F0104);
        WriteInt(0x823C7A88, 0x3D60823C);
        WriteInt(0x823C7A8C, 0x616B7A20);
        WriteInt(0x823C7A90, 0x7D8B60AE);
        WriteInt(0x823C7A94, 0x8161FFF8);
        WriteInt(0x823C7A98, 0x2C0C0000);
        WriteInt(0x823C7A9C, 0x40820010);
        WriteInt(0x823C7AA0, 0x419A0008);
        WriteInt(0x823C7AA4, 0x4BD169C0);
        WriteInt(0x823C7AA8, 0x4BD16A08);
        WriteInt(0x823C7AAC, 0x4BD169B8);

        //Hooks
        WriteInt(0x820DB45C, 0x482EC2E4);
        WriteInt(0x820DB820, 0x482EBF60);
        WriteInt(0x820DE650, 0x482E9170);
        WriteInt(0x820DE460, 0x482E9620);
    }

    hook maps\mp\_events::firstBlood( killId )
    {
        return;
    }

     ServerSettings()
    {
        //Bounces
        WriteShort(0x820D216C, 0x4800);     //Force Bounce(PM_ProjectVelocity)
        WriteInt(0x820DABE4, 0x48000018);   //Bounces(PM_StepSlideMove)

        //Elevators
        WriteShort(0x820D8360, 0x4800);   //Elevators(PM_CorrectAllSolid)
        WriteInt(0x820D8310, 0x60000000); //PM_CorrectAllSolid(For Easy Elevators)

        //PM_CheckDuck(For Easy Elevators)
        addresses = [0x820D4E74, 0x820D4F34, 0x820D5020];
        for(a = 0; a < addresses.size; a++)
        WriteInt(addresses[a], 0x60000000);

        //WallbangEverything
        WriteFloat(0x82008C98, 9999999.0);
        WriteInt(0x821CDFAC, 0x60E72830);
    }

    loadCustomDvars()
    {
        if( self getPlayerCustomDvar( "loadoutSaved" ) == "1" ) 
            self loadLoadout();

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
            WriteByte( 0x823C7A20 + self getEntityNumber(), 1 );

        if( self getPlayerCustomDvar( "wildscope" ) == "1" )
            WriteByte( 0x823C7720 + self getEntityNumber(), 1 );
    }
