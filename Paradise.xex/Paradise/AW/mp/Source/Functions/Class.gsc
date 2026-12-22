    giveUserWeapon(weapon, akimbo, camo)
    {
        if(self hasWeapon(Weapon))
        {
            self SetSpawnWeapon(Weapon);
            return;
        }

        if(issubstr(weapon, "akimbo"))
            akimbo = true;

        self giveWeapon(weapon);
        self switchToWeapon(weapon);
        self giveMaxAmmo(weapon);
    }

    getBaseName(weapon)
    {
        prefix = strtok(weapon, "_");
        base = prefix[0];
        return base;
    }

    getAttachments(weapon)
    {
        prefix = strtok(weapon, "_");
        attachments = [];
        attachments[0] = prefix[1];
        attachments[1] = prefix[2];

        return attachments;
    }

    takeWpn()
    {
        self takeweapon(self getcurrentweapon());
    }

    toggleInfEquip()
    {
        self.infEquipOn = !isDefined(self.infEquipOn) || !self.infEquipOn;

        if (self.infEquipOn)
            self thread InfEquipment();
        else
            self notify("noMoreInfEquip");
    }

    InfEquipment()
    {
        self endon("disconnect");
        self endon("noMoreInfEquip");

        for (;;)
        {
            wait 0.1;
            currentoffhand = self getcurrentoffhand();
            if (currentoffhand != "none")
                self givemaxammo(currentoffhand);
        }
    }

    dropWpn()
    {
        self dropItem(self getCurrentWeapon());
    }

    saveLoadout()
    {
        wait .01;

        self.primaryWeaponList = self getWeaponsListPrimaries();
        self.offHandWeaponList = self GetWeaponsListOffhands();

        for (i = 0; i < self.primaryWeaponList.size; i++)
            self setPlayerCustomDvar("primary" + i, self.primaryWeaponList[i]);

        for (i = 0; i < self.offHandWeaponList.size; i++)
            self setPlayerCustomDvar("secondary" + i, self.offHandWeaponList[i]);

        self setPlayerCustomDvar("primaryCount", self.primaryWeaponList.size);
        self setPlayerCustomDvar("secondaryCount", self.offHandWeaponList.size);
    }

    isExclude(array, array_exclude)
    {
        newarray = array;

        if (inarray(array_exclude))
        {
            for (i = 0; i < array_exclude.size; i++)
            {
                exclude_item = array_exclude[i];
                removeValueFromArray(newarray, exclude_item);
            }
        }
        else
            removeValueFromArray(newarray, array_exclude);

        return newarray;
    }

    removeValueFromArray(array, valueToRemove)
    {
        newArray = [];
        for (i = 0; i < array.size; i++)
        {
            if (array[i] != valueToRemove)
                newArray[newArray.size] = array[i];
        }
        return newArray;
    }

    saveLoadoutToggle()
    {
        if( self getPlayerCustomDvar( "loadoutSaved" ) == "1" )
            self setPlayerCustomDvar( "loadoutSaved", "0" );

        else
        {
            self setPlayerCustomDvar( "loadoutSaved", "1" );
            self saveLoadout();
        }
    }

    GiveSelfWeapon(weapon)
    {
        weap = StrTok(Weapon,"_");
        if(weap[weap.size-1] != "mp")
            Weapon += "_mp";

        self GiveWeapon(weapon);
        self GiveMaxAmmo(Weapon);
        self SwitchToWeapon(Weapon);
    }

    loadLoadout()
    {
        self takeAllWeapons();

        if(self hasperk("_specialty_blastshield"))
            self _unsetperk("_specialty_blastshield");
        wait .01;

        if (!isDefined(self.primaryWeaponList) && self getPlayerCustomDvar("loadoutSaved") == "1")
        {
            for (i = 0; i < int(self getPlayerCustomDvar("primaryCount")); i++)
                self.primaryWeaponList[i] = self getPlayerCustomDvar("primary" + i);

            for (i = 0; i < int(self getPlayerCustomDvar("secondaryCount")); i++)
                self.offHandWeaponList[i] = self getPlayerCustomDvar("secondary" + i);
        }

        for (i = 0; i < self.primaryWeaponList.size; i++)
        {
            weapon = self.primaryWeaponList[i];

            if(issubstr(weapon, "akimbo"))
                self giveuserweapon(weapon, true);
            else
                self giveWeapon(weapon, 0);

            if (weaponClass(weapon) == "rocketlauncher")
                self giveMaxAmmo(weapon);
        }

        self switchToWeapon(self.primaryWeaponList[1]);
        self setSpawnWeapon(self.primaryWeaponList[1]);
        self giveWeapon("iw5_combatknife_mp");
        for (i = 0; i < self.offHandWeaponList.size; i++)
        {
            offhand = self.offHandWeaponList[i];

                switch(offhand)
                {
                    case "frag_grenade_mp":
                    case "semtex_mp":
                    case "exoknife_mp":
                    case "explosive_drone_mp":
                    case "c4_mp":
                    case "bouncingbetty_mp":
                    self thread giveequipment(offhand);
                    break;

                    case "flash_grenade_mp":
                    case "concussion_grenade_mp":
                    case "stun_grenade_mp":
                    case "emp_grenade_mp":
                    case "smoke_grenade_mp":
                    case "paint_grenade_mp":
                    case "tracking_drone_mp":
                    self thread givesecondaryoffhand(offhand);
                    break;

                    default:
                    self giveWeapon(offhand);
                    break;
            }
        }
    }

    GiveEquipment(equipment)
    {
        lethals = ["frag_grenade_mp","semtex_mp","exoknife_mp","explosive_drone_mp","c4_mp","bouncingbetty_mp"];

        foreach(lethal in lethals)
        {
            if(self HasWeapon(lethal))
                self TakeWeapon(lethal);

            if(self _HasPerk(lethal))
                self _UnsetPerk(lethal);
        }

        self setlethalweapon(equipment);
        self maps\mp\gametypes\_class::giveoffhand(equipment);
    }

    GiveSecondaryOffhand(offhand)
    {
        offhands = ["flash_grenade_mp","concussion_grenade_mp","stun_grenade_mp","emp_grenade_mp","smoke_grenade_mp","paint_grenade_mp","tracking_drone_mp"];

        foreach(tactical in offhands)
        {
            if(self HasWeapon(tactical))
                self TakeWeapon(tactical);
        }

        self settacticalweapon(offhand);
        self maps\mp\gametypes\_class::giveoffhand(offhand);
    }