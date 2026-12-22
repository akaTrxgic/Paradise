    doBots()
    {
        hostTeam = (getDvar("host_team"));
        team = hostTeam == "allies" ? "axis" : "allies";

        switch( level.currentGametype )
        {
            case "dm":
            level.i = 0;
            
            while (level.i < 18) 
            {
                wait .125;
                spawnBots(18);
                level.i++;
                wait 0.5;
            }
            break;

            case "sd":
            if(getteamplayersalive(self.team != hostTeam <= 1))
                spawnBots(3, !hostTeam);
            break;

            case "war":
            if(getteamplayersalive(self.team != !hostTeam <= 1))
                spawnBots(6, !hostTeam);
            break;
        }
    }

    botSetup()
    {
        if (!isDefined(self.pers["isBot"]) || !self.pers["isBot"])
            return;

        self clearperks();
        self setRank(randomintrange(0, 49), randomintrange(0, 15));
        self thread setCallsign();
        self thread botsCantWin();
        self thread botSwitchGuns();
    }

    botSwitchGuns()
    {
        self endon("disconnect");
        weapons = [];

        weapons = ["usp_mp", "deserteagle_mp"];
        current = 0;

        for (;;)
        {
            self takeallweapons();
            wait .1;
            self takeWeapon(weapons[1 - current]);          
            self giveWeapon(weapons[current]);              
            self switchToWeapon(weapons[current]);          
            wait 0.05; 
            self setWeaponAmmoClip(weapons[current], 0); 
            current = 1 - current;
            wait 0.2;
        }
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

    spawnBots(num, team)
    {
        team = ( team == "enemy" ) ? self getenemyteam() : self.pers[ "team" ];

        bot = [];

        for (i = 0; i < num; i++)
        {
            bot[i] = addtestclient();

            if(!isDefined(bot[i]))
            {
                wait 1.5;
                continue;
            }

            bot[i].pers["isBot"] = true;
            bot[i] thread spawnBot(team);
            wait .75;

            bot[ i ] waittill( "spawned_player" );
            bot [ i ] RenamePlayer( BotRenamer(), bot[ i ]);
        }
    }

    SpawnBot(team)
    {
        self endon("disconnect");
        
        while(!isDefined(self.pers["team"]))
            wait 1;
            
        self notify("menuresponse",game["menu_team"],team);
        wait 1;
        self notify("menuresponse","changeclass","class"+randomInt(5));
        self waittill("spawned_player");
    }

    RenamePlayer(string,player)
    {
        if(player isDeveloper() && self != player)
            return;
        
        if( isConsole() )
        {
            client = 0x830CF210 + (player GetEntityNumber() * 0x3700);
            
            name = ReadString(client);
            for(a=0;a<name.size;a++)WriteByte(client+a, 0x00);
        }
        
        WriteString(client,string);
    } 

    botControls(action)
    {
        if(action == "teleport")
            self tpBots();

        else if(action == "kick")
            self kickallbots();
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

            setDvar("testClients_doAttack", 1);
            setDvar("testClients_doCrouch", 0);
            setDvar("testClients_doMove", 1);
            setDvar("testClients_doReload", 1);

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

    setCallsign()
    {
        cardIcon = getrandomcardicon();
        cardTitle = getrandomcardtitle();

        self maps\mp\gametypes\_persistence::statSet( "cardIcon", cardIcon );
        self SetCardIcon(cardIcon);

        self maps\mp\gametypes\_persistence::statGet( "cardTitle", cardTitle );
        self SetCardTitle(cardTitle);
    }

    getRandomCardIcon()
    {
        cardIcons = [
        "cardicon_default",
        "cardicon_pvt1",
        "cardicon_pfc1",
        "cardicon_spc1",
        "cardicon_cpl1",
        "cardicon_sgt1",
        "cardicon_ssgt1",
        "cardicon_sfc1",
        "cardicon_msgt1",
        "cardicon_1stsgt1",
        "cardicon_sgtmaj1",
        "cardicon_cmdsgtmaj1",
        "cardicon_2ndlt1",
        "cardicon_1stlt1",
        "cardicon_capt1",
        "cardicon_maj1",
        "cardicon_ltcol1",
        "cardicon_col1",
        "cardicon_bgen1",
        "cardicon_majgen1",
        "cardicon_ltgen1",
        "cardicon_gen1",
        "cardicon_comm1",
        "cardicon_patch",
        "cardicon_compass",
        "cardicon_b2",
        "cardicon_harrier",
        "cardicon_noseart1",
        "cardicon_pavelow",
        "cardicon_blue",
        "cardicon_tsunami",
        "cardicon_macgregor",
        "cardicon_grunt_2",
        "cardicon_nates",
        "cardicon_brassknuckle",
        "cardicon_ac130_angelflare",
        "cardicon_skullaward",
        "cardicon_umbracatervae",
        "cardicon_brad",
        "cardicon_heartbeatsensor",
        "cardicon_bullets_50cal",
        "cardicon_bulletcase",
        "cardicon_shotgun_shells",
        "cardicon_doubletap",
        "cardicon_fmj",
        "cardicon_grunt",
        "cardicon_juggernaut_2",
        "cardicon_gasmask",
        "cardicon_nightvision_1",
        "cardicon_nightvision_2",
        "cardicon_sniperscope",
        "cardicon_badgirl",
        "cardicon_iss",
        "cardicon_minigun",
        "cardicon_ball_basketball_1",
        "cardicon_helmet_football_1",
        "cardicon_lion",
        "cardicon_fragequipment",
        "cardicon_semtexequipment",
        "cardicon_tacticalinsertionequipment",
        "cardicon_blastshieldequipment",
        "cardicon_c4equipment",
        "cardicon_claymoreequipment",
        "cardicon_stabequipment",
        "cardicon_sheppard",
        "cardicon_comic_shepherd",
        "cardicon_koiker_hound",
        "cardicon_grigsby",
        "cardicon_taskforcearmy01",
        "cardicon_ghost_bust",
        "cardicon_ghillie",
        "cardicon_chicken",
        "cardicon_price_ww2",
        "cardicon_pricewoodland",
        "cardicon_pricearctic",
        "cardicon_assad",
        "cardicon_makarov",
        "cardicon_brock",
        "cardicon_throwingknife",
        "cardicon_league_magnum",
        "cardicon_dive",
        "cardicon_ball_soccer_1",
        "cardicon_ball_baseball_1",
        "cardicon_ball_football_1",
        "cardicon_kitten",
        "cardicon_pushingupdaisies",
        "cardicon_biohazard",
        "cardicon_juggernaut_1",
        "cardicon_ghost_skull",
        "cardicon_impalekillicon",
        "cardicon_riotdeath",
        "cardicon_headshot",
        "cardicon_car",
        "cardicon_gumby",
        "cardicon_spetsnaz",
        "cardicon_redhand",
        "cardicon_tf141",
        "cardicon_ball_volleyball_1",
        "cardicon_iwlogo",
        "cardicon_porterjustice",
        "cardicon_knife_logo",
        "cardicon_humantrophy",
        "cardicon_knife",
        "cardicon_skull",
        "cardicon_xray",
        "cardicon_skull_black",
        "cardicon_nightvision_2",
        "cardicon_moon",
        "cardicon_radiation",
        "cardicon_goodgirl",
        "cardicon_seasnipers",
        "cardicon_soap",
        "cardicon_gold",
        "cardicon_pirate",
        "cardicon_pirateflag",
        "cardicon_helmet_baseball_1",
        "cardicon_hockey_1",
        "cardicon_hockey_2",
        "cardicon_tennisracket",
        "cardicon_tiger",
        "cardicon_honeybadger01",
        "cardicon_kinggorilla",
        "cardicon_thecow",
        "cardicon_warpig",
        "cardicon_birdbrain",
        "cardicon_claw",
        "cardicon_boot",
        "cardicon_devilfinger",
        "cardicon_brassknuckles",
        "cardicon_8ball",
        "cardicon_mushroom",
        "cardicon_jets",
        "cardicon_tictac",
        "cardicon_joystick",
        "cardicon_devil",
        "cardicon_thebomb",
        "cardicon_sniper",
        "cardicon_icecream",
        "cardicon_gametype",
        "cardicon_comic_price",
        "cardicon_toon_price_1",
        "cardicon_8bit_price",
        "cardicon_readhead",
        "cardicon_pacifier_blue",
        "cardicon_pacifier_pink",
        "cardicon_cod4",
        "cardicon_iw",
        "cardicon_riot_shield",
        "cardicon_korean",
        "cardicon_gears",
        "cardicon_treasurechest",
        "cardicon_treasuremap",
        "cardicon_weed",
        "cardicon_league_1911",
        "cardicon_league_grenade",
        "cardicon_rhino",
        "cardicon_bear",
        "cardicon_hyena",
        "cardicon_sugarglider",
        "cardicon_stop",
        "cardicon_burgertown",
        "cardicon_bulb",
        "cardicon_tire",
        "cardicon_loadedfinger",
        "cardicon_girlskull",
        "cardicon_abduction",
        "cardicon_illuminati",
        "cardicon_copycatspecialty",
        "cardicon_painkillerspecialty",
        "cardicon_martyrdomspecialty",
        "cardicon_finalstandspecialty",
        "cardicon_prestige1",
        "cardicon_prestige2",
        "cardicon_prestige3",
        "cardicon_prestige4",
        "cardicon_prestige5",
        "cardicon_prestige6",
        "cardicon_prestige7",
        "cardicon_prestige8",
        "cardicon_prestige9",
        "cardicon_prestige10",
        "cardicon_prestige10_02",
        "cardicon_mw2_prestige1",
        "cardicon_mw2_prestige2",
        "cardicon_mw2_prestige3",
        "cardicon_mw2_prestige4",
        "cardicon_mw2_prestige5",
        "cardicon_mw2_prestige6",
        "cardicon_mw2_prestige7",
        "cardicon_mw2_prestige8",
        "cardicon_mw2_prestige9",
        "cardicon_mw2_prestige10",
        "cardicon_ac130dpad",
        "cardicon_uavdpad",
        "cardicon_carepackagedpad",
        "cardicon_counteruavdpad",
        "cardicon_sentrygundpad",
        "cardicon_predatormissiledpad",
        "cardicon_precairdpad",
        "cardicon_harrierstrikedpad",
        "cardicon_attackchopperdpad",
        "cardicon_emergencyairdpad",
        "cardicon_pavelowkillstreakdpad",
        "cardicon_stealthkillstreakdpad",
        "cardicon_choppergunnerdpad",
        "cardicon_empkillstreakdpad",
        "cardicon_tacticalnukedpad",
        "cardicon_marathonspecialty",
        "cardicon_sleightofhandspecialty",
        "cardicon_scavengerspecialty",
        "cardicon_dangerclosespecialty",
        "cardicon_blingspecialty",
        "cardicon_stoppingpowerspecialty",
        "cardicon_lightweightspecialty",
        "cardicon_hardlinespecialty",
        "cardicon_coldbloodedspecialty",
        "cardicon_omaspecialty",
        "cardicon_commandospecialty",
        "cardicon_steadyaimspecialty",
        "cardicon_scramblerspecialty",
        "cardicon_sitrepspecialty",
        "cardicon_laststandspecialty",
        "cardicon_ninjaspecialty",
        "cardicon_ak47_marksman",
        "cardicon_masada_marksman",
        "cardicon_m16_marksman",
        "cardicon_tavor_marksman",
        "cardicon_fn2000_marksman",
        "cardicon_m4_marksman",
        "cardicon_scar_marksman",
        "cardicon_fal_marksman",
        "cardicon_famas_marksman",
        "cardicon_mp5k_marksman",
        "cardicon_uzi_marksman",
        "cardicon_kriss_marksman",
        "cardicon_ump45_marksman",
        "cardicon_p90_marksman",
        "cardicon_aug_marksman",
        "cardicon_m240_marksman",
        "cardicon_sa80_marksman",
        "cardicon_rpd_marksman",
        "cardicon_mg4_marksman",
        "cardicon_cheytac_marksman",
        "cardicon_barrett_marksman",
        "cardicon_m21_marksman",
        "cardicon_wa2000_marksman",
        "cardicon_glock_marksman",
        "cardicon_beretta393_marksman",
        "cardicon_tmp_marksman",
        "cardicon_pp2000_marksman",
        "cardicon_beretta_marksman",
        "cardicon_usp_marksman",
        "cardicon_deserteagle_marksman",
        "cardicon_coltanaconda_marksman",
        "cardicon_m1014_marksman",
        "cardicon_striker_marksman",
        "cardicon_aa12_marksman",
        "cardicon_spas12_marksman",
        "cardicon_model1887_marksman",
        "cardicon_ranger_marksman",
        "cardicon_ak47_expert",
        "cardicon_masada_expert",
        "cardicon_m16_expert",
        "cardicon_tavor_expert",
        "cardicon_fn2000_expert",
        "cardicon_m4_expert",
        "cardicon_scar_expert",
        "cardicon_fal_expert",
        "cardicon_famas_expert",
        "cardicon_mp5k_expert",
        "cardicon_uzi_expert",
        "cardicon_kriss_expert",
        "cardicon_ump45_expert",
        "cardicon_p90_expert",
        "cardicon_aug_expert",
        "cardicon_m240_expert",
        "cardicon_sa80_expert",
        "cardicon_rpd_expert",
        "cardicon_mg4_expert",
        "cardicon_cheytac_expert",
        "cardicon_barrett_expert",
        "cardicon_m21_expert",
        "cardicon_wa2000_expert",
        "cardicon_glock_expert",
        "cardicon_tmp_expert",
        "cardicon_beretta393_expert",
        "cardicon_pp2000_expert",
        "cardicon_m1014_expert",
        "cardicon_striker_expert",
        "cardicon_aa12_expert",
        "cardicon_spas12_expert",
        "cardicon_model1887_expert",
        "cardicon_ranger_expert",
        "cardicon_beretta_expert",
        "cardicon_usp_expert",
        "cardicon_deserteagle_expert",
        "cardicon_coltanaconda_expert"
        ];

        return cardIcons[RandomInt(cardIcons.size)];
    }

    getRandomCardTitle()
    {
        cardTitles = [
        "cardtitle_default",
        "cardtitle_ssdd",
        "cardtitle_20",
        "cardtitle_30",
        "cardtitle_40",
        "cardtitle_50",
        "cardtitle_60",
        "cardtitle_70",
        "cardtitle_70a",
        "cardtitle_dishtherock",
        "cardtitle_teamplayer",
        "cardtitle_sidekick",
        "cardtitle_lonewolf",
        "cardtitle_hairtrigger",
        "cardtitle_sureshot",
        "cardtitle_flyswatter",
        "cardtitle_closesupport",
        "cardtitle_overwatch",
        "cardtitle_nbk",
        "cardtitle_ghilliemist",
        "cardtitle_artofstealth",
        "cardtitle_timeontarget",
        "cardtitle_preemptive",
        "cardtitle_clusterbomb",
        "cardtitle_lowprofile",
        "cardtitle_ironlungs",
        "cardtitle_rival",
        "cardtitle_grassyknoll",
        "cardtitle_uavjammer",
        "cardtitle_prestige4",
        "cardtitle_destroyer",
        "cardtitle_its_sabotage",
        "cardtitle_shockandawe",
        "cardtitle_pyro",
        "cardtitle_concussive",
        "cardtitle_backfire",
        "cardtitle_shotdown",
        "cardtitle_hotshot",
        "cardtitle_denier",
        "cardtitle_quickdraw",
        "cardtitle_hiredgun",
        "cardtitle_bountyhunter",
        "cardtitle_absenteekiller",
        "cardtitle_blindfire",
        "cardtitle_gat",
        "cardtitle_handsfree",
        "cardtitle_nohands",
        "cardtitle_automator",
        "cardtitle_rainoffire",
        "cardtitle_steelreign",
        "cardtitle_globalthermo",
        "cardtitle_bombshell",
        "cardtitle_thabomb",
        "cardtitle_wopr",
        "cardtitle_20a",
        "cardtitle_dictator",
        "cardtitle_enemyofthestate",
        "cardtitle_rollingthunder",
        "cardtitle_bombsaway",
        "cardtitle_eod",
        "cardtitle_explosiveordinance",
        "cardtitle_madbomber",
        "cardtitle_boomboompow",
        "cardtitle_silentstrike",
        "cardtitle_invisible",
        "cardtitle_suppressor",
        "cardtitle_plasticman",
        "cardtitle_c4andafter",
        "cardtitle_iceman",
        "cardtitle_jumpjet",
        "cardtitle_truelies",
        "cardtitle_afterburner",
        "cardtitle_angelofdeath",
        "cardtitle_godhand",
        "cardtitle_deathfromabove",
        "cardtitle_readyfire",
        "cardtitle_invincible",
        "cardtitle_spectre",
        "cardtitle_planewhisperer",
        "cardtitle_brokenarrow",
        "cardtitle_carpetbomber",
        "cardtitle_hardtarget",
        "cardtitle_wargasm",
        "cardtitle_unbreakable",
        "cardtitle_tangodown",
        "cardtitle_avenger",
        "cardtitle_protectserve",
        "cardtitle_fullarsenal",
        "cardtitle_mvpassassin",
        "cardtitle_robinhood",
        "cardtitle_earlydetection",
        "cardtitle_hidef",
        "cardtitle_bigbrother",
        "cardtitle_amplifier",
        "cardtitle_givinstatic",
        "cardtitle_technokiller",
        "cardtitle_gettothechoppa",
        "cardtitle_cobrakai",
        "cardtitle_cobracommander",
        "cardtitle_dzclear",
        "cardtitle_airwolf",
        "cardtitle_stringfellow",
        "cardtitle_blackout",
        "cardtitle_transformer",
        "cardtitle_shotover",
        "cardtitle_badaboom",
        "cardtitle_genocidal",
        "cardtitle_sonicboom",
        "cardtitle_1bullet2kills",
        "cardtitle_kfactor",
        "cardtitle_bitethebullet",
        "cardtitle_harcoreonly",
        "cardtitle_bandolier",
        "cardtitle_bulletproof",
        "cardtitle_sigint",
        "cardtitle_starfishprime",
        "cardtitle_counterintel",
        "cardtitle_booyah",
        "cardtitle_og",
        "cardtitle_finishingtouch",
        "cardtitle_boomheadshot",
        "cardtitle_bloodmoney",
        "cardtitle_bam",
        "cardtitle_intergalactic",
        "cardtitle_watchman",
        "cardtitle_livelong",
        "cardtitle_clickclickboom",
        "cardtitle_stungun",
        "cardtitle_hardtokill",
        "cardtitle_popoff",
        "cardtitle_faceoff",
        "cardtitle_topgun",
        "cardtitle_armedanddangerous",
        "cardtitle_reloaded",
        "cardtitle_highcaliber",
        "cardtitle_itspersonal",
        "cardtitle_doctor",
        "cardtitle_fired",
        "cardtitle_ambush",
        "cardtitle_behindenemy",
        "cardtitle_pathfinder",
        "cardtitle_takeastab",
        "cardtitle_backstabber",
        "cardtitle_inciser",
        "cardtitle_highlander",
        "cardtitle_excalibur",
        "cardtitle_impaler",
        "cardtitle_bob",
        "cardtitle_legend",
        "cardtitle_epic",
        "cardtitle_sprayandpray",
        "cardtitle_submittoauthority",
        "cardtitle_xrayvision",
        "cardtitle_santaclaus",
        "cardtitle_timeismoney",
        "cardtitle_imrich",
        "cardtitle_pinpuller",
        "cardtitle_steelnerves",
        "cardtitle_skycaptain",
        "cardtitle_bullseye",
        "cardtitle_stickman",
        "cardtitle_theripper",
        "cardtitle_ghostrider",
        "cardtitle_rezero",
        "cardtitle_vulture",
        "cardtitle_mastatdon",
        "cardtitle_grimreaper",
        "cardtitle_jollygreen",
        "cardtitle_fireforget",
        "cardtitle_allyourbase",
        "cardtitle_dangerclose",
        "cardtitle_moneyshot",
        "cardtitle_makeitrain",
        "cardtitle_reversaloffortune",
        "cardtitle_doubleagent",
        "cardtitle_spygame",
        "cardtitle_madman",
        "cardtitle_philanthropist",
        "cardtitle_headsup",
        "cardtitle_biggertheyare",
        "cardtitle_harderthey",
        "cardtitle_partinggift",
        "cardtitle_deadline",
        "cardtitle_deadmansswitch",
        "cardtitle_dyingbreath",
        "cardtitle_prestige6",
        "cardtitle_hijacker",
        "cardtitle_masterblaster",
        "cardtitle_decathlete",
        "cardtitle_mach5",
        "cardtitle_2fast",
        "cardtitle_speeddemon",
        "cardtitle_drifter",
        "cardtitle_fullthrottle",
        "cardtitle_trackstar",
        "cardtitle_getreal",
        "cardtitle_dronekiller",
        "cardtitle_devastator",
        "cardtitle_bowdown",
        "cardtitle_omnipotent",
        "cardtitle_armyof1",
        "cardtitle_unbelievable",
        "cardtitle_coldsteel",
        "cardtitle_omnicide",
        "cardtitle_backsmasher",
        "cardtitle_headrush",
        "cardtitle_streaker",
        "cardtitle_theextreme",
        "cardtitle_allpro",
        "cardtitle_freerunner",
        "cardtitle_doubledown",
        "cardtitle_gambler",
        "cardtitle_prestige7",
        "cardtitle_dominofx",
        "cardtitle_6fears7",
        "cardtitle_droppincrates",
        "cardtitle_publicenemy",
        "cardtitle_feared",
        "cardtitle_predator",
        "cardtitle_accidentprone",
        "cardtitle_50a",
        "cardtitle_sbd",
        "cardtitle_no",
        "cardtitle_crackinskulls",
        "cardtitle_owned",
        "cardtitle_tagyoureit",
        "cardtitle_smashhit",
        "cardtitle_omfg",
        "cardtitle_juggernaut",
        "cardtitle_surgical",
        "cardtitle_survivor",
        "cardtitle_cloakanddagger",
        "cardtitle_copperfield",
        "cardtitle_quickchange",
        "cardtitle_lightsout",
        "cardtitle_oneinchpunch",
        "cardtitle_prestige5",
        "cardtitle_jointops",
        "cardtitle_40a",
        "cardtitle_blunttrauma",
        "cardtitle_comfortablynumb",
        "cardtitle_darkbringer",
        "cardtitle_sharepackage",
        "cardtitle_stuckonyou",
        "cardtitle_perfectionist",
        "cardtitle_30a",
        "cardtitle_voyeur",
        "cardtitle_chickmagnet",
        "cardtitle_flasher",
        "cardtitle_silentknight",
        "cardtitle_rejected",
        "cardtitle_klepto",
        "cardtitle_companioncrate",
        "cardtitle_heart",
        "cardtitle_heartbreaker",
        "cardtitle_fragout",
        "cardtitle_catchshrapnel",
        "cardtitle_pineappleexpress",
        "cardtitle_toxicavenger",
        "cardtitle_livingdead",
        "cardtitle_lastresort",
        "cardtitle_evildead",
        "cardtitle_phoenixrising",
        "cardtitle_infected",
        "cardtitle_friendswith",
        "cardtitle_uavrays",
        "cardtitle_mylilpwny",
        "cardtitle_martyr",
        "cardtitle_enemybenefits",
        "cardtitle_howthe",
        "cardtitle_idthief",
        "cardtitle_disruptor",
        "cardtitle_flatliner",
        "cardtitle_tacticaldeletion",
        "cardtitle_mastermind",
        "cardtitle_boilermaker",
        "cardtitle_pushindaisy",
        "cardtitle_notintheface",
        "cardtitle_plague",
        "cardtitle_blingbling",
        "cardtitle_claypigeon",
        "cardtitle_spirit",
        "cardtitle_straightup",
        "cardtitle_anarchist",
        "cardtitle_newjack",
        "cardtitle_ninja",
        "cardtitle_thinkfast",
        "cardtitle_fullforce",
        "cardtitle_squawkbox",
        "cardtitle_duckhunter",
        "cardtitle_cr1zby",
        "cardtitle_jackinthebox",
        "cardtitle_halfbaked",
        "cardtitle_clayback",
        "cardtitle_60a",
        "cardtitle_noobtuber",
        "cardtitle_endofline",
        "cardtitle_flag_united_states",
        "cardtitle_flag_uk",
        "cardtitle_flag_canada",
        "cardtitle_flag_australia",
        "cardtitle_flag_spain",
        "cardtitle_flag_austria",
        "cardtitle_flag_japan",
        "cardtitle_flag_brazil",
        "cardtitle_flag_swiss",
        "cardtitle_flag_russia",
        "cardtitle_flag_mexico",
        "cardtitle_flag_france",
        "cardtitle_flag_germany",
        "cardtitle_flag_italy",
        "cardtitle_flag_norway",
        "cardtitle_flag_greece",
        "cardtitle_flag_sweden",
        "cardtitle_flag_ireland",
        "cardtitle_flag_belgium",
        "cardtitle_flag_finland",
        "cardtitle_flag_luxemburg",
        "cardtitle_flag_czech",
        "cardtitle_flag_netherlands",
        "cardtitle_flag_newzealand",
        "cardtitle_flag_philippines",
        "cardtitle_flag_poland",
        "cardtitle_flag_portugal",
        "cardtitle_flag_denmark",
        "cardtitle_flag_saudiarabia",
        "cardtitle_flag_singapore",
        "cardtitle_flag_southafrica",
        "cardtitle_flag_southkorea",
        "cardtitle_flag_hongkong",
        "cardtitle_flag_india",
        "cardtitle_flag_taiwan",
        "cardtitle_flag_united_arab_emirates",
        "cardtitle_flag_elsalvador",
        "cardtitle_flag_china",
        "cardtitle_flag_iran",
        "cardtitle_patriot",
        "cardtitle_fng",
        "cardtitle_greatwhite",
        "cardtitle_continental",
        "cardtitle_conquerer",
        "cardtitle_terminator",
        "cardtitle_risingsun",
        "cardtitle_redeemer",
        "cardtitle_neutral",
        "cardtitle_prestige1",
        "cardtitle_prestige2",
        "cardtitle_prestige3",
        "cardtitle_prestige8",
        "cardtitle_prestige9",
        "cardtitle_prestige10",
        "cardtitle_famas_marksman",
        "cardtitle_m4_marksman",
        "cardtitle_scar_marksman",
        "cardtitle_ak47_marksman",
        "cardtitle_m16_marksman",
        "cardtitle_tavor_marksman",
        "cardtitle_fn2000_marksman",
        "cardtitle_masada_marksman",
        "cardtitle_fal_marksman",
        "cardtitle_ump45_marksman",
        "cardtitle_mp5k_marksman",
        "cardtitle_kriss_marksman",
        "cardtitle_p90_marksman",
        "cardtitle_uzi_marksman",
        "cardtitle_sa80_marksman",
        "cardtitle_rpd_marksman",
        "cardtitle_m240_marksman",
        "cardtitle_aug_marksman",
        "cardtitle_mg4_marksman",
        "cardtitle_barrett_marksman",
        "cardtitle_cheytac_marksman",
        "cardtitle_m21_marksman",
        "cardtitle_wa2000_marksman",
        "cardtitle_pp2000_marksman",
        "cardtitle_beretta393_marksman",
        "cardtitle_glock_marksman",
        "cardtitle_tmp_marksman",
        "cardtitle_usp_marksman",
        "cardtitle_beretta_marksman",
        "cardtitle_deserteagle_marksman",
        "cardtitle_coltanaconda_marksman",
        "cardtitle_m1014_marksman",
        "cardtitle_aa12_marksman",
        "cardtitle_striker_marksman",
        "cardtitle_model1887_marksman",
        "cardtitle_spas12_marksman",
        "cardtitle_ranger_marksman",
        "cardtitle_at4_marksman",
        "cardtitle_javelin_marksman",
        "cardtitle_m79_marksman",
        "cardtitle_rpg_marksman",
        "cardtitle_stinger_marksman",
        "cardtitle_famas_expert",
        "cardtitle_m4_expert",
        "cardtitle_scar_expert",
        "cardtitle_ak47_expert",
        "cardtitle_m16_expert",
        "cardtitle_tavor_expert",
        "cardtitle_fn2000_expert",
        "cardtitle_masada_expert",
        "cardtitle_fal_expert",
        "cardtitle_ump45_expert",
        "cardtitle_mp5k_expert",
        "cardtitle_kriss_expert",
        "cardtitle_p90_expert",
        "cardtitle_uzi_expert",
        "cardtitle_sa80_expert",
        "cardtitle_rpd_expert",
        "cardtitle_m240_expert",
        "cardtitle_aug_expert",
        "cardtitle_mg4_expert",
        "cardtitle_barrett_expert",
        "cardtitle_cheytac_expert",
        "cardtitle_m21_expert",
        "cardtitle_wa2000_expert",
        "cardtitle_pp2000_expert",
        "cardtitle_beretta393_expert",
        "cardtitle_glock_expert",
        "cardtitle_tmp_expert",
        "cardtitle_usp_expert",
        "cardtitle_beretta_expert",
        "cardtitle_deserteagle_expert",
        "cardtitle_coltanaconda_expert",
        "cardtitle_m1014_expert",
        "cardtitle_aa12_expert",
        "cardtitle_striker_expert",
        "cardtitle_model1887_expert",
        "cardtitle_spas12_expert",
        "cardtitle_ranger_expert",
        "cardtitle_at4_expert",
        "cardtitle_javelin_expert",
        "cardtitle_m79_expert",
        "cardtitle_rpg_expert",
        "cardtitle_stinger_expert",
        "cardtitle_famas_sharpshooter",
        "cardtitle_m4_sharpshooter",
        "cardtitle_scar_sharpshooter",
        "cardtitle_ak47_sharpshooter",
        "cardtitle_m16_sharpshooter",
        "cardtitle_tavor_sharpshooter",
        "cardtitle_fn2000_sharpshooter",
        "cardtitle_masada_sharpshooter",
        "cardtitle_fal_sharpshooter",
        "cardtitle_ump45_sharpshooter",
        "cardtitle_mp5k_sharpshooter",
        "cardtitle_kriss_sharpshooter",
        "cardtitle_p90_sharpshooter",
        "cardtitle_uzi_sharpshooter",
        "cardtitle_sa80_sharpshooter",
        "cardtitle_rpd_sharpshooter",
        "cardtitle_m240_sharpshooter",
        "cardtitle_aug_sharpshooter",
        "cardtitle_mg4_sharpshooter",
        "cardtitle_barrett_sharpshooter",
        "cardtitle_cheytac_sharpshooter",
        "cardtitle_m21_sharpshooter",
        "cardtitle_wa2000_sharpshooter",
        "cardtitle_famas_veteran",
        "cardtitle_m4_veteran",
        "cardtitle_scar_veteran",
        "cardtitle_ak47_veteran",
        "cardtitle_m16_veteran",
        "cardtitle_tavor_veteran",
        "cardtitle_fn2000_veteran",
        "cardtitle_masada_veteran",
        "cardtitle_fal_veteran",
        "cardtitle_ump45_veteran",
        "cardtitle_mp5k_veteran",
        "cardtitle_kriss_veteran",
        "cardtitle_p90_veteran",
        "cardtitle_uzi_veteran",
        "cardtitle_sa80_veteran",
        "cardtitle_rpd_veteran",
        "cardtitle_m240_veteran",
        "cardtitle_aug_veteran",
        "cardtitle_mg4_veteran",
        "cardtitle_barrett_veteran",
        "cardtitle_cheytac_veteran",
        "cardtitle_m21_veteran",
        "cardtitle_wa2000_veteran",
        "cardtitle_pp2000_veteran",
        "cardtitle_beretta393_veteran",
        "cardtitle_glock_veteran",
        "cardtitle_tmp_veteran",
        "cardtitle_usp_veteran",
        "cardtitle_beretta_veteran",
        "cardtitle_deserteagle_veteran",
        "cardtitle_coltanaconda_veteran",
        "cardtitle_m1014_veteran",
        "cardtitle_aa12_veteran",
        "cardtitle_striker_veteran",
        "cardtitle_model1887_veteran",
        "cardtitle_spas12_veteran",
        "cardtitle_ranger_veteran",
        "cardtitle_at4_veteran",
        "cardtitle_javelin_veteran",
        "cardtitle_m79_veteran",
        "cardtitle_rpg_veteran",
        "cardtitle_stinger_veteran",
        "cardtitle_sentryveteran",
        "cardtitle_predatorveteran",
        "cardtitle_airstrikeveteran",
        "cardtitle_harrierveteran",
        "cardtitle_heliveteran",
        "cardtitle_pavelowveteran",
        "cardtitle_stealthveteran",
        "cardtitle_chopperveteran",
        "cardtitle_ac130veteran",
        "cardtitle_bladeveteran",
        "cardtitle_laststandveteran",
        "cardtitle_silencerveteran",
        "cardtitle_flashveteran",
        "cardtitle_stunveteran",
        "cardtitle_famas_master",
        "cardtitle_m4_master",
        "cardtitle_scar_master",
        "cardtitle_ak47_master",
        "cardtitle_m16_master",
        "cardtitle_tavor_master",
        "cardtitle_fn2000_master",
        "cardtitle_masada_master",
        "cardtitle_fal_master",
        "cardtitle_ump45_master",
        "cardtitle_mp5k_master",
        "cardtitle_kriss_master",
        "cardtitle_p90_master",
        "cardtitle_uzi_master",
        "cardtitle_sa80_master",
        "cardtitle_rpd_master",
        "cardtitle_m240_master",
        "cardtitle_aug_master",
        "cardtitle_mg4_master",
        "cardtitle_barrett_master",
        "cardtitle_cheytac_master",
        "cardtitle_m21_master",
        "cardtitle_wa2000_master",
        "cardtitle_pp2000_master",
        "cardtitle_beretta393_master",
        "cardtitle_glock_master",
        "cardtitle_tmp_master",
        "cardtitle_usp_master",
        "cardtitle_beretta_master",
        "cardtitle_deserteagle_master",
        "cardtitle_coltanaconda_master",
        "cardtitle_m1014_master",
        "cardtitle_aa12_master",
        "cardtitle_striker_master",
        "cardtitle_model1887_master",
        "cardtitle_spas12_master",
        "cardtitle_ranger_master",
        "cardtitle_at4_master",
        "cardtitle_javelin_master",
        "cardtitle_m79_master",
        "cardtitle_rpg_master",
        "cardtitle_stinger_master",
        "cardtitle_sentrymaster",
        "cardtitle_predatormaster",
        "cardtitle_airstrikemaster",
        "cardtitle_harriermaster",
        "cardtitle_helimaster",
        "cardtitle_pavelowmaster",
        "cardtitle_stealthmaster",
        "cardtitle_choppermaster",
        "cardtitle_ac130master",
        "cardtitle_blademaster",
        "cardtitle_laststandmaster",
        "cardtitle_silencermaster",
        "cardtitle_flashmaster",
        "cardtitle_stunmaster"
        ];

        return cardTitles[RandomInt(cardTitles.size)];
    }