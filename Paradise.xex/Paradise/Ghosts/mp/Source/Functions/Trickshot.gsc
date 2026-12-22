    initNoClip()
    {    
        if( level.oomUtilDisabled )
        {
            self iprintln("^1ERROR^7: UFO use is [^1Disabled^7]!");
            return;
        }

        if(!self.NoClipT)
        {
            self thread doNoClip();
            self.NoClipT = 1;
        }
        else
        {
            self notify("EndNoClip");
            self.NoClipT = 0;
        }
    }

    doNoClip()
    {
        self endon("EndNoClip");
        self.Fly = 0;
        UFO = spawn("script_model", self.origin);
        for (;;) 
        {
            if (self FragButtonPressed()) 
            {
                self playerLinkTo(UFO);
                self.Fly = 1;
            } else {
                self unlink();
                self.Fly = 0;
            }
            if (self.Fly == 1) {
                Fly = self.origin + vectorScale(anglesToForward(self getPlayerAngles()), 20);
                UFO moveTo(Fly, .01);
            }
            wait .001;
        }
    }

    monitortrampoline(model)
    {
        self endon("disconnect");
        level endon("game_ended");

        for (;;)
        {
            if (!isDefined(model))
                break;
            if (distance(self.origin, model.origin) < 85)
                self setVelocity(self getVelocity() + (0, 0, 200));

            wait 0.01;
        }
    }

    makeSlide(slideEntity)
    {
        level endon("game_ended");
        self endon("disconnect");
        self endon("stop_slide");

        for (;;)
        {
            if (!isDefined(slideEntity)) 
                break;

            for (i = 0; i < level.players.size; i++)
            {
                player = level.players[i];

                if (isDefined(slideEntity) && player isInPos(slideEntity.origin) && player meleeButtonPressed() && !self.menu["isOpen"])
                {
                    player setOrigin(player getOrigin() + (0, 0, 10));
                    playngles2 = anglesToForward(player getPlayerAngles());
                    x = 0;

                    player setVelocity(player getVelocity() + (playngles2[0] * 750, playngles2[1] * 750, 0));

                    while (x < 15)
                    {
                        player setVelocity(player getVelocity() + (0, 0, 100));
                        x++;
                        wait 0.01;
                    }

                    wait 1;
                }
            }

            wait 0.01;
        }
    }

    isInPos(sP) 
    {
        if (distance(self.origin, sP) < 100) 
            return true;
        else 
            return false;
    }

    SpawnScriptModel(origin,model,angles,time,clip)
    {
        if(isDefined(time)) wait time;

        ent = spawn("script_model",origin);
        ent SetModel(model);

        if(isDefined(angles))
            ent.angles = angles;

        if(isDefined(clip))
            ent CloneBrushModelToScriptModel(clip);

        return ent;
    }

    doSpawnables( action, type )
    {
        switch( type )
        {
            case "cpStall":
            if( action == "delete" )
            {
                if( isDefined( self.spawnedCP ) )
                    self.spawnedCP maps\mp\killstreaks\_airdrop::deleteCrate();
            }

            else
            {
                if ( isDefined( self.spawnedCP ) )
                    self.spawnedCP maps\mp\killstreaks\_airdrop::deleteCrate();

                cpOrigin = bullettrace( self gettagorigin( "j_head" ), self gettagorigin( "j_head" ) + anglesToForward( self getplayerangles() ) * 100, 0, self )[ "position" ] + ( 0, 0, 20 );
                self.spawnedCP = spawnscriptmodel( cpOrigin, "carepackage_friendly_iw6", self.angles,(0,0,0),level.airdropcratecollision);
                self.spawnedCP.team = self.team;
                self.spawnedCP.owner = self;
                self.spawnedCP.cratetype = "uav";
                self.spawnedCP maps\mp\killstreaks\_airdrop::killstreakCrateThink("airdrop_assault");
            }
            break;

            case "slide":
            if (action == "delete")
            {
                if( isDefined(self.slideThread) )
                {
                    self.slideThread delete();
                    self.slideThread = undefined;
                }

                if( isDefined(self.spawnedSlide))
                {
                    self.spawnedSlide delete();
                    self.spawnedSlide = undefined;
                }
            }

            else
            {
                if (isDefined(self.slideThread))
                {
                    self.slideThread delete();
                    self.slideThread = undefined;
                }
                if (isDefined(self.spawnedSlide))
                {
                    self.spawnedSlide delete();
                    self.spawnedSlide = undefined;
                }

                slideOrigin = (bullettrace(self gettagorigin("j_head"), self gettagorigin("j_head") + anglesToForward(self getplayerangles()) * 100,0,self)["position"] + (0, 0, 20));
                self.spawnedSlide = spawnscriptmodel(slideOrigin, "carepackage_friendly_iw6", self.spawnedSlide.angles, (0,0,0), level.airdropcratecollision);
                self.spawnedSlide.angles = (60, self getPlayerAngles()[1] - 180, 0);
                self.slideThread = self thread makeSlide(self.spawnedSlide);
            }
            break;

            case "bounce":
            if(action == "delete")
            {
                if(isDefined(self.trampolineThread))
                {
                    self.trampolineThread delete();
                    self.trampolineThread = undefined;
                }

                if(isDefined(self.spawnedTrampoline))
                {
                    self.spawnedTrampoline delete();
                    self.spawnedTrampoline = undefined;
                }
            }

            else
            {
                if (isDefined(self.trampolineThread))
                {
                    self.trampolineThread delete();
                    self.trampolineThread = undefined;
                }

                if( isDefined( self.spawnedTrampoline))
                {
                    self.spawnedTrampoline delete();
                    self.spawnedTrampoline = undefined;
                }
        
                self.spawnedTrampoline = spawn("script_model", self.origin);
                self.spawnedTrampoline setModel("carepackage_friendly_iw6");
                self.trampolineThread = self thread monitortrampoline(self.spawnedTrampoline);
            }
            break;

            case "platform":
            if(level.oomUtilDisabled)
            {
                self iprintln("^1ERROR^7: Platform Spawning is [^1Disabled^7]!");
                return; 
            }

            if( action == "delete")
            {
                if(!isDefined(self.spawnedplat))
                self.spawnedplat = [];
            
                if(isDefined(self.spawnedplat))
                {
                    for(i = -3; i < 3; i++)
                    {
                        if(!isDefined(self.spawnedplat[i]))
                        continue;
                    
                        for(d = -3; d < 3; d++)
                        {
                            if(isDefined(self.spawnedplat[i][d]))
                            self.spawnedplat[i][d] delete();
                        }
                    }
                }
            }

            else
            {
                if(isDefined(self.spawnedplat))
                {
                    for(i = -3; i < 3; i++)
                    {
                        if(!isDefined(self.spawnedplat[i]))
                        continue;
                    
                        for(d = -3; d < 3; d++)
                        {
                            if(isDefined(self.spawnedplat[i][d]))
                            self.spawnedplat[i][d] delete();
                        }
                    }
                }

                startpos = self.origin + (0, 0, -15);

                for(i = -3; i < 3; i++)
                {    
                    if(!isDefined(self.spawnedplat[i]))
                    self.spawnedplat[i] = [];
                
                    for(d = -3; d < 3; d++)
                        self.spawnedplat[i][d] = spawnScriptModel(startpos + (d * 56, i * 30, 0),"carepackage_friendly_iw6",(0,0,0),0,level.airDropCrateCollision);
                }
            }
            break;

            case "crate":
            if(level.oomUtilDisabled)
            {
                self iprintln("^1ERROR^7: Crate Spawning is[^1Disabled^7]!");
                return;
            }

            if (action == "delete")
            {
                if(isDefined(self.spawnedcrate))
                {
                    self.spawnedcrate delete();
                    self.spawnedcrate = undefined;
                }
            }

            else
            {
                if (isDefined(self.spawnedcrate))
                {
                    self.spawnedcrate delete();
                    self.spawnedcrate = undefined;
                }

                self.spawnedcrate = spawnscriptmodel(self.origin + (0, 0, -15), "carepackage_friendly_iw6", (0,0,0), 0, level.airdropcratecollision);
            }
            break;
        }
    }

    doUnstuck()
    {
        if(!isAlive(self))
            return;

        FAR = 25;
        pos = self.origin;

        pos = physicsTrace(pos, pos + (0, 0, FAR), false, self);
        pos += (0, 0, 1);

        pos = physicsTrace(pos, pos + (0, 0, FAR), false, self);
        pos = playerPhysicsTrace(pos, pos - (0, 0, FAR * 2), false, self);

        self setOrigin(pos);
    }

    tpToSpawn()
    {
        if(isDefined(self.spawnOrigin))
            self setOrigin(self.spawnOrigin + (0, 0, 10));
    }

    toggleCan()
    {
        canWpn = self getPlayerCustomDvar("setCanWpn");

        if(canWpn != "" && canWpn != "0")
            self setPlayerCustomDvar("setCanWpn", "0");
        else
            self setPlayerCustomDvar("setCanWpn", self getCurrentWeapon());
    }

    toggleInfCan()
    {
        if(self getPlayerCustomDvar("infCan") == "1")
            self setPlayerCustomDvar("infCan", "0");
        else
            self setPlayerCustomDvar("infCan", "1");
    }

    canswapLoop()
    {
        self endon("disconnect");

        for(;;)
        {
            self waittill("weapon_change", weapon);

            if(!isDefined(weapon) || weapon == "none")
                continue;

            if(self getPlayerCustomDvar("infCan") != "1" && weapon != self getPlayerCustomDvar("setCanWpn"))
                continue;

            clip  = self getWeaponAmmoClip(weapon);
            stock = self getWeaponAmmoStock(weapon);
            self takeWeapon(weapon);
            waittillframeend;
            self giveWeapon(weapon);
            self setWeaponAmmoStock(weapon, stock);
            self setWeaponAmmoClip(weapon, clip);
        }
    }

    getClientAddress(offset)
    {
        return ReadInt(0x83376CF8) + (self getEntityNumber() * 0x3700) + offset;
    }

    toggleSetInsta()
    {
        instaWpn = self getPlayerCustomDvar("setInstaWpn");

        if(instaWpn != "" && instaWpn != "0")
            self setPlayerCustomDvar("setInstaWpn", "0");
        else
            self setPlayerCustomDvar("setInstaWpn", self getCurrentWeapon());

        self notify("stop_instashoot");
        self thread instaShootLoop();
    }

    instashoot()
    {
        if( self getPlayerCustomDvar( "insta" ) == "1" )
            self setPlayerCustomDvar( "insta", "0" );
        else
            self setPlayerCustomDvar( "insta", "1" );

        self notify("stop_instashoot");
        self thread instaShootLoop();
    }

    instaShootLoop()
    {
        self endon("disconnect");
        self endon("stop_instashoot");

        for(;;)
        {
            mode = 0;
            instaWpn = self getPlayerCustomDvar("setInstaWpn");

            if(instaWpn != "" && instaWpn != "0")
            {
                if(self getCurrentWeapon() == instaWpn)
                    self.instaValue = ReadInt(self getClientAddress(0x41C));

                if(isDefined(self.instaValue))
                    mode = self.instaValue;
            }
            else
                self.instaValue = undefined;

            if( self getPlayerCustomDvar( "insta" ) == "1" )
                mode = -1;

            WriteInt(0x82846D40 + (self getEntityNumber() * 4), mode);

            self waittill("weapon_change");
        }
    }

    toggleAlwaysLunge()
    {
        if( self getPlayerCustomDvar( "knifeLunge" ) == "1" )
        {
            WriteByte( 0x82846D20 + self getEntityNumber(), 0 );
            self setPlayerCustomDvar( "knifeLunge", "0" );
        }

        else
        {
            WriteByte( 0x82846D20 + self getEntityNumber(), 1 );
            self setPlayerCustomDvar( "knifeLunge", "1" );
        }
    }

    toggleWildscope()
    {
        if( self getPlayerCustomDvar( "wildscope" ) == "1" )
        {
            WriteByte( 0x82846D00 + self getEntityNumber(), 0 );
            self setPlayerCustomDvar( "wildscope", "0" );
        }

        else
        {
            WriteByte( 0x82846D00 + self getEntityNumber(), 1 );
            self setPlayerCustomDvar( "wildscope", "1" );
        }
    }

    doTwoPiece()
    {
        if(level.currentGametype == "dm")
        {
            self.kills   = 28;
            self.score   = 28;
            self.pers["pointstowin"] = 28;
            self.pers["kills"] = 28;
            self.pers["score"] = 28;
        }
    }

    dropCanswap()
    {
        weap = "iw6_m27_mp";
        self giveweapon(weap);
        self dropitem(weap);
    }

    toggleSuiBind()
    {
        if( self getPlayerCustomDvar( "suicideBind" ) == "1" )
            self setPlayerCustomDvar( "suicideBind", "0" );
        
        else
            self setPlayerCustomDvar( "suicideBind", "1" );
    }

    constantUAV()
    {
        self endon("disconnect");

        for(;;)
        {
            self.hasradar = true;
            self.radarmode = "normal_radar";
            wait .5;
        }
    }
