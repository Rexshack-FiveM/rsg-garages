-- id: never change it, parked cars are kept under it. point: where players stand for the list. bays: where cars appear and can be parked.
-- A garage that is removed here sends its cars to the dealership at the next start.
Config.Garages = {
    pillbox = { label = 'Pillbox Hill', point = vector3(213.2, -796.05, 30.86), bays = {
        vector4(222.02, -804.19, 30.26, 248.19), vector4(223.93, -799.11, 30.25, 248.53), vector4(226.46, -794.33, 30.24, 248.29),
        vector4(232.33, -807.97, 30.02, 69.17), vector4(234.42, -802.76, 30.04, 67.2) } },
    alta = { label = 'Alta', point = vector3(274.29, -334.15, 44.92), bays = {
        vector4(265.96, -332.3, 44.51, 250.68), vector4(291.0, -341.0, 44.5, 160.8) } },
    vinewood = { label = 'Vinewood', point = vector3(69.84, 12.6, 68.96), bays = {
        vector4(60.8, 17.54, 68.82, 339.7), vector4(57.8, 19.0, 69.2, 340.2), vector4(54.5, 20.2, 69.2, 340.2) } },
    delperro = { label = 'Del Perro', point = vector3(-1160.86, -741.41, 19.63), bays = {
        vector4(-1167.9, -746.0, 19.0, 37.4), vector4(-1145.2, -745.42, 19.26, 108.22) } },
    vespucci = { label = 'Vespucci Beach', point = vector3(-1185.32, -1500.64, 4.38), bays = {
        vector4(-1188.14, -1487.95, 3.97, 124.06), vector4(-1192.7, -1509.5, 3.9, 125.8) } },
    airport = { label = 'Airport', point = vector3(-773.12, -2033.04, 8.88), bays = {
        vector4(-779.77, -2040.18, 8.47, 315.34) } },
    grove = { label = 'Grove Street', point = vector3(-71.29, -1821.68, 25.94), bays = {
        vector4(-66.6, -1826.7, 26.2, 226.2) } },
    docks = { label = 'Elysian Island', point = vector3(165.75, -3227.2, 5.89), bays = {
        vector4(168.34, -3236.1, 5.43, 272.05), vector4(163.0, -3217.5, 5.5, 270.2), vector4(163.0, -3213.2, 5.5, 270.2) } },
    harmony = { label = 'Harmony', point = vector3(1137.77, 2663.54, 37.9), bays = {
        vector4(1127.7, 2647.84, 37.58, 1.41) } },
    sandy = { label = 'Sandy Shores', point = vector3(1737.03, 3718.88, 34.05), bays = {
        vector4(1725.4, 3716.78, 34.15, 20.54), vector4(1747.2, 3721.1, 33.7, 95.2) } },
    grapeseed = { label = 'Grapeseed', point = vector3(2552.68, 4671.8, 33.95), bays = {
        vector4(2550.17, 4681.96, 33.81, 17.05), vector4(2535.4, 4679.5, 33.2, 316.6) } },
    paleto = { label = 'Paleto Bay', point = vector3(76.88, 6397.3, 31.23), bays = {
        vector4(62.15, 6403.41, 30.81, 211.38), vector4(65.6, 6380.6, 30.8, 213.0) } },
}

-- The impound lot of the game, in Davis.
Config.Impound = { label = 'Davis', point = vector3(401.76, -1632.57, 29.29), bays = {
    vector4(396.81, -1643.67, 28.9, 140.0), vector4(401.24, -1648.08, 28.9, 139.3), vector4(411.12, -1656.0, 28.9, 139.9),
    vector4(418.38, -1646.28, 28.9, 229.7), vector4(419.97, -1641.74, 28.9, 266.2) } }
