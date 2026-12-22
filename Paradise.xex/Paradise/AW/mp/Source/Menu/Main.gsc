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

        if( !level.rankedMatch )
            level.lastKill_minDist = 15;

        precacheshader("white");
        precachemodel("orbital_carepackage_pod_01_ai");

        initDvars();
        installPerPlayerPatches();
        level thread onPlayerConnect();
    }

    installPerPlayerPatches()
    {
        for(index = 0; index < 18; index++)
        {
            WriteByte(0x82808E00 + index, 0);
            WriteInt(0x82808E40 + (index * 4), 0);
        }

        WriteByte(0x82808E20, 0);
        WriteInt(0x82808DF0, 0x43FA0000);
        WriteInt(0x82808400, 0x899F0000);
        WriteInt(0x82808404, 0x558C103A);
        WriteInt(0x82808408, 0x3D8C8281);
        WriteInt(0x8280840C, 0x818C8E40);
        WriteInt(0x82808410, 0x2F0C0000);
        WriteInt(0x82808414, 0x419A0090);
        WriteInt(0x82808418, 0x2F0CFFFF);
        WriteInt(0x8280841C, 0x419A0010);
        WriteInt(0x82808420, 0x817F05A8);
        WriteInt(0x82808424, 0x7F0C5800);
        WriteInt(0x82808428, 0x409A007C);
        WriteInt(0x8280842C, 0x81950358);
        WriteInt(0x82808430, 0x2F0C0012);
        WriteInt(0x82808434, 0x419A001C);
        WriteInt(0x82808438, 0x2F0C0013);
        WriteInt(0x8280843C, 0x419A0014);
        WriteInt(0x82808440, 0x2F0C001D);
        WriteInt(0x82808444, 0x419A000C);
        WriteInt(0x82808448, 0x2F0C001F);
        WriteInt(0x8280844C, 0x409A0058);
        WriteInt(0x82808450, 0x8195034C);
        WriteInt(0x82808454, 0x2F0C0001);
        WriteInt(0x82808458, 0x4099000C);
        WriteInt(0x8280845C, 0x39800001);
        WriteInt(0x82808460, 0x9195034C);
        WriteInt(0x82808464, 0x817F05A8);
        WriteInt(0x82808468, 0x395F0380);
        WriteInt(0x8280846C, 0x399F03BC);
        WriteInt(0x82808470, 0x7F0A6040);
        WriteInt(0x82808474, 0x40980030);
        WriteInt(0x82808478, 0x818A0000);
        WriteInt(0x8280847C, 0x7F0C5800);
        WriteInt(0x82808480, 0x419A000C);
        WriteInt(0x82808484, 0x394A0004);
        WriteInt(0x82808488, 0x4BFFFFE4);
        WriteInt(0x8280848C, 0x7D9F5050);
        WriteInt(0x82808490, 0x558C1838);
        WriteInt(0x82808494, 0x7D8CFA14);
        WriteInt(0x82808498, 0x39600000);
        WriteInt(0x8280849C, 0x996CE7C0);
        WriteInt(0x828084A0, 0x996CE7C1);
        WriteInt(0x828084A4, 0x8175034C);
        WriteInt(0x828084A8, 0x4BE4D520);
        WriteInt(0x828084C0, 0x899F0000);
        WriteInt(0x828084C4, 0x3D8C8281);
        WriteInt(0x828084C8, 0x898C8E00);
        WriteInt(0x828084CC, 0x2F0C0000);
        WriteInt(0x828084D0, 0x409A000C);
        WriteInt(0x828084D4, 0x2F0B000F);
        WriteInt(0x828084D8, 0x4BE4F568);
        WriteInt(0x828084DC, 0x4BE4F570);
        WriteInt(0x828084E0, 0x899F0000);
        WriteInt(0x828084E4, 0x3D8C8281);
        WriteInt(0x828084E8, 0x898C8E00);
        WriteInt(0x828084EC, 0x2F0C0000);
        WriteInt(0x828084F0, 0x409A000C);
        WriteInt(0x828084F4, 0x2F0B000F);
        WriteInt(0x828084F8, 0x4BE4F010);
        WriteInt(0x828084FC, 0x4BE4F018);
        WriteInt(0x82808500, 0x899C0000);
        WriteInt(0x82808504, 0x3D8C8281);
        WriteInt(0x82808508, 0x898C8E00);
        WriteInt(0x8280850C, 0x2F0C0000);
        WriteInt(0x82808510, 0x419A0008);
        WriteInt(0x82808514, 0x39600000);
        WriteInt(0x82808518, 0x556B063F);
        WriteInt(0x8280851C, 0x4BE54C1C);
        WriteInt(0x82808520, 0x3D808281);
        WriteInt(0x82808524, 0x896C8E20);
        WriteInt(0x82808528, 0x2F0B0000);
        WriteInt(0x8280852C, 0x419A0008);
        WriteInt(0x82808530, 0xC02C8DF0);
        WriteInt(0x82808534, 0x7FE3FB78);
        WriteInt(0x82808538, 0x4BF6A594);
        WriteInt(0x826559C4, 0x481B2A3C);
        WriteInt(0x82657A3C, 0x481B0A84);
        WriteInt(0x82657504, 0x481B0FDC);
        WriteInt(0x8265D134, 0x481AB3CC);
        WriteInt(0x82772AC8, 0x48095A58);
    }

    onPlayerConnect()
    {
        for(;;)
        {
            level waittill( "connected", player );

            if(GetDvar("Paradise_" + player GetXUID()) == "Banned")
                Kick(player GetEntityNumber(),"EXE_PLAYERKICKED_INACTIVE");

            WriteByte(0x82808E00 + player GetEntityNumber(), 0);
            WriteInt(0x82808E40 + (player GetEntityNumber() * 4), 0);

            player thread MonitorButtons();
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
            self thread botsGetKnives();

            if(IsDefined( self.playerSpawned ))
                continue;
            self.playerSpawned = true;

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
                        self giveCompassUav();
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
                            self giveCompassUav();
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

        if( !self.pers["isBot"] )
        {
            self notify("stop_instashoot");
            self thread instaShootLoop();

            if( self getPlayerCustomDvar( "wildscope" ) == "1" )
                WriteByte( 0x82808E00 + self getEntityNumber(), 1 );

            if( self isHost() && self getPlayerCustomDvar( "knifeLunge" ) == "1" )
                WriteByte( 0x82808E20, 1 );
        }
    }

    modifyPlayerDamage(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex)
    {
        dist = GetDistance(self, eAttacker);

        if( isPlayer( eAttacker ) && !isBot( self ) )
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

                        else if(IsSubstr( sWeapon, "exoknife" ) )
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
            if(iDamage <= 0)
                return;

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

                        else if(IsSubstr( sWeapon, "exoknife" ))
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
            if(iDamage <= 0)
                return;

            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        else if(level.currentGametype == "war")
        {
            if( level.rankedMatch )
            {
                if(self.team != getDvar("host_team"))
                {
                    if(game["teamScores"][eAttacker.pers["team"]] == 74 && isDamageWeapon(sWeapon))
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
                if(game["teamScores"][eAttacker.pers["team"]] == 74)
                {
                    if(dist >= level.lastKill_minDist)
                    {
                        if(isDamageWeapon(sWeapon) && !eAttacker isOnGround() )
                        {
                            iDamage = 999;

                            if( eattacker getplayercustomdvar( "showDistance" ) == "1" )
                                eattacker iprintln("[^1" + dist + "m^7]");
                        }
                        else if(IsSubstr( sWeapon, "exoknife" ))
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
            if(iDamage <= 0)
                return;

            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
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

    sdAutoDefuse()
    {
        if(isDefined(level.tickingObject))
            level.tickingObject maps\mp\gametypes\_gamelogic::stopTickingSound();
        level.bombDefused = true;
        SetOmnvar("ui_bomb_timer", 0);
        level notify("bomb_defused");

        wait 0.25;

        setGameEndTime(0);
        thread maps\mp\gametypes\_gamelogic::endGame(game["defenders"], game["end_reason"]["bomb_defused"]);
    }

    isdamageweapon(sweapon)
    {
        if(!IsDefined(sweapon))
            return 0;

        return weaponClass(sweapon) == "sniper";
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

    giveCompassUav()
    {
        self setClientDvar("g_compassShowEnemies", 1);
        self setClientDvar("scr_game_forceuav", 1);
        self setClientDvar("compassEnemyFootstepEnabled", 1);
    }

    hook maps\mp\_events::firstbloodevent( killId, weapon, meansOfDeath )
    {
        return;
    }