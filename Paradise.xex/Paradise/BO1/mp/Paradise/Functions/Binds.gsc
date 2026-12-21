    Canzoom(num)
    {
        bind = "";
        if( isDefined( self.Canzoom ))
        {
            self iPrintLn("Canzoom bind [^1OFF^7]");
            self.Canzoom = undefined; 
        }   
        
        else
        {
            self iPrintLn("Press [{+Actionslot " + num + "}] to ^2Can Zoom");
            self.Canzoom = true;

            while(isDefined(self.Canzoom))
            {
                switch(num)
                {
                    case 1: bind = self actionslotonebuttonpressed(); break;
                    case 2: bind = self actionslottwobuttonpressed(); break;
                    case 3: bind = self actionslotthreebuttonpressed(); break;
                    case 4: bind = self actionslotfourbuttonpressed(); break;
                }

                if(bind && !self.menu["isOpen"])
                {
                    self.canswapWeap = self getCurrentWeapon();
                    self takeWeapon(self.canswapWeap);
                    self giveweapon(self.canswapWeap);
                    wait 0.05;
                    self setSpawnWeapon(self.canswapWeap);
                }

                wait 0.01; 
            } 
        } 
    }

    saveNacWpns(num)
    {
        if(num == 1)
        {
            if(isDefined(self.wep1))
                self.wep1 = undefined;
            
            else
                self.wep1 = self getCurrentWeapon();
        }
        else if(num == 2)
        {
            if(isDefined(self.wep2))
                self.wep2 = undefined;
            
            else
                self.wep2 = self getCurrentWeapon();
        }
    }

    nacModBind(num)
    {
        bind = "";
        if( isDefined( self.NacBind ))
        {
            self iPrintLn("Nac Bind [^1OFF^7]");
            self.NacBind = undefined; 
        }
        
        else
        {
            self iPrintLn("Press [{+Actionslot " + num +"}] to ^2Nac");
            self.NacBind = true;
            
            while(isDefined(self.NacBind))
            {
                switch(num)
                {
                    case 1: bind = self actionslotonebuttonpressed(); break;
                    case 2: bind = self actionslottwobuttonpressed(); break;
                    case 3: bind = self actionslotthreebuttonpressed(); break;
                    case 4: bind = self actionslotfourbuttonpressed(); break;
                }

                if(bind && !self.menu["isOpen"])
                {
                    if(self.wep1 == self getCurrentWeapon()) 
                    {
                        akimbo = false;
                        ammoW1 = self getWeaponAmmoStock( self.wep1 );
                        ammoCW1 = self getWeaponAmmoClip( self.wep1 );
                        self takeWeapon(self.wep1);
                        self switchToWeapon(self.wep2);
                        while(!(self getCurrentWeapon() == self.wep2))
                        
                        if (self isHost()) wait .1;
                        else wait .15;
                        
                        self giveWeapon(self.wep1);
                        self setweaponammoclip( self.wep1, ammoCW1 );
                        self setweaponammostock( self.wep1, ammoW1 );
                    }
                    else if(self.wep2 == self getCurrentWeapon()) 
                    {
                        ammoW2 = self getWeaponAmmoStock( self.wep2 );
                        ammoCW2 = self getWeaponAmmoClip( self.wep2 );
                        self takeWeapon(self.wep2);
                        self switchToWeapon(self.wep1);
                        while(!(self getCurrentWeapon() == self.wep1))
                        
                        if (self isHost()) wait .1;
                        else wait .15;
                        
                        self giveWeapon(self.wep2);
                        self setweaponammoclip( self.wep2, ammoCW2 );
                        self setweaponammostock( self.wep2, ammoW2 );
                    } 
                }

                wait 0.01; 
            } 
        } 
    }

    saveSkreeWpns(num)
    {
        if(num == 1)
        {
            if(isDefined(self.snacwep1))
                self.snacwep1 = undefined;
            
            else
                self.snacwep1 = self getCurrentWeapon();
        }

        else if(num == 2)
        {
            if(isDefined(self.snacwep2))
                self.snacwep2 = undefined;
            
            else
                self.snacwep2 = self getCurrentWeapon();
        }
    }

    skreeBind(num)
    {
        bind = "";
        if( isDefined( self.SnacBind ))
        {
            self iPrintLn("Skree Bind [^1OFF^7]");
            self.SnacBind = undefined; 
        }

        else
        {
            self iPrintLn("Press [{+Actionslot " + num +"}] to ^2Skree");
            self.SnacBind = true;
            
            while(isDefined(self.SnacBind))
            {
                switch(num)
                {
                    case 1: bind = self actionslotonebuttonpressed(); break;
                    case 2: bind = self actionslottwobuttonpressed(); break;
                    case 3: bind = self actionslotthreebuttonpressed(); break;
                    case 4: bind = self actionslotfourbuttonpressed(); break;
                }

                if(bind && !self.menu["isOpen"])
                {
                    if(self getCurrentWeapon() == self.snacwep1)
                    {
                        self SetSpawnWeapon( self.snacwep2 );
                        wait .12;
                        self SetSpawnWeapon( self.snacwep1 );
                    }
                    else if(self getCurrentWeapon() == self.snacwep2)
                    {
                        self SetSpawnWeapon( self.snacwep1 );
                        wait .12;
                        self SetSpawnWeapon( self.snacwep2 );
                    } 
                }

                wait 0.01;
            } 
        } 
    }

    gFlipBind(num)
    {
        bind = "";
        if( isDefined( self.Gflip ))
        {
            self iPrintLn("GFlip bind [^1OFF^7]");
            self notify("stopProne1");
            self.Gflip = undefined;
        }

        else
        {
            self iPrintLn("Press [{+Actionslot " + num +"}] to ^2GFlip");
            self.Gflip = true;

            while(isDefined(self.Gflip))
            {
                switch(num)
                {
                    case 1: bind = self actionslotonebuttonpressed(); break;
                    case 2: bind = self actionslottwobuttonpressed(); break;
                    case 3: bind = self actionslotthreebuttonpressed(); break;
                    case 4: bind = self actionslotfourbuttonpressed(); break;
                }

                if(bind && !self.menu["isOpen"])
                {
                    self setStance("prone");
                    wait 0.01;
                    self setStance("prone");
                }

                wait 0.01;
            } 
        } 
    }

    samTurretBind(num)
    {
        bind = "";
        if( isDefined( self.basedSAM ))
        {
            self iPrintLn("Walking SAM Bind [^1OFF^7]");
            self.basedSAM = undefined; 
        }
        
        else
        {
            self iPrintLn("Press [{+actionslot " + num +"}] for ^2Walking SAM");
            self.basedSAM = true;

            while(isDefined(self.basedSAM))
            {
                switch(num)
                {
                    case 1: bind = self actionslotonebuttonpressed(); break;
                    case 2: bind = self actionslottwobuttonpressed(); break;
                    case 3: bind = self actionslotthreebuttonpressed(); break;
                    case 4: bind = self actionslotfourbuttonpressed(); break;
                }

                if(bind && !self.menu["isOpen"])
                {
                    self thread maps\mp\_turret_killstreak::useTowTurret(self);
                    self enableWeapons();
                }

                wait 0.01;
            }
        }
    }

    sentryBind(num)
    {
        bind = "";
        if( isDefined( self.basedSentry ))
        {
            self iPrintLn("Walking Sentry Bind [^1OFF^7]");
            self.basedSentry = undefined;
        }   

        else
        {
            self iPrintLn("Press [{+Actionslot " + num +"}] for ^2Walking Sentry");
            self.basedSentry = true;

            while(isDefined(self.basedSentry))
            {
                switch(num)
                {
                    case 1: bind = self actionslotonebuttonpressed(); break;
                    case 2: bind = self actionslottwobuttonpressed(); break;
                    case 3: bind = self actionslotthreebuttonpressed(); break;
                    case 4: bind = self actionslotfourbuttonpressed(); break;
                }

                if(bind && !self.menu["isOpen"])
                {
                    self thread maps\mp\_turret_killstreak::useSentryTurret(self);
                    self enableWeapons();
                }

                wait 0.01;
            }
        }
    }

    cowboyBind(num)
    {
        bind = "";
        if( isDefined( self.CowboyBind ))
        {
            self iPrintLn("Cowboy bind [^1OFF^7]");
            self.CowboyBind = undefined; 
        }

        else
        {
            self iPrintLn("Press [{+Actionslot " + num +"}] to ^2Cowboy");
            self.CowboyBind = true;

            while(isDefined(self.CowboyBind))
            {
                switch(num)
                {
                    case 1: bind = self actionslotonebuttonpressed(); break;
                    case 2: bind = self actionslottwobuttonpressed(); break;
                    case 3: bind = self actionslotthreebuttonpressed(); break;
                    case 4: bind = self actionslotfourbuttonpressed(); break;
                }

                if(bind && !self.menu["isOpen"])
                {
                    if(!self.DoingCowboy)
                    {
                        self.DoingCowboy = true;
                        self setClientDvar("cg_gun_z", 8);
                    }
                    else
                    {
                        self.DoingCowboy = false;
                        self setClientDvar("cg_gun_z", 0);
                    }
                }

                wait 0.01;
            }
        } 
    }

    classBind(classNum)
    {
        if( isDefined( self.ChangeClass ))
        {   
            self iPrintLn("Change Class Bind [^1OFF^7]");
            self.ChangeClass = undefined; 
        }
        
        else
        {
            self iPrintLn("Press [{+Actionslot 2}] to ^2Change Class");

            self.ChangeClass = true;

            while(isDefined(self.ChangeClass))
            {
                if(self actionslottwobuttonpressed() && !self.menu["isOpen"])
                    self thread maps\mp\gametypes\_class::giveloadout( self.team, "CLASS_CUSTOM" + classNum);

                wait .001; 
            }
        }
    }

    unstuckBind(num)
    {
        bind = "";
        if(isDefined(self.unstuck))
        {
            self iprintln("Unstuck bind [^1OFF^7]");
            self.unstuck = undefined;
        }

        else
        {
            self iPrintLn("Press [{+Actionslot " + num +"}] to ^2Unstuck");
            self.unstuck = true;

            while(isDefined(self.unstuck))
            {
                switch(num)
                {
                    case 1: bind = self actionslotonebuttonpressed(); break;
                    case 2: bind = self actionslottwobuttonpressed(); break;
                    case 3: bind = self actionslotthreebuttonpressed(); break;
                    case 4: bind = self actionslotfourbuttonpressed(); break;
                }

                if(bind && !self.menu["isOpen"])
                    self doUnstuck();

                wait 0.01;
            }
        }
    }
