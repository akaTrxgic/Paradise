    UFOMode()
    {
        if(level.oomUtilDisabled)
        {
            self iprintln("^1ERROR^7: UFO use is [^1Disabled^7]!");
            return;
        }

        if(!isDefined( self.UFOMode ))
        {
            self.UFOMode = true;
            self thread UFODude();
        }
        else
        {
            self.UFOMode = undefined;
            self notify("stop_ufo");
        }
    }

    UFODude()
    {
        self endon("stop_ufo");
        self endon("unverified");

        if(isdefined(self.N))
        self.N delete();
        self.N  = spawn("script_origin", self.origin);
        self.On = 0;
        for(;;)
        {
            if(self secondaryoffhandbuttonpressed())
            {
                self.On       = 1;
                self.N.origin = self.origin;
                self linkto(self.N);
            }
            else
            {
                self.On = 0;
                self unlink();
            }
            if(self.On == 1)
            {
                vec           = anglestoforward(self getPlayerAngles());
                end           = (vec[0] * 20, vec[1] * 20, vec[2] * 20);
                self.N.origin = self.N.origin+end;
            }
            wait 0.05;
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
                self setVelocity(self getVelocity() + (0, 0, 1500));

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
            {
                break;
            }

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
                        player setVelocity(player getVelocity() + (0, 0, 750));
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

                self.spawnedSlide = spawn("script_model",bullettrace(self gettagorigin("j_head"),self gettagorigin("j_head") + anglesToForward(self getplayerangles()) * 100, 0,self)["position"] + (0, 0, 20));
                self.spawnedSlide.angles = (0, self getPlayerAngles()[1] - 90, 60);
                self.spawnedSlide setModel("mp_supplydrop_ally");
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

                self.spawnedTrampoline = spawn("script_model", self.origin);
                self.spawnedTrampoline setModel("mp_supplydrop_ally");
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
                if(!isDefined(self.spawnedplat))
                self.spawnedplat = [];
            
                location = self.origin;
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
                if(!isDefined(self.spawnedplat))
                self.spawnedplat = [];
            
                location = self.origin;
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

                startpos = location + (0, 0, -15);

                for(i = -3; i < 3; i++)
                {      
                    if(!isDefined(self.spawnedplat[i]))
                    self.spawnedplat[i] = [];
                
                    for(d = -3; d < 3; d++)
                    {
                        self.spawnedplat[i][d] = spawn("script_model", startpos + (d * 25, i * 45, 0));
                        self.spawnedplat[i][d] setModel("mp_supplydrop_ally");
                        self.spawnedplat[i][d].angles = (0, 0, 0);
                    }
                }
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
            }

            else
            {
                if (isDefined(self.spawnedcrate))
                {
                    self.spawnedcrate delete();
                    self.spawnedcrate = undefined;
                }

                cratePos = self.origin + (0, 0, -15); 
                self.spawnedcrate = spawn("script_model", cratePos);
                self.spawnedcrate setModel("mp_supplydrop_ally");
                self.spawnedcrate.angles = (0, 0, 0);
            }
            break;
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

            ps = self getClientAddress(0);
            slot = self getHeldWeaponAddress(ReadShort(ps + 0x144));
            if(isDefined(slot))
                WriteByte(slot + 0x15, 0);

            WriteInt(ps + 0x3C, 0);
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

    doUnstuck()
    {
        if(!isAlive(self))
            return;

        FAR = 25;
        pos = self.origin;

        pos = bulletTrace(pos, pos + (0, 0, FAR), false, self)["position"];
        pos += (0, 0, 1);

        pos = bulletTrace(pos, pos + (0, 0, FAR), false, self)["position"];
        pos = playerPhysicsTrace(pos, pos - (0, 0, FAR * 2));

        self setOrigin(pos);
    }

    tptoSpawn()
    {
        if(!isDefined(self.setSpawnOrigin))
            return;

        self setOrigin(self.setSpawnOrigin);
        self setPlayerAngles(self.setSpawnAngles);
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

    toggleWildscope()
    {
        if( self getPlayerCustomDvar( "wildscope" ) == "1" )
        {
            WriteByte( 0x826D0600 + self getEntityNumber(), 0 );
            self setPlayerCustomDvar( "wildscope", "0" );
        }

        else
        {
            WriteByte( 0x826D0600 + self getEntityNumber(), 1 );
            self setPlayerCustomDvar( "wildscope", "1" );
        }
    }

    toggleAlwaysLunge()
    {
        if( self getPlayerCustomDvar( "knifeLunge" ) == "1" )
        {
            WriteByte( 0x826D0620 + self getEntityNumber(), 0 );
            self setPlayerCustomDvar( "knifeLunge", "0" );
        }

        else
        {
            WriteByte( 0x826D0620 + self getEntityNumber(), 1 );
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

    canswapLoop()
    {
        self endon("disconnect");
        self endon("stop_canswap");

        canValue = undefined;
        if( self getPlayerCustomDvar( "setCan" ) == "1" && self getCurrentWeapon() == self getPlayerCustomDvar( "setCanWpn" ) )
            canValue = ReadShort(self getClientAddress(0x144));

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
                    if(ReadInt(ps + 0x1D8 + (i * 0x1C)) != 0)
                        WriteByte(ps + 0x1D8 + (i * 0x1C) + 0x16, 0);
            }

            self waittill("weapon_change");

            if( self getPlayerCustomDvar( "setCan" ) == "1" && self getCurrentWeapon() == self getPlayerCustomDvar( "setCanWpn" ) )
                canValue = ReadShort(self getClientAddress(0x144));
        }
    }

    getClientAddress(offset)
    {
        return ReadInt(0x83036D80) + (self getEntityNumber() * 0x2A28) + offset;
    }

    getHeldWeaponAddress(weaponValue)
    {
        ps = self getClientAddress(0);
        for(i = 0; i < 15; i++)
            if(ReadInt(ps + 0x1D8 + (i * 0x1C)) == weaponValue)
                return ps + 0x1D8 + (i * 0x1C);

        return undefined;
    }

    resetFirstRaise(weaponValue)
    {
        slot = self getHeldWeaponAddress(weaponValue);
        if(isDefined(slot))
            WriteByte(slot + 0x16, 0);
    }