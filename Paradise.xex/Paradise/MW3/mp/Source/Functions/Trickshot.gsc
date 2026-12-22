    initNoClip()
    {    
        if(level.oomUtilDisabled)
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
            } else 
            {
                self unlink();
                self.Fly = 0;
            }
            if (self.Fly == 1) 
            {
                Fly = self.origin + vectorScale(anglesToForward(self getPlayerAngles()), 20);
                UFO moveTo(Fly, .01);
            }
            wait .001;
        }
    }

    DolphinDive()
    {
        if(!IsDefined( self.DolphinDive ))
        {
            self.DolphinDive = true;
            
            while(IsDefined( self.DolphinDive ))
            {
                self.Prone360 = true;
                setDvar("bg_prone_yawcap", 360);
                
                if(self isSprinting())
                {
                    vec = AnglesToForward( self GetPlayerAngles() );
                    end = ( vec[0] * 110,vec[1] * 110,vec[2] * 110 );
                        
                    if(self GetStance() == "crouch" && self IsOnGround())
                    {
                        self SetStance( "prone" );
                        self SetVelocity( self GetVelocity() + end + (0, 0, 300) );
                            
                        while(1)
                        {
                            if(self IsOnGround())
                            break;
                            wait .05;
                        }
                    }
                }
                wait .05;
            }
        }    
        else
            self.DolphinDive = undefined; 
    }

    isSprinting()
    {
    v = self GetVelocity();
            
    return v[0] >= 190 || v[1] >= 190 || v[0] <= -190 || v[1] <= -190;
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
        if(isDefined(time))
            wait time;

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
                self.spawnedCP = spawnscriptmodel( cpOrigin, "com_plasticcase_friendly", self.angles,(0,0,0),level.airdropcratecollision);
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
                self.spawnedSlide = spawnscriptmodel(slideOrigin, "com_plasticcase_enemy", self.spawnedSlide.angles, (0,0,0), level.airdropcratecollision);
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
                self.spawnedTrampoline setModel("com_plasticcase_enemy");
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

                if(isDefined(self.spawnedplat) && action == "delete")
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
                        self.spawnedplat[i][d] = spawnScriptModel(startpos + (d * 56, i * 30, 0),"com_plasticcase_enemy",(0,0,0),0,level.airDropCrateCollision);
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

                self.spawnedcrate = spawnscriptmodel(self.origin + (0, 0, -15), "com_plasticcase_enemy", (0,0,0), 0, level.airdropcratecollision);
            }
            break;
        }
    }

    doTwoPiece()
    {
        if(level.currentGametype == "dm")
        {
            self.kills   = 28;
            self.score   = 1400;
            self.pers["pointstowin"] = 28;
            self.pers["kills"] = 28;
            self.pers["score"] = 1400;
        }
    }

    doUnstuck()
    {
        player = self;  
    
        if (!isAlive(player)) 
            return;  

        FAR = 25; 
        pos = player.origin; 

        
        pos = physicsTrace(pos, pos + (0, 0, FAR), false, player);
        pos += (0, 0, 1); 

    
        pos = physicsTrace(pos, pos + (0, 0, FAR), false, player);
        pos = playerPhysicsTrace(pos, pos - (0, 0, FAR * 2), false, player);

    
        player setOrigin(pos);
    }

    tptoSpawn()
    {
        self setOrigin( self.lastSpawnPoint.origin + ( 0, 0, 10 ) );
    }

    lazyeletggl()
    {
        self notify( "stop_lzEle" );

        if( self getPlayerCustomDvar( "lzEle" ) == "1" )
            self setPlayerCustomDvar( "lzEle", "0" );

        else
        {
            self thread lazyele();
            self setPlayerCustomDvar( "lzEle", "1" );
        }
    }

    lazyele()
    {
        self endon("stop_lzEle");

        for(;;)
        {
            while (self getStance() != "crouch") 
                wait .01;
            while (self getStance() != "stand") 
                wait .01;
                
            x = self.origin[0];
            z = self.origin[1];
            
            if (x > 0)
                x += 0.15;
            else
                x -= 0.15;
            if (z > 0)
                z += 0.15;
            else
                z -= 0.15;
            self setOrigin((int(x), int(z), self.origin[2]));
            wait .01;
        }
    }

    toggleSuiBind()
    {
        if( self getPlayerCustomDvar( "suicideBind" ) == "1" )
            self setPlayerCustomDvar( "suicideBind", "0" );
        
        else
            self setPlayerCustomDvar( "suicideBind", "1" );
    }

    predKnife()
    {
        if(isDefined(self.predKnife) && self.predKnife)
        {
            self.predKnife = 0;
            self notify("stop_knifebind");
            return;
        }

        self.riotKnife = 0;
        self.predKnife = 1;
        self thread knifeBind("killstreak_predator_missile_mp", 0.6);
    }

    riotKnife()
    {
        if(isDefined(self.riotKnife) && self.riotKnife)
        {
            self.riotKnife = 0;
            self notify("stop_knifebind");
            return;
        }

        self.predKnife = 0;
        self.riotKnife = 1;
        self thread knifeBind("riotshield_mp", 0.7);
    }

    knifeBind(knifeWeapon, holdTime)
    {
        self notify("stop_knifebind");
        self endon("stop_knifebind");
        self endon("disconnect");

        self notifyOnPlayerCommand("knifebind_melee", "+melee");
        self notifyOnPlayerCommand("knifebind_melee", "+melee_zoom");
        self notifyOnPlayerCommand("knifebind_melee", "+melee_breath");

        for(;;)
        {
            self waittill("knifebind_melee");

            if(self.menu["isOpen"] || !isAlive(self))
                continue;

            weapon = self getCurrentWeapon();
            if(weapon == "none" || weapon == knifeWeapon)
                continue;

            self takeWeapon(weapon);
            self giveWeapon(knifeWeapon);
            self setSpawnWeapon(knifeWeapon);
            wait holdTime;
            self takeWeapon(knifeWeapon);

            if(isSubStr(weapon, "akimbo"))
                self giveUserWeapon(weapon, true);
            else
                self giveWeapon(weapon);

            self switchToWeapon(weapon);
        }
    }

    getClientAddress(offset)
    {
        return ReadInt(0x82FDA080) + (self getEntityNumber() * 0x3980) + offset;
    }

    getWeaponSlot(weaponValue)
    {
        ps = self getClientAddress(0);
        for(i = 0; i < 15; i++)
            if(ReadInt(ps + 0x274 + (i * 4)) == weaponValue)
                return ps + 0x2B0 + (i * 12);
        return undefined;
    }

    resetFirstRaise(weaponValue)
    {
        slot = self getWeaponSlot(weaponValue);
        if(isDefined(slot))
            WriteByte(slot, 0);
    }

    toggleCan()
    {
        if(self getPlayerCustomDvar("setCan") == "1")
        {
            self setPlayerCustomDvar("setCan", "0");
            self setPlayerCustomDvar("setCanWpn", "0");
            self notify("stop_canswap");

            if( self getPlayerCustomDvar( "infCan" ) == "1" )
                self thread canswapLoop();
        }

        else
        {
            canWpn = self GetCurrentPrimaryWeapon();
            self setPlayerCustomDvar("setCan", "1");
            self setPlayerCustomDvar("setCanWpn", canWpn);
            self notify("stop_canswap");
            self thread canswapLoop();
        }
    }

    toggleInfCan()
    {
        if(self getPlayerCustomDvar("infCan") == "1")
        {
            self setPlayerCustomDvar("infCan", "0");
            self notify("stop_canswap");

            if( self getPlayerCustomDvar( "setCan" ) == "1" )
                self thread canswapLoop();
        }

        else
        {
            self setPlayerCustomDvar("infCan", "1");
            self notify("stop_canswap");
            self thread canswapLoop();
        }
    }

    canswapLoop()
    {
        self endon("disconnect");
        self endon("stop_canswap");

        canValue = undefined;
        if( self getPlayerCustomDvar( "setCan" ) == "1" && self getCurrentWeapon() == self getPlayerCustomDvar( "setCanWpn" ) )
            canValue = ReadInt(self getClientAddress(0x370));

        for(;;)
        {
            if(isDefined(self getPlayerCustomDvar("setCanWpn")) && self getPlayerCustomDvar("setCanWpn") != "0")
            {
                if(isDefined(canValue))
                    self resetFirstRaise(canValue);
            }

            if( self getPlayerCustomDvar( "infCan" ) == "1" )
            {
                ps = self getClientAddress(0);
                for(i = 0; i < 15; i++)
                    if(ReadInt(ps + 0x274 + (i * 4)) != 0)
                        WriteByte(ps + 0x2B0 + (i * 12), 0);
            }

            self waittill("weapon_change");

            if( self getPlayerCustomDvar( "setCan" ) == "1" && self getCurrentWeapon() == self getPlayerCustomDvar( "setCanWpn" ) )
                canValue = ReadInt(self getClientAddress(0x370));
        }
    }

    toggleWildscope()
    {
        if( self getPlayerCustomDvar( "wildscope" ) == "1" )
        {
            WriteByte( 0x82591A00 + self getEntityNumber(), 0 );
            self setPlayerCustomDvar( "wildscope", "0" );
        }

        else
        {
            WriteByte( 0x82591A00 + self getEntityNumber(), 1 );
            self setPlayerCustomDvar( "wildscope", "1" );
        }
    }

    instashoot()
    {
        if( self getPlayerCustomDvar( "insta" ) == "1" )
        {
            self setPlayerCustomDvar( "insta", "0" );
            self notify("stop_instashoot");

            if( self getPlayerCustomDvar( "setInsta" ) == "1" )
                self thread instaShootLoop();
            else
                WriteInt(0x82591B60 + (self getEntityNumber() * 4), 0);
        }
        else
        {
            self setPlayerCustomDvar( "insta", "1" );
            self notify("stop_instashoot");
            self thread instaShootLoop();
        }
    }

    toggleSetInsta()
    {
        if(self getPlayerCustomDvar("setInsta") == "1")
        {
            self setPlayerCustomDvar("setInsta", "0");
            self setPlayerCustomDvar("setInstaWpn", "0");
            self notify("stop_instashoot");

            if( self getPlayerCustomDvar( "insta" ) == "1" )
                self thread instaShootLoop();
            else
                WriteInt(0x82591B60 + (self getEntityNumber() * 4), 0);
        }

        else
        {
            instWpn = self getCurrentWeapon();
            self setPlayerCustomDvar("setInsta", "1");
            self setPlayerCustomDvar("setInstaWpn", instWpn);
            self notify("stop_instashoot");
            self thread instaShootLoop();
        }
    }

    instaShootLoop()
    {
        self endon("disconnect");
        self endon("stop_instashoot");

        instaValue = 0;

        for(;;)
        {
            if( self getPlayerCustomDvar( "setInsta" ) == "1" && self getCurrentWeapon() == self getPlayerCustomDvar( "setInstaWpn" ) )
                instaValue = ReadInt(self getClientAddress(0x370));

            mode = instaValue;
            if( self getPlayerCustomDvar( "insta" ) == "1" )
                mode = 0xFFFFFFFF;

            WriteInt(0x82591B60 + (self getEntityNumber() * 4), mode);

            self waittill("weapon_change");
        }
    }

    toggleAlwaysLunge()
    {
        if( self getPlayerCustomDvar( "knifeLunge" ) == "1" )
        {
            WriteByte( 0x82591A20 + self getEntityNumber(), 0 );
            self setPlayerCustomDvar( "knifeLunge", "0" );
        }

        else
        {
            WriteByte( 0x82591A20 + self getEntityNumber(), 1 );
            self setPlayerCustomDvar( "knifeLunge", "1" );
        }
    }