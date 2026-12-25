# rsg-garages

Public garages for the RSG framework (FiveM for GTA V Enhanced). Every garage keeps its own cars: what you park at Pillbox Hill comes out at Pillbox Hill. Wrecked, lost and police-seized cars wait at the impound lot.

## Features
- 12 garages: Pillbox Hill, Alta, Vinewood, Del Perro, Vespucci Beach, Airport, Grove Street, Elysian Island, Harmony, Sandy Shores, Grapeseed and Paleto Bay.
- Parking: drive your own car to a marker of the garage and press `E`.
- Taking out: walk to the garage point, open the list (rsg-target, or `E`) and choose a car. Fuel, damage and customs work are kept.
- $25 to take a car out, and up to 3 cars per character at each garage.
- The **Vehicles** app on the phone shows where every car is and sets the route.
- Impound lot in Davis, the one of the game: $250 to get a car back. Cars go there when they are burnt out, disappear, are still outside when the server restarts, or are sent by the police. An owner can also have an empty car that is stuck or under water brought there.
- 10 languages.

## Install
1. Update rsg-core (2.19.5), rsg-dealership (1.12.0), rsg-housing (1.2.0), rsg-phone (1.14.0) and rsg-police (1.3.0) together with this resource.
2. Put `rsg-garages` in resources and add `ensure rsg-garages` to server.cfg after rsg-dealership.
3. There is no table to import: rsg-dealership adds the column it needs to its own table at the first start.
4. Check the points and bays in `shared/locations.lua` in game.

Cars that players already own are at the dealership after the update, or still at the home they were parked at.

## Discord log
Channel `garages`. Set `set rsg_webhook_garages "https://discord.com/api/webhooks/..."` (or the default `set rsg_webhook`) in server.cfg. Logged: cars collected at the impound lot (`Config.LogImpound`) and, off by default, every car parked and taken out (`Config.LogParking`).

## Support
- https://buymeacoffee.com/rexshack
- https://rexshack.tebex.store
