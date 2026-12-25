# rsg-garages - docs

## Dependencies
rsg-core 2.19.5. The cars come from rsg-dealership 1.12.0; without it the garages are closed. Optional: rsg-target, rsg-economy, rsg-police 1.3.0 (impounding), rsg-housing 1.2.0 (garages at homes) and rsg-phone 1.14.0 (the Vehicles app).

## How it works
rsg-dealership keeps the place of every car in its table (`garage:<id>`, `impound:<reason>`, `home:<id>`, `dealer` or `out`). This resource checks who asks and where they stand, takes the fee and asks the dealership to store or make the car. A car can only be made when it is at the garage the player stands at, and only once.

## Config
`shared/config.lua`
| Setting | Meaning |
|---|---|
| `UseTarget`, `Blips`, `Blip` | rsg-target on foot, and the map |
| `Fee` | Price to take a car out, 25 |
| `MaxCars` | Cars per character at each garage, 3 |
| `PayFrom` | Accounts, tried in this order |
| `PointDistance`, `ParkDistance`, `BayDistance`, `BayClear` | Distances in metres |
| `ImpoundFees` | Price at the impound lot for each reason, 250 |
| `LogParking`, `LogImpound` | Discord log switches |

`shared/locations.lua`: `Config.Garages` (id, `label`, `point`, `bays`) and `Config.Impound`. Keep an id once cars are parked under it. The cars of a garage that is removed go to the dealership at the next start.

The positions come from the public qb-garages config and the decompiled game scripts, and have to be checked in game.

## Money
Fees go through rsg-economy as a service (multiplier and tax). Ledger: `service:garage`, `service:impound`, `refund:garage`, `refund:impound`. The fee is given back when the car cannot be made.

## Impound lot
Reasons: `wreck` (burnt out for `Config.Collect.WreckMinutes` of rsg-dealership), `lost` (disappeared), `restart` (outside when the server restarted), `police`, and `owner` (brought in by its owner: the car has to be empty with nobody within `Config.Collect.RecoverDistance`).

## Callbacks
`garage`, `park`, `take`, `impound`, `release`, `recover`. Each one checks the character, position, world, handcuffs and ownership on the server, one request at a time for each player.

## Export (server)
`GetPlace(kind, id)`: `{ label, x, y }` of a garage (`'garage', id`) or the impound lot (`'impound'`), or `nil`.

## Tables
None. The column `place` is in `rsg_dealership_vehicles`.

## Discord log
Channel `garages`; see the README.

## Support
- https://buymeacoffee.com/rexshack
- https://rexshack.tebex.store
