    LoadSettings()
    {
        self.presets = [];

        self.presets["X"] = int( self LoadPreset( "menuPosX", "155" ) );
        self.presets["Y"] = int( self LoadPreset( "menuPosY", "-20" ) );
        self.presets["R"] = int( self LoadPreset( "menuColorRed", "245" ) );
        self.presets["G"] = int( self LoadPreset( "menuColorGreen", "230" ) );
        self.presets["B"] = int( self LoadPreset( "menuColorBlue", "140" ) );
        self.presets["BindOne"] = self loadPreset( "menuBindOne", "+speed_throw" );
        self.presets["BindTwo"] = self loadPreset( "menuBindTwo", "+actionslot 2" );

        self.presets["Option_BG"] = dividecolor(27, 27, 29);
        self.presets["Outline_BG"] = dividecolor(27, 27, 29);
        self.presets["Title_BG"] = dividecolor(255, 255, 255); 
        self.presets["Text"] = dividecolor(255, 255, 255);
        self.presets["Option_Font"] = "default";
        self.presets["Font_Scale"] = 1;
        self.presets["Toggle_BG"] = dividecolor(self.presets["R"], self.presets["G"], self.presets["B"]);
        self.presets["MenuTitle_Color"] = dividecolor(self.presets["R"], self.presets["G"], self.presets["B"]);
        self.presets["Scroller_BG"] = dividecolor(self.presets["R"], self.presets["G"], self.presets["B"]);
        self.presets["Scroller_Shader"] = "hudsoftline";
    }

    bindButtonPressed( button )
    {
        switch( button )
        {
            case "+speed_throw": return self AdsButtonPressed();
            case "+smoke": return self SecondaryOffhandButtonPressed();
            case "+attack": return self AttackButtonPressed();
            case "+frag": return self FragButtonPressed();
            case "+melee": return self MeleeButtonPressed();
            case "+actionslot 1": return self ActionSlotOneButtonPressed();
            case "+actionslot 2": return self ActionSlotTwoButtonPressed();
            case "+actionslot 3": return self ActionSlotThreeButtonPressed();
            case "+actionslot 4": return self ActionSlotFourButtonPressed();

            default: return;
        }
    }

    loadPreset( dvar, defaultVal )
    {
        value = self getPlayerCustomDvar( dvar );

        if( value == "" )
            return defaultVal;

        return value;
    }

    updatePreset( value, dvar )
    {
        current = self getPlayerCustomDvar( dvar );

        if( current != value + "" )
        {
            self setPlayerCustomDvar( dvar, value + "" );
            wait .02;
            self LoadSettings();
            self refreshMenu();
        }
    }

    refreshMenu()
    {
        if(!self hasMenu())
            return false;
            
        if(self isMenuOpen())
        { 
            current  = self getCurrentMenu();
            previous = self.previousMenu;
            for(e = previous.size; e > 0; e--)
            {
                self newMenu();
                wait .05;
                waittillframeend;
            }
            self menuClose(); 
            self.menu["isLocked"] = true;
        }
        
        wait .05;
        
        self menuOpen();
        if(IsDefined( previous ))
        {
            foreach( menu in previous )
            {
                if( menu != "main" )
                    self newMenu( menu );
            }
            self newMenu( current );
            self.menu["isLocked"] = false;
        }
    }

    toggleAlmostHits()
    {
        if( self getplayercustomdvar( "almostHits" ) == "1" )
            self setplayerCustomDvar( "almostHits", "0" );

        else
            self setplayercustomdvar( "almostHits", "1" );
    }

    toggleDistanceMsg()
    {
        if( self getplayercustomdvar( "showDistance" ) == "1" )
            self setplayerCustomDvar( "showDistance", "0" );

        else
            self setplayercustomdvar( "showDistance", "1" );
    }

    updateMenuPosition(position)
    {
        switch(position)
        {
            case "left":    self setPlayerCustomDvar( "menuPosX", "-325" ); break;
            case "centerX": self setPlayerCustomDvar( "menuPosX", "-165" ); break;
            case "right":   self setPlayerCustomDvar( "menuPosX", "155" );  break;

            case "top":     self setPlayerCustomDvar( "menuPosY", "-100" ); break;
            case "centerY": self setPlayerCustomDvar( "menuPosY", "-20" );  break;
            case "bottom":  self setPlayerCustomDvar( "menuPosY", "60" );   break;
        }
        self LoadSettings();
        self refreshMenu();
    }

    updateMenuTheme(theme)
    {
        switch(theme)
        {
            case "red":    self setPlayerCustomDvar( "menuColorRed", "255" ); self setPlayerCustomDvar( "menuColorGreen", "0" ); self setPlayerCustomDvar( "menuColorBlue", "0" ); break;
            case "green":  self setPlayerCustomDvar( "menuColorRed", "0" );   self setPlayerCustomDvar( "menuColorGreen", "255" ); self setPlayerCustomDvar( "menuColorBlue", "0" ); break;
            case "blue":   self setPlayerCustomDvar( "menuColorRed", "0" );   self setPlayerCustomDvar( "menuColorGreen", "0" );   self setPlayerCustomDvar( "menuColorBlue", "255" ); break;
            case "orange": self setPlayerCustomDvar( "menuColorRed", "255" ); self setPlayerCustomDvar( "menuColorGreen", "165" ); self setPlayerCustomDvar( "menuColorBlue", "0" ); break;
            case "yellow": self setPlayerCustomDvar( "menuColorRed", "255" ); self setPlayerCustomDvar( "menuColorGreen", "255" ); self setPlayerCustomDvar( "menuColorBlue", "0" ); break;
            case "cyan":   self setPlayerCustomDvar( "menuColorRed", "0" );   self setPlayerCustomDvar( "menuColorGreen", "255" ); self setPlayerCustomDvar( "menuColorBlue", "255" ); break;
            case "mint":   self setPlayerCustomDvar( "menuColorRed", "152" ); self setPlayerCustomDvar( "menuColorGreen", "255" ); self setPlayerCustomDvar( "menuColorBlue", "152" ); break;
            case "pink":   self setPlayerCustomDvar( "menuColorRed", "248" ); self setPlayerCustomDvar( "menuColorGreen", "200" ); self setPlayerCustomDvar( "menuColorBlue", "220" ); break;
            case "purple": self setPlayerCustomDvar( "menuColorRed", "176" ); self setPlayerCustomDvar( "menuColorGreen", "38" );  self setPlayerCustomDvar( "menuColorBlue", "255" ); break;
            case "random": self setPlayerCustomDvar( "menuColorRed", "" + randomInt( 256 ) ); self setPlayerCustomDvar( "menuColorGreen", "" + randomInt( 256 ) ); self setPlayerCustomDvar( "menuColorBlue", "" + randomInt( 256 ) ); break;
            default:       self setPlayerCustomDvar( "menuColorRed", "245" ); self setPlayerCustomDvar( "menuColorGreen", "230" ); self setPlayerCustomDvar( "menuColorBlue", "140" ); break;
        }
        self LoadSettings();
        self refreshMenu();
    }
