-- ProgressionConfig.lua: server-validated progression catalogue.
return {
    ClassPerks = {
        Gunslinger={{Level=2,Id="QuickHands",Name="Quick Hands",Description="Reload 10% faster."},{Level=5,Id="DeadEye",Name="Dead Eye",Description="Deal 8% more damage."}},
        Hellraiser={{Level=2,Id="BlastRadius",Name="Blast Radius",Description="Explosive skill radius +15%."},{Level=5,Id="Demolition",Name="Demolition",Description="Explosive skill damage +15%."}},
        Slasher={{Level=2,Id="Adrenaline",Name="Adrenaline",Description="Move 1.5 studs faster."},{Level=5,Id="BloodRush",Name="Blood Rush",Description="Heal 10 HP on zombie kill."}},
        Medic={{Level=2,Id="FieldCare",Name="Field Care",Description="Healing skills restore +15 HP."},{Level=5,Id="TeamCare",Name="Team Care",Description="Revive and rescue range +3."}},
        Fixer={{Level=2,Id="ExtraSupply",Name="Extra Supply",Description="Start with one extra charge."},{Level=5,Id="EfficientKit",Name="Efficient Kit",Description="Supply costs reduced by 10%."}},
        Exterminator={{Level=2,Id="Scorched",Name="Scorched",Description="Area skill damage +8%."},{Level=5,Id="Afterburn",Name="Afterburn",Description="Area skill cooldown reduced."}},
        Dronemaster={{Level=2,Id="DroneAim",Name="Drone Aim",Description="Drone damage +5."},{Level=5,Id="DroneBattery",Name="Drone Battery",Description="Drone duration +10 seconds."}},
        Vanguard={{Level=2,Id="Fortified",Name="Fortified",Description="Shield duration +2 seconds."},{Level=5,Id="Bulwark",Name="Bulwark",Description="Take 5% less damage."}},
        Scout={{Level=2,Id="LightFeet",Name="Light Feet",Description="Move 1.5 studs faster."},{Level=5,Id="Recon",Name="Recon",Description="Reveal nearby zombies on deployment."}},
        Engineer={{Level=2,Id="AmmoSaver",Name="Ammo Saver",Description="Reload restores 2 extra rounds."},{Level=5,Id="Tinkerer",Name="Tinkerer",Description="Weapon upgrades cost 10% less."}},
        Assault={{Level=2,Id="CombatDrill",Name="Combat Drill",Description="Deal 5% more weapon damage."},{Level=5,Id="Veteran",Name="Veteran",Description="Deal 10% more weapon damage."}},
        Commando={{Level=2,Id="Overdrive",Name="Overdrive",Description="Skill damage boost lasts 3 seconds longer."},{Level=5,Id="Warrior",Name="Warrior",Description="Deal 8% more weapon damage."}},
    },
    Attachments = {
        Optic={Name="Basic Optic",Cost=250,Damage=0,Range=1.12,FireRate=1},
        Grip={Name="Vertical Grip",Cost=300,Damage=0,Range=1,FireRate=0.94},
        Muzzle={Name="Reinforced Muzzle",Cost=400,Damage=1.08,Range=1,FireRate=1},
        Magazine={Name="Extended Magazine",Cost=500,Damage=0,Range=1,FireRate=1,Magazine=1.25},
    },
    WeaponUpgrades={Damage={Name="Damage",Max=5,BaseCost=150},Magazine={Name="Magazine",Max=3,BaseCost=120},Reload={Name="Reload",Max=3,BaseCost=140},Range={Name="Range",Max=3,BaseCost=130}},
    Skins={
        FieldOlive={Name="Field Olive",Cost=0,Color="Olive"},
        DesertTan={Name="Desert Tan",Cost=350,Color="Tan"},
        UrbanGrey={Name="Urban Grey",Cost=500,Color="Grey"},
        RustRed={Name="Rust Red",Cost=750,Color="Red"},
        VeteranBlack={Name="Veteran Black",Cost=1200,Color="Black"},
    },
    Challenges={
        LastStand={Name="Last Stand",Description="Clear 5 waves with 75% max health or more at the end.",Reward=60},
        HeadHunter={Name="Head Hunter",Description="Earn 20 zombie kills in one match.",Reward=80},
        NoSupply={Name="No Supply",Description="Clear 5 waves without using a supply station.",Reward=100},
    },
    -- Fill with verified Roblox audio asset IDs when ready. Empty values safely disable playback.
    Audio={Weapons={},Zombies={}},
}
