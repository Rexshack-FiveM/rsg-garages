Config = {}

Config.UseTarget = true     -- rsg-target for the garage list on foot; without it a marker and the E key are used
Config.Blips = true         -- show every garage and the impound lot on the map
Config.Blip = { garage = { sprite = 357, colour = 3, scale = 0.7 }, impound = { sprite = 68, colour = 47, scale = 0.8 } }

Config.Fee = 25             -- dollars to take a car out of a public garage (rsg-economy's service multiplier and tax are added). 0 = free
Config.MaxCars = 3          -- cars one character can keep at each garage
Config.PayFrom = { 'cash', 'bank' }

Config.PointDistance = 2.5  -- metres from the garage point, on foot
Config.ParkDistance = 6.0   -- metres from the garage point, in a car
Config.BayDistance = 3.5    -- metres from a bay, in a car: parking works there too
Config.BayClear = 2.8       -- a bay is taken when a vehicle is this close to its middle

-- What a car costs at the impound lot, by the reason it is there.
Config.ImpoundFees = {
    wreck = 250,   -- burnt out
    lost = 250,    -- disappeared from the world
    restart = 250, -- still outside when the server restarted
    police = 250,  -- sent there by an officer
    owner = 250,   -- the owner had it brought there
}

-- Discord log (rsg-core webhook channel "garages").
Config.LogParking = false   -- every car parked or taken out
Config.LogImpound = true    -- cars collected at the impound lot
