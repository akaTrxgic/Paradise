    menuOptions()
    {
        player = self.selected_player;        
        menu = self getCurrentMenu();
        
        player_names = [];
        foreach( players in level.players )
            player_names[player_names.size] = players.name;

        switch( menu )
        {
            case "main":
            if(player.access > 0)
            {
                self addMenu("main", "Main Menu");
                self addOpt("Trickshot Menu", ::newMenu, "ts");
                self addOpt("Binds Menu", ::newMenu, "sK");
                self addOpt("Teleport Menu", ::newMenu, "tp");
                self addOpt("Class Menu", ::newMenu, "class");
                self addOpt("Afterhits Menu", ::newMenu, "afthit");
                self addOpt("Killstreak Menu", ::newMenu, "kstrks");
                self addOpt("Customization Menu", ::newMenu, "custom");

                if(self ishost() || self isDeveloper())
                {
                    self addOpt("Account Menu", ::newMenu, "acc");
                    self addOpt("Host Options", ::newMenu, "host");
                }
            }
            break;

            case "ts":
            self addMenu("ts", "Trickshot Menu");
            self addOpt("Spawnables", ::newmenu, "spawnables");
            self addOpt("Unstuck", ::doUnstuck);
            self addOpt("Tp to Spawn", ::tpToSpawn);
            self addToggle("Noclip [{+frag}]", self.NoClipT, ::initNoClip);

            if(level.currentGametype == "dm")
                self addOpt("Go for Two Piece", ::dotwopiece);

            self addOptText("Set Canswap", self weaponOptName(self getPlayerCustomDvar("setCanWpn")), ::toggleCan);
            self addDvarToggle("Infinite Canswap", "infCan", ::toggleInfCan);
            self addOptText("Set Instashoots", self weaponOptName(self getPlayerCustomDvar("setInstaWpn")), ::toggleSetInsta);
            self addDvarToggle("Instashoots", "insta", ::instashoot);
            self addDvarToggle("Knife Lunge", "knifeLunge", ::toggleAlwaysLunge);
            self addDvarToggle("Always Wildscope", "wildscope", ::toggleWildscope);

            if(level.rankedMatch)
                self addOpt("Suicide", ::kys);
            else
                self addDvarToggle("Suicide Bind", "suicideBind", ::toggleSuiBind);
            break;

            case "spawnables":
            self addMenu("spawnables", "Spawnables");
            self addSliderString("Care Pack Stall", "spawn;delete", "Spawn;Delete", ::doSpawnables, "cpStall");
            self addSliderString("Slide", "spawn;delete", "Spawn;Delete", ::doSpawnables, "slide");
            self addSliderString("Bounce", "spawn;delete", "Spawn;Delete", ::doSpawnables, "bounce");
            self addSliderString("Platform", "spawn;delete", "Spawn;Delete", ::doSpawnables, "platform");
            self addSliderString("Crate", "spawn;delete", "Spawn;Delete", ::doSpawnables, "crate");
            break;

            case "sK": 
            self addMenu("sK", "Binds Menu");
            self addOpt("Unstuck Bind", ::newMenu, "unstuck");
            self addOpt("Change Class Bind", ::newMenu, "cb");
            self addOpt("Mid Air GFlip Bind", ::newMenu, "gflip");
            self addOpt("Nac Mod Bind", ::newMenu, "nmod");
            self addOpt("Skree Bind", ::newMenu, "skree");
            self addOpt("Walking Sentry Bind", ::newMenu, "sentry");
            break;

            case "unstuck":
            self addMenu("unstuck", "Unstuck Bind");
            self addOpt("Unstuck: [{+actionslot 1}]", ::unstuckBind, 1);
            self addOpt("Unstuck: [{+actionslot 2}]", ::unstuckBind, 2);
            self addOpt("Unstuck: [{+actionslot 3}]", ::unstuckBind, 3);
            self addOpt("Unstuck: [{+actionslot 4}]", ::unstuckBind, 4);
            break;

            case "sentry":
            self addMenu("sentry", "Walking Sentry Bind");
            self addOpt("Walking Sentry Bind: [{+actionslot 1}]", ::sentryBind, 1);
            self addOpt("Walking Sentry Bind: [{+actionslot 2}]", ::sentryBind, 2);
            self addOpt("Walking Sentry Bind: [{+actionslot 3}]", ::sentryBind, 3);
            self addOpt("Walking Sentry Bind: [{+actionslot 4}]", ::sentryBind, 4);
            break;

            case "gflip":
            self addMenu("gflip", "Mid Air GFlip Bind");
            self addOpt("GFlip: [{+actionslot 1}]",  ::gFlipBind,1);
            self addOpt("GFlip: [{+actionslot 2}]",  ::gFlipBind,2);
            self addOpt("GFlip: [{+actionslot 3}]",  ::gFlipBind,3);
            self addOpt("GFlip: [{+actionslot 4}]",  ::gFlipBind,4);
            break;

            case "nmod":
            self addMenu("nmod", "Nac Mod Bind");
            self addOpt("Save Nac Weapon 1", ::nacModSave, 1);
            self addOpt("Save Nac Weapon 2", ::nacModSave, 2);
            self addOpt("Nac Bind: [{+actionslot 1}]", ::nacModBind,1);
            self addOpt("Nac Bind: [{+actionslot 2}]", ::nacModBind,2);
            self addOpt("Nac Bind: [{+actionslot 3}]", ::nacModBind,3);
            self addOpt("Nac Bind: [{+actionslot 4}]", ::nacModBind,4);
            break;

            case "skree":
            self addMenu("skree", "Skree Bind");
            self addOpt("Save Skree Weapon 1", ::skreeModSave, 1);
            self addOpt("Save Skree Weapon 2", ::skreeModSave, 2);
            self addOpt("Skree Bind: [{+actionslot 1}]", ::skreeBind,1);
            self addOpt("Skree Bind: [{+actionslot 2}]", ::skreeBind,2);
            self addOpt("Skree Bind: [{+actionslot 3}]", ::skreeBind,3);
            self addOpt("Skree Bind: [{+actionslot 4}]", ::skreeBind,4);
            break;

            case "cb":
            self addMenu("cb", "Change Class Bind");
            self addOpt("Bind Class 1: [{+actionslot 2}]",  ::classBind,1);
            self addOpt("Bind Class 2: [{+actionslot 2}]",  ::classBind,2);
            self addOpt("Bind Class 3: [{+actionslot 2}]",  ::classBind,3);
            self addOpt("Bind Class 4: [{+actionslot 2}]",  ::classBind,4);
            self addOpt("Bind Class 5: [{+actionslot 2}]",  ::classBind,5);
            self addOpt("Bind Class 6: [{+actionslot 2}]",  ::classBind,6);
            break;

            case "tp":
            self addMenu("tp", "Teleport Menu");

            self addOpt("Set Spawn", ::setSpawn);
            self addOpt("Unset Spawn", ::unsetSpawn);
            self addToggle("Save & Load", self.snl, ::saveandload);
            
            if(getDvar("mapname") == "mp_prisonbreak")
            {
                tpNames = "Hilltop 1;Hilltop 2;Waterfall;Distance Cliff 1;Distance Cliff 2;Distance Cliff 3";
                tpCoords = [
                    (-5591.67, -912.814, 1947.81),
                    (-6375.85, 2558.38, 2150.17),
                    (-6714.49, 902.8, 1524.04),
                    (-15714.5, 15693.3, 8406.34),
                    (-21353.4, 11285.6, 6681.67),
                    (-12926.6, -22831.8, 6063.3)
                ];
            }
            else if(getDvar("mapname") == "mp_lonestar")
            {
                tpNames = "Parking Garage Roof;";
                tpCoords = [
                    (67.2244, 1788.87, 580.968)
                ];
            }
            else if(getDvar("mapname") == "mp_frag")
            {
                tpNames = "Owens Roof";
                tpCoords = [
                    (-348.583, 1487.86, 921.125)
                ];
            }
            else if(getDvar("mapname") == "mp_fahrenheit")
            {
                tpNames = "Library Roof 1;Library Roof 2;Superty Union Roof;Health Center Roof";
                tpCoords = [
                    (163.791, -2001, 1669.13),
                    (938.147, -2729.1, 1724.02),
                    (-1001.32, -4689.84, 1834.64),
                    (-3062.36, -1650.35, 1057.13)
                ];
            }
            else if(getDvar("mapname") == "mp_hashima")
            {
                tpNames = "Complex Roof;Complex Ledge;Warehouse Roof";
                tpCoords = [
                    (-2657.33, 4851.85, 1457.13),
                    (-735.619, 5113.88, 1131.02),
                    (-675.734, -832.674, 1386.13)
                ];
            }
            else if(getDvar("mapname") == "mp_sovereign")
            {
                tpNames = "Roof 1;Roof 2;Roof 3";
                tpCoords = [
                    (921.323, 1245.21, 839.125),
                    (1792.56, 1984.58, 579.125),
                    (1765.35, 5621.11, 1008.12)
                ];
            }
            else if(getDvar("mapname") == "mp_chasm")
            {
                tpNames = "Glass Tower Roof";
                tpCoords = [
                    (-4548.54, -2674.93, 3137.13)
                ];
            }
            else if(getDvar("mapname") == "mp_flooded")
            {
                tpNames = "Parking Garage Roof;Brown Building Roof;Crane;Distance Roof";
                tpCoords = [
                    (62.4653, -925.004, 1377.13),
                    (1488.8, -933.495, 1031.13),
                    (-288.774, 344.85, 2478.46),
                    (2629.91, 7134.45, 1358.13)
                ];
            }
            else if(getDvar("mapname") == "mp_strikezone")
            {
                tpNames = "Greenway Park Sign;Parking Garage Roof;Greenway Park Roof";
                tpCoords = [
                    (-6674.71, -2467.74, 2455.93),
                    (2277.63, 2751.49, 780.125),
                    (-509.322, -449.98, 769.125)
                ];
            }
            else if(getDvar("mapname") == "mp_ca_rumble")
            {
                tpNames = "Aquarium Roof";
                tpCoords = [
                    (1990.67, 1944.31, 722.806)
                ];
            }
            else if(getDvar("mapname") == "mp_swamp")
            {
                tpNames = "Top of Bridge;Treetop";
                tpCoords = [
                    (2725.12, -107.887, 414.967),
                    (2196.31, -508.024, 1223.93)
                ];
            }
            else if(getDvar("mapname") == "mp_boneyard_ns")
            {
                tpNames = "#3 Roof;";
                tpCoords = [
                    (264.148, -783.875, 1147.13)
                ];
            }

            if( isDefined( tpNames ) && isDefined( tpCoords ))
                self addSliderString("Teleport Spot", tpCoords, tpNames, ::tptospot);
            
            else
                self addOpt("No Custom Spots");
            break;

            case "class":
            weapon = self getcurrentweapon();
            base = getbaseweaponname(weapon);
            attOpts = getweaponvalidattachments(base);

            self addMenu("class", "Class Menu"); 
            self addOpt("Weapons", ::newMenu, "wpns");
            
            camoNames = ["Snow","Brush","Autumn","Ocean","Scale","Red","Caustic","Crocodile","Green","Net","Trail","Woodland","Gold","Leopard","Abstract","Hyrdra","Skulls","Tattoo","Nebula","Flags","Unicorn","Heavy Metal","Koi","Fitness","Extinction","Bling","Advanced Warfare","Soap","Blunt Force","Hex","Eyeballs","1987","Heartlands","Molten","Makarov","Circuit","Space Cats","Cpt. Price","Ducky","Inferno","Body Count","Kiss of Death","War Cry","Festive","Spectrum","Ice"];
            camoIDs = ["27","20","19","25","28","26","21","22","23","24","29","30","01","36","42","43","44","45","46","41","39","38","35","34","11","08","06","15","33","09","32","16","17","14","13","31","10","37","40","07","18","02","03","12","04","05"];
            self addSliderString("Camos", camoIDs, camoNames, ::camoString);

            attachIDs = [ "acog","acogpistol","acogsniper","acogsmg","akimbo","ammoslug","ammoslugpump","barrelbored","barrelrange","barrelrange02","barrelrange03","dlcweap02scope","dlcweap03scope","dlcweap03vzscope","eotech","eotechlmg","eotechshotgun","eotechsmg","firetypeauto","firetypeburst","firetypeburstdmr","firetypeburstlight","firetypesingle","firetypesinglelight","flashsuppress","flashsuppress02","flashsuppress03","fmj","g28scope","gl","glarx160","gm6scope","gm6vzscope","grip","griphide","hybrid","hybridsmg","imbelscope","ironsight","l115a3scope","l115a3vzscope","mk14scope","reflex","reflexlmg","reflexshotgun","reflexsmg","rof","rshieldradar","rshieldscrambler","rshieldspikes","shotgun","silencer","silencer02","silencer02round","silencer03","silencer03sniper","silencerl115a3","silencersniperhide","svuscope","tactical","thermal","thermalsmg","thermalsniper","tracker","trackersmg","usrscope","usrvzscope","vksscope","vksvzscope","xmags" ];
            attachNames = [ "ACOG Scope","ACOG Scope","ACOG Scope","ACOG Scope","Akimbo","Slug Rounds","Slug Rounds","Chrome Lined","Muzzle Break","Muzzle Break","Muzzle Break","Scope","Scope","Scope","Holographic","Holographic","Holographic","Holographic","Fully Auto","Burst Fire","Burst Fire","Burst Fire","Semi-Auto","Semi-Auto","Flash Suppressor","Flash Suppressor","Flash Suppressor","Armor-Piercing","Scope","Grenade Launcher","Grenade Launcher","Scope","Scope","Foregrip","Foregrip","Thermal Hybrid","Thermal Hybrid","Scope","Iron Sight","Scope","Variable Zoom","Scope","Reflex","Reflex","Reflex","Reflex","Rapid Fire","Radar","Scrambler","Titanium Frame","Shotgun","Silencer","Silencer","Silencer","Silencer","Silencer","Silencer","Silencer","Scope","Tactical Knife","Thermal","Thermal","Thermal","Tracker Sight","Tracker Sight","Scope","Scope","Scope","Scope","Extended Mags"];

            if( isDefined( attOpts ) )
            {
                validIDs   = [];
                validNames = [];
                for( a = 0; a < attachIDs.size; a++ )
                {
                    for( i = 0; i < attOpts.size; i++ )
                    {
                        if( attachIDs[ a ] == attOpts[ i ] )
                        {
                            validIDs[ validIDs.size ]     = attachIDs[ a ];
                            validNames[ validNames.size ] = attachNames[ a ];
                        }
                    }
                }
                self addSliderString("Attachments", validIDs, validNames, ::GivePlayerAttachment);
            }
            
            self addSliderString("Equipment", "frag_grenade_mp;semtex_mp;throwingknife_mp;proximity_explosive_mp;c4_mp;mortar_shell_mp", "Frag;Semtex;Throwing Knife;I.E.D.;C4;Canister Bomb", ::GiveEquipment);
            self addSliderString("Tacticals", "flash_grenade_mp;concussion_grenade_mp;smoke_grenade_mp;trophy_mp;motion_sensor_mp;thermobaric_grenade_mp", "9-Bang;Concussion;Smoke;Trophy System;Motion Sensor;Thermobaric", ::GiveSecondaryOffhand);
            self addDvarToggle("Save Loadout", "loadoutSaved", ::saveLoadoutToggle);
            self addOpt("Take Current Weapon", ::takeWpn);
            self addOpt("Drop Current Weapon", ::dropWpn);
            self addToggle("Infinite Equipment", self.infEquipOn, ::toggleInfEquip);
            break;

            case "wpns":
            self addMenu("wpns", "Weapons");

            arIDs = "dlcweap01_mp;sc2010_mp;bren_mp;ak12_mp;fads_mp;r5rgp_mp;msbs_mp;honeybadger_mp;arx160_mp";
            arNames = "Maverick;SC-2010;SA-805;AK-12;FAD;Remington R5;MSBS;Honey Badger;ARX-160";
            self addSliderString("Assault Rifles", arIDs, arNames, ::giveUserWeapon);

            smgIDs = "pp19_mp;cbjms_mp;kriss_mp;vepr_mp;k7_mp;microtar_mp;dlcweap02_mp_dlcweap02scope;dlcweap02_mp";
            smgNames = "Bizon;CBJ-MS;Vector CRB;Vepr;K7;MTAR-X;Ripper;Sightless Ripper";
            self addSliderString("Sub Machine Guns", smgIDs, smgNames, ::giveUserWeapon);

            lmgIDs = "ameli_mp;m27_mp;lsat_mp;kac_mp";
            lmgNames = "Ameli;M27-IAR;LSAT;Chain SAW";
            self addSliderstring("Light Machine Guns", lmgIDs, lmgNames, ::giveUserWeapon);

            mrksmanIDs = "g28_mp_g28scope;mk14_mp_mk14scope;imbel_mp_imbelscope;svu_mp_svuscope";
            mrksmanNames = "MR-28;MK14 EBR;IA-2;SVU";
            self addSliderstring("Marksman Rifles", mrksmanIDs, mrksmanNames, ::giveUserWeapon);

            srIDs = "dlcweap03_mp_dlcweap03scope;dlcweap03_mp;usr_mp_usrscope;usr_mp;l115a3_mp_l115a3scope;l115a3_mp;gm6_mp_gm6scope;gm6_mp;vks_mp_vksscope;vks_mp";
            srNames = "Maverick-A2;Scopeless Maverick-A2;USR;Scopeless USR;L115;Scopless L115;Lynx;Scopeless Lynx;VKS;Scopeless VKS";
            self addSliderstring("Sniper Rifles", srIDs, srNames, ::giveUserWeapon);

            sgIDs = "maul_mp;fp6_mp;mts255_mp;uts15_mp";
            sgNames = "Bulldog;FP6;MTS-255;Tac 12";
            self addSliderstring("Shotguns", sgIDs, sgNames, ::giveUserWeapon);

            pstlIDs = "m9a1_mp;mp443_mp;p226_mp;magnum_mp;magnumhorde_mp;pdw_mp;pdwauto_mp";
            pstlNames = "M9A1;MP-443 Grach;P226;.44 Magnum;Wild Widow;PDW;Gold PDW";
            self addSliderstring("Pistols", pstlIDs, pstlNames, ::giveUserWeapon);

            lnchrIDs = "rgm_mp;panzerfaust3_mp;mk32_mp;mk32horde_mp;maaws_mp";
            lnchrNames = "Kastet;Panzerfaust;MK32;MK32 Single Shot;MAAWS";
            self addSliderstring("Launchers", lnchrIDs, lnchrNames, ::giveUserWeapon);

            specIDs = "knifeonly_mp;knifeonlyfast_mp;minigun_mp";
            specNames = "Combat Knife;Gold Knife;Minigun";
            self addSliderstring("Specials", specIDs, specNames, ::giveUserWeapon);

            self addOpt("Default Weapon", ::giveselfweapon, "defaultweapon_mp");
            self addOpt("Riot Shield", ::giveUserWeapon, "riotshield_mp");
            break;

            case "afthit":
            self addMenu("afthit", "Afterhits Menu");

            arIDs = "dlcweap01_mp;sc2010_mp;bren_mp;ak12_mp;fads_mp;r5rgp_mp;msbs_mp;honeybadger_mp;arx160_mp";
            arNames = "Maverick;SC-2010;SA-805;AK-12;FAD;Remington R5;MSBS;Honey Badger;ARX-160";
            self addSliderString("Assault Rifles", arIDs, arNames, ::afterhit);

            smgIDs = "pp19_mp;cbjms_mp;kriss_mp;vepr_mp;k7_mp;microtar_mp;dlcweap02_mp_dlcweap02scope;dlcweap02_mp";
            smgNames = "Bizon;CBJ-MS;Vector CRB;Vepr;K7;MTAR-X;Ripper;Sightless Ripper";
            self addSliderString("Submachine Guns", smgIDs, smgNames, ::afterhit);

            lmgIDs = "ameli_mp;m27_mp;lsat_mp;kac_mp";
            lmgNames = "Ameli;M27-IAR;LSAT;Chain SAW";
            self addSliderString("Light Machine Guns", lmgIDs, lmgNames, ::afterhit);

            mrksmanIDs = "g28_mp_g28scope;g28_mp;mk14_mp_mk14scope;mk14_mp;imbel_mp_imbelscope;imbel_mp;svu_mp_svuscope;svu_mp";
            mrksmanNames = "MR-28;Scopeless MR-28;MK14 EBR;Scopeless MK14-EBR;IA-2;Scopeless IA-2;SVU;Scopeless SVU";
            self addSliderstring("Marksman Rifles", mrksmanIDs, mrksmanNames, ::afterhit);

            srIDs = "dlcweap03_mp_dlcweap03scope;dlcweap03_mp;usr_mp_usrscope;usr_mp;l115a3_mp_l115a3scope;_l115a3_mp;gm6_mp_gm6scope;gm6_mp;vks_mp_vksscope;vks_mp";
            srNames = "Maverick-A2;Scopeless Maverick-A2;USR;Scopeless USR;L115;Scopless L115;Lynx;Scopeless Lynx;VKS;Scopeless VKS";
            self addSliderString("Sniper Rifles", srIDs, srNames, ::afterhit);

            sgIDs = "maul_mp;fp6_mp;mts255_mp;uts15_mp";
            sgNames = "Bulldog;FP6;MTS-255;Tac 12";
            self addSliderstring("Shotguns", sgIDs, sgNames, ::afterhit);

            pstlIDs = "m9a1_mp;mp443_mp;p226_mp;magnum_mp;magnumhorde_mp;pdw_mp;pdwauto_mp";
            pstlNames = "M9A1;MP-443 Grach;P226;.44 Magnum;Wild Widow;PDW;Gold PDW";
            self addSliderstring("Pistols", pstlIDs, pstlNames, ::afterhit);

            lnchrIDs = "rgm_mp;panzerfaust3_mp;mk32_mp;mk32horde_mp;maaws_mp";
            lnchrNames = "Kastet;Panzerfaust;MK32;MK32 Single Shot;MAAWS";
            self addSliderString("Launchers", lnchrIDs, lnchrNames, ::afterhit);

            miscIDs = "knifeonly_mp;knifeonlyfast_mp;minigun_mp";
            miscNames = "Combat Knife;Gold Knife;Minigun";
            self addSliderString("Miscellaneous", miscIDs, miscNames, ::afterhit);
            break;

            case "acc":
            self addMenu("acc", "Account Menu");
            self addOpt("Level 60", ::level60);
            self addSliderString("Prestige", "0;1;2;3;4;5;6;7;8;9;10", "0;1;2;3;4;5;6;7;8;9;10", ::doPrestige);
            self addOpt("Unlock All", ::doUnlocks);
            self addOpt("Paradise Classes", ::paradiseClasses);
            self addOpt("Gamertag Classes", ::coloredGtClasses);
            self addOpt("Invisible Classes", ::invisClasses);
            self addOpt("Custom Class Names", ::keyboard, "Class Names", ::customNames);
            break;

            case "kstrks":
            self addMenu("kstrks", "Killstreak Menu");  

            for(a=1;a<27;a++)
            self addOpt(TableLookupIString("mp/killstreaktable.csv", 0, a, 2), ::doKillstreak, TableLookup("mp/killstreaktable.csv", 0, a, 1));

            if(self ishost() || self isdeveloper())
                self addOpt("Killcam Nuke", ::fakenuke);
            break;

            case "custom":
            self addMenu("custom", "Customization Menu");
            self addSliderString("Menu Bind 1", "+speed_throw;+smoke;+attack;+frag;+actionslot 1;+actionslot 2;+actionslot 3;+actionslot 4;+melee", "[{+speed_throw}];[{+smoke}];[{+attack}];[{+frag}];[{+actionslot 1}];[{+actionslot 2}];[{+actionslot 3}];[{+actionslot 4}];[{+melee}]", ::updatePreset, "menuBindOne");
            self addSliderString("Menu Bind 2", "+speed_throw;+smoke;+attack;+frag;+actionslot 1;+actionslot 2;+actionslot 3;+actionslot 4;+melee;none", "[{+speed_throw}];[{+smoke}];[{+attack}];[{+frag}];[{+actionslot 1}];[{+actionslot 2}];[{+actionslot 3}];[{+actionslot 4}];[{+melee}];None", ::updatePreset, "menuBindTwo");
            self addDvarToggle("Menu Instructions", "menuInst", ::toggleMenuInst);
            self addDvarToggle("Almost Hits", "almostHits", ::toggleAlmostHits);
            self addDvarToggle("Distance", "showDistance", ::toggleDistanceMsg);
            self addSliderString("X Position", "left;centerX;right", "Left;Center;Right", ::updateMenuPosition);
            self addSliderString("Y Position", "top;centerY;bottom", "Top;Center;Bottom", ::updateMenuPosition);
            self addSliderString("Menu Theme", "default;red;green;blue;orange;yellow;cyan;mint;pink;purple;random", "Default;Red;Green;Blue;Orange;Yellow;Cyan;Mint Green;Pink;Purple;Random", ::updateMenuTheme);
            break;

            case "host":
            self addMenu("host", "Host Options");
            self addOpt("Client Menu", ::newMenu, "Verify");
            self addOpt("Bot Options", ::newMenu, "bots");
            self addOpt("Lobby Settings", ::newMenu, "lobby");
            self addToggle("Disable OOM Utilities", level.oomUtilDisabled, ::oomToggle);
            break;

            case "bots":
            self addMenu("bots", "Bot Options");
            self addSliderValue("Spawn Bots", 1, 1, 18, 1, ::spawnBots);
            self addToggle("Freeze Bots", self.frozenBots, ::toggleFreezeBots);
            self addSliderString("Bot Controls", "teleport;kick", "TP Bots;Kick All Bots", ::botControls);
            break;

            case "lobby":
            self addMenu("lobby", "Lobby Settings");
            self addToggle("Low Gravity", level.lowGrav, ::LowGravity);
            self addToggle("Toggle Floaters", self.floaters, ::togglelobbyfloat);
            self addsliderstring("Minimum Distance", "15;25;50;100;150;200;250", undefined, ::setMinDistance);
            self addSliderValue("Game Timer", 0, -10, 10, 1, ::editTime);
            self addOpt("Fast Restart", ::FastRestart);
            self addOpt("End Game", ::endGame);
            break;
        }
        self clientOptions();
    }

    clientOptions()
    {   
        if(self isHost() || self isdeveloper())
        {
            self addMenu("Verify",  "Clients Menu");

            foreach( player in level.players )
            {
                if (isDefined(player.pers) && isDefined(player.pers["isBot"]) && player.pers["isBot"])
                    continue;

                perm = "None";

                if (isDefined(level.status) && isDefined(player.access) && isDefined(level.status[player.access]))
                    perm = level.status[player.access];
                
                if (player isDeveloper())
                    perm = perm + " ^7| ^6Developer";

                self addOpt(player getname() + " [" + perm + "^7]", ::newmenu, "Verify_" + player getName(), undefined);
            }

            foreach(player in level.players)
            {
                if (isDefined(player.pers) && isDefined(player.pers["isBot"]) && player.pers["isBot"])
                    continue;

                perm = "None";

                if (isDefined(level.status) && isDefined(player.access) && isDefined(level.status[player.access]))
                    perm2 = level.status[player.access];

                self addMenu("Verify_" + player getName(), player getName() + " [" + perm2 + "^7]");
                self addOpt("Change Access Level", ::newMenu, "access", undefined);

                if( level.currentGametype == "dm" )
                    self addOpt("Give 29 Kills", ::fastLast, player, undefined);
                self addOpt("Ban Player", ::banSped, player, undefined);
                self addOpt("Kick Player", ::kickSped, player, undefined);    
                self addOpt("Teleport to Crosshairs", ::teleportToCrosshair, player, undefined);  
                
                self addMenu("access", "Change Access Level");
                for(a=0;a<level.status.size-1;a++)
                    self addOpt("Give: " + level.status[a], ::initializesetup, a, player);
            }
        }
    }

    drawMenu()
    {
        if(!isDefined(self.menu["UI"]))
            self.menu["UI"] = [];
        if(!isDefined(self.menu["UI_TOG"]))
            self.menu["UI_TOG"] = [];    
        if(!isDefined(self.menu["UI_SLIDE"]))
            self.menu["UI_SLIDE"] = [];
        if(!isDefined(self.menu["UI_STRING"]))
            self.menu["UI_STRING"] = [];    
            
        self.menu["UI"]["MENU_TITLE"] = self createtext("objective", 2, "TOP", "CENTER", self.presets["X"] + 159.6, self.presets["Y"] - 105, 5, 1, level.MenuName, self.presets["MenuTitle_Color"]);
        self.menu["UI"]["OPT_BG"] = self createRectangle("TOPLEFT", "CENTER", self.presets["X"] + 57.6, self.presets["Y"] - 70, 204, 182, self.presets["Option_BG"], "white", 1, 1);    
        self.menu["UI"]["OUTLINE"] = self createRectangle("TOPLEFT", "CENTER", self.presets["X"] + 56.4, self.presets["Y"] - 121.5, 204, 234, self.presets["Outline_BG"], "white", 0, .7); 
        self.menu["UI"]["SCROLLER"] = self createRectangle("LEFT", "CENTER", self.presets["X"] + 57.6, self.presets["Y"] - 108, 200, 10, self.presets["Scroller_BG"], self.presets["Scroller_Shader"], 2, 1);
        self.menu["UI"]["SCROLLERICON"] = self createRectangle("LEFT", "CENTER", self.presets["X"] + 45, self.presets["Y"] - 108, 10, 10, self.presets["ScrollerIcon_BG"], self.presets["Scroller_ShaderIcon"], 3, 1);
        self resizeMenu();
    }

    menuMonitor()
    {
        self endon("disconnect");
        self endon("end_menu");

        while(player.access != 0)
        {
            if(!self.menu["isOpen"])
            {
                if( isDefined( self.presets["BindTwo"] ) && self.presets["BindTwo"] != "none" )
                {
                    if( self bindButtonPressed( self.presets["BindOne"] ) && self bindButtonPressed( self.presets["BindTwo"] ) )
                    {
                        self menuOpen();
                        wait .2;
                    }
                }

                else
                {
                    if( self bindButtonPressed( self.presets["BindOne"] ) )
                    {
                        self menuOpen();
                        wait .2;
                    }
                }
            }

            else
            {
                if(self isButtonPressed("+actionslot 1") || self isButtonPressed("+actionslot 2"))
                {
                    if(!self isButtonPressed("+actionslot 1") || !self isButtonPressed("+actionslot 2"))
                    {
                        if(!self isButtonPressed("+actionslot 1"))
                            self.menu[ self getCurrentMenu() + "_cursor" ] += self isButtonPressed("+actionslot 2");
                        if(!self isButtonPressed("+actionslot 2"))
                            self.menu[ self getCurrentMenu() + "_cursor" ] -= self isButtonPressed("+actionslot 1");

                        self scrollingSystem();
                        wait .08;
                    }
                }
                else if(self isButtonPressed("+actionslot 3") || self isButtonPressed("+actionslot 4"))
                {
                    if(!self isButtonPressed("+actionslot 3") || !self isButtonPressed("+actionslot 4"))
                    {
                        if(isDefined(self.eMenu[ self getCursor() ].val) || IsDefined( self.eMenu[ self getCursor() ].ID_list ))
                        {
                            if( self isButtonPressed("+actionslot 3") )   
                                self updateSlider( "L2" );
                            if( self isButtonPressed("+actionslot 4") )    
                                self updateSlider( "R2" );
                            wait .1;
                        }
                    }
                }

                else if( self useButtonPressed() )
                {
                    player = self.selected_player;
                    menu = self.eMenu[self getCursor()];

                    if( player != self && self isHost() )
                    {
                        player.was_edited = true;
                        self iPrintLnBold( menu.opt + " Has Been Activated" );
                    }
                    
                    if( self.eMenu[ self getCursor() ].func == ::newMenu && self != player )
                        self iPrintLnBold( "^1ERROR: ^7Cannot Access Menus While In A Selected Player" );
                    else if(isDefined(self.sliders[ self getCurrentMenu() + "_" + self getCursor() ])){
                        slider = self.sliders[ self getCurrentMenu() + "_" + self getCursor() ];
                        slider = (IsDefined( menu.ID_list ) ? menu.ID_list[slider] : slider);
                        player thread doOption( menu.func, slider, menu.p1, menu.p2, menu.p3, menu.p4, menu.p5 );
                    }
                    else 
                        player thread doOption( menu.func, menu.p1, menu.p2, menu.p3, menu.p4, menu.p5, undefined );

                    wait .05;
                    if(IsDefined( menu.toggle ) || IsDefined( menu.optText ))
                        self setMenuText();
                    if( player != self )
                                self.menu["OPT"]["MENU_TITLE"] settext( self.menuTitle + " ("+ player getName() +")");  
                    wait .15;
                    if( isDefined(player.was_edited) && self isHost() )
                        player.was_edited = undefined;
                }
                else if( self meleeButtonPressed() )
                {
                    if( self.selected_player != self )
                    {
                        self.selected_player = self;
                        self setMenuText();
                        self refreshTitle();
                    }
                    else if( self getCurrentMenu() == "main" )
                        self menuClose();
                    else 
                        self newMenu(undefined);
                    wait .2;
                }
            }
            wait .05;
        }
    }

    menuOpen()
    {
        self.menu["isOpen"] = true;
        
        self menuoptions();
        self drawMenu();
        self drawText();
        self setMenuText(); 
        self updateScrollbar();

        self thread menuDeath();
    }

    menuDeath()
    {
        self endon("disconnect");
        self endon("menuClosed");

        while(self.menu["isOpen"])
        {
            self waittill_any("death","game_ended","menuresponse");
            self menuClose();
        }
    }

    menuClose()
    {
        self destroyAll(self.menu["UI"]); 
        self destroyAll(self.menu["OPT"]);
        self destroyAll(self.menu["UI_TOG"]);
        self destroyAll(self.menu["UI_SLIDE"]);
        self.menu["isOpen"] = false;
    }

    drawText()
    {
        self destroyAll(self.menu["OPT"]);

        if(!isDefined(self.menu["OPT"]))
            self.menu["OPT"] = [];

        for(e=0;e<10;e++)
            self.menu["OPT"][e] = self createText(self.presets["Option_Font"], self.presets["Font_Scale"], "LEFT", "CENTER", self.presets["X"] + 5, self.presets["Y"] - 62 + (e * 15), 3, 1, "", self.presets["Text"], undefined);
    }

    refreshTitle()
    {
        self.menu["UI"]["MENU_TITLE"] settext(level.MenuName);
    }
        
    scrollingSystem()
    {
        if(self getCursor() >= self.eMenu.size || self getCursor() < 0 || self getCursor() == 9)
        {
            if(self getCursor() <= 0)
                self.menu[ self getCurrentMenu() + "_cursor" ] = self.eMenu.size -1;
            else if(self getCursor() >= self.eMenu.size)
                self.menu[ self getCurrentMenu() + "_cursor" ] = 0;
        }
        
        self setMenuText();
        self updateScrollbar();
    }

    updateScrollbar()
    {
        curs = (self getCursor() >= 10) ? 9 : self getCursor();  
        self.menu["UI"]["SCROLLER"].y = (self.menu["OPT"][curs].y);
        //self.menu["UI"]["SCROLLERICON"].y = (self.menu["OPT"][curs].y);
        
        size       = (self.eMenu.size >= 10) ? 10 : self.eMenu.size;
        height     = int(15 * size); // 18
        math   = (self.eMenu.size > 10) ? ((180 / self.eMenu.size) * size) : (height - 15);
        position_Y = (self.eMenu.size-1) / ((height - 15) - math);
    } 

    setMenuText()
    {
        self endon("disconnect");

        self menuoptions();
        self resizeMenu();

        ary = (self getCursor() >= 10) ? (self getCursor() - 9) : 0;

        if( isDefined( self.menu["UI_TOG"] ) )  
            self destroyAll(self.menu["UI_TOG"]);

        if( isDefined( self.menu["UI_SLIDE"] ) )
            self destroyAll(self.menu["UI_SLIDE"]);
        
        for(e=0;e<10;e++)
        {
            self.menu["OPT"][e].x = self.presets["X"] + 61; 
            
            if(isDefined(self.eMenu[ ary + e ].opt))
                self.menu["OPT"][e] settext( self.eMenu[ ary + e ].opt );
            else 
                self.menu["OPT"][e] settext("");

            if(IsDefined( self.eMenu[ ary + e ].toggle ))
            {
                self.menu["OPT"][e].x += 0; 
                self.menu["UI_TOG"][e + 10] = self createRectangle("CENTER", "CENTER", self.menu["OPT"][e].x + 189, self.menu["OPT"][e].y, 7, 7, (self.eMenu[ ary + e ].toggle) ? self.presets["Toggle_BG"] : dividecolor(150, 150, 150), "white", 5, 1, undefined);
            }
            
            if(IsDefined( self.eMenu[ ary + e ].val ))
            {
                self.menu["UI_SLIDE"][e] = self createRectangle("RIGHT", "CENTER", self.menu["OPT"][e].x + 193, self.menu["OPT"][e].y, 38, 1, (0,0,0), "white", 4, 1, undefined);
                self.menu["UI_SLIDE"][e + 10] = self createRectangle("LEFT", "CENTER", self.menu["OPT"][e].x + 188, self.menu["UI_SLIDE"][e].y, 1, 6, self.presets["Toggle_BG"], "white", 5, 1, undefined);
                if( self getCursor() == ( ary + e ) )
                        self.menu["UI_SLIDE"]["VAL"] = self createText("objective", 1, "RIGHT", "CENTER", self.menu["OPT"][e].x + 150, self.menu["OPT"][e].y, 5, 1, self.sliders[ self getCurrentMenu() + "_" + self getCursor() ] + "", self.presets["Text"]);
                self updateSlider( "", e, ary + e );
            }

            if(IsDefined( self.eMenu[ (ary + e) ].ID_list ) )
            {
                if(!isDefined( self.sliders[ self getCurrentMenu() + "_" + (ary + e)] ))
                    self.sliders[ self getCurrentMenu() + "_" + (ary + e) ] = 0;
                    
                self.menu["UI_SLIDE"]["STRING_"+e] = self createText("objective", 1, "RIGHT", "CENTER", self.menu["OPT"][e].x + 193, self.menu["OPT"][e].y, 6, 1, "", self.presets["Text"], undefined);
                self updateSlider( "", e, ary + e );
            }

            if(IsDefined( self.eMenu[ ary + e ].optText ))
                self.menu["UI_SLIDE"]["TEXT_"+e] = self createText("objective", 1, "RIGHT", "CENTER", self.menu["OPT"][e].x + 193, self.menu["OPT"][e].y, 6, 1, self.eMenu[ ary + e ].optText, (0, 1, 0), undefined);

            if(self.eMenu[ ary + e ].func == ::newMenu && IsDefined( self.eMenu[ ary + e ].func ) )
            {
                self.menu["UI_SLIDE"]["SUBMENU"+e] = self createtext("objective", 1, "RIGHT", "CENTER", self.menu["OPT"][e].x + 196, self.menu["OPT"][e].y - 0.75, 5, 1, ">", (1,1,1), undefined);
                self.menu["UI_SLIDE"]["SUBMENU"+e].foreground = true;
            }
        }
    }
        
    resizeMenu()
    {
        size   = (self.eMenu.size >= 10) ? 10 : self.eMenu.size;
        height = int(15 * size);
        math   = (self.eMenu.size > 10) ? ((180 / self.eMenu.size) * size) : (height - 15);
        
        self.menu["UI"]["OPT_BG"] SetShader( "white", 200, height + 1 );
        self.menu["UI"]["OUTLINE"] SetShader( "white", 204, height + 54 );
    }