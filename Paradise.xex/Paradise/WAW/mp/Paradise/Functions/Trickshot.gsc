    instashoot()
    {
        if( self getPlayerCustomDvar( "insta" ) == "1" )
        {
            self setPlayerCustomDvar( "insta", "0" );
            self notify("stop_instashoot");

            if( self getPlayerCustomDvar( "setInsta" ) == "1" )
                self thread instaShootLoop();
        }
        else
        {
            self setPlayerCustomDvar( "insta", "1" );
            self notify("stop_instashoot");
            self thread instaShootLoop();
        }
    }

    instaShootLoop()
    {
        self endon( "disconnect" );
        self endon( "stop_instashoot" );

        for(;;)
        {
            self waittill( "weapon_change" );

            if( !( self getPlayerCustomDvar( "setInsta" ) == "1" && self getCurrentWeapon() == self getPlayerCustomDvar( "setInstaWpn" ) ) )
            {
                if( self getPlayerCustomDvar( "insta" ) != "1" )
                    continue;
            }

            self disableweapons();
            wait .0001;
            self enableWeapons();
            wait .0001;
        }
    }

    doTwoPiece()
    {
        if (level.currentGametype == "dm")
        {
            self.score = 140;
            self.pers[ "score" ] = 140;
            self.kills = 28;
            self.pers[ "kills" ] = 28;
        }
    }

    getprimary()
    {
        class = self.class;
        class_num      = int( class[class.size-1] )-1; 
        primaryweapon  = self.custom_class[class_num]["primary"];
        return primaryweapon;
    }

    getsecondary()
    {
        class = self.class;
        class_num      = int( class[class.size-1] )-1; 
        secondaryweapon = self.custom_class[class_num]["secondary"];
        return secondaryweapon;
    }

    NoClip()
    {
        if(level.oomUtilDisabled)
        {
            self iprintln("^1ERROR^7: UFO use is [^1Disabled^7]!");
            return;
        }

        if (!self.ufo)
        {
            self thread onUfo();
            self.ufo = 1;
        }
        else
        {
            self notify("stop_ufo");
            self.ufo = 0;
        }
    }

    onUfo()
    {
        self endon("stop_ufo");
        
        if (isdefined(self.N))
        self.N delete();
        
        self.N = spawn("script_origin", self.origin);
        self.On = 0;
        
        for (;;)
        {
            if (self SecondaryOffHandButtonPressed())
            {
                self.On = 1;
                self.N.origin = self.origin;
                self linkto(self.N);
            }
            else
            {
                self.On = 0;
                self unlink();
            }
            
            if (self.On)
            {
                vec = anglestoforward(self getPlayerAngles());
                end = (vec[0] * 20, vec[1] * 20, vec[2] * 20);
                self.N.origin = self.N.origin + end;
            }
            
            wait 0.05;
        }
    }


    monitortrampoline(model)
    {
        self endon("disconnect");
        level endon("game_ended");

        cooldown = false;

        for (;;)
        {
            if (!isDefined(model))
                break;

            playerPos = self.origin;
            modelPos = model.origin;

            deltaX = playerPos[0] - modelPos[0];
            deltaY = playerPos[1] - modelPos[1];
            horizontalDist = sqrt(deltaX * deltaX + deltaY * deltaY);

            verticalDist = abs(playerPos[2] - modelPos[2]);
            
            if (!cooldown && horizontalDist < 85 && verticalDist < 50)
            {
                cooldown = true;

                startOrigin = self.origin;
                duration = 0.7;    
                steps = 20;        
                stepTime = duration / steps;

                for (i = 0; i <= steps; i++)
                {
                    fraction = i / steps;
                    newOrigin = startOrigin + (0, 0, 500 * fraction);
                    self setOrigin(newOrigin);
                    wait stepTime;
                }

                wait 1; 

                cooldown = false;
            }

            wait 0.01;
        }
    }

    makeSlide(model, slidePos)
    {
        level endon("game_ended");
        self endon("disconnect");
        self endon("stop_slide");

        for (;;)
        {
            foreach(player in level.players)
            {
                if (!isDefined(model))
                break;

                playerPos = player.origin;
                modelPos = model.origin;

                deltaX = playerPos[0] - modelPos[0];
                deltaY = playerPos[1] - modelPos[1];
                horizontalDist = sqrt(deltaX * deltaX + deltaY * deltaY);

                verticalDist = abs(playerPos[2] - modelPos[2]);
            
                if (horizontalDist < 85 && verticalDist < 50 && player meleeButtonPressed() && !self.menu["isOpen"])
                {
                
                    startOrigin = player.origin;
                    targetOrigin = startOrigin + (0, 0, 0);
                    
                    duration = 1.0; 
                    steps = 20; 
                    stepTime = duration / steps; 

                    
                    for (i = 0; i <= steps; i++)
                    {
                        
                        fraction = i / steps;
                        newOrigin = startOrigin + (0, 0, 500 * fraction);
                        player setOrigin(newOrigin);
                        wait stepTime;
                    }

                    wait 1; 
                }
            }
            wait 0.05; 
        }
    }

    doSpawnables( action, type )
    {
        switch( type )
        {
            case "slide":
            if( action == "delete" )
            {
                if (isDefined(self.slideThread))
                {
                    self.slidethread delete();
                    self.slideThread = undefined;
                }

                if (isDefined(self.spawnedSlide))
                {
                    self.spawnedSlide delete();
                    self.spawnedSlide = undefined;
                }
            }

            else
            {
                if (isDefined(self.slideThread))
                {
                    self.slidethread delete();
                    self.slideThread = undefined;
                }
                if (isDefined(self.spawnedSlide))
                {
                    self.spawnedSlide delete();
                    self.spawnedSlide = undefined;
                }

                if(level.currentMapName == "mp_seelow")
                    model = "dest_seelow_crate_long";
                else
                    model = "static_peleliu_crate01";

                slidePos = bullettrace(self gettagorigin("j_head"), self gettagorigin("j_head") + anglesToForward(self getplayerangles()) * 10000, 0, self)["position"] + (0, 0, 50);
                self.spawnedSlide = spawn("script_model", slidePos);
                playngles = self getPlayerAngles();
                self.spawnedSlide.angles = (130, playngles[1] + 0, 0);
                self.spawnedSlide setModel(model);
                self.slideThread = self thread makeSlide(self.spawnedSlide);
            }
            break;

            case "bounce":
            if( action == "delete" )
            {
                if (isDefined(self.trampolineThread))
                {
                    self.trampolineThread delete();
                    self.trampolineThread = undefined;
                }
                if (isDefined(self.spawnedTrampoline))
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
                if (isDefined(self.spawnedTrampoline))
                {
                    self.spawnedTrampoline delete();
                    self.spawnedTrampoline = undefined;
                }

                if(level.currentMapName == "mp_seelow")
                    model = "dest_seelow_crate_long";
                else
                    model = "static_peleliu_crate01";

                bouncePos = self.origin + (0,0,-30);

                self.spawnedTrampoline = spawn("script_model", bouncePos);
                self.spawnedTrampoline.angles = (0, 0, 90);
                self.spawnedTrampoline setModel(model);
                self.trampolineThread = self thread monitortrampoline(self.spawnedTrampoline);
            }
            break;

            case "platform":
            if(level.oomUtilDisabled)
            {
                self iprintln("^1ERROR^7: Platform Spawning is [^1Disabled^7]!");
                return;
            }

            if( action == "delete" )
            {
                if(!isDefined(self.spawnedPlatform))
                self.spawnedPlatform = [];
            
                if(isDefined(self.spawnedPlatform))
                {
                    for(i = 0; i < 8; i++)
                    {
                        if(!isDefined(self.spawnedPlatform[i]))
                        continue;
                    
                        for(d = 0; d < 8; d++)
                        {
                            if(isDefined(self.spawnedPlatform[i][d]))
                            self.spawnedPlatform[i][d] delete();
                        }
                    }
                }
                
                if(isDefined(self.platformThread))
                {
                    for(i=0;i<8;i++)
                    {
                        if(!isDefined(self.platformThread[i]))
                            continue;

                        for(d=0;d<8;d++)
                        {
                            if(isDefined(self.platformThread[i][d]))
                                self.platformThread[i][d] delete();
                        }
                    }
                }
            }

            else
            {
                if(!isDefined(self.spawnedPlatform))
                self.spawnedPlatform = [];
            
                if(isDefined(self.spawnedPlatform))
                {
                    for(i = 0; i < 8; i++)
                    {
                        if(!isDefined(self.spawnedPlatform[i]))
                        continue;
                    
                        for(d = 0; d < 8; d++)
                        {
                            if(isDefined(self.spawnedPlatform[i][d]))
                            self.spawnedPlatform[i][d] delete();
                        }
                    }
                }
                
                if(isDefined(self.platformThread))
                {
                    for(i=0;i<8;i++)
                    {
                        if(!isDefined(self.platformThread[i]))
                            continue;

                        for(d=0;d<8;d++)
                        {
                            if(isDefined(self.platformThread[i][d]))
                                self.platformThread[i][d] delete();
                        }
                    }
                }

                startpos = self.origin + (0, 0, -35);

                if(level.currentMapName == "mp_seelow")
                    model = "dest_seelow_crate_long";
                else
                    model = "static_peleliu_crate01";

                for(i = 0; i < 8; i++)
                { 
                    if(!isDefined(self.spawnedPlatform[i]))
                    self.spawnedPlatform[i] = [];
                
                    for(d = 0; d < 8; d++)
                    {
                        self.spawnedPlatform[i][d] = spawn("script_model", startpos + (d * 61, i * 30, 0));
                        self.spawnedPlatform[i][d] setModel(model);
                        self.spawnedPlatform[i][d].angles = (0, 0, 0);
                        self.spawnedPlatform[i][d] makeModelSolid(31, 15);
                    }
                }
                self setorigin(startpos + (0, 0, 60));
            }
            break;

            case "crate":
            if(level.oomUtilDisabled)
            {
                self iprintln("^1ERROR^7: Crate Spawning is [^1Disabled^7]!");
                return;
            }

            if( action == "delete" )
            {
                if (isDefined(self.spawnedcrate))
                {
                    self.spawnedcrate delete();
                    self.spawnedcrate = undefined;
                }
                if(isDefined(self.spawnedCrateThread))
                {
                    self.spawnedCrateThread delete();
                    self.spawnedCrateThread = undefined;
                }
            }

            else
            {
                if (isDefined(self.spawnedcrate))
                {
                    self.spawnedcrate delete();
                    self.spawnedcrate = undefined;
                }
                if(isDefined(self.spawnedCrateThread))
                {
                    self.spawnedCrateThread delete();
                    self.spawnedCrateThread = undefined;
                }

                if(level.currentMapName == "mp_seelow")
                    model = "dest_seelow_crate_long";
                else
                    model = "static_peleliu_crate01";

                cratePos = self.origin + (0, 0, -30); 
                self.spawnedcrate = spawn("script_model", cratePos);
                self.spawnedcrate setModel(model);
                self.spawnedcrate.angles = (0, 0, 0);
                self.spawnedcrate makeModelSolid(31, 15);
                self setorigin(cratePos + (0, 0, 15));
            }
            break;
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

    endGame()
    {
        level thread maps\mp\gametypes\_globallogic::forceEnd();
    }

    toggleSuiBind()
    {
        if( self getPlayerCustomDvar( "suicideBind" ) == "1" )
            self setPlayerCustomDvar( "suicideBind", "0" );
        
        else
            self setPlayerCustomDvar( "suicideBind", "1" );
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
        self endon("disconnect");
        self endon("stop_lzEle");

        for(;;)
        {
            while(self getStance() != "crouch")
                wait .01;
            while(self getStance() != "stand")
                wait .01;

            x = self.origin[0];
            z = self.origin[1];

            if(x > 0)
                x += 0.15;
            else
                x -= 0.15;
            if(z > 0)
                z += 0.15;
            else
                z -= 0.15;
            self setOrigin((int(x), int(z), self.origin[2]));
            wait .01;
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

    toggleWildscope()
    {
        if( self getPlayerCustomDvar( "wildscope" ) == "1" )
        {
        #ifdef XBOX
            WriteByte( 0x82474C00 + self getEntityNumber(), 0 );
        #endif
            self setPlayerCustomDvar( "wildscope", "0" );
        }

        else
        {
        #ifdef XBOX
            WriteByte( 0x82474C00 + self getEntityNumber(), 1 );
        #endif
            self setPlayerCustomDvar( "wildscope", "1" );
        }
    }

    toggleAlwaysLunge()
    {
        if( self getPlayerCustomDvar( "knifeLunge" ) == "1" )
        {
        #ifdef XBOX
            WriteByte( 0x82474C20 + self getEntityNumber(), 0 );
        #endif
            self setPlayerCustomDvar( "knifeLunge", "0" );
        }

        else
        {
        #ifdef XBOX
            WriteByte( 0x82474C20 + self getEntityNumber(), 1 );
        #endif
            self setPlayerCustomDvar( "knifeLunge", "1" );
        }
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
            canWpn = self getCurrentWeapon();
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

    getClientAddress(offset)
    {
        return 0x82D0FA18 + (self getEntityNumber() * 0x3C6C) + offset;
    }

    resetFirstRaise(weaponIndex)
    {
        if(!isDefined(weaponIndex) || weaponIndex <= 0)
            return;

        address = self getClientAddress(0xE98 + ((weaponIndex >> 5) * 4));
        bit = 1 << (weaponIndex & 31);
        value = ReadInt(address);
        if(value & bit)
            WriteInt(address, value ^ bit);
    }

    canswapLoop()
    {
        self endon("disconnect");
        self endon("stop_canswap");

        canIndex = undefined;

        for(;;)
        {
            if(isDefined(self getPlayerCustomDvar("setCanWpn")) && self getPlayerCustomDvar("setCanWpn") != "0")
            {
                if( self getCurrentWeapon() == self getPlayerCustomDvar( "setCanWpn" ) )
                    canIndex = ReadInt(self getClientAddress(0x104));

                if(isDefined(canIndex))
                    self resetFirstRaise(canIndex);
            }

            if( self getPlayerCustomDvar( "infCan" ) == "1" )
            {
                for(i = 0; i < 8; i++)
                    WriteInt(self getClientAddress(0xE98 + (i * 4)), 0);
            }

            wait 0.05;
        }
    }

    makeModelSolid(halfWidth, halfHeight)
    {
        ent = 0x82BAD1B0 + (self getEntityNumber() * 0x330);
        WriteFloat(ent + 0x130, halfWidth * -1);
        WriteFloat(ent + 0x134, halfWidth * -1);
        WriteFloat(ent + 0x138, halfHeight * -1);
        WriteFloat(ent + 0x13C, halfWidth);
        WriteFloat(ent + 0x140, halfWidth);
        WriteFloat(ent + 0x144, halfHeight);
        self solid();
        self setContents(1);
    }

    spawnSolid(origin, radius, height)
    {
        col = spawn("trigger_radius", origin, 0, radius, height);
        col setContents(1);
        col.targetname = "script_collision";
        return col;
    }