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
        level.lastKill_minDist     = 15;
        level.oomUtilDisabled      = 0;

        precacheshader("line_horizontal");
        
        initDvars();
        lowerBarriers();
        installPerPlayerPatches();

        if(level.currentGametype == "sd")
        {
            level.sdOriginalOnDeadEvent = level.onDeadEvent;
            level.onDeadEvent = ::sdOnDeadEvent;
        }

        level thread OnPlayerConnect();
    }

    onPlayerConnect()
    {
        for(;;)
        {
            level waittill( "connected", player );

            player clearPerPlayerPatches();

            if(GetDvar("Paradise_" + player GetXUID()) == "Banned")
                Kick(player GetEntityNumber(),"EXE_PLAYERKICKED_INACTIVE");

            player loadSettings();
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

            if(!isDefined(level.overflowFixThreaded))
            {
                level.overflowFixThreaded = true;
                level thread overflowFix();
            }

            self loadCustomDvars();

            self thread botsgetknives();

            if(isDefined(self.pers["botName"]))
                self RenamePlayer(self.pers["botName"], self);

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

    modifyPlayerDamage(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex)
    {
        if(!isDefined(eAttacker) || !isPlayer(eAttacker))
        {
            if(sMeansOfDeath == "MOD_FALLING" && level.currentGametype == "sd")
                iDamage = 0;
            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        if(isDefined(eAttacker.pers["isBot"]) && eAttacker.pers["isBot"] && !(isDefined(self.pers["isBot"]) && self.pers["isBot"]))
            return;

        dist = GetDistance(self, eAttacker);
        
        if( isDefined( eAttacker.pers["isBot"] ) && eAttacker.pers["isBot"] && !self.pers["isBot"] )
        	iDamage = 0;

        if(isDefined(eAttacker.access) && eAttacker.access > 0 && eAttacker != self && sMeansOfDeath != "MOD_MELEE" && isSniper(sWeapon))
            iDamage = 999;

        if(level.currentGametype == "dm")
        {
            if(sMeansOfDeath == "MOD_GRENADE" || sMeansOfDeath == "MOD_GRENADE_SPLASH")
                iDamage = 0;

            if(eAttacker.kills < 29)
            {
                if(isDamageWeapon(sWeapon)) iDamage = 999;
            }

            else if(eAttacker.kills == 29)
            {
                if(dist >= level.lastKill_minDist)
                {
                    if(isDamageWeapon(sWeapon) && !eAttacker isOnGround())
                    {
                        if( eattacker GetPlayerCustomDvar( "showDistance" ) == "1" )
                            eattacker iprintln("[^1" + dist + "m^7]");

                        iDamage = 999;
                    }

                    else if(IsSubstr( sWeapon, "hatchet" ) || IsSubstr( sWeapon, "knife_ballistic" ))
                    {
                        if( eattacker GetPlayerCustomDvar( "showDistance" ) == "1" )
                            eattacker iprintln("[^1" + dist + "m^7]");

                        iDamage = 999;
                    }

                    else if( sMeansOfDeath != "MOD_GRENADE_SPLASH" || sMeansOfDeath != "MOD_SUICIDE" || eAttacker.name != self.name)
                    {
                        eAttacker iprintlnbold("^7You ^1must ^7be in air and exceed ^1" + level.lastKill_minDist + "m^7!");
                        iDamage = 0;
                    }
                }

                else
                {
                    if(sMeansOfDeath != "MOD_GRENADE_SPLASH" || sMeansOfDeath != "MOD_SUICIDE" || eAttacker.name != self.name)
                    {
                        eAttacker iprintlnbold("^7You ^1must ^7be in air and exceed ^1" + level.lastKill_minDist + "m^7!");
                        iDamage = 0;
                    }
                }
            }

            if(sMeansOfDeath == "MOD_GRENADE_SPLASH")
            {
                if(isAlive(self) && !self.pers["isBot"] && (issubstr(sWeapon, "frag_grenade_mp") || issubstr(sWeapon, "sticky_grenade_mp")))
                {
                    self thread grenadeBounces(vDir);
                    iDamage = 1;
                }
            }

            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        else if(level.currentGametype == "sd")
        {
            if(sMeansOfDeath == "MOD_FALLING")
                iDamage = 0;

            enemyTeam = getOtherTeam(eAttacker.team);

            if(getTeamPlayersAlive(enemyTeam) > 1)
            {
                if(isDamageWeapon(sWeapon))
                    iDamage = 999;
            }
            else if(getTeamPlayersAlive(enemyTeam) == 1)
            {
                if(dist >= level.lastKill_minDist)
                {
                    if(isDamageWeapon(sWeapon) && !eAttacker isOnGround())
                    {
                        if( eattacker GetPlayerCustomDvar( "showDistance" ) == "1" )
                            eattacker iprintln("[^1" + dist + "m^7]");

                        iDamage = 999;
                    }

                    else if(IsSubstr( sWeapon, "hatchet" ) || IsSubstr( sWeapon, "knife_ballistic" ))
                    {
                        if( eattacker GetPlayerCustomDvar( "showDistance" ) == "1" )
                            eattacker iprintln("[^1" + dist + "m^7]");

                        iDamage = 999;
                    }

                    else if(sMeansOfDeath != "MOD_GRENADE_SPLASH" || sMeansOfDeath != "MOD_SUICIDE" || eAttacker.name != self.name)
                    {
                        eAttacker iprintlnbold("^7You ^1must ^7be in air and exceed ^1" + level.lastKill_minDist + "m^7!");
                        iDamage = 0;
                    }
                }
                else
                {
                    if(sMeansOfDeath != "MOD_GRENADE_SPLASH" || sMeansOfDeath != "MOD_SUICIDE" || eAttacker.name != self.name)
                    {
                        eAttacker iprintlnbold("^7You ^1must ^7be in air and exceed ^1" + level.lastKill_minDist + "m^7!");
                        iDamage = 0;
                    }
                }
            }

            if(sMeansOfDeath == "MOD_GRENADE_SPLASH")
            {
                if(isAlive(self) && !self.pers["isBot"] && (issubstr(sWeapon, "frag_grenade_mp") || issubstr(sWeapon, "sticky_grenade_mp")))
                {
                    self thread grenadeBounces(vDir);
                    iDamage = 1;
                }
            }
            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        else if(level.currentGametype == "tdm")
        {

            if(game["teamScores"][eAttacker.pers["team"]] < 74)
            {
                if(isDamageWeapon(sWeapon))
                    iDamage = 999;  
            }

            else if(game["teamScores"][eAttacker.pers["team"]] == 74)
            {
                if(dist >= level.lastKill_minDist)
                {
                    if(isDamageWeapon(sWeapon) && !eAttacker isOnGround())
                    {
                        if( eattacker GetPlayerCustomDvar( "showDistance" ) == "1" )
                            eattacker iprintln("[^1" + dist + "m^7]");

                        iDamage = 999;
                    }
                    
                    else if(IsSubstr( sWeapon, "hatchet" ) || IsSubstr( sWeapon, "knife_ballistic" ))
                    {
                        if( eattacker GetPlayerCustomDvar( "showDistance" ) == "1" )
                            eattacker iprintln("[^1" + dist + "m^7]");

                        iDamage = 999;
                    }

                    else if(sMeansOfDeath != "MOD_GRENADE_SPLASH" || sMeansOfDeath != "MOD_SUICIDE" || eAttacker.name != self.name)
                    {
                        eAttacker iprintlnbold("^7You ^1must ^7be in air and exceed ^1" + level.lastKill_minDist + "m^7!");
                        iDamage = 0;
                    }
                }
                else
                {
                    if(sMeansOfDeath != "MOD_GRENADE_SPLASH" || sMeansOfDeath != "MOD_SUICIDE" || eAttacker.name != self.name)
                    {
                        eAttacker iprintlnbold("^7You ^1must ^7be in air and exceed ^1" + level.lastKill_minDist + "m^7!");
                        iDamage = 0;
                    }
                }
            }

            if(sMeansOfDeath == "MOD_GRENADE_SPLASH")
            {
                if(isAlive(self) && !self.pers["isBot"] && (issubstr(sWeapon, "frag_grenade_mp") || issubstr(sWeapon, "sticky_grenade_mp")))
                {
                    self thread grenadeBounces(vDir);
                    iDamage = 1;
                }
            }

            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }
    }

    grenadeBounces(vdir)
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

    isSniper(sweapon)
    {
        if(!IsDefined(sweapon))
            return 0;

        sub = strTok(sweapon,"_");

        switch(sub[0])
        {
            case "svu":
            case "dsr50":
            case "ballista":
            case "as50":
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
            case "saritch":
            case "sa58":
            case "svu":
            case "dsr50":
            case "ballista":
            case "as50":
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

    lowerBarriers()
    {
        lowerbarrier("mp_carrier", 150);
        lowerbarrier("mp_bridge", 1000);
        lowerbarrier("mp_concert", 200);
        lowerbarrier("mp_nightclub", 250);
        lowerbarrier("mp_slums", 350);
        lowerbarrier("mp_meltdown", 100);
        lowerbarrier("mp_raid", 120);
        lowerbarrier("mp_studio", 20);
        lowerbarrier("mp_downhill", 620);
        lowerbarrier("mp_vertigo", 1000);
        lowerbarrier("mp_hydro", 1000);
        lowerbarrier("mp_nuketown_2020", 200);
        removehighbarrier();
    }

    lowerbarrier(map, value)
    {
        if(level.script != map)
            return;
        
        hurt_triggers = GetEntArray( "trigger_hurt", "classname" );

        foreach(barrier in hurt_triggers)
            if(barrier.origin[2] <= 0 ) barrier.origin = barrier.origin - ( 0, 0, value );
    }

    removehighbarrier()
    {
        hurt_triggers = GetEntArray( "trigger_hurt", "classname" );

        foreach( barrier in hurt_triggers )
            if( barrier.origin[ 2] >= 70 && IsDefined( barrier.origin[ 2] ) ) barrier.origin = barrier.origin + ( 0, 0, 99999 );
    }

    ServerSettings()
    {
        //Bounces
        WriteInt(0x8269F688, 0x60000000);

        WriteInt(0x826987A4, 0x4800004C);
        addresses = [0x82699530, 0x82699668, 0x826996C4, 0x82699744];
        for(a = 0; a < addresses.size; a++)
        WriteInt(addresses[a], 0x60000000);

        WriteFloat(0x82004344, 9999999.0);
        WriteInt(0x82300214, 0x60E7A832);
    }

    keepTeamRadar(team)
    {
        level notify("keep_team_radar");
        level endon("keep_team_radar");
        level endon("game_ended");

        for(;;)
        {
            if(getTeamSpyplane(team) <= 0)
                maps\mp\killstreaks\_radar::setteamspyplanewrapper(team, 1);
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
            WriteByte(0x82956200 + index, 0);
            WriteByte(0x82956220 + index, 0);
        }

        WriteInt(0x82956300, 0x819D01A0);
        WriteInt(0x82956304, 0x3D608295);
        WriteInt(0x82956308, 0x7D6B6214);
        WriteInt(0x8295630C, 0x898B6200);
        WriteInt(0x82956310, 0x2F0C0000);
        WriteInt(0x82956314, 0x419A0008);
        WriteInt(0x82956318, 0x4BD6301C);
        WriteInt(0x8295631C, 0x81750594);
        WriteInt(0x82956320, 0x4BD62FFC);

        WriteInt(0x82956340, 0x819F01A0);
        WriteInt(0x82956344, 0x3FC08295);
        WriteInt(0x82956348, 0x7FDE6214);
        WriteInt(0x8295634C, 0x899E6220);
        WriteInt(0x82956350, 0x2F0C0000);
        WriteInt(0x82956354, 0x419A0008);
        WriteInt(0x82956358, 0x39600001);
        WriteInt(0x8295635C, 0x557E063E);
        WriteInt(0x82956360, 0x4BD5C80C);

        WriteInt(0x826B9318, 0x4829CFE8);
        WriteInt(0x826B2B68, 0x482A37D8);

        WriteInt(0x82956380, 0x819F01A0);
        WriteInt(0x82956384, 0x3D608295);
        WriteInt(0x82956388, 0x7D6B6214);
        WriteInt(0x8295638C, 0x898B6200);
        WriteInt(0x82956390, 0x81790594);
        WriteInt(0x82956394, 0x2F0C0000);
        WriteInt(0x82956398, 0x419A0008);
        WriteInt(0x8295639C, 0x39600000);
        WriteInt(0x829563A0, 0x4BD6555C);
        WriteInt(0x826BB8F8, 0x4829AA88);

        WriteInt(0x82956480, 0x819F01A0);
        WriteInt(0x82956484, 0x3D608295);
        WriteInt(0x82956488, 0x7D6B6214);
        WriteInt(0x8295648C, 0x898B6200);
        WriteInt(0x82956490, 0x2F0C0000);
        WriteInt(0x82956494, 0x419A0008);
        WriteInt(0x82956498, 0x807F01B8);
        WriteInt(0x8295649C, 0x7C7B1B78);
        WriteInt(0x829564A0, 0x4BD65358);

        WriteInt(0x829564C0, 0x819F01A0);
        WriteInt(0x829564C4, 0x3D608295);
        WriteInt(0x829564C8, 0x7D6B6214);
        WriteInt(0x829564CC, 0x898B6200);
        WriteInt(0x829564D0, 0x2F0C0000);
        WriteInt(0x829564D4, 0x419A0008);
        WriteInt(0x829564D8, 0x807F01B8);
        WriteInt(0x829564DC, 0x7C7E1B78);
        WriteInt(0x829564E0, 0x4BD5A374);

        WriteInt(0x82956500, 0x819C01A0);
        WriteInt(0x82956504, 0x3D608295);
        WriteInt(0x82956508, 0x7D6B6214);
        WriteInt(0x8295650C, 0x898B6200);
        WriteInt(0x82956510, 0x2F0C0000);
        WriteInt(0x82956514, 0x419A0008);
        WriteInt(0x82956518, 0x807C01B8);
        WriteInt(0x8295651C, 0x7C7F1B78);
        WriteInt(0x82956520, 0x4B87148C);

        WriteInt(0x826BB7F4, 0x4829AC8C);
        WriteInt(0x826B0850, 0x482A5C70);
        WriteInt(0x821C79A8, 0x4878EB58);
    }

    clearPerPlayerPatches()
    {
        index = self getEntityNumber();
        WriteByte(0x82956200 + index, 0);
        WriteByte(0x82956220 + index, 0);
    }

    loadCustomDvars()
    {
        if (self getPlayerCustomDvar("loadoutSaved") == "1") 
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
            WriteByte( 0x82956220 + self getEntityNumber(), 1 );

        if( self getPlayerCustomDvar( "wildscope" ) == "1" )
            WriteByte( 0x82956200 + self getEntityNumber(), 1 );
    }
