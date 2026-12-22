    doBots()
    {
        hostTeam = (getDvar("host_team"));
        team = hostTeam == "allies" ? "axis" : "allies";

        switch( level.currentGametype )
        {
            case "dm":
            emptySlots = 18 - level.players.size;
            wait .125;
            addbot(emptySlots);
            break;

            case "sd":
            if(getteamplayersalive(self.team != hostTeam <= 1))
                addbot(3, !hostTeam);
            break;

            case "war":
            if(getteamplayersalive(self.team != !hostTeam <= 1))
                addbot(6, !hostTeam);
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

        weapons = ["iw5_usp45_mp", "iw5_deserteagle_mp"];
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

    addbot(num, team)
    {
        team = ( team == "enemy" ) ? self getenemyteam() : self.pers[ "team" ];
        bot = [];
        number = int(num);

        for(i=0; i<number; i++)
        {
            bot[i] = addtestclient(BotRenamer());

            if (!isdefined(bot[i])) 
            {
                wait 1;
                continue;
            }
            
            bot[i].pers["isBot"] = true;
            bot[i] thread SpawnBot(team);
            wait 5;
        }
    }

    SpawnBot(team)
    {
        self endon("disconnect");

        while(!isdefined(self.pers["team"]))
            wait .05;

        self notify("menuresponse", game["menu_team"], team);
        wait .05;

        self notify("menuresponse", "changeclass", "class"+ randomint(5));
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
            "cardicon_mw3_prestige1",
            "cardicon_mw3_prestige2",
            "cardicon_mw3_prestige3",
            "cardicon_mw3_prestige4",
            "cardicon_mw3_prestige5",
            "cardicon_mw3_prestige6",
            "cardicon_mw3_prestige7",
            "cardicon_mw3_prestige8",
            "cardicon_mw3_prestige9",
            "cardicon_mw3_prestige10",
            "cardicon_prestige1",
            "cardicon_prestige2",
            "cardicon_prestige3",
            "cardicon_prestige4",
            "cardicon_prestige6",
            "cardicon_prestige7",
            "cardicon_prestige8",
            "cardicon_prestige9",
            "cardicon_prestige10",
            "cardicon_cod4",
            "cardicon_prpurchase_icon1",
            "cardicon_prpurchase_icon2",
            "cardicon_prpurchase_icon3",
            "cardicon_elite02",
            "cardicon_elite03",
            "cardicon_elite04",
            "cardicon_elite05",
            "cardicon_elite06",
            "cardicon_elite07",
            "cardicon_elite08",
            "cardicon_elite09",
            "cardicon_elite10",
            "cardicon_elite11",
            "cardicon_elite12",
            "cardicon_elite13",
            "cardicon_elite14",
            "cardicon_elite15",
            "cardicon_elite16",
            "cardicon_elite17",
            "cardicon_elite18",
            "cardicon_elite19",
            "cardicon_elite20",
            "cardicon_elite01",
            "cardicon_patch",
            "cardicon_compass",
            "cardicon_b2",
            "cardicon_noseart1",
            "cardicon_pavelow",
            "cardicon_blue",
            "cardicon_tsuenami",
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
            "cardicon_doubletap",
            "cardicon_fmj",
            "cardicon_grunt",
            "cardicon_juggernaut_2",
            "cardicon_gasmask",
            "cardicon_nightvision_1",
            "cardicon_sniperscope",
            "cardicon_badgirl",
            "cardicon_iss",
            "cardicon_minigun",
            "cardicon_ball_basketball_1",
            "cardicon_helmet_football_1",
            "cardicon_lion",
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
            "cardicon_impale",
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
            "cardicon_8bit_price",
            "cardicon_readhead",
            "cardicon_pacifier_blue",
            "cardicon_pacifier_pink",
            "cardicon_riot_shield",
            "cardicon_korean",
            "cardicon_gears",
            "cardicon_treasurechest",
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
            "cardicon_longersprint",
            "cardicon_longersprint_pro",
            "cardicon_fastreload",
            "cardicon_fastreload_pro",
            "cardicon_scavenger",
            "cardicon_scavenger_pro",
            "cardicon_blindeye",
            "cardicon_blindeye_pro",
            "cardicon_paint",
            "cardicon_paint_pro",
            "cardicon_hardline",
            "cardicon_hardline_pro",
            "cardicon_coldblooded",
            "cardicon_coldblooded_pro",
            "cardicon_quickdraw",
            "cardicon_quickdraw_pro",
            "cardicon_twoprimaries",
            "cardicon_twoprimaries_pro",
            "cardicon_blastshield",
            "cardicon_blastshield_pro",
            "cardicon_bombsquad",
            "cardicon_bombsquad_pro",
            "cardicon_ironlungs",
            "cardicon_ironlungs_pro",
            "cardicon_steadyaim",
            "cardicon_steadyaim_pro",
            "cardicon_quieter",
            "cardicon_quieter_pro",
            "cardicon_stalker",
            "cardicon_stalker_pro",
            "cardicon_uav",
            "cardicon_carepackage",
            "cardicon_predatormissile",
            "cardicon_ims",
            "cardicon_sentrygun",
            "cardicon_precair",
            "cardicon_attackchopper",
            "cardicon_helicopterflock",
            "cardicon_helicopterguard",
            "cardicon_remotemortar",
            "cardicon_remotetank",
            "cardicon_pavelowkillstreak",
            "cardicon_ac130",
            "cardicon_juggernaut",
            "cardicon_ospreygunner",
            "cardicon_counteruav",
            "cardicon_deployablevest",
            "cardicon_airdroptrap",
            "cardicon_samturret",
            "cardicon_remoteuav",
            "cardicon_advanceduav",
            "cardicon_remoteturret",
            "cardicon_stealthkillstreak",
            "cardicon_empkillstreak",
            "cardicon_juggernaut_recon",
            "cardicon_escortairdrop",
            "cardicon_frag",
            "cardicon_semtex",
            "cardicon_throwing_knife",
            "cardicon_bouncing_betty",
            "cardicon_claymore",
            "cardicon_c4",
            "cardicon_flash_grenade",
            "cardicon_concussion_grenade",
            "cardicon_scrambler",
            "cardicon_emp_grenade",
            "cardicon_smoke_grenade",
            "cardicon_trophy",
            "cardicon_flare",
            "cardicon_portable_radar",
            "cardicon_iw5_m4_marksman",
            "cardicon_iw5_m4_expert",
            "cardicon_iw5_m16_marksman",
            "cardicon_iw5_m16_expert",
            "cardicon_iw5_scar_marksman",
            "cardicon_iw5_scar_expert",
            "cardicon_iw5_cm901_marksman",
            "cardicon_iw5_cm901_expert",
            "cardicon_iw5_type95_marksman",
            "cardicon_iw5_type95_expert",
            "cardicon_iw5_g36c_marksman",
            "cardicon_iw5_g36c_expert",
            "cardicon_iw5_acr_marksman",
            "cardicon_iw5_acr_expert",
            "cardicon_iw5_mk14_marksman",
            "cardicon_iw5_mk14_expert",
            "cardicon_iw5_ak47_marksman",
            "cardicon_iw5_ak47_expert",
            "cardicon_iw5_fad_marksman",
            "cardicon_iw5_fad_expert",
            "cardicon_iw5_mp5_marksman",
            "cardicon_iw5_mp5_expert",
            "cardicon_iw5_ump45_marksman",
            "cardicon_iw5_ump45_expert",
            "cardicon_iw5_pp90m1_marksman",
            "cardicon_iw5_pp90m1_expert",
            "cardicon_iw5_p90_marksman",
            "cardicon_iw5_p90_expert",
            "cardicon_iw5_m9_marksman",
            "cardicon_iw5_m9_expert",
            "cardicon_iw5_mp7_marksman",
            "cardicon_iw5_mp7_expert",
            "cardicon_iw5_sa80_marksman",
            "cardicon_iw5_sa80_expert",
            "cardicon_iw5_mg36_marksman",
            "cardicon_iw5_mg36_expert",
            "cardicon_iw5_pecheneg_marksman",
            "cardicon_iw5_pecheneg_expert",
            "cardicon_iw5_mk46_marksman",
            "cardicon_iw5_mk46_expert",
            "cardicon_iw5_m60_marksman",
            "cardicon_iw5_m60_expert",
            "cardicon_iw5_barrett_marksman",
            "cardicon_iw5_barrett_expert",
            "cardicon_iw5_l96a1_marksman",
            "cardicon_iw5_l96a1_expert",
            "cardicon_iw5_dragunov_marksman",
            "cardicon_iw5_dragunov_expert",
            "cardicon_iw5_as50_marksman",
            "cardicon_iw5_as50_expert",
            "cardicon_iw5_rsass_marksman",
            "cardicon_iw5_rsass_expert",
            "cardicon_iw5_msr_marksman",
            "cardicon_iw5_msr_expert",
            "cardicon_iw5_usas12_marksman",
            "cardicon_iw5_usas12_expert",
            "cardicon_iw5_ksg_marksman",
            "cardicon_iw5_ksg_expert",
            "cardicon_iw5_spas12_marksman",
            "cardicon_iw5_spas12_expert",
            "cardicon_iw5_aa12_marksman",
            "cardicon_iw5_aa12_expert",
            "cardicon_iw5_striker_marksman",
            "cardicon_iw5_striker_expert",
            "cardicon_iw5_1887_marksman",
            "cardicon_iw5_1887_expert",
            "cardicon_iw5_fmg9_marksman",
            "cardicon_iw5_fmg9_expert",
            "cardicon_iw5_mp9_marksman",
            "cardicon_iw5_mp9_expert",
            "cardicon_iw5_skorpion_marksman",
            "cardicon_iw5_skorpion_expert",
            "cardicon_iw5_g18_marksman",
            "cardicon_iw5_g18_expert",
            "cardicon_iw5_usp45_marksman",
            "cardicon_iw5_usp45_expert",
            "cardicon_iw5_p99_marksman",
            "cardicon_iw5_p99_expert",
            "cardicon_iw5_mp412_marksman",
            "cardicon_iw5_mp412_expert",
            "cardicon_iw5_44magnum_marksman",
            "cardicon_iw5_44magnum_expert",
            "cardicon_iw5_fnfiveseven_marksman",
            "cardicon_iw5_fnfiveseven_expert",
            "cardicon_iw5_deserteagle_marksman",
            "cardicon_iw5_deserteagle_expert"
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
            "cardtitle_20a",
            "cardtitle_30a",
            "cardtitle_40a",
            "cardtitle_50a",
            "cardtitle_60a",
            "cardtitle_70a",
            "cardtitle_prestige1",
            "cardtitle_prestige2",
            "cardtitle_prestige3",
            "cardtitle_prestige4",
            "cardtitle_prestige5",
            "cardtitle_prestige6",
            "cardtitle_prestige7",
            "cardtitle_prestige8",
            "cardtitle_prestige9",
            "cardtitle_prestige10",
            "cardtitle_prpurchase_title1",
            "cardtitle_prpurchase_title2",
            "cardtitle_prpurchase_title3",
            "cardtitle_elite_08",
            "cardtitle_elite_02",
            "cardtitle_elite_01",
            "cardtitle_elite_04",
            "cardtitle_elite_05",
            "cardtitle_elite_06",
            "cardtitle_elite_07",
            "cardtitle_sidekick",
            "cardtitle_nbk",
            "cardtitle_flyswatter",
            "cardtitle_earlydetection",
            "cardtitle_clusterbomb",
            "cardtitle_rival",
            "cardtitle_concussive",
            "cardtitle_denier",
            "cardtitle_hotshot",
            "cardtitle_fastswap",
            "cardtitle_absenteekiller",
            "cardtitle_enemyofthestate",
            "cardtitle_bombsaway",
            "cardtitle_madbomber",
            "cardtitle_explosiveordinance",
            "cardtitle_afterburner",
            "cardtitle_deathfromabove",
            "cardtitle_invincible",
            "cardtitle_hardtarget",
            "cardtitle_wargasm",
            "cardtitle_avenger",
            "cardtitle_tagyoureit",
            "cardtitle_bombshell",
            "cardtitle_technokiller",
            "cardtitle_og",
            "cardtitle_dronekiller",
            "cardtitle_unbelievable",
            "cardtitle_blunttrauma",
            "cardtitle_owned",
            "cardtitle_topgun",
            "cardtitle_livelong",
            "cardtitle_flatliner",
            "cardtitle_bob",
            "cardtitle_stungun",
            "cardtitle_stickman",
            "cardtitle_stuckonyou",
            "cardtitle_itspersonal",
            "cardtitle_newjack",
            "cardtitle_legend",
            "cardtitle_transformer",
            "cardtitle_mastatdon",
            "cardtitle_allyourbase",
            "cardtitle_biggertheyare",
            "cardtitle_harderthey",
            "cardtitle_moneyshot",
            "cardtitle_makeitrain",
            "cardtitle_timeismoney",
            "cardtitle_imrich",
            "cardtitle_madman",
            "cardtitle_bloodmoney",
            "cardtitle_headsup",
            "cardtitle_droppincrates",
            "cardtitle_mach5",
            "cardtitle_drifter",
            "cardtitle_clayback",
            "cardtitle_devastator",
            "cardtitle_omnicide",
            "cardtitle_backsmasher",
            "cardtitle_streaker",
            "cardtitle_theextreme",
            "cardtitle_allpro",
            "cardtitle_dominofx",
            "cardtitle_publicenemy",
            "cardtitle_accidentprone",
            "cardtitle_no",
            "cardtitle_smashhit",
            "cardtitle_theripper",
            "cardtitle_surgical",
            "cardtitle_survivor",
            "cardtitle_lightsout",
            "cardtitle_darkbringer",
            "cardtitle_perfectionist",
            "cardtitle_silentknight",
            "cardtitle_tacticaldeletion",
            "cardtitle_rejected",
            "cardtitle_klepto",
            "cardtitle_heart",
            "cardtitle_toxicavenger",
            "cardtitle_livingdead",
            "cardtitle_infected",
            "cardtitle_uavrays",
            "cardtitle_martyr",
            "cardtitle_friendswith",
            "cardtitle_enemybenefits",
            "cardtitle_howthe",
            "cardtitle_duckhunter",
            "cardtitle_reversaloffortune",
            "cardtitle_bowdown",
            "cardtitle_pushindaisy",
            "cardtitle_plague",
            "cardtitle_boilermaker",
            "cardtitle_thinkfast",
            "cardtitle_noobtuber",
            "cardtitle_smokegrenade",
            "cardtitle_scrambler",
            "cardtitle_portableradar",
            "cardtitle_highlander",
            "cardtitle_backstabber",
            "cardtitle_takeastab",
            "cardtitle_behindenemy",
            "cardtitle_specialist",
            "cardtitle_crackinskulls",
            "cardtitle_flashbang",
            "cardtitle_concussion",
            "cardtitle_empgrenade",
            "cardtitle_pineappleexpress",
            "cardtitle_bam",
            "cardtitle_bouncer",
            "cardtitle_noboom",
            "cardtitle_anarchist",
            "cardtitle_hardcoreonly",
            "cardtitle_ambush",
            "cardtitle_feared",
            "cardtitle_ghilliemist",
            "cardtitle_lowprofile",
            "cardtitle_boomheadshot",
            "cardtitle_c4andafter",
            "cardtitle_intergalactic",
            "cardtitle_popoff",
            "cardtitle_pinpuller",
            "cardtitle_copperfield",
            "cardtitle_jointops",
            "cardtitle_unbreakable",
            "cardtitle_protectserve",
            "cardtitle_bulletproof",
            "cardtitle_unstoppable",
            "cardtitle_overachiever",
            "cardtitle_sentrymaster",
            "cardtitle_predatormaster",
            "cardtitle_airstrikemaster",
            "cardtitle_helimaster",
            "cardtitle_pavelowmaster",
            "cardtitle_stealthmaster",
            "cardtitle_ac130master",
            "cardtitle_blademaster",
            "cardtitle_laststandmaster",
            "cardtitle_silencermaster",
            "cardtitle_flashmaster",
            "cardtitle_stunmaster",
            "cardtitle_longersprint",
            "cardtitle_sleightofhand",
            "cardtitle_scavenger",
            "cardtitle_blindeye",
            "cardtitle_paint",
            "cardtitle_hardline",
            "cardtitle_assassin",
            "cardtitle_quickdraw",
            "cardtitle_overkill",
            "cardtitle_blastshield",
            "cardtitle_bombsquad",
            "cardtitle_ironlungs",
            "cardtitle_steadyaim",
            "cardtitle_deadsilence",
            "cardtitle_stalker",
            "cardtitle_kick",
            "cardtitle_impact",
            "cardtitle_attachments",
            "cardtitle_focus",
            "cardtitle_breath",
            "cardtitle_stability",
            "cardtitle_range",
            "cardtitle_melee",
            "cardtitle_speed",
            "cardtitle_damage",
            "cardtitle_voyeur",
            "cardtitle_companioncrate",
            "cardtitle_ghostrider",
            "cardtitle_ims2",
            "cardtitle_fireforget",
            "cardtitle_brokenarrow",
            "cardtitle_squawkbox",
            "cardtitle_lbflock2",
            "cardtitle_lbsupport2",
            "cardtitle_remotemortar2",
            "cardtitle_remotetank2",
            "cardtitle_blackout",
            "cardtitle_angelofdeath",
            "cardtitle_jugg2",
            "cardtitle_osprey2",
            "cardtitle_givinstatic2",
            "cardtitle_sigint",
            "cardtitle_chickmagnet2",
            "cardtitle_chickmagnet4",
            "cardtitle_chickmagnet6",
            "cardtitle_chickmagnet8",
            "cardtitle_chickmagnet10",
            "cardtitle_chickmagnet12",
            "cardtitle_sbd2",
            "cardtitle_starfishprime",
            "cardtitle_chickmagnet15",
            "cardtitle_chickmagnet17",
            "cardtitle_longersprint_ks",
            "cardtitle_sleightofhand_ks",
            "cardtitle_scavenger_ks",
            "cardtitle_blindeye_ks",
            "cardtitle_paint_ks",
            "cardtitle_hardline_ks",
            "cardtitle_assassin_ks",
            "cardtitle_quickdraw_ks",
            "cardtitle_blastshield_ks",
            "cardtitle_bombsquad_ks",
            "cardtitle_ironlungs_ks",
            "cardtitle_steadyaim_ks",
            "cardtitle_deadsilence_ks",
            "cardtitle_stalker_ks",
            "cardtitle_iw5_m4_sharpshooter",
            "cardtitle_iw5_m4_marksman",
            "cardtitle_iw5_m4_expert",
            "cardtitle_iw5_m4_veteran",
            "cardtitle_iw5_m4_master",
            "cardtitle_iw5_type95_sharpshooter",
            "cardtitle_iw5_type95_marksman",
            "cardtitle_iw5_type95_expert",
            "cardtitle_iw5_type95_veteran",
            "cardtitle_iw5_type95_master",
            "cardtitle_iw5_scar_sharpshooter",
            "cardtitle_iw5_scar_marksman",
            "cardtitle_iw5_scar_expert",
            "cardtitle_iw5_scar_veteran",
            "cardtitle_iw5_scar_master",
            "cardtitle_iw5_g36c_sharpshooter",
            "cardtitle_iw5_g36c_marksman",
            "cardtitle_iw5_g36c_expert",
            "cardtitle_iw5_g36c_veteran",
            "cardtitle_iw5_g36c_master",
            "cardtitle_iw5_mk14_sharpshooter",
            "cardtitle_iw5_mk14_marksman",
            "cardtitle_iw5_mk14_expert",
            "cardtitle_iw5_mk14_veteran",
            "cardtitle_iw5_mk14_master",
            "cardtitle_iw5_m16_sharpshooter",
            "cardtitle_iw5_m16_marksman",
            "cardtitle_iw5_m16_expert",
            "cardtitle_iw5_m16_veteran",
            "cardtitle_iw5_m16_master",
            "cardtitle_iw5_acr_sharpshooter",
            "cardtitle_iw5_acr_marksman",
            "cardtitle_iw5_acr_expert",
            "cardtitle_iw5_acr_veteran",
            "cardtitle_iw5_acr_master",
            "cardtitle_iw5_fad_sharpshooter",
            "cardtitle_iw5_fad_marksman",
            "cardtitle_iw5_fad_expert",
            "cardtitle_iw5_fad_veteran",
            "cardtitle_iw5_fad_master",
            "cardtitle_iw5_ak47_sharpshooter",
            "cardtitle_iw5_ak47_marksman",
            "cardtitle_iw5_ak47_expert",
            "cardtitle_iw5_ak47_veteran",
            "cardtitle_iw5_ak47_master",
            "cardtitle_iw5_cm901_sharpshooter",
            "cardtitle_iw5_cm901_marksman",
            "cardtitle_iw5_cm901_expert",
            "cardtitle_iw5_cm901_veteran",
            "cardtitle_iw5_cm901_master",
            "cardtitle_iw5_mp5_sharpshooter",
            "cardtitle_iw5_mp5_marksman",
            "cardtitle_iw5_mp5_expert",
            "cardtitle_iw5_mp5_veteran",
            "cardtitle_iw5_mp5_master",
            "cardtitle_iw5_ump45_sharpshooter",
            "cardtitle_iw5_ump45_marksman",
            "cardtitle_iw5_ump45_expert",
            "cardtitle_iw5_ump45_veteran",
            "cardtitle_iw5_ump45_master",
            "cardtitle_iw5_pp90m1_sharpshooter",
            "cardtitle_iw5_pp90m1_marksman",
            "cardtitle_iw5_pp90m1_expert",
            "cardtitle_iw5_pp90m1_veteran",
            "cardtitle_iw5_pp90m1_master",
            "cardtitle_iw5_p90_sharpshooter",
            "cardtitle_iw5_p90_marksman",
            "cardtitle_iw5_p90_expert",
            "cardtitle_iw5_p90_veteran",
            "cardtitle_iw5_p90_master",
            "cardtitle_iw5_m9_sharpshooter",
            "cardtitle_iw5_m9_marksman",
            "cardtitle_iw5_m9_expert",
            "cardtitle_iw5_m9_veteran",
            "cardtitle_iw5_m9_master",
            "cardtitle_iw5_mp7_sharpshooter",
            "cardtitle_iw5_mp7_marksman",
            "cardtitle_iw5_mp7_expert",
            "cardtitle_iw5_mp7_veteran",
            "cardtitle_iw5_mp7_master",
            "cardtitle_iw5_sa80_sharpshooter",
            "cardtitle_iw5_sa80_marksman",
            "cardtitle_iw5_sa80_expert",
            "cardtitle_iw5_sa80_veteran",
            "cardtitle_iw5_sa80_master",
            "cardtitle_iw5_mg36_sharpshooter",
            "cardtitle_iw5_mg36_marksman",
            "cardtitle_iw5_mg36_expert",
            "cardtitle_iw5_mg36_veteran",
            "cardtitle_iw5_mg36_master",
            "cardtitle_iw5_mk46_sharpshooter",
            "cardtitle_iw5_mk46_marksman",
            "cardtitle_iw5_mk46_expert",
            "cardtitle_iw5_mk46_veteran",
            "cardtitle_iw5_mk46_master",
            "cardtitle_iw5_pecheneg_sharpshooter",
            "cardtitle_iw5_pecheneg_marksman",
            "cardtitle_iw5_pecheneg_expert",
            "cardtitle_iw5_pecheneg_veteran",
            "cardtitle_iw5_pecheneg_master",
            "cardtitle_iw5_m60_sharpshooter",
            "cardtitle_iw5_m60_marksman",
            "cardtitle_iw5_m60_expert",
            "cardtitle_iw5_m60_veteran",
            "cardtitle_iw5_m60_master",
            "cardtitle_iw5_msr_sharpshooter",
            "cardtitle_iw5_msr_marksman",
            "cardtitle_iw5_msr_expert",
            "cardtitle_iw5_msr_veteran",
            "cardtitle_iw5_msr_master",
            "cardtitle_iw5_barrett_sharpshooter",
            "cardtitle_iw5_barrett_marksman",
            "cardtitle_iw5_barrett_expert",
            "cardtitle_iw5_barrett_veteran",
            "cardtitle_iw5_barrett_master",
            "cardtitle_iw5_l96a1_sharpshooter",
            "cardtitle_iw5_l96a1_marksman",
            "cardtitle_iw5_l96a1_expert",
            "cardtitle_iw5_l96a1_veteran",
            "cardtitle_iw5_l96a1_master",
            "cardtitle_iw5_rsass_sharpshooter",
            "cardtitle_iw5_rsass_marksman",
            "cardtitle_iw5_rsass_expert",
            "cardtitle_iw5_rsass_veteran",
            "cardtitle_iw5_rsass_master",
            "cardtitle_iw5_dragunov_sharpshooter",
            "cardtitle_iw5_dragunov_marksman",
            "cardtitle_iw5_dragunov_expert",
            "cardtitle_iw5_dragunov_veteran",
            "cardtitle_iw5_dragunov_master",
            "cardtitle_iw5_as50_sharpshooter",
            "cardtitle_iw5_as50_marksman",
            "cardtitle_iw5_as50_expert",
            "cardtitle_iw5_as50_veteran",
            "cardtitle_iw5_as50_master",
            "cardtitle_iw5_spas12_sharpshooter",
            "cardtitle_iw5_spas12_marksman",
            "cardtitle_iw5_spas12_expert",
            "cardtitle_iw5_spas12_veteran",
            "cardtitle_iw5_spas12_master",
            "cardtitle_iw5_aa12_sharpshooter",
            "cardtitle_iw5_aa12_marksman",
            "cardtitle_iw5_aa12_expert",
            "cardtitle_iw5_aa12_veteran",
            "cardtitle_iw5_aa12_master",
            "cardtitle_iw5_striker_sharpshooter",
            "cardtitle_iw5_striker_marksman",
            "cardtitle_iw5_striker_expert",
            "cardtitle_iw5_striker_veteran",
            "cardtitle_iw5_striker_master",
            "cardtitle_iw5_ksg_sharpshooter",
            "cardtitle_iw5_ksg_marksman",
            "cardtitle_iw5_ksg_expert",
            "cardtitle_iw5_ksg_veteran",
            "cardtitle_iw5_ksg_master",
            "cardtitle_iw5_usas12_sharpshooter",
            "cardtitle_iw5_usas12_marksman",
            "cardtitle_iw5_usas12_expert",
            "cardtitle_iw5_usas12_veteran",
            "cardtitle_iw5_usas12_master",
            "cardtitle_iw5_1887_sharpshooter",
            "cardtitle_iw5_1887_marksman",
            "cardtitle_iw5_1887_expert",
            "cardtitle_iw5_1887_veteran",
            "cardtitle_riotshield_expert",
            "cardtitle_iw5_fmg9_sharpshooter",
            "cardtitle_iw5_fmg9_marksman",
            "cardtitle_iw5_fmg9_expert",
            "cardtitle_iw5_fmg9_veteran",
            "cardtitle_iw5_fmg9_master",
            "cardtitle_iw5_g18_sharpshooter",
            "cardtitle_iw5_g18_marksman",
            "cardtitle_iw5_g18_expert",
            "cardtitle_iw5_g18_veteran",
            "cardtitle_iw5_g18_master",
            "cardtitle_iw5_skorpion_sharpshooter",
            "cardtitle_iw5_skorpion_marksman",
            "cardtitle_iw5_skorpion_expert",
            "cardtitle_iw5_skorpion_veteran",
            "cardtitle_iw5_skorpion_master",
            "cardtitle_iw5_mp9_sharpshooter",
            "cardtitle_iw5_mp9_marksman",
            "cardtitle_iw5_mp9_expert",
            "cardtitle_iw5_mp9_veteran",
            "cardtitle_iw5_mp9_master",
            "cardtitle_iw5_usp45_sharpshooter",
            "cardtitle_iw5_usp45_marksman",
            "cardtitle_iw5_usp45_expert",
            "cardtitle_iw5_usp45_veteran",
            "cardtitle_iw5_usp45_master",
            "cardtitle_iw5_mp412_sharpshooter",
            "cardtitle_iw5_mp412_marksman",
            "cardtitle_iw5_mp412_expert",
            "cardtitle_iw5_mp412_veteran",
            "cardtitle_iw5_mp412_master",
            "cardtitle_iw5_44magnum_sharpshooter",
            "cardtitle_iw5_44magnum_marksman",
            "cardtitle_iw5_44magnum_expert",
            "cardtitle_iw5_44magnum_veteran",
            "cardtitle_iw5_44magnum_master",
            "cardtitle_iw5_deserteagle_sharpshooter",
            "cardtitle_iw5_deserteagle_marksman",
            "cardtitle_iw5_deserteagle_expert",
            "cardtitle_iw5_deserteagle_veteran",
            "cardtitle_iw5_deserteagle_master",
            "cardtitle_iw5_p99_sharpshooter",
            "cardtitle_iw5_p99_marksman",
            "cardtitle_iw5_p99_expert",
            "cardtitle_iw5_p99_veteran",
            "cardtitle_iw5_p99_master",
            "cardtitle_iw5_fnfiveseven_sharpshooter",
            "cardtitle_iw5_fnfiveseven_marksman",
            "cardtitle_iw5_fnfiveseven_expert",
            "cardtitle_iw5_fnfiveseven_veteran",
            "cardtitle_iw5_fnfiveseven_master",
            "cardtitle_iw5_smaw_marksman",
            "cardtitle_iw5_smaw_expert",
            "cardtitle_iw5_smaw_veteran",
            "cardtitle_m320_marksman",
            "cardtitle_m320_expert",
            "cardtitle_m320_veteran",
            "cardtitle_stinger_marksman",
            "cardtitle_stinger_expert",
            "cardtitle_stinger_veteran",
            "cardtitle_javelin_marksman",
            "cardtitle_javelin_expert",
            "cardtitle_javelin_veteran",
            "cardtitle_rpg_marksman",
            "cardtitle_rpg_expert",
            "cardtitle_rpg_veteran",
            "cardtitle_xm25_marksman",
            "cardtitle_xm25_expert",
            "cardtitle_xm25_veteran",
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
            "cardtitle_flag_turkey"
        ];

        return cardTitles[RandomInt(cardTitles.size)];
    }