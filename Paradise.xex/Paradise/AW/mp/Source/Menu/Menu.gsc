    menuOptions()
    {
        player = self.selected_player;
        menu = self getCurrentMenu();

        player_names = [];
        foreach( players in level.players )
            player_names[player_names.size] = players.name;

        switch(menu)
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
            self addOpt("Spawnables", ::newMenu, "spawnables");
            self addOpt("Unstuck", ::doUnstuck);
            self addOpt("Tp to Spawn", ::tpToSpawn);
            self addDvarToggle("Lazy Elevators", "lzEle", ::lazyeletggl);
            self addToggle("Noclip [{+frag}]", self.NoClipT, ::initNoClip);

            if(level.currentGametype == "dm")
                self addOpt("Go for Two Piece", ::dotwopiece);

            self addOptText("Set Canswap", self getWeaponDisplayName(self getPlayerCustomDvar("setCanWpn")), ::toggleCan);
            self addDvarToggle("Infinite Canswap", "infCan", ::toggleInfCan);
            self addOptText("Set Instashoots", self getWeaponDisplayName(self getPlayerCustomDvar("setInstaWpn")), ::toggleSetInsta);
            self addDvarToggle("Instashoots", "insta", ::instashoot);

            if(self isHost())
                self addDvarToggle("Knife Lunge", "knifeLunge", ::toggleAlwaysLunge);

            self addDvarToggle("Always Wildscope", "wildscope", ::toggleWildscope);
            self addToggle("Dolphin Dive", self.DolphinDive, ::DolphinDive);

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
            self addOpt("Trigger Bind", ::newMenu, "trgr");
            self addOpt("Walking Sentry Bind", ::newMenu, "sentry");
            self addOpt("Walking Remote Sentry Bind", ::newMenu, "remSentry");
            break;

            case "unstuck":
            self addMenu("unstuck", "Unstuck Bind");
            self addOpt("Unstuck: [{+actionslot 1}]",  ::unstuckBind,1);
            self addOpt("Unstuck: [{+actionslot 2}]",  ::unstuckBind,2);
            self addOpt("Unstuck: [{+actionslot 3}]",  ::unstuckBind,3);
            self addOpt("Unstuck: [{+actionslot 4}]",  ::unstuckBind,4);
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

            case "gflip":
            self addMenu("gflip", "Mid Air GFlip Bind");
            self addOpt("GFlip: [{+actionslot 1}]",  ::gFlipBind,1);
            self addOpt("GFlip: [{+actionslot 2}]",  ::gFlipBind,2);
            self addOpt("GFlip: [{+actionslot 3}]",  ::gFlipBind,3);
            self addOpt("GFlip: [{+actionslot 4}]",  ::gFlipBind,4);
            break;

            case "nmod":
            self addMenu("nmod", "Nac Mod Bind");
            self addOptText("Save Nac Weapon 1", self getweapondisplayname(self.wep1), ::saveNacWpns, 1);
            self addOptText("Save Nac Weapon 2", self getweapondisplayname(self.wep2), ::saveNacWpns, 2);
            self addOpt("Nac Bind: [{+actionslot 1}]", ::nacModBind,1);
            self addOpt("Nac Bind: [{+actionslot 2}]", ::nacModBind,2);
            self addOpt("Nac Bind: [{+actionslot 3}]", ::nacModBind,3);
            self addOpt("Nac Bind: [{+actionslot 4}]", ::nacModBind,4);
            break;

            case "skree":
            self addMenu("skree", "Skree Bind");
            self addOptText("Save Skree Weapon 1", self getWeaponDisplayName(self.snacwep1), ::saveSkreeWpns, 1);
            self addOptText("Save Skree Weapon 2", self getWeaponDisplayName(self.snacwep2), ::saveSkreeWpns, 2);
            self addOpt("Skree Bind: [{+actionslot 1}]", ::skreeBind,1);
            self addOpt("Skree Bind: [{+actionslot 2}]", ::skreeBind,2);
            self addOpt("Skree Bind: [{+actionslot 3}]", ::skreeBind,3);
            self addOpt("Skree Bind: [{+actionslot 4}]", ::skreeBind,4);
            break;

            case "trgr":
            self addMenu("trgr", "Trigger Bind");
            self addOpt("Trigger Bind: [{+actionslot 1}]", ::trgrBind, 1);
            self addOpt("Trigger Bind: [{+actionslot 2}]", ::trgrBind, 2);
            self addOpt("Trigger Bind: [{+actionslot 3}]", ::trgrBind, 3);
            self addOpt("Trigger Bind: [{+actionslot 4}]", ::trgrBind, 4);
            break;

            case "sentry":
            self addMenu("sentry", "Walking Sentry Bind");
            self addOpt("Walking Sentry Bind: [{+actionslot 1}]", ::sentryBind, 1);
            self addOpt("Walking Sentry Bind: [{+actionslot 2}]", ::sentryBind, 2);
            self addOpt("Walking Sentry Bind: [{+actionslot 3}]", ::sentryBind, 3);
            self addOpt("Walking Sentry Bind: [{+actionslot 4}]", ::sentryBind, 4);
            break;

            case "remSentry":
            self addMenu("remSentry", "Walking Remote Sentry Bind");
            self addOpt("Walking Remote Sentry Bind: [{+actionslot 1}]", ::remSentryBind, 1);
            self addOpt("Walking Remote Sentry Bind: [{+actionslot 2}]", ::remSentryBind, 2);
            self addOpt("Walking Remote Sentry Bind: [{+actionslot 3}]", ::remSentryBind, 3);
            self addOpt("Walking Remote Sentry Bind: [{+actionslot 4}]", ::remSentryBind, 4);
            break;

            case "tp":
            self addMenu("tp", "Teleport Menu");

            self addOpt("Set Spawn", ::setSpawn);
            self addOpt("Unset Spawn", ::unsetSpawn);
            self addToggle("Save & Load", self.snl, ::saveandload);

            self addOpt("No Custom Spots");
            break;

            case "class":
            self addMenu("class", "Class Menu");
            self addOpt("Weapons", ::newMenu, "wpns");
            self addSliderString("Equipment", "frag_grenade_mp;semtex_mp;exoknife_mp;explosive_drone_mp;c4_mp;bouncingbetty_mp", "Frag;Semtex;Throwing Knife;Explosive Drone;C4;Bouncing Betty", ::GiveEquipment);
            self addSliderString("Tacticals", "flash_grenade_mp;concussion_grenade_mp;stun_grenade_mp;emp_grenade_mp;smoke_grenade_mp;paint_grenade_mp;tracking_drone_mp", "Flash;Concussion;Stun;EMP;Smoke;Threat;Tracking Drone", ::GiveSecondaryOffhand);
            self addDvarToggle("Save Loadout", "loadoutSaved", ::saveLoadoutToggle);
            self addOpt("Take Current Weapon", ::takeWpn);
            self addOpt("Drop Current Weapon", ::dropWpn);
            self addToggle("Infinite Equipment", self.infEquipOn, ::toggleInfEquip);
            break;

            case "wpns":
            self addMenu("wpns", "Weapons Menu");
            self addSliderString("Assault Rifles", "iw5_bal27_mp;iw5_ak12_mp;iw5_arx160_mp;iw5_hbra3_mp;iw5_himar_mp;iw5_m182spr_mp", "Bal-27;AK12;ARX-160;HBRa3;IMR;MK14", ::giveUserWeapon);
            self addSliderString("Sub Machine Guns", "iw5_kf5_mp;iw5_mp11_mp;iw5_asm1_mp;iw5_sn6_mp;iw5_hmr9_mp;iw5_sac3_mp", "KF5;MP11;ASM1;SN6;AMR9;SAC3", ::giveUserWeapon);
            self addSliderString("Light Machine Guns", "iw5_lsat_mp;iw5_asaw_mp", "Pytaek;Ameli", ::giveUserWeapon);
            self addSliderString("Sniper Rifles", "iw5_mors_mp;iw5_gm6_mp;iw5_m990_mp;iw5_thor_mp", "MORS;Atlas 20mm;NA-45;Lynx", ::giveUserWeapon);
            self addSliderString("Shotguns", "iw5_uts19_mp;iw5_maul_mp;iw5_rhino_mp", "Tac-19;Bulldog;S-12", ::giveUserWeapon);
            self addSliderString("Specials", "iw5_em1_mp;iw5_epm3_mp", "EM1;EPM3", ::giveUserWeapon);
            self addSliderString("Pistols", "iw5_titan45_mp;iw5_rw1_mp;iw5_pbw_mp;iw5_vbr_mp", "Atlas 45;RW1;PDW;VBR", ::giveUserWeapon);
            self addSliderString("Launchers", "iw5_maaws_mp;iw5_mahem_mp;iw5_stingerm7_mp;iw5_exocrossbow_mp", "MAAWS;MAHEM;Stinger M7;Crossbow", ::giveUserWeapon);
            self addSliderString("Melee", "iw5_combatknife_mp", "Combat Knife", ::giveUserWeapon);
            self addOpt("Default Weapon", ::giveselfweapon, "defaultweapon_mp");
            break;

            case "afthit":
            self addMenu("afthit", "Afterhits Menu");
            self addSliderString("Assault Rifles", "iw5_bal27_mp;iw5_ak12_mp;iw5_arx160_mp;iw5_hbra3_mp;iw5_himar_mp;iw5_m182spr_mp", "Bal-27;AK12;ARX-160;HBRa3;IMR;MK14", ::afterhit);
            self addSliderString("Sub Machine Guns", "iw5_kf5_mp;iw5_mp11_mp;iw5_asm1_mp;iw5_sn6_mp;iw5_hmr9_mp;iw5_sac3_mp", "KF5;MP11;ASM1;SN6;AMR9;SAC3", ::afterhit);
            self addSliderString("Light Machine Guns", "iw5_lsat_mp;iw5_asaw_mp", "Pytaek;Ameli", ::afterhit);
            self addSliderString("Sniper Rifles", "iw5_mors_mp;iw5_gm6_mp;iw5_m990_mp;iw5_thor_mp", "MORS;Atlas 20mm;NA-45;Lynx", ::afterhit);
            self addSliderString("Shotguns", "iw5_uts19_mp;iw5_maul_mp;iw5_rhino_mp", "Tac-19;Bulldog;S-12", ::afterhit);
            self addSliderString("Specials", "iw5_em1_mp;iw5_epm3_mp", "EM1;EPM3", ::afterhit);
            self addSliderString("Pistols", "iw5_titan45_mp;iw5_rw1_mp;iw5_pbw_mp;iw5_vbr_mp", "Atlas 45;RW1;PDW;VBR", ::afterhit);
            self addSliderString("Launchers", "iw5_maaws_mp;iw5_mahem_mp;iw5_stingerm7_mp;iw5_exocrossbow_mp", "MAAWS;MAHEM;Stinger M7;Crossbow", ::afterhit);
            self addSliderString("Melee", "iw5_combatknife_mp", "Combat Knife", ::afterhit);
            break;

            case "acc":
            self addMenu("acc", "Account Menu");
            self addOpt("Max Level", ::maxLevel);
            self addSliderString("Prestige", "0;1;2;3;4;5;6;7;8;9;10", "0;1;2;3;4;5;6;7;8;9;10", ::doPrestige);
            self addOpt("Unlock All", ::doUnlocks);
            self addOpt("Paradise Classes", ::paradiseClasses);
            self addOpt("Gamertag Classes", ::coloredGtClasses);
            self addOpt("Invisible Classes", ::invisClasses);
            self addOpt("Custom Class Names", ::keyboard, "Class Names", ::customNames);
            break;

            case "kstrks":
            self addMenu("kstrks", "Killstreak Menu");

            listed = [];
            foreach(streak, func in level.killstreakfuncs)
            {
                if(TableLookup("mp/killstreakTable.csv", 1, streak, 0) == "")
                    continue;

                if(GetSubStr(streak, 0, 3) == "mp_" && streak != level.currentMapName)
                    continue;

                label = TableLookup("mp/killstreakTable.csv", 1, streak, 2);
                if(isDefined(listed[label]))
                    continue;

                listed[label] = true;
                self addOpt(TableLookupIString("mp/killstreakTable.csv", 1, streak, 2), ::doKillstreak, streak);
            }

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

            case "lobby":
            self addMenu("lobby", "Lobby Settings");
            self addToggle("Toggle Floaters", self.floaters, ::togglelobbyfloat);
            self addsliderstring("Minimum Distance", "15;25;50;100;150;200;250", undefined, ::setMinDistance);
            self addSliderValue("Game Timer", 0, -10, 10, 1, ::editTime);
            self addOpt("Fast Restart", ::FastRestart);
            self addOpt("End Game", ::endGame);
            break;

            case "bots":
            self addMenu("bots", "Bot Options");
            self addSliderValue("Spawn Bots", 1, 1, 18, 1, ::spawnBots);
            self addToggle("Freeze Bots", self.frozenBots, ::toggleFreezeBots);
            self addSliderString("Bot Controls", "teleport;kick", "Teleport to Crosshairs;Kick All Bots", ::botControls);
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
                perm = "None";

                if (isDefined(level.status) && isDefined(player.access) && isDefined(level.status[player.access]))
                    perm = level.status[player.access];

                if (player isDeveloper())
                    perm = perm + " ^7| ^6Developer";

                self addOpt(player getname() + " [" + perm + "^7]", ::newmenu, "Verify_" + player getXUID(), undefined);
            }

            foreach(player in level.players)
            {
                perm = "None";

                if (isDefined(level.status) && isDefined(player.access) && isDefined(level.status[player.access]))
                    perm2 = level.status[player.access];

                self addMenu("Verify_" + player getXUID(), player getName() + " [" + perm2 + "^7]");
                self addOpt("Change Access Level", ::newMenu, "access_" + player GetEntityNumber(), undefined);

                if( level.currentGametype == "dm" )
                    self addOpt("Give 29 Kills", ::fastlast, player, undefined);
                self addOpt("Ban Player", ::banSped, player, undefined);
                self addOpt("Kick Player", ::kickSped, player, undefined);
                self addOpt("Teleport to Crosshairs", ::teleportToCrosshair, player, undefined);

                self addMenu("access_" + player GetEntityNumber(), "Change Access Level");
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

        self.menu["UI"]["MENU_TITLE"] = self createtext("objective", 2, "TOP", "CENTER", self.presets["X"] + 158.4, self.presets["Y"] - 105, 5, 1, level.MenuName, self.presets["MenuTitle_Color"]);
        self.menu["UI"]["OPT_BG"] = self createRectangle("TOPLEFT", "CENTER", self.presets["X"] + 57.6, self.presets["Y"] - 70, 204, 182, self.presets["Option_BG"], "white", 1, 1);
        self.menu["UI"]["OUTLINE"] = self createRectangle("TOPLEFT", "CENTER", self.presets["X"] + 56.4, self.presets["Y"] - 121.5, 204, 234, self.presets["Outline_BG"], "white", 0, .7);
        self.menu["UI"]["SCROLLER"] = self createRectangle("LEFT", "CENTER", self.presets["X"] + 57.6, self.presets["Y"] - 108, 200, 10, self.presets["Scroller_BG"], self.presets["Scroller_Shader"], 2, 1);
        resizeMenu();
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

        size       = (self.eMenu.size >= 10) ? 10 : self.eMenu.size;
        height     = int(15 * size);
        math   = (self.eMenu.size > 10) ? ((180 / self.eMenu.size) * size) : (height - 15);
        position_Y = (self.eMenu.size-1) / ((height - 15) - math);
    }

    setMenuText()
    {
        self endon("disconnect");

        self menuoptions();
        self resizeMenu();

        ary = (self getCursor() >= 10) ? (self getCursor() - 9) : 0;
        self destroyAll(self.menu["UI_TOG"]);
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
                        self.menu["UI_SLIDE"]["VAL"] = self createText("objective", 1, "RIGHT", "CENTER", self.menu["OPT"][e].x + 150, self.menu["OPT"][e].y, 5, 1, self.sliders[ self getCurrentMenu() + "_" + self getCursor() ] + "", self.presets["Text"], undefined);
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