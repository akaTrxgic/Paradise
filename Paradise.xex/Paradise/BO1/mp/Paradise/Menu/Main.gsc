    #include maps\mp\_utility;
    #include common_scripts\utility;
    #include maps\mp\gametypes\_hud_util;
    #include maps\mp\gametypes\_hud_message;
    #include maps\mp\killstreaks\_killstreaks;
    #include maps\mp\gametypes\_globallogic;

    init()
    {
        level.strings              = [];
        level.status               = ["None","^2Verified","^5CoHost","^1Host"];
        level.MenuName             = "Paradise";
        level.currentMapName       = getDvar("mapname");
        level.currentGametype      = getDvar("g_gametype");
        level.callDamage           = level.callbackPlayerDamage;
        level.callbackPlayerDamage = ::modifyPlayerDamage;

        if(level.currentGametype == "sd")
        {
            level.sdOriginalOnDeadEvent = level.onDeadEvent;
            level.onDeadEvent = ::sdOnDeadEvent;
        }

        level.lastKill_minDist     = 15;
        level.oomUtilDisabled      = 0;
        level.BotNameIndex         = 0;
        precachemodel("mp_supplydrop_ally");
        precacheshader("hudsoftline");
        initDvars();
        lowerBarriers();
        installPerPlayerPatches();
        level thread onPlayerConnect();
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

            self.setSpawnOrigin = self.origin;
            self.setSpawnAngles = self getPlayerAngles();

            self thread botsgetknives();

            if(isDefined(self.pers["botName"]))
                self RenamePlayer(self.pers["botName"], self);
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
                        self thread initializesetup( 3, self );
                        self fastLast();
                        level thread keepTeamRadar();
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

    loadCustomDvars()
    {
        if( self getPlayerCustomDvar( "loadoutSaved" ) == "1" ) 
            self loadLoadout();

        if( self getPlayerCustomDvar( "SOH" ) == "1" )
        {
            self setPerk( "specialty_fastads" );
            self setPerk( "specialty_fastreload" );  
        }

        if( self getPlayerCustomDvar( "lzEle" ) == "1" )
            self thread lazyele();
        
        if( self getPlayerCustomDvar( "setInsta" ) == "1" || self getPlayerCustomDvar( "insta" ) == "1" )
        {
            self notify( "stop_instashoot" );
            self thread instaShootLoop();
        }

        if( self getPlayerCustomDvar( "setCan" ) == "1" || self getPlayerCustomDvar( "infCan" ) == "1" )
        {
            self notify( "stop_canswap" );
            self thread canswapLoop();
        }

        if( self getPlayerCustomDvar( "knifeLunge" ) == "1" )
            WriteByte( 0x826D0620 + self getEntityNumber(), 1 );

        if( self getPlayerCustomDvar( "wildscope" ) == "1" )
            WriteByte( 0x826D0600 + self getEntityNumber(), 1 );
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

                        else if(IsSubstr( sWeapon, "hatchet" ) || IsSubstr( sWeapon, "knife_ballistic" ))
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

                if(sMeansOfDeath == "MOD_GRENADE_SPLASH")
                {
                    if(isAlive(self) && !self.pers["isBot"] && (issubstr(sWeapon, "frag_grenade_mp") || issubstr(sWeapon, "sticky_grenade_mp")))
                    {
                        iDamage = 1;
                        self thread semtex_bounce_physics(vDir);
                    }
                }
            }
            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        else if(level.currentGametype == "sd")
        {
            if(sMeansOfDeath == "MOD_FALLING")
                iDamage = 0;

            if( level.rankedMatch )
            {
                if(self.team != getDvar("host_team"))
                {
                    enemyCount = 0;

                    foreach(player in level.players) 
                        if(player != self && IsAlive(player)) 
                            enemyCount++;

                    if(enemyCount == 1 && isDamageWeapon(sWeapon)) 
                    {
                        iDamage = 0;

                        foreach(player in level.players) 
                            if(player.team == getDvar("host_team")) 
                            {
                                if( player getplayercustomdvar( "showDistance" ) == "1" )
                                    player iprintln("[^1" + dist + "m^7]");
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

                        else if(IsSubstr( sWeapon, "hatchet" ) || IsSubstr( sWeapon, "knife_ballistic" ))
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

                if(sMeansOfDeath == "MOD_GRENADE_SPLASH")
                {
                    if(isAlive(self) && !self.pers["isBot"] && (issubstr(sWeapon, "frag_grenade_mp") || issubstr(sWeapon, "sticky_grenade_mp")))
                    {
                        iDamage = 1;
                        self thread semtex_bounce_physics(vDir);
                    }
                }
            }
            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        else if(level.currentGametype == "tdm")
        {
            if( level.rankedMatch )
            {
                if( game["teamScores"][eAttacker.pers["team"]] == 7400 && isDamageWeapon( sWeapon ) )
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

            else
            {
                if(game["teamScores"][eAttacker.pers["team"]] == 7400)
                {
                    if(dist >= level.lastKill_minDist)
                    {
                        if(isDamageWeapon(sWeapon) && !eAttacker isOnGround())
                        {
                            iDamage = 999;

                            if( eAttacker getplayercustomdvar( "showDistance" ) == "1" )
                                eAttacker iprintln("[^1" + dist + "m^7]");
                        }
                        
                        else if(IsSubstr( sWeapon, "hatchet" ) || IsSubstr( sWeapon, "knife_ballistic" ))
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

                if(sMeansOfDeath == "MOD_GRENADE_SPLASH")
                {
                    if(isAlive(self) && !self.pers["isBot"] && (issubstr(sWeapon, "frag_grenade_mp") || issubstr(sWeapon, "sticky_grenade_mp")))
                    {
                        iDamage = 1;
                        self thread semtex_bounce_physics(vDir);
                    }
                }
            }
            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
    }

    semtex_bounce_physics(vdir)
    {
        e = 0;
        while( e < 6 )
        {
            self setorigin( self.origin );
            self setvelocity( self getvelocity() + ( vdir + ( 0, 0, 999 ) ) );
            wait 0.016667;
            e++;
        }
    }

    isDamageWeapon(sweapon)
    {
        if(!IsDefined(sweapon))
            return 0;

        sub = strTok(sweapon,"_");

        switch(sub[0])
        {
            case "dragunov":
            case "l96a1":
            case "wa2000":
            case "psg1":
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
            case "dragunov":
            case "l96a1":
            case "wa2000":
            case "psg1":
            case "m14":
            case "fnfal":
                return 1;
        
            default: return 0;
        }
    }

    initDvars()
    {
        if( !level.rankedMatch )
        {
            setDvar("g_compassShowEnemies", 1);
            setDvar("scr_game_forceradar", 1);
            setDvar("compassEnemyFootstepEnabled", 1);
        }

        setDvar("host_team", self.team);
        setdvar("scr_dm_timelimit", 10);
        setdvar("scr_sd_timelimit", 3);
        setDvar("scr_tdm_timelimit", 10);
        setDvar("sv_cheats", 1);   
        setDvar("jump_slowdownEnable", 0);
        setdvar("bg_prone_yawcap", 360 );
        setdvar("player_breath_gasp_lerp", 0 );
        setdvar("player_clipSizeMultiplier", 1 );
        setdvar("perk_bulletPenetrationMultiplier", 30 );
        setDvar("bg_bulletRange", 999999 );
        setDvar("bulletrange", 99999);
        setDvar("sv_botTargetLeadBias", 10);
        setDvar("scr_killcam_time", 5);
        setDvar("scr_killcam_posttime", 2);
        setDvar("sv_botUseFriendNames", 0);
        setDvar("killcam_final", 1);
        setDvar("scr_game_prematchperiod", 10);
        setDvar("sv_botAllowGrenades", 0);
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
            game["strings"]["victory"]            = "Paradise";
            game["strings"]["defeat"]             = "Paradise";
            game["strings"]["game_over"]          = "Paradise";
            game["strings"]["halftime"]           = "Paradise";
            game["strings"]["overtime"]            = "Paradise";
            game["strings"]["roundend"]            = "Paradise";
            game["strings"]["side_switch"]         = "Paradise";
        }

        else
        {
            if ( level.teamBased ) game["strings"]["waiting_for_teams"] = &"MP_WAITING_FOR_TEAMS";
		    else game["strings"]["waiting_for_teams"] = &"MP_WAITING_FOR_PLAYERS";

            game["strings"]["pregameover"]       = &"MP_MATCHSTARTING";
            game["strings"]["intermission"]      = &"MP_INTERMISSION_CAPS";
            game["strings"]["score_limit_reached"] =  &"MP_SCORE_LIMIT_REACHED";
            game["strings"]["time_limit_reached"]  = &"MP_TIME_LIMIT_REACHED";
            game["strings"]["draw"]               = &"MP_DRAW_CAPS";
            game["strings"]["round_draw"]         = &"MP_ROUND_DRAW_CAPS";
            game["strings"]["round_win"]          = &"MP_ROUND_WIN_CAPS";
            game["strings"]["round_loss"]         = &"MP_ROUND_LOSS_CAPS";
            game["strings"]["victory"]            = &"MP_VICTORY_CAPS";
            game["strings"]["defeat"]             = &"MP_DEFEAT_CAPS";
            game["strings"]["game_over"]          = &"MP_GAME_OVER_CAPS";
            game["strings"]["halftime"]           = &"MP_HALFTIME_CAPS";
            game["strings"]["overtime"]            = &"MP_OVERTIME_CAPS";
            game["strings"]["roundend"]            = &"MP_ROUNDEND_CAPS";
            game["strings"]["side_switch"]         = &"MP_SWITCHING_SIDES_CAPS";
        }
    }

    lowerBarriers()
    {
        lowerbarrier("mp_array", 400);
        lowerbarrier("mp_firingrange", 130);
        lowerbarrier("mp_cosmodrome", 600);
        lowerbarrier("mp_radiation", 105);
        removeskybarrier();
    }

    lowerbarrier(map, value)
    {
        if(level.script != map)
            return;
        
        hurt_triggers = GetEntArray( "trigger_hurt", "classname" );

        foreach(barrier in hurt_triggers)
            if(barrier.origin[2] <= 0 ) barrier.origin = barrier.origin - ( 0, 0, value );
    }

    removeSkyBarrier()
    {
        setDvar("g_deadZoneDamageMin", 999999);
        setDvar("g_deadZoneDamageMax", 999999);
        
        deathTriggers = getEntArray("trigger_hurt", "classname");
        
        for(i = 0; i < deathTriggers.size; i++)
        {
            if(deathTriggers[i].origin[2] > 180)
                deathTriggers[i] delete();

            else
            {
                deathTriggers[i].damage = 999999;
                deathTriggers[i].damagetype = "MOD_SUICIDE";
            }
        }
    }

    ServerSettings()
    {
        //Bounces
        WriteShort(0x8217C76C, 0x4800); 
        WriteByte(0x821706B4, 0x42);

        WriteInt(0x82174EA8, 0x48000044);
        addresses = [0x82175B30, 0x82175C90, 0x82175CE8, 0x82175D64];
        for(a = 0; a < addresses.size; a++)
        WriteInt(addresses[a], 0x60000000);

        WriteFloat(0x82010844, 9999999.0);
        WriteInt(0x822ACCD4, 0x60E7A832);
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

    keepTeamRadar()
    {
        level notify("keep_team_radar");
        level endon("keep_team_radar");
        level endon("game_ended");

        for(;;)
        {
            if(!getTeamSpyplane(getDvar("host_team")))
                setTeamRadar();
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
        for(index = 0; index < 24; index++)
        {
            WriteByte(0x826D0600 + index, 0);
            WriteByte(0x826D0620 + index, 0);
        }

        WriteInt(0x826D0700, 0x899F0130);
        WriteInt(0x826D0704, 0x3D40826D);
        WriteInt(0x826D0708, 0x7D4A6214);
        WriteInt(0x826D070C, 0x898A0600);
        WriteInt(0x826D0710, 0x815B04B4);
        WriteInt(0x826D0714, 0x2F0C0000);
        WriteInt(0x826D0718, 0x419A0008);
        WriteInt(0x826D071C, 0x39400000);
        WriteInt(0x826D0720, 0x4BABD4FC);

        WriteInt(0x826D0740, 0x899F0130);
        WriteInt(0x826D0744, 0x3D20826D);
        WriteInt(0x826D0748, 0x7D296214);
        WriteInt(0x826D074C, 0x89890620);
        WriteInt(0x826D0750, 0x2F0C0000);
        WriteInt(0x826D0754, 0x419A0008);
        WriteInt(0x826D0758, 0x39600001);
        WriteInt(0x826D075C, 0x556B063E);
        WriteInt(0x826D0760, 0x4BAB88D8);

        WriteInt(0x8218DC18, 0x48542AE8);
        WriteInt(0x82189034, 0x4854770C);

        WriteInt(0x826D0780, 0x899F0130);
        WriteInt(0x826D0784, 0x3D60826D);
        WriteInt(0x826D0788, 0x7D6B6214);
        WriteInt(0x826D078C, 0x898B0600);
        WriteInt(0x826D0790, 0x2F0C0000);
        WriteInt(0x826D0794, 0x419A0008);
        WriteInt(0x826D0798, 0xA07F0144);
        WriteInt(0x826D079C, 0x7C7E1B78);
        WriteInt(0x826D07A0, 0x4BAB6460);

        WriteInt(0x826D07C0, 0x899F0130);
        WriteInt(0x826D07C4, 0x3D60826D);
        WriteInt(0x826D07C8, 0x7D6B6214);
        WriteInt(0x826D07CC, 0x898B0600);
        WriteInt(0x826D07D0, 0x2F0C0000);
        WriteInt(0x826D07D4, 0x419A0008);
        WriteInt(0x826D07D8, 0xA07F0144);
        WriteInt(0x826D07DC, 0x7C7D1B78);
        WriteInt(0x826D07E0, 0x4BAB6580);

        WriteInt(0x826D0800, 0x899F0130);
        WriteInt(0x826D0804, 0x3D60826D);
        WriteInt(0x826D0808, 0x7D6B6214);
        WriteInt(0x826D080C, 0x898B0600);
        WriteInt(0x826D0810, 0x817D04B4);
        WriteInt(0x826D0814, 0x2F0C0000);
        WriteInt(0x826D0818, 0x419A0008);
        WriteInt(0x826D081C, 0x39600000);
        WriteInt(0x826D0820, 0x4BAB65D4);

        WriteInt(0x826D0840, 0x899D0130);
        WriteInt(0x826D0844, 0x3D60826D);
        WriteInt(0x826D0848, 0x7D6B6214);
        WriteInt(0x826D084C, 0x898B0600);
        WriteInt(0x826D0850, 0x2F0C0000);
        WriteInt(0x826D0854, 0x419A0008);
        WriteInt(0x826D0858, 0xA07D0144);
        WriteInt(0x826D085C, 0x7C7A1B78);
        WriteInt(0x826D0860, 0x4BAE7968);

        WriteInt(0x826D0880, 0x892A0018);
        WriteInt(0x826D0884, 0x898B0130);
        WriteInt(0x826D0888, 0x3D40826D);
        WriteInt(0x826D088C, 0x7D4A6214);
        WriteInt(0x826D0890, 0x898A0620);
        WriteInt(0x826D0894, 0x7D296378);
        WriteInt(0x826D0898, 0x4BAA1F20);

        WriteInt(0x82186BFC, 0x48549B84);
        WriteInt(0x82186D5C, 0x48549A64);
        WriteInt(0x82186DF0, 0x48549A10);
        WriteInt(0x821B81C4, 0x4851867C);
        WriteInt(0x821727B4, 0x4855E0CC);
    }

    clearPerPlayerPatches()
    {
        index = self getEntityNumber();
        WriteByte(0x826D0600 + index, 0);
        WriteByte(0x826D0620 + index, 0);
    }
