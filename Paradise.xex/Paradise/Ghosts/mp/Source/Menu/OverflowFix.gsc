    settext_hook(text, nsettext = false) overrides settext
    {
        if(!isDefined(level.strings))
            level.strings = [];
        
        if(!isDefined(level.OverFlowFix))
            level thread overflowfix();

        self.text = text;
        
        if(nsettext || !isDefined(text) || !isString(text))
            self settext(text);
        else
        {
            self notify("stop_TextMonitor");
            self addToStringArray(text);
            self thread watchForOverFlow(text);
        }
    }

    overflowfix()
    {
        if(isDefined(level.OverFlowFix))
            return;
        level.OverFlowFix = true;
        
        level.overflow       = NewHudElem();
        level.overflow.alpha = 0;
        level.overflow.archived = false;
        level.overflow settext("marker", true);

        for(;;)
        {
            level waittill("CHECK_OVERFLOW");
            
            if(level.strings.size >= 30)
            {
                level.overflow ClearAllTextAfterHudElem();
                level.strings = [];
                level notify("FIX_OVERFLOW");
            }
        }
    }

    addToStringArray(text, silent = false)
    {
        if(!isDefined(text) || !isString(text))
            return;

        if(!isDefined(level.strings))
            level.strings = [];

        for(i = 0; i < level.strings.size; i++)
        {
            if(level.strings[i] == text)
                return;
        }

        level.strings[level.strings.size] = text;

        if(!silent)
            level notify("CHECK_OVERFLOW");
    }

    watchForOverFlow(text)
    {
        self endon("stop_TextMonitor");

        while(isDefined(self))
        {
            self SetText(text, true);
            level waittill("FIX_OVERFLOW");
            addToStringArray(text, true);
        }
    }
