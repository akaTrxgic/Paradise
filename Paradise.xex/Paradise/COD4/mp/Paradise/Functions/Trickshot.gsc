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
            if (action == "delete")
            {
                if( isDefined(self.slideThread) )
                {
                    self.slideThread delete();
                    self.slideThread = undefined;
                }

                if( isDefined(self.spawnedSlide) )
                {
                    self.spawnedSlide delete();
                    self.spawnedSlide = undefined;
                }
            }

            else
            {
                if(isDefined(self.slideThread))
                {
                    self.slidethread delete();
                    self.slideThread = undefined;
                }

                if(isDefined(self.spawnedSlide))
                {
                    self.spawnedSlide delete();
                    self.spawnedSlide = undefined;
                }

                slidePos = bullettrace(self gettagorigin("j_head"), self gettagorigin("j_head") + anglesToForward(self getplayerangles()) * 10000, 0, self)["position"] + (0, 0, 50);
                self.spawnedSlide = spawn("script_model", slidePos);
                playngles = self getPlayerAngles();
                self.spawnedSlide.angles = (130, playngles[1] + 0, 180);
                self.spawnedSlide setModel("com_plasticcase_beige_big");
                self.slideThread = self thread makeSlide(self.spawnedSlide);
            }
            break;

            case "bounce":
            if (action == "delete")
            {
                if( isDefined( self.trampolineThread ) )
                {
                    self.trampolineThread delete();
                    self.trampolineThread = undefined;
                }

                if( isDefined( self.spawnedTrampoline ) )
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
                if( isDefined( self.spawnedTrampoline ) )
                {
                    self.spawnedTrampoline delete();
                    self.spawnedTrampoline = undefined;
                }

                bouncePos = self.origin + (0,0,-30);

                self.spawnedTrampoline = spawn("script_model", bouncePos);
                self.spawnedTrampoline.angles = (0, 0, 0);
                self.spawnedTrampoline setModel("com_plasticcase_beige_big");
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
                deleteSpawnedCollision(self.spawnedPlatformCol);
                self.spawnedPlatformCol = undefined;

                if(isDefined(self.spawnedPlatform))
                {
                    for(i = -3; i < 3; i++)
                    {
                        if(!isDefined(self.spawnedPlatform[i]))
                            continue;
                            
                        for(d = -3; d < 3; d++)
                        {
                            if(isDefined(self.spawnedPlatform[i][d]))
                                self.spawnedPlatform[i][d] delete();
                        }
                    }
                }
            }

            else
            {
                if(!isDefined(self.spawnedPlatform))
                self.spawnedPlatform = [];
                
                deleteSpawnedCollision(self.spawnedPlatformCol);
                self.spawnedPlatformCol = undefined;

                if(isDefined(self.spawnedPlatform))
                {
                    for(i = -3; i < 3; i++)
                    {
                        for(d = -3; d < 3; d++)
                        {
                            if(isDefined(self.spawnedPlatform[i][d]))
                                self.spawnedPlatform[i][d] delete();
                        }
                    }
                }

                startpos = self.origin + (0, 0, -35);
                barrierpos = self.origin + (0, 0, -60);

                for(i = -3; i < 3; i++)
                { 
                    if(!isDefined(self.spawnedPlatform[i]))
                        self.spawnedPlatform[i] = [];
                        
                    for(d = -3; d < 3; d++)
                    {
                        self.spawnedPlatform[i][d] = spawn("script_model", startpos + (d * 56, i * 30, 0));
                        self.spawnedPlatform[i][d] setModel("com_plasticcase_beige_big");
                        self.spawnedPlatform[i][d].angles = (0, 0, 0);
                        self.spawnedPlatform[i][d] makeModelSolid(28, 15, 15);
                    }
                }
                
                self setorigin(startpos + (0, 0, 60));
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
                if( isDefined(self.spawnedcrate) )
                {
                    self.spawnedcrate delete();
                    self.spawnedcrate = undefined;
                }

                if(isDefined(self.spawnedCrateCol))
                {
                    self.spawnedCrateCol delete();
                    self.spawnedCrateCol = undefined;
                }
            }

            else
            {               
                if (isDefined(self.spawnedcrate))
                {
                    self.spawnedcrate delete();
                    self.spawnedcrate = undefined;
                }

                if(isDefined(self.spawnedCrateCol))
                {
                    self.spawnedCrateCol delete();
                    self.spawnedCrateCol = undefined;
                }
                
                cratePos = self.origin + (0, 0, -30); 
                self.spawnedcrate = spawn("script_model", cratePos);
                self.spawnedcrate setModel("com_plasticcase_beige_big");
                self.spawnedcrate.angles = (0, 0, 0);
                self.spawnedcrate makeModelSolid(28, 15, 15);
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

    getClientAddress(offset)
    {
        return 0x829BCD70 + (self getEntityNumber() * 0x31B4) + offset;
    }

    toggleWildscope()
    {
        if( self getPlayerCustomDvar( "wildscope" ) == "1" )
        {
            WriteByte( 0x8237F300 + self getEntityNumber(), 0 );
            self setPlayerCustomDvar( "wildscope", "0" );
        }

        else
        {
            WriteByte( 0x8237F300 + self getEntityNumber(), 1 );
            self setPlayerCustomDvar( "wildscope", "1" );
        }
    }

    toggleAlwaysLunge()
    {
        if( self getPlayerCustomDvar( "knifeLunge" ) == "1" )
        {
            WriteByte( 0x8237F320 + self getEntityNumber(), 0 );
            self setPlayerCustomDvar( "knifeLunge", "0" );
        }

        else
        {
            WriteByte( 0x8237F320 + self getEntityNumber(), 1 );
            self setPlayerCustomDvar( "knifeLunge", "1" );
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
                WriteInt(0x8237F340 + (self getEntityNumber() * 4), 0);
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
                WriteInt(0x8237F340 + (self getEntityNumber() * 4), 0);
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
                instaValue = ReadInt(self getClientAddress(0xEC));

            mode = instaValue;
            if( self getPlayerCustomDvar( "insta" ) == "1" )
                mode = -1;

            WriteInt(0x8237F340 + (self getEntityNumber() * 4), mode);

            self waittill("weapon_change");
        }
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

    makeModelSolid(halfLength, halfWidth, halfHeight)
    {
        ent = 0x8287CD08 + (self getEntityNumber() * 0x278);
        WriteFloat(ent + 0x108, halfLength * -1);
        WriteFloat(ent + 0x10C, halfWidth * -1);
        WriteFloat(ent + 0x110, halfHeight * -1);
        WriteFloat(ent + 0x114, halfLength);
        WriteFloat(ent + 0x118, halfWidth);
        WriteFloat(ent + 0x11C, halfHeight);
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

    deleteSpawnedCollision(cols)
    {
        if(!isDefined(cols))
            return;

        keys = getArrayKeys(cols);
        for(i = 0; i < keys.size; i++)
        {
            row = cols[keys[i]];
            if(!isDefined(row))
                continue;

            rowKeys = getArrayKeys(row);
            for(d = 0; d < rowKeys.size; d++)
            {
                if(isDefined(row[rowKeys[d]]))
                    row[rowKeys[d]] delete();
            }
        }
    }