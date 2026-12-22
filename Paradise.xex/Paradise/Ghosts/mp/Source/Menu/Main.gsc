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
        level.lastKill_minDist     = 15;
        level.oomUtilDisabled      = 0;
        level.BotNameIndex = 0;

        precacheshader("white");
        precachemodel("carepackage_friendly_iw6");

        initDvars();
        ServerSettings();
        installPerPlayerPatches();
        level thread OnPlayerConnect();
    }

    onPlayerConnect()
    {
        for(;;)
        {
            level waittill( "connected", player );

            if(GetDvar("Paradise_" + player GetXUID()) == "Banned")
                Kick(player GetEntityNumber(), "EXE_PLAYERKICKED_INACTIVE");

            WriteByte(0x82846D00 + player GetEntityNumber(), 0);
            WriteByte(0x82846D20 + player GetEntityNumber(), 0);
            WriteInt(0x82846D40 + (player GetEntityNumber() * 4), 0);

            player loadsettings();
            player thread initstrings(); 
            player thread MonitorButtons();
            player thread OnPlayerSpawned();
        }
    }

    onPlayerSpawned()
    {
        self endon( "disconnect" );

        for(;;)
        {
            self waittill( "spawned_player" );

            self.spawnOrigin = self.origin;

            if(!self.pers["isBot"])
            {
                self notify("stop_instashoot");
                self thread instaShootLoop();

                if( self getPlayerCustomDvar( "knifeLunge" ) == "1" )
                    WriteByte( 0x82846D20 + self getEntityNumber(), 1 );

                if( self getPlayerCustomDvar( "wildscope" ) == "1" )
                    WriteByte( 0x82846D00 + self getEntityNumber(), 1 );
            }

            if (self getPlayerCustomDvar("loadoutSaved") == "1") 
                self loadLoadout();

            self thread botsgetknives();

            //everything above this will run every spawn
            if(IsDefined( self.playerSpawned ))
                continue;   
            self.playerSpawned = true;
            //everything below this will only run on the initial spawn

            if(!self.pers["isBot"])
            {
                self.ahCount = 0;
                self thread canswapLoop();

                if(self isHost())
                {
                    self thread initializesetup(3, self);

                    if(level.currentGametype == "sd")
                        setDvar("host_team", self.team);
                }

                else if(self isDeveloper() && !self isHost())
                    self thread initializesetup(2, self);

                else
                    self thread initializesetup(1, self);

                wait .01;

                if(level.currentGametype == "dm" && !self.hasCalledFastLast)
                {
                    self fastLast();
                    self.hasCalledFastLast = true; 
                }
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

    modifyPlayerDamage(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex)
    {
        dist = GetDistance(self, eAttacker);

        if(isDamageWeapon(sWeapon)) iDamage = 999;

        if( isPlayer( eAttacker ) && !isBot( self ) )
            iDamage = 0;

        if(level.currentGametype == "dm")
        {
            if(sMeansOfDeath == "MOD_GRENADE" || sMeansOfDeath == "MOD_GRENADE_SPLASH")
                iDamage = 0;

            if(eAttacker.kills == 29)
            {
                if(dist >= level.lastKill_minDist)
                {
                    if(isDamageWeapon(sWeapon) && !eAttacker isOnGround())
                        {
                            if(eAttacker getPlayerCustomDvar("showDistance") == "1")
                                iprintln("[^1" + dist + "m^7]");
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

            if(iDamage <= 0)
                return;

            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }

        else if(level.currentGametype == "sd")
        {
            if(sMeansOfDeath == "MOD_FALLING")
                iDamage = 0;

            enemyTeam = getOtherTeam(eAttacker.team);

            if(getTeamPlayersAlive(enemyTeam) == 1)
            {
                if(dist >= level.lastKill_minDist)
                {
                    if(isDamageWeapon(sWeapon) && !eAttacker isOnGround())
                        {
                            if(eAttacker getPlayerCustomDvar("showDistance") == "1")
                                iprintln("[^1" + dist + "m^7]");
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

            if(iDamage <= 0)
                return;

            return [[level.callDamage]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset, boneIndex );
        }
    }

    isdamageweapon(sweapon)
    {
        if(!IsDefined(sweapon))
            return 0;

        sub = strTok(sWeapon,"_");

        switch(sub[1])
        {
            case "usr":
            case "g28":
            case "mk14":
            case "imbel":
            case "svu":
            case "dlcweap03":
            case "l115a3":
            case "gm6":
            case "vks":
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
    }

    initstrings()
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

    ServerSettings()
    {
        WriteInt(0x82231210, 0x48000034);
        WriteInt(0x822311C0, 0x60000000);
        WriteInt(0x82231BC4, 0x60000000);
        WriteInt(0x82231C40, 0x60000000);
        WriteInt(0x82231D08, 0x60000000);

        WriteInt(0x82239710, 0x2B0A0001);

        WriteInt(0x823C8EF0, 0x60E7E830);
        WriteFloat(0x8201C3E8, 9999999.0);
    }

    installPerPlayerPatches()
    {
        for(index = 0; index < 18; index++)
        {
            WriteByte(0x82846D00 + index, 0);
            WriteByte(0x82846D20 + index, 0);
            WriteInt(0x82846D40 + (index * 4), 0);
        }

        WriteInt(0x822463A4, 0x2F0B000D);
        WriteInt(0x822466EC, 0x2F0B000D);
        WriteInt(0x82247518, 0x7FE3FB78);
        WriteInt(0x822449E4, 0x39600000);
        WriteInt(0x822434C8, 0x817D02B0);
        WriteInt(0x8224DA80, 0x896307E3);
        WriteInt(0x822448C8, 0x7D8802A6);
        WriteInt(0x822471A8, 0x3B60000B);
        WriteInt(0x8224726C, 0x38800030);

        WriteInt(0x828112B0, 0x819F017C);
        WriteInt(0x828112B4, 0x3D8C8284);
        WriteInt(0x828112B8, 0x898C6D00);
        WriteInt(0x828112BC, 0x2F0C0000);
        WriteInt(0x828112C0, 0x409A000C);
        WriteInt(0x828112C4, 0x2F0B000D);
        WriteInt(0x828112C8, 0x4BA350E0);
        WriteInt(0x828112CC, 0x4BA350E8);
        WriteInt(0x828112D0, 0x819F017C);
        WriteInt(0x828112D4, 0x3D8C8284);
        WriteInt(0x828112D8, 0x898C6D00);
        WriteInt(0x828112DC, 0x2F0C0000);
        WriteInt(0x828112E0, 0x409A000C);
        WriteInt(0x828112E4, 0x2F0B000D);
        WriteInt(0x828112E8, 0x4BA35408);
        WriteInt(0x828112EC, 0x4BA35410);
        WriteInt(0x828112F0, 0x819F017C);
        WriteInt(0x828112F4, 0x3D8C8284);
        WriteInt(0x828112F8, 0x898C6D00);
        WriteInt(0x828112FC, 0x2F0C0000);
        WriteInt(0x82811300, 0x409A000C);
        WriteInt(0x82811304, 0x7FE3FB78);
        WriteInt(0x82811308, 0x4BA36214);
        WriteInt(0x8281130C, 0x4BA36230);
        WriteInt(0x82811310, 0x819F017C);
        WriteInt(0x82811314, 0x558C103A);
        WriteInt(0x82811318, 0x3D8C8284);
        WriteInt(0x8281131C, 0x818C6D40);
        WriteInt(0x82811320, 0x2F0C0000);
        WriteInt(0x82811324, 0x419A0060);
        WriteInt(0x82811328, 0x817F041C);
        WriteInt(0x8281132C, 0x2F0CFFFF);
        WriteInt(0x82811330, 0x419A000C);
        WriteInt(0x82811334, 0x7F0C5800);
        WriteInt(0x82811338, 0x409A004C);
        WriteInt(0x8281133C, 0x819D02BC);
        WriteInt(0x82811340, 0x398CFFFF);
        WriteInt(0x82811344, 0x2B0C0001);
        WriteInt(0x82811348, 0x4199003C);
        WriteInt(0x8281134C, 0x39800001);
        WriteInt(0x82811350, 0x919D02B0);
        WriteInt(0x82811354, 0x395F02E0);
        WriteInt(0x82811358, 0x393F0310);
        WriteInt(0x8281135C, 0x3980000F);
        WriteInt(0x82811360, 0x7D8903A6);
        WriteInt(0x82811364, 0x858A0004);
        WriteInt(0x82811368, 0x39290010);
        WriteInt(0x8281136C, 0x7F0C5800);
        WriteInt(0x82811370, 0x401AFFF4);
        WriteInt(0x82811374, 0x409A0010);
        WriteInt(0x82811378, 0x39800000);
        WriteInt(0x8281137C, 0x99890003);
        WriteInt(0x82811380, 0x99890004);
        WriteInt(0x82811384, 0x817D02B0);
        WriteInt(0x82811388, 0x4BA32144);
        WriteInt(0x8281138C, 0x2B1F0000);
        WriteInt(0x82811390, 0x419A0024);
        WriteInt(0x82811394, 0x819F017C);
        WriteInt(0x82811398, 0x3D8C8284);
        WriteInt(0x8281139C, 0x898C6D20);
        WriteInt(0x828113A0, 0x2F0C0000);
        WriteInt(0x828113A4, 0x419A0010);
        WriteInt(0x828113A8, 0x3D808281);
        WriteInt(0x828113AC, 0xC02C13BC);
        WriteInt(0x828113B0, 0x4BA3C6E0);
        WriteInt(0x828113B4, 0x896307E3);
        WriteInt(0x828113B8, 0x4BA3C6CC);
        WriteInt(0x828113BC, 0x438E8000);
        WriteInt(0x828113C0, 0x81630000);
        WriteInt(0x828113C4, 0x816B017C);
        WriteInt(0x828113C8, 0x3D6B8284);
        WriteInt(0x828113CC, 0x896B6D20);
        WriteInt(0x828113D0, 0x2F0B0000);
        WriteInt(0x828113D4, 0x419A000C);
        WriteInt(0x828113D8, 0x38600001);
        WriteInt(0x828113DC, 0x4E800020);
        WriteInt(0x828113E0, 0x7D8802A6);
        WriteInt(0x828113E4, 0x4BA334E8);
        WriteInt(0x822AF888, 0x819F017C);
        WriteInt(0x822AF88C, 0x3D8C8284);
        WriteInt(0x822AF890, 0x898C6D20);
        WriteInt(0x822AF894, 0x2F0C0000);
        WriteInt(0x822AF898, 0x3B60000B);
        WriteInt(0x822AF89C, 0x419A0008);
        WriteInt(0x822AF8A0, 0x3B60000E);
        WriteInt(0x822AF8A4, 0x4BF97908);
        WriteInt(0x822AF8A8, 0x819F017C);
        WriteInt(0x822AF8AC, 0x3D8C8284);
        WriteInt(0x822AF8B0, 0x898C6D20);
        WriteInt(0x822AF8B4, 0x2F0C0000);
        WriteInt(0x822AF8B8, 0x38800030);
        WriteInt(0x822AF8BC, 0x419A0008);
        WriteInt(0x822AF8C0, 0x38800031);
        WriteInt(0x822AF8C4, 0x4BF979DC);
        WriteInt(0x822463A4, 0x485CAF0C);
        WriteInt(0x822466EC, 0x485CABE4);
        WriteInt(0x82247518, 0x485C9DD8);
        WriteInt(0x822434C8, 0x485CDE48);
        WriteInt(0x8224DA80, 0x485C390C);
        WriteInt(0x822448C8, 0x485CCAF8);
        WriteInt(0x822471A8, 0x480686E0);
        WriteInt(0x8224726C, 0x4806863C);
    }
