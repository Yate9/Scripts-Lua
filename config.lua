Config                      = {}
Config.Locale               = 'en'

Config.Accounts             = { 'bank', 'black_money' }
Config.AccountLabels        = { bank = 'Banco', black_money = 'Dinero Negro' }

Config.EnableSocietyPayouts = true -- pay from the society account that the player is employed at? Requirement: esx_society
Config.ShowDotAbovePlayer   = false
Config.DisableWantedLevel   = true
Config.EnableHud            = true -- enable the default hud? Display current job and accounts (black, bank & cash)

Config.PaycheckInterval     = 30 * 60000
Config.MaxPlayers           = GetConvarInt('sv_maxclients', 200) -- set this value to 255 if you're running OneSync
Config.WeightDefault            = 5.0   -- the max inventory weight without backpack
Config.EnableDebug          = false
Config.JobSalaryFree = {"offambulance", "offpolice", "legal5"}
Config.PaymentModeChange = {
    "comercio1",
    "comercio2",
    "comercio3",
}