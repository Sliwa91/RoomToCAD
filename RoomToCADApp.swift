import SwiftUI
import RoomPlan
import ARKit
import RealityKit
import SceneKit
import Vision
import CoreML
import QuickLook
import UniformTypeIdentifiers
import Compression

// MARK: - 1. Equipment Categories, Presets & Data Models
enum EquipmentCategory: String, CaseIterable, Identifiable {
    case electrical    = "Electrical"
    case mechanical    = "Mechanical"
    case office        = "Office"
    case grainElevator = "Grain"
    case flourMill     = "Flour Mill"
    case beverage      = "Beverage"
    case warehouse     = "Warehouse"
    case meatProc      = "Meat Proc."
    case tankRail      = "Tank & Rail"
    
    var id: String { rawValue }
    
    var tagPrefix: String {
        switch self {
        case .electrical:    return "E"
        case .mechanical:    return "M"
        case .office:        return "O"
        case .grainElevator: return "G"
        case .flourMill:     return "F"
        case .beverage:      return "B"
        case .warehouse:     return "W"
        case .meatProc:      return "MP"
        case .tankRail:      return "R"
        }
    }
    
    var dxfLayer: String {
        switch self {
        case .electrical:    return "ELEC_EQUIP"
        case .mechanical:    return "MECH_EQUIP"
        case .office:        return "OFFICE_EQUIP"
        case .grainElevator: return "GRAIN_EQUIP"
        case .flourMill:     return "FLOUR_EQUIP"
        case .beverage:      return "BEV_EQUIP"
        case .warehouse:     return "WHSE_EQUIP"
        case .meatProc:      return "MEAT_EQUIP"
        case .tankRail:      return "RAIL_EQUIP"
        }
    }
    
    var dxfColorIndex: Int {
        switch self {
        case .electrical:    return 6   // Magenta
        case .mechanical:    return 5   // Blue
        case .office:        return 3   // Green
        case .grainElevator: return 30  // Orange
        case .flourMill:     return 2   // Yellow
        case .beverage:      return 4   // Cyan
        case .warehouse:     return 1   // Red
        case .meatProc:      return 11  // Coral / Light Red
        case .tankRail:      return 40  // Dark Yellow / Amber
        }
    }
    
    var previewColor: Color {
        switch self {
        case .electrical:    return .pink
        case .mechanical:    return .blue
        case .office:        return .mint
        case .grainElevator: return .orange
        case .flourMill:     return .yellow
        case .beverage:      return .cyan
        case .warehouse:     return .red
        case .meatProc:      return Color(red: 1.0, green: 0.45, blue: 0.45)
        case .tankRail:      return .brown
        }
    }
    
    var presets: [EquipmentPreset] {
        EquipmentPreset.allCases.filter { $0.category == self }
    }
}

enum EquipmentPreset: String, CaseIterable, Identifiable {
    // Electrical Distribution, Generators, Conduit, Cable Tray & Grounding
    case switchgear      = "Switchgear"
    case switchboard     = "Switchboard"
    case mcc             = "MCC"
    case transformer     = "Transformer"
    case panelboard      = "Panelboard"
    case vfd             = "VFD / Drive"
    case disconnect      = "Disconnect"
    case ats             = "ATS"
    case ups             = "UPS / Battery"
    case junctionBox     = "Junction Box"
    case busway          = "Busway / Tap"
    case generator       = "Generator"
    case genEnclosure    = "Gen. Enclosure"
    case fuelDayTank     = "Fuel Day Tank"
    case loadBank        = "Load Bank"
    case parallelingGear = "Paralleling Swgr"
    case emtConduit      = "EMT Conduit"
    case rmcConduit      = "RMC/IMC Conduit"
    case pvcConduit      = "PVC Conduit"
    case ladderTray      = "Ladder Tray"
    case wireMeshTray    = "Wire Mesh Tray"
    case pullBox         = "Pull Box"
    case groundBar       = "Ground Bus Bar"
    case groundRod       = "Ground Rod"
    case groundTestWell  = "Ground Test Well"
    case cadweld         = "Cadweld / Bond"
    case bondingJumper   = "Bonding Jumper"
    case surgeArrester   = "Surge Arrester"
    
    // Mechanical
    case motorPump       = "Motor / Pump"
    case ahu             = "AHU"
    case rtu             = "RTU"
    case chiller         = "Chiller"
    case boiler          = "Boiler"
    case airCompressor   = "Compressor"
    case exhaustFan      = "Exhaust Fan"
    case valve           = "Valve"
    case tank            = "Tank / Vessel"
    case heatExchanger   = "Heat Exch."
    
    // Office
    case desk            = "Desk"
    case workstation     = "Workstation"
    case conferenceTable = "Conf. Table"
    case fileCabinet     = "File Cabinet"
    case printerCopier   = "Printer/MFP"
    case serverRack      = "Server Rack"
    case bookshelf       = "Bookshelf"
    case whiteboard      = "Whiteboard"
    case officeChair     = "Office Chair"
    
    // Grain Elevator
    case bucketElevator  = "Bucket Elev."
    case receivingPit    = "Receiving Pit"
    case dragConveyor    = "Drag Conveyor"
    case beltConveyor    = "Belt Conveyor"
    case grainDryer      = "Grain Dryer"
    case grainBin        = "Grain Bin/Silo"
    case distributor     = "Turnhead/Dist."
    case diverterGate    = "Diverter Gate"
    case truckScale      = "Truck Scale"
    case dustCollector   = "Dust Collector"
    case aerationFan     = "Aeration Fan"
    case grainCleaner    = "Grain Cleaner"
    
    // Flour Mill
    case rollerMill      = "Roller Mill"
    case plansifter      = "Plansifter"
    case purifier        = "Purifier"
    case impactDetacher  = "Entoleter"
    case pneumaticLift   = "Pneum. Lift"
    case conditioningBin = "Tempering Bin"
    case scourer         = "Scourer"
    case flourBin        = "Flour Silo"
    case packerBagger    = "Flour Bagger"
    case checkweigher    = "Checkweigher"
    case metalDetector   = "Metal Detect."
    case cyclone         = "Cyclone Sep."
    
    // Beverage Filling (Cans, Plastic/PET, Glass)
    case depalletizer    = "Depalletizer"
    case canRinser       = "Can Rinser"
    case canFiller       = "Can Filler"
    case canSeamer       = "Can Seamer"
    case blowMolder      = "PET Blow Mold"
    case petRinser       = "PET Rinser"
    case petFiller       = "PET Filler"
    case bottleCapper    = "Bottle Capper"
    case glassWasher     = "Glass Washer"
    case glassFiller     = "Glass Filler"
    case glassCrowner    = "Glass Crowner"
    case pasteurizer     = "Pasteurizer"
    case carbonator      = "Carbonator"
    case labeler         = "Labeler"
    case shrinkWrapper   = "Shrink Wrap"
    case casePacker      = "Case Packer"
    case palletizer      = "Palletizer"
    case cipSkid         = "CIP Skid"
    case dateCoder       = "Date Coder"
    
    // Parts Distribution Warehouse
    case palletRack      = "Pallet Rack"
    case cantileverRack  = "Cantilever"
    case shelvingUnit    = "Bin Shelving"
    case vlmCarousel     = "VLM/Carousel"
    case mezzanine       = "Mezzanine"
    case dockDoor        = "Dock Door"
    case dockLeveler     = "Dock Leveler"
    case forkliftCharger = "Forklift Chgr"
    case packStation     = "Pack Station"
    case sorterConveyor  = "Sort Conveyor"
    case stretchWrapper  = "Stretch Wrap"
    case receivingDesk   = "Recv. Desk"
    
    // Meat Processing (Beef, Chicken/Poultry, Pork)
    case stunBox         = "Stun Box/Restr."
    case overheadRail    = "Carcass Rail"
    case scalderTank     = "Scalder Tank"
    case poultryPicker   = "Picker/Plucker"
    case hogDehairer     = "Hog Dehairer"
    case hidePuller      = "Hide Puller"
    case eviscLine       = "Evisceration"
    case splittingSaw    = "Splitting Saw"
    case carcassWash     = "Carcass Wash"
    case spinChiller     = "Spin Chiller"
    case blastFreezer    = "Blast Freezer"
    case boneOutTable    = "Debone Table"
    case bandSaw         = "Band Saw"
    case meatGrinder     = "Meat Grinder"
    case bowlChopper     = "Bowl Chopper"
    case tumblerMixer    = "Tumbler/Mixer"
    case brineInjector   = "Brine Injector"
    case sausageStuffer  = "Stuffer/Linker"
    case smokehouse      = "Smokehouse"
    case thermoformer    = "Thermoformer"
    case traySealer      = "Tray Sealer"
    case vacPackager     = "Vac Packager"
    case xrayDetector    = "X-Ray/Metal"
    case sanitarySink    = "Sanitation Stn"
    
    // Oil Storage Tanks, Rail & Railcars
    case oilStorageTank  = "Oil Storage Tank"
    case horizontalTank  = "Horiz. Oil Tank"
    case tankDike        = "Containment Dike"
    case railTrack       = "Rail Track"
    case railSwitch      = "Rail Switch/Turnout"
    case railBumper      = "Rail Bumper Stop"
    case loadingRack     = "Rail Load Rack"
    case tankRailcar     = "Tank Railcar"
    case hopperRailcar   = "Hopper Railcar"
    case boxRailcar      = "Boxcar"
    case flatRailcar     = "Flatcar"
    
    var id: String {
        return rawValue
    }
    
    var category: EquipmentCategory {
        switch self {
        case .switchgear, .switchboard, .mcc, .transformer, .panelboard,
             .vfd, .disconnect, .ats, .ups, .junctionBox, .busway,
             .generator, .genEnclosure, .fuelDayTank, .loadBank, .parallelingGear,
             .emtConduit, .rmcConduit, .pvcConduit, .ladderTray, .wireMeshTray,
             .pullBox, .groundBar, .groundRod, .groundTestWell, .cadweld,
             .bondingJumper, .surgeArrester:
            return .electrical
        case .motorPump, .ahu, .rtu, .chiller, .boiler,
             .airCompressor, .exhaustFan, .valve, .tank, .heatExchanger:
            return .mechanical
        case .desk, .workstation, .conferenceTable, .fileCabinet,
             .printerCopier, .serverRack, .bookshelf, .whiteboard, .officeChair:
            return .office
        case .bucketElevator, .receivingPit, .dragConveyor, .beltConveyor,
             .grainDryer, .grainBin, .distributor, .diverterGate,
             .truckScale, .dustCollector, .aerationFan, .grainCleaner:
            return .grainElevator
        case .rollerMill, .plansifter, .purifier, .impactDetacher,
             .pneumaticLift, .conditioningBin, .scourer, .flourBin,
             .packerBagger, .checkweigher, .metalDetector, .cyclone:
            return .flourMill
        case .depalletizer, .canRinser, .canFiller, .canSeamer,
             .blowMolder, .petRinser, .petFiller, .bottleCapper,
             .glassWasher, .glassFiller, .glassCrowner, .pasteurizer,
             .carbonator, .labeler, .shrinkWrapper, .casePacker,
             .palletizer, .cipSkid, .dateCoder:
            return .beverage
        case .palletRack, .cantileverRack, .shelvingUnit, .vlmCarousel,
             .mezzanine, .dockDoor, .dockLeveler, .forkliftCharger,
             .packStation, .sorterConveyor, .stretchWrapper, .receivingDesk:
            return .warehouse
        case .stunBox, .overheadRail, .scalderTank, .poultryPicker,
             .hogDehairer, .hidePuller, .eviscLine, .splittingSaw,
             .carcassWash, .spinChiller, .blastFreezer, .boneOutTable,
             .bandSaw, .meatGrinder, .bowlChopper, .tumblerMixer,
             .brineInjector, .sausageStuffer, .smokehouse, .thermoformer,
             .traySealer, .vacPackager, .xrayDetector, .sanitarySink:
            return .meatProc
        case .oilStorageTank, .horizontalTank, .tankDike,
             .railTrack, .railSwitch, .railBumper, .loadingRack,
             .tankRailcar, .hopperRailcar, .boxRailcar, .flatRailcar:
            return .tankRail
        }
    }
    
    var defaultDimensions: SIMD3<Float> {
        switch self {
        case .switchgear:      return SIMD3<Float>(1.2192, 2.2860, 0.9144)
        case .switchboard:     return SIMD3<Float>(0.9144, 2.2860, 0.6096)
        case .mcc:             return SIMD3<Float>(0.5080, 2.2860, 0.5080)
        case .transformer:     return SIMD3<Float>(1.5240, 1.8288, 1.2192)
        case .panelboard:      return SIMD3<Float>(0.5080, 1.2192, 0.1524)
        case .vfd:             return SIMD3<Float>(0.4572, 0.9144, 0.3048)
        case .disconnect:      return SIMD3<Float>(0.3048, 0.6096, 0.2032)
        case .ats:             return SIMD3<Float>(0.7620, 1.5240, 0.4572)
        case .ups:             return SIMD3<Float>(0.7620, 1.8288, 0.9144)
        case .junctionBox:     return SIMD3<Float>(0.3048, 0.3048, 0.1524)
        case .busway:          return SIMD3<Float>(0.6096, 0.3048, 0.2540)
        case .generator:       return SIMD3<Float>(3.0480, 2.1336, 1.2192)
        case .genEnclosure:    return SIMD3<Float>(4.8768, 2.7432, 1.8288)
        case .fuelDayTank:     return SIMD3<Float>(1.2192, 1.0668, 0.9144)
        case .loadBank:        return SIMD3<Float>(1.5240, 1.8288, 1.2192)
        case .parallelingGear: return SIMD3<Float>(2.4384, 2.2860, 0.9144)
        case .emtConduit:      return SIMD3<Float>(3.0480, 0.0508, 0.0508)
        case .rmcConduit:      return SIMD3<Float>(3.0480, 0.1016, 0.1016)
        case .pvcConduit:      return SIMD3<Float>(3.0480, 0.1016, 0.1016)
        case .ladderTray:      return SIMD3<Float>(3.0480, 0.1524, 0.6096)
        case .wireMeshTray:    return SIMD3<Float>(3.0480, 0.1016, 0.4572)
        case .pullBox:         return SIMD3<Float>(0.6096, 0.6096, 0.3048)
        case .groundBar:       return SIMD3<Float>(0.6096, 0.1016, 0.0508)
        case .groundRod:       return SIMD3<Float>(0.1524, 0.1524, 0.1524)
        case .groundTestWell:  return SIMD3<Float>(0.2540, 0.3048, 0.2540)
        case .cadweld:         return SIMD3<Float>(0.1524, 0.1524, 0.1524)
        case .bondingJumper:   return SIMD3<Float>(0.3048, 0.0508, 0.0508)
        case .surgeArrester:   return SIMD3<Float>(0.2032, 0.3048, 0.2032)
        case .motorPump:       return SIMD3<Float>(0.7620, 0.6096, 0.6096)
        case .ahu:             return SIMD3<Float>(2.4384, 1.8288, 1.2192)
        case .rtu:             return SIMD3<Float>(2.1336, 1.2192, 1.5240)
        case .chiller:         return SIMD3<Float>(3.0480, 1.8288, 1.5240)
        case .boiler:          return SIMD3<Float>(1.2192, 1.8288, 1.2192)
        case .airCompressor:   return SIMD3<Float>(1.2192, 1.5240, 0.9144)
        case .exhaustFan:      return SIMD3<Float>(0.7620, 0.7620, 0.7620)
        case .valve:           return SIMD3<Float>(0.3048, 0.3048, 0.3048)
        case .tank:            return SIMD3<Float>(1.2192, 2.1336, 1.2192)
        case .heatExchanger:   return SIMD3<Float>(1.8288, 0.9144, 0.6096)
        case .desk:            return SIMD3<Float>(1.5240, 0.7620, 0.7620)
        case .workstation:     return SIMD3<Float>(1.8288, 1.2192, 1.5240)
        case .conferenceTable: return SIMD3<Float>(2.4384, 0.7620, 1.2192)
        case .fileCabinet:     return SIMD3<Float>(0.4572, 1.3208, 0.7112)
        case .printerCopier:   return SIMD3<Float>(0.6096, 1.0668, 0.6096)
        case .serverRack:      return SIMD3<Float>(0.6096, 2.1336, 1.0668)
        case .bookshelf:       return SIMD3<Float>(0.9144, 1.8288, 0.3048)
        case .whiteboard:      return SIMD3<Float>(1.8288, 1.2192, 0.0508)
        case .officeChair:     return SIMD3<Float>(0.6096, 1.0160, 0.6096)
        case .bucketElevator:  return SIMD3<Float>(1.2192, 3.0480, 0.9144)
        case .receivingPit:    return SIMD3<Float>(3.6576, 0.1524, 3.0480)
        case .dragConveyor:    return SIMD3<Float>(3.0480, 0.6096, 0.6096)
        case .beltConveyor:    return SIMD3<Float>(3.0480, 0.9144, 0.9144)
        case .grainDryer:      return SIMD3<Float>(2.4384, 3.6576, 3.6576)
        case .grainBin:        return SIMD3<Float>(5.4864, 6.0960, 5.4864)
        case .distributor:     return SIMD3<Float>(1.2192, 1.8288, 1.2192)
        case .diverterGate:    return SIMD3<Float>(0.6096, 0.6096, 0.6096)
        case .truckScale:      return SIMD3<Float>(3.0480, 0.3048, 18.288)
        case .dustCollector:   return SIMD3<Float>(1.8288, 3.0480, 1.8288)
        case .aerationFan:     return SIMD3<Float>(0.9144, 0.9144, 0.9144)
        case .grainCleaner:    return SIMD3<Float>(1.8288, 2.4384, 1.8288)
        case .rollerMill:      return SIMD3<Float>(1.5240, 1.8288, 1.2192)
        case .plansifter:      return SIMD3<Float>(2.4384, 2.7432, 2.1336)
        case .purifier:        return SIMD3<Float>(2.4384, 1.8288, 1.2192)
        case .impactDetacher:  return SIMD3<Float>(0.9144, 1.2192, 0.9144)
        case .pneumaticLift:   return SIMD3<Float>(0.4572, 3.0480, 0.4572)
        case .conditioningBin: return SIMD3<Float>(2.1336, 3.6576, 2.1336)
        case .scourer:         return SIMD3<Float>(1.5240, 1.5240, 0.9144)
        case .flourBin:        return SIMD3<Float>(3.0480, 4.5720, 3.0480)
        case .packerBagger:    return SIMD3<Float>(1.8288, 2.4384, 1.5240)
        case .checkweigher:    return SIMD3<Float>(1.2192, 1.2192, 0.7620)
        case .metalDetector:   return SIMD3<Float>(0.9144, 1.2192, 0.6096)
        case .cyclone:         return SIMD3<Float>(1.2192, 3.0480, 1.2192)
        case .depalletizer:    return SIMD3<Float>(2.4384, 3.0480, 2.4384)
        case .canRinser:       return SIMD3<Float>(1.8288, 1.5240, 0.9144)
        case .canFiller:       return SIMD3<Float>(2.4384, 2.4384, 2.4384)
        case .canSeamer:       return SIMD3<Float>(1.5240, 2.1336, 1.5240)
        case .blowMolder:      return SIMD3<Float>(3.0480, 2.4384, 2.4384)
        case .petRinser:       return SIMD3<Float>(1.8288, 2.1336, 1.8288)
        case .petFiller:       return SIMD3<Float>(2.4384, 2.4384, 2.4384)
        case .bottleCapper:    return SIMD3<Float>(1.5240, 2.1336, 1.5240)
        case .glassWasher:     return SIMD3<Float>(3.6576, 2.4384, 2.4384)
        case .glassFiller:     return SIMD3<Float>(2.4384, 2.4384, 2.4384)
        case .glassCrowner:    return SIMD3<Float>(1.5240, 2.1336, 1.5240)
        case .pasteurizer:     return SIMD3<Float>(6.0960, 2.1336, 2.4384)
        case .carbonator:      return SIMD3<Float>(1.8288, 2.1336, 1.5240)
        case .labeler:         return SIMD3<Float>(1.8288, 1.8288, 1.5240)
        case .shrinkWrapper:   return SIMD3<Float>(3.0480, 1.8288, 1.5240)
        case .casePacker:      return SIMD3<Float>(2.4384, 2.1336, 1.8288)
        case .palletizer:      return SIMD3<Float>(3.0480, 3.0480, 3.0480)
        case .cipSkid:         return SIMD3<Float>(2.4384, 2.1336, 1.5240)
        case .dateCoder:       return SIMD3<Float>(0.6096, 1.5240, 0.6096)
        case .palletRack:      return SIMD3<Float>(2.4384, 3.6576, 1.0668)
        case .cantileverRack:  return SIMD3<Float>(3.0480, 3.0480, 1.5240)
        case .shelvingUnit:    return SIMD3<Float>(1.2192, 2.1336, 0.6096)
        case .vlmCarousel:     return SIMD3<Float>(3.0480, 4.5720, 2.4384)
        case .mezzanine:       return SIMD3<Float>(4.5720, 2.7432, 4.5720)
        case .dockDoor:        return SIMD3<Float>(2.4384, 2.7432, 0.3048)
        case .dockLeveler:     return SIMD3<Float>(1.8288, 0.1524, 2.4384)
        case .forkliftCharger: return SIMD3<Float>(0.6096, 1.2192, 0.6096)
        case .packStation:     return SIMD3<Float>(1.8288, 1.5240, 0.9144)
        case .sorterConveyor:  return SIMD3<Float>(3.6576, 0.9144, 0.9144)
        case .stretchWrapper:  return SIMD3<Float>(1.8288, 2.4384, 2.4384)
        case .receivingDesk:   return SIMD3<Float>(1.2192, 1.0668, 0.6096)
        case .stunBox:         return SIMD3<Float>(2.4384, 2.1336, 1.2192)
        case .overheadRail:    return SIMD3<Float>(3.6576, 0.3048, 0.3048)
        case .scalderTank:     return SIMD3<Float>(3.6576, 1.5240, 1.5240)
        case .poultryPicker:   return SIMD3<Float>(2.4384, 1.8288, 1.5240)
        case .hogDehairer:     return SIMD3<Float>(3.0480, 1.8288, 1.5240)
        case .hidePuller:      return SIMD3<Float>(1.8288, 2.7432, 1.2192)
        case .eviscLine:       return SIMD3<Float>(4.5720, 1.8288, 1.2192)
        case .splittingSaw:    return SIMD3<Float>(1.2192, 1.8288, 0.9144)
        case .carcassWash:     return SIMD3<Float>(2.4384, 2.7432, 1.5240)
        case .spinChiller:     return SIMD3<Float>(4.5720, 1.8288, 2.1336)
        case .blastFreezer:    return SIMD3<Float>(3.6576, 2.7432, 3.0480)
        case .boneOutTable:    return SIMD3<Float>(3.0480, 0.9144, 1.2192)
        case .bandSaw:         return SIMD3<Float>(0.9144, 1.8288, 0.9144)
        case .meatGrinder:     return SIMD3<Float>(1.2192, 1.5240, 0.9144)
        case .bowlChopper:     return SIMD3<Float>(1.8288, 1.5240, 1.5240)
        case .tumblerMixer:    return SIMD3<Float>(2.4384, 1.8288, 1.5240)
        case .brineInjector:   return SIMD3<Float>(2.1336, 1.8288, 1.2192)
        case .sausageStuffer:  return SIMD3<Float>(1.5240, 1.5240, 0.9144)
        case .smokehouse:      return SIMD3<Float>(3.0480, 2.7432, 2.4384)
        case .thermoformer:    return SIMD3<Float>(4.5720, 1.8288, 1.2192)
        case .traySealer:      return SIMD3<Float>(1.8288, 1.5240, 1.2192)
        case .vacPackager:     return SIMD3<Float>(1.5240, 1.2192, 1.0668)
        case .xrayDetector:    return SIMD3<Float>(1.8288, 1.5240, 0.9144)
        case .sanitarySink:    return SIMD3<Float>(1.2192, 1.0668, 0.6096)
        case .oilStorageTank:  return SIMD3<Float>(6.0960, 4.8768, 6.0960)
        case .horizontalTank:  return SIMD3<Float>(6.0960, 2.4384, 2.4384)
        case .tankDike:        return SIMD3<Float>(9.1440, 0.9144, 9.1440)
        case .railTrack:       return SIMD3<Float>(12.192, 0.3048, 1.4351)
        case .railSwitch:      return SIMD3<Float>(9.1440, 0.3048, 2.4384)
        case .railBumper:      return SIMD3<Float>(1.5240, 1.2192, 1.8288)
        case .loadingRack:     return SIMD3<Float>(6.0960, 3.6576, 1.8288)
        case .tankRailcar:     return SIMD3<Float>(15.240, 4.2672, 3.0480)
        case .hopperRailcar:   return SIMD3<Float>(16.764, 4.5720, 3.0480)
        case .boxRailcar:      return SIMD3<Float>(18.288, 4.5720, 3.0480)
        case .flatRailcar:     return SIMD3<Float>(18.288, 1.2192, 3.0480)
        }
    }
}

struct TaggedEquipment: Identifiable {
    let id = UUID()
    var label: String
    var category: EquipmentCategory
    var tagID: String
    var worldPosition: SIMD3<Float>
    var dimensions: SIMD3<Float>
    var detectedByML: Bool
}

struct SpotElevation: Identifiable {
    let id = UUID()
    var tagID: String
    var worldPosition: SIMD3<Float> // meters (Y = vertical up)
    var note: String = ""
}

struct SavedScan: Identifiable {
    let id = UUID()
    var name: String
    var timestamp: Date
    var capturedRoom: CapturedRoom? = nil
    var extraRooms: [CapturedRoom] = []
    var importedModelURL: URL? = nil
    var equipment: [TaggedEquipment] = []
    var roomName: String = "Unassigned"
    var spotElevations: [SpotElevation] = []
    var meshObjURL: URL? = nil
    
    var isImported: Bool { importedModelURL != nil && capturedRoom == nil }
    var allRooms: [CapturedRoom] {
        (capturedRoom.map { [$0] } ?? []) + extraRooms
    }
    var totalWallCount: Int { allRooms.reduce(0) { $0 + $1.walls.count } }
    var passCount: Int { isImported ? 1 : allRooms.count }
}

// MARK: - Portable .roomcad Sharing, Lock & Project Models
struct SharedScanPackage: Codable {
    var version: Int = 1
    var name: String
    var timestamp: Date
    var roomName: String? = "Unassigned"
    var capturedRoomData: Data?
    var extraRoomsData: [Data] = []
    var importedFileExtension: String?
    var importedModelData: Data?
    var equipment: [CodableEquipment]
    var spotElevations: [CodableSpotElevation]? = nil
}

struct CodableEquipment: Codable {
    var label: String
    var categoryRaw: String
    var tagID: String
    var posX: Float; var posY: Float; var posZ: Float
    var dimX: Float; var dimY: Float; var dimZ: Float
    var detectedByML: Bool
}

struct CodableSpotElevation: Codable {
    var tagID: String
    var posX: Float; var posY: Float; var posZ: Float
    var note: String
}

struct ScanLockInfo: Codable, Equatable {
    var scanBaseName: String
    var lockedBy: String
    var deviceID: String
    var timestamp: Date
}

struct ProjectRecord: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String               // e.g. "Client - Site - Division"
    var client: String
    var location: String
    var division: String
    var bookmarkData: Data?        // Security-scoped bookmark for THIS project's folder
    var displayPath: String        // Human-readable folder name
}

// MARK: - 2. Main App Entry Point
@main
struct RoomToCADApp: App {
    var body: some SwiftUI.Scene {
        WindowGroup {
            ContentView()
        }
    }
}

// MARK: - 3. SwiftUI View Interface
struct ContentView: View {
    @StateObject private var controller = RoomCaptureController()
    @State private var exportURL: URL?
    @State private var showShareSheet = false
    @State private var showScansList = false
    @State private var showEmployeeIDSheet = false
    @State private var showProjectSetupSheet = false
    @State private var showCreateRoomSheet = false
    @State private var showMeshOverlay: Bool = true
    @State private var wallThicknessInches: Double = 6.0
    
    @State private var selectedCategory: EquipmentCategory = .electrical
    @State private var selectedPreset: EquipmentPreset = .mcc

    var body: some View {
        ZStack {
            RoomCaptureViewRepresentable(
                roomCaptureView: controller.roomCaptureView,
                onTap: { location in
                    if controller.isScanning && !controller.isPaused {
                        if controller.isSpotElevationMode {
                            controller.tagSpotElevationAtScreenPoint(location)
                        } else {
                            controller.tagEquipmentAtScreenPoint(location, preset: selectedPreset)
                        }
                    }
                }
            )
            .edgesIgnoringSafeArea(.all)
            
            // Live 25% opacity LiDAR mesh overlay
            MeshOverlayView(
                arSession: controller.roomCaptureView.captureSession.arSession,
                isVisible: controller.isScanning && showMeshOverlay
            )
            .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Text(controller.statusMessage)
                        .font(.caption)
                        .padding(10)
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                        .lineLimit(2)
                    
                    Spacer()
                    
                    Button {
                        showEmployeeIDSheet = true
                    } label: {
                        Text(controller.hasEmployeeID ? "ID: \(controller.employeeID)" : "Set ID")
                            .font(.caption.bold())
                            .padding(8)
                            .background(Color.black.opacity(0.65))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    
                    Button("Scans (\(controller.savedScans.count))") {
                        showScansList = true
                    }
                    .font(.caption.bold())
                    .padding(10)
                    .background(Color.blue.opacity(0.85))
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.top, 50)
                
                if controller.isScanning && !controller.isPaused {
                    HStack(spacing: 8) {
                        Button {
                            controller.isSpotElevationMode.toggle()
                        } label: {
                            Label(
                                controller.isSpotElevationMode ? "Spot Elevation Mode ON" : "Spot Elevation Mode",
                                systemImage: "arrow.up.and.down.text.horizontal"
                            )
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(controller.isSpotElevationMode ? Color.green : Color.black.opacity(0.65))
                            .foregroundColor(.white)
                            .cornerRadius(14)
                        }
                        
                        Button {
                            showMeshOverlay.toggle()
                        } label: {
                            Label(
                                showMeshOverlay ? "Grid Mesh ON" : "Mesh OFF",
                                systemImage: "square.grid.3x3.fill"
                            )
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(showMeshOverlay ? Color.cyan : Color.black.opacity(0.65))
                            .foregroundColor(.white)
                            .cornerRadius(14)
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal)
                    
                    if !controller.isSpotElevationMode {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(EquipmentCategory.allCases) { cat in
                                    Button(cat.rawValue) {
                                        selectedCategory = cat
                                        if let first = cat.presets.first {
                                            selectedPreset = first
                                        }
                                    }
                                    .font(.caption.bold())
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(selectedCategory == cat ? cat.previewColor : Color.black.opacity(0.65))
                                    .foregroundColor(.white)
                                    .cornerRadius(14)
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(selectedCategory.presets) { preset in
                                    Button(preset.rawValue) {
                                        selectedPreset = preset
                                    }
                                    .font(.caption.bold())
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(selectedPreset == preset ? selectedCategory.previewColor : Color.black.opacity(0.50))
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    Text(controller.isSpotElevationMode
                         ? "Tap floor/ground to log elevation (EL-\(String(format: "%02d", controller.currentSpotElevations.count + 1))) • Room: \(controller.activeRoomName)"
                         : "Tap to tag \(selectedCategory.rawValue): \(selectedPreset.rawValue) (\(controller.nextTagPreview(for: selectedCategory))) • Room: \(controller.activeRoomName)")
                        .font(.caption2)
                        .foregroundColor(.white)
                        .padding(6)
                        .background(Color.black.opacity(0.55))
                        .cornerRadius(8)
                }
                
                Spacer()
                
                VStack(spacing: 12) {
                    if !controller.isScanning {
                        VStack(spacing: 4) {
                            Text(String(format: "Wall Thickness: %.1f in", wallThicknessInches))
                                .font(.caption)
                                .foregroundColor(.white)
                            Slider(value: $wallThicknessInches, in: 2.0...20.0, step: 0.5)
                                .accentColor(.orange)
                        }
                        .padding(10)
                        .background(.ultraThinMaterial)
                        .cornerRadius(10)
                        
                        Button(controller.savedScans.isEmpty ? "Start Scan (\(controller.activeRoomName))" : "Scan Next Area (\(controller.activeRoomName))") {
                            controller.startNewScan()
                        }
                        .buttonStyle(ActionButtonStyle(color: .green))
                        
                        if !controller.savedScans.isEmpty {
                            HStack(spacing: 10) {
                                Button("DXF") {
                                    if let url = controller.exportCombinedDXF(wallThicknessInches: Float(wallThicknessInches)) {
                                        exportURL = url
                                        showShareSheet = true
                                    }
                                }
                                .buttonStyle(ActionButtonStyle(color: .orange))
                                
                                Button("3D DXF") {
                                    if let url = controller.exportCombined3DDXF(wallThicknessInches: Float(wallThicknessInches)) {
                                        exportURL = url
                                        showShareSheet = true
                                    }
                                }
                                .buttonStyle(ActionButtonStyle(color: .purple))
                                
                                Button("USDZ") {
                                    Task {
                                        if let url = await controller.exportCombinedUSDZ() {
                                            exportURL = url
                                            showShareSheet = true
                                        }
                                    }
                                }
                                .buttonStyle(ActionButtonStyle(color: .blue))
                                
                                Button("CSV") {
                                    if let url = controller.exportCombinedCSV() {
                                        exportURL = url
                                        showShareSheet = true
                                    }
                                }
                                .buttonStyle(ActionButtonStyle(color: .teal))
                            }
                        }
                    } else {
                        HStack(spacing: 12) {
                            Button(controller.isPaused ? "Resume" : "Pause") {
                                controller.togglePause()
                            }
                            .buttonStyle(ActionButtonStyle(color: .yellow))
                            
                            Button(controller.rescanTargetID != nil ? "Save Rescan" : "Finish & Save (\(controller.currentEquipment.count) eq / \(controller.currentSpotElevations.count) el)") {
                                controller.finishAndSaveCurrentScan()
                            }
                            .buttonStyle(ActionButtonStyle(color: .red))
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            if !controller.hasEmployeeID {
                showEmployeeIDSheet = true
            }
        }
        .onOpenURL { url in
            let ext = url.pathExtension.lowercased()
            if ext == "roomcad" {
                controller.importShareablePackage(from: url)
            } else if ext == "zip" {
                controller.importTwindoDebugZip(from: url)
            } else {
                controller.importExternalScan(from: url)
            }
        }
        .sheet(isPresented: $showEmployeeIDSheet) {
            EmployeeIDSheet(controller: controller)
                .interactiveDismissDisabled(!controller.hasEmployeeID)
        }
        .sheet(isPresented: $showProjectSetupSheet) {
            ProjectFolderSetupSheet(controller: controller) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    showCreateRoomSheet = true
                }
            }
        }
        .sheet(isPresented: $showCreateRoomSheet) {
            CreateRoomSheet(controller: controller)
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = exportURL {
                ShareSheet(activityItems: [url])
            }
        }
        .sheet(isPresented: $showScansList) {
            SavedScansSheet(
                controller: controller,
                wallThicknessInches: Float(wallThicknessInches),
                onRescan: { scan in
                    showScansList = false
                    controller.startRescan(for: scan)
                },
                onExport: { url in
                    showScansList = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        exportURL = url
                        showShareSheet = true
                    }
                }
            )
        }
    }
}

// MARK: - 4. Saved Scans List Sheet & 2D/3D Preview
struct SavedScansSheet: View {
    @ObservedObject var controller: RoomCaptureController
    var wallThicknessInches: Float
    var onRescan: (SavedScan) -> Void
    var onExport: (URL) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var showFileImporter = false
    @State private var showTwindoZipImporter = false
    @State private var showRestoreBackupImporter = false
    @State private var showClearLocalAlert = false
    @State private var showFolderPicker = false
    @State private var showChangeProjectLocationPicker = false
    @State private var showProjectSetupSheet = false
    @State private var showCreateRoomSheet = false
    
    private var supportedImportTypes: [UTType] {
        var types: [UTType] = [.usdz, .zip]
        for ext in ["roomcad", "obj", "stl", "ply", "dae", "dxf", "zip"] {
            if let t = UTType(filenameExtension: ext) {
                types.append(t)
            }
        }
        return types
    }

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Project & Cloud Folder Sync")) {
                    TextField("Your Name (shown on check-out)", text: $controller.userName)
                        .textFieldStyle(.roundedBorder)
                        .font(.caption)
                    
                    if !controller.projects.isEmpty {
                        Picker("Active Project", selection: Binding(
                            get: { controller.activeProjectID ?? controller.projects.first!.id },
                            set: { controller.selectProject(id: $0) }
                        )) {
                            ForEach(controller.projects) { proj in
                                Text(proj.name).tag(proj.id)
                            }
                        }
                        .font(.caption)
                        
                        if let active = controller.activeProject {
                            Button {
                                showChangeProjectLocationPicker = true
                            } label: {
                                Label("Change Save Location (\(active.displayPath))", systemImage: "folder.badge.gearshape")
                                    .font(.caption)
                            }
                        }
                    }
                    
                    if let folder = controller.syncFolderURL {
                        HStack {
                            Label(folder.lastPathComponent, systemImage: "folder.fill")
                                .foregroundColor(.blue)
                                .lineLimit(1)
                            Spacer()
                            Button("Sync Now") { controller.syncFromFolder() }
                                .buttonStyle(.borderedProminent)
                                .font(.caption.bold())
                        }
                        Button("Change Sync Folder") { showFolderPicker = true }
                            .font(.caption)
                    } else {
                        Button { showFolderPicker = true } label: {
                            Label("Link OneDrive / Google Drive / iCloud Folder", systemImage: "folder.badge.plus")
                        }
                    }
                    
                    Button { showProjectSetupSheet = true } label: {
                        Label("Setup Project Folder", systemImage: "folder.badge.gearshape")
                    }
                    
                    Button { showCreateRoomSheet = true } label: {
                        Label("Create Room / Area", systemImage: "plus.rectangle.on.folder")
                    }
                    
                    Button { showTwindoZipImporter = true } label: {
                        Label("Import Twindo Debug (.ZIP)", systemImage: "doc.zipper")
                    }
                    .foregroundColor(.indigo)
                    
                    Button {
                        if let url = controller.exportProjectBackupZIP() {
                            onExport(url)
                        }
                    } label: {
                        Label("Backup Project to OneDrive (.ZIP)", systemImage: "icloud.and.arrow.up")
                    }
                    .foregroundColor(.blue)
                    .disabled(controller.savedScans.isEmpty)
                    
                    Button { showRestoreBackupImporter = true } label: {
                        Label("Restore Project Backup (.ZIP)", systemImage: "icloud.and.arrow.down")
                    }
                    .foregroundColor(.teal)
                    
                    Button(role: .destructive) { showClearLocalAlert = true } label: {
                        Label("Free Up Space (Clear Local Scans)", systemImage: "trash")
                    }
                    .disabled(controller.savedScans.isEmpty)
                    
                    Picker("Active Room for New Scans", selection: $controller.activeRoomName) {
                        ForEach(controller.rooms, id: \.self) { room in
                            Text(room).tag(room)
                        }
                    }
                    .font(.caption)
                }
                
                ForEach(controller.rooms, id: \.self) { room in
                    let roomScans = controller.savedScans.filter { $0.roomName == room }
                    if !roomScans.isEmpty || room == controller.activeRoomName {
                        Section(header: HStack {
                            Text(room)
                            Spacer()
                            Text("\(roomScans.count) scan\(roomScans.count == 1 ? "" : "s")")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }) {
                            ForEach(roomScans) { scan in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(scan.name).font(.headline)
                                        Spacer()
                                        Text(scan.isImported ? "Imported" : "\(scan.passCount) pass\(scan.passCount == 1 ? "" : "es")")
                                            .font(.caption2.bold())
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.secondary.opacity(0.2))
                                            .cornerRadius(6)
                                    }
                                    
                                    if let lock = controller.lockInfo(for: scan) {
                                        HStack(spacing: 6) {
                                            Image(systemName: controller.isLockedByMe(scan) ? "lock.open.fill" : "lock.fill")
                                            Text(controller.isLockedByMe(scan)
                                                 ? "Checked out by you • \(lock.timestamp.formatted(date: .omitted, time: .shortened))"
                                                 : "Opened by \(lock.lockedBy) • \(lock.timestamp.formatted(date: .omitted, time: .shortened))")
                                        }
                                        .font(.caption2.bold())
                                        .foregroundColor(controller.isLockedByMe(scan) ? .orange : .red)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background((controller.isLockedByMe(scan) ? Color.orange : Color.red).opacity(0.15))
                                        .cornerRadius(6)
                                    }
                                    
                                    let summary = EquipmentCategory.allCases.compactMap { cat -> String? in
                                        let count = scan.equipment.filter { $0.category == cat }.count
                                        return count > 0 ? "\(cat.tagPrefix):\(count)" : nil
                                    }.joined(separator: " ")
                                    let elText = scan.spotElevations.isEmpty ? "" : " • EL:\(scan.spotElevations.count)"
                                    
                                    Text(scan.isImported
                                         ? "Imported file (\(scan.importedModelURL?.pathExtension.uppercased() ?? "3D"))"
                                         : "Walls: \(scan.totalWallCount) • \(summary.isEmpty ? "No equipment tagged" : summary)\(elText)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 8) {
                                            NavigationLink(destination: ScanPreviewView(
                                                scan: scan,
                                                wallThicknessInches: wallThicknessInches,
                                                controller: controller,
                                                onRescan: { onRescan(scan) },
                                                onExportDXF: {
                                                    if let url = controller.exportSingleScanDXF(scan, wallThicknessInches: wallThicknessInches) {
                                                        onExport(url)
                                                    }
                                                },
                                                onExportUSDZ: {
                                                    Task {
                                                        if let url = await controller.exportSingleScanUSDZ(scan) {
                                                            onExport(url)
                                                        }
                                                    }
                                                }
                                            )) {
                                                Text("Preview")
                                                    .font(.caption.bold())
                                                    .padding(.horizontal, 10)
                                                    .padding(.vertical, 6)
                                                    .background(Color.purple.opacity(0.85))
                                                    .foregroundColor(.white)
                                                    .cornerRadius(8)
                                            }
                                            .buttonStyle(.plain)
                                            
                                            Button("Rescan") { onRescan(scan) }
                                                .buttonStyle(.borderedProminent).tint(.green).font(.caption.bold())
                                                .disabled(controller.isLockedByOther(scan))
                                            
                                            Button("DXF") {
                                                if let url = controller.exportSingleScanDXF(scan, wallThicknessInches: wallThicknessInches) {
                                                    onExport(url)
                                                }
                                            }
                                            .buttonStyle(.borderedProminent).tint(.orange).font(.caption.bold())
                                            
                                            Button("3D DXF") {
                                                if let url = controller.exportSingleScan3DDXF(scan, wallThicknessInches: wallThicknessInches) {
                                                    onExport(url)
                                                }
                                            }
                                            .buttonStyle(.borderedProminent).tint(.purple).font(.caption.bold())
                                            
                                            Button("USDZ") {
                                                Task {
                                                    if let url = await controller.exportSingleScanUSDZ(scan) {
                                                        onExport(url)
                                                    }
                                                }
                                            }
                                            .buttonStyle(.borderedProminent).tint(.blue).font(.caption.bold())
                                            
                                            Button("CSV") {
                                                if let url = controller.exportSingleScanCSV(scan) {
                                                    onExport(url)
                                                }
                                            }
                                            .buttonStyle(.borderedProminent).tint(.teal).font(.caption.bold())
                                            
                                            if let meshURL = scan.meshObjURL {
                                                Button("Mesh .OBJ") {
                                                    onExport(meshURL)
                                                }
                                                .buttonStyle(.borderedProminent).tint(.brown).font(.caption.bold())
                                            }
                                            
                                            Button("Share") {
                                                if let url = controller.exportShareablePackage(for: scan) {
                                                    onExport(url)
                                                }
                                            }
                                            .buttonStyle(.borderedProminent).tint(.indigo).font(.caption.bold())
                                            
                                            if controller.syncFolderURL != nil {
                                                if controller.isLockedByMe(scan) {
                                                    Button("Check In") { controller.checkInScan(scan) }
                                                        .buttonStyle(.borderedProminent).tint(.orange).font(.caption.bold())
                                                } else if controller.isLockedByOther(scan) {
                                                    Button("Unlock") { controller.checkInScan(scan, force: true) }
                                                        .buttonStyle(.bordered).tint(.red).font(.caption.bold())
                                                } else {
                                                    Button("Check Out") { controller.checkOutScan(scan) }
                                                        .buttonStyle(.bordered).tint(.indigo).font(.caption.bold())
                                                }
                                            }
                                            
                                            Menu {
                                                ForEach(controller.rooms.filter { $0 != scan.roomName }, id: \.self) { dest in
                                                    Button(dest) { controller.moveScan(scan, toRoom: dest) }
                                                }
                                                Divider()
                                                Button { showCreateRoomSheet = true } label: {
                                                    Label("New Room / Area...", systemImage: "plus")
                                                }
                                            } label: {
                                                Label("Move to Room", systemImage: "folder")
                                                    .font(.caption.bold())
                                                    .padding(.horizontal, 10)
                                                    .padding(.vertical, 6)
                                                    .background(Color.secondary.opacity(0.18))
                                                    .cornerRadius(8)
                                            }
                                        }
                                    }
                                    .padding(.top, 2)
                                }
                                .padding(.vertical, 4)
                            }
                            .onDelete { offsets in
                                let idsToDelete = offsets.map { roomScans[$0].id }
                                controller.savedScans.removeAll { idsToDelete.contains($0.id) }
                            }
                        }
                    }
                }
                
                if controller.savedScans.count > 1 {
                    Section(header: Text("Combined Multi-Scan Export")) {
                        Button("Export Combined DXF (All \(controller.savedScans.count) Scans)") {
                            if let url = controller.exportCombinedDXF(wallThicknessInches: wallThicknessInches) {
                                onExport(url)
                            }
                        }
                        Button("Export Combined 3D DXF (All \(controller.savedScans.count) Scans)") {
                            if let url = controller.exportCombined3DDXF(wallThicknessInches: wallThicknessInches) {
                                onExport(url)
                            }
                        }
                        Button("Export Combined USDZ (All \(controller.savedScans.count) Scans)") {
                            Task {
                                if let url = await controller.exportCombinedUSDZ() {
                                    onExport(url)
                                }
                            }
                        }
                        Button("Export Combined Equipment Schedule (.CSV)") {
                            if let url = controller.exportCombinedCSV() {
                                onExport(url)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Saved Scans")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { showFileImporter = true } label: {
                        Label("Import", systemImage: "square.and.arrow.down")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .fileImporter(isPresented: $showFileImporter, allowedContentTypes: supportedImportTypes, allowsMultipleSelection: false) { result in
                if case .success(let urls) = result, let first = urls.first {
                    let ext = first.pathExtension.lowercased()
                    if ext == "roomcad" {
                        controller.importShareablePackage(from: first)
                    } else if ext == "zip" {
                        controller.importTwindoDebugZip(from: first)
                    } else {
                        controller.importExternalScan(from: first)
                    }
                }
            }
            .fileImporter(isPresented: $showTwindoZipImporter, allowedContentTypes: [.zip], allowsMultipleSelection: false) { result in
                if case .success(let urls) = result, let first = urls.first {
                    controller.importTwindoDebugZip(from: first)
                }
            }
            .fileImporter(isPresented: $showRestoreBackupImporter, allowedContentTypes: [.zip], allowsMultipleSelection: false) { result in
                if case .success(let urls) = result, let first = urls.first {
                    controller.restoreProjectBackupZIP(from: first)
                }
            }
            .alert("Free Up Phone Space?", isPresented: $showClearLocalAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Clear Local Scans", role: .destructive) {
                    controller.clearLocalProjectScans()
                }
            } message: {
                Text("Make sure you have already tapped 'Backup Project to OneDrive (.ZIP)' and saved the archive. This removes local copies of the active project's scans from your iPhone.")
            }
            .fileImporter(isPresented: $showFolderPicker, allowedContentTypes: [.folder], allowsMultipleSelection: false) { result in
                if case .success(let urls) = result, let folder = urls.first {
                    controller.saveSyncFolder(folder)
                }
            }
            .fileImporter(isPresented: $showChangeProjectLocationPicker, allowedContentTypes: [.folder], allowsMultipleSelection: false) { result in
                if case .success(let urls) = result, let folder = urls.first, let activeID = controller.activeProjectID {
                    controller.updateProjectSaveLocation(for: activeID, to: folder)
                }
            }
            .sheet(isPresented: $showProjectSetupSheet) {
                ProjectFolderSetupSheet(controller: controller) {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        showCreateRoomSheet = true
                    }
                }
            }
            .sheet(isPresented: $showCreateRoomSheet) {
                CreateRoomSheet(controller: controller)
            }
        }
    }
}

struct ScanPreviewView: View {
    let scan: SavedScan
    let wallThicknessInches: Float
    @ObservedObject var controller: RoomCaptureController
    var onRescan: () -> Void
    var onExportDXF: () -> Void
    var onExportUSDZ: () -> Void

    enum PreviewMode: String, CaseIterable {
        case twoD = "2D Floor Plan"
        case threeD = "3D Model"
    }

    @State private var previewMode: PreviewMode = .twoD
    @State private var modelURL: URL? = nil
    @State private var isLoading3D = false

    var body: some View {
        VStack(spacing: 12) {
            Picker("Preview Mode", selection: $previewMode) {
                ForEach(PreviewMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .onChange(of: previewMode) { _, newMode in
                if newMode == .threeD && modelURL == nil {
                    load3DPreview()
                }
            }

            if previewMode == .twoD {
                GeometryReader { geo in
                    Canvas { context, size in
                        let padding: CGFloat = 24
                        let drawWidth = max(1, size.width - padding * 2)
                        let drawHeight = max(1, size.height - padding * 2)

                        var minX: Float = .greatestFiniteMagnitude
                        var maxX: Float = -.greatestFiniteMagnitude
                        var minZ: Float = .greatestFiniteMagnitude
                        var maxZ: Float = -.greatestFiniteMagnitude

                        func expandBounds(x: Float, z: Float, margin: Float = 0.2) {
                            minX = min(minX, x - margin)
                            maxX = max(maxX, x + margin)
                            minZ = min(minZ, z - margin)
                            maxZ = max(maxZ, z + margin)
                        }

                        for room in scan.allRooms {
                            for w in room.walls {
                                let hw = w.dimensions.x / 2
                                let p1 = w.transform * SIMD4<Float>(-hw, 0, 0, 1)
                                let p2 = w.transform * SIMD4<Float>(hw, 0, 0, 1)
                                expandBounds(x: p1.x, z: p1.z)
                                expandBounds(x: p2.x, z: p2.z)
                            }
                        }
                        for eq in scan.equipment {
                            expandBounds(x: eq.worldPosition.x, z: eq.worldPosition.z, margin: max(0.8, max(eq.dimensions.x, eq.dimensions.z) / 2))
                        }
                        for spot in scan.spotElevations {
                            expandBounds(x: spot.worldPosition.x, z: spot.worldPosition.z, margin: 0.5)
                        }

                        guard minX < maxX, minZ < maxZ else { return }
                        let spanX = CGFloat(maxX - minX)
                        let spanZ = CGFloat(maxZ - minZ)
                        let scale = min(drawWidth / spanX, drawHeight / spanZ)
                        let offsetX = (size.width - spanX * scale) / 2
                        let offsetY = (size.height - spanZ * scale) / 2

                        func toPoint(_ x: Float, _ z: Float) -> CGPoint {
                            CGPoint(x: offsetX + CGFloat(x - minX) * scale, y: offsetY + CGFloat(z - minZ) * scale)
                        }

                        let wallStroke = max(2.0, CGFloat(wallThicknessInches / 39.37) * scale)

                        for room in scan.allRooms {
                            for wall in room.walls {
                                let hw = wall.dimensions.x / 2
                                let p1 = wall.transform * SIMD4<Float>(-hw, 0, 0, 1)
                                let p2 = wall.transform * SIMD4<Float>(hw, 0, 0, 1)
                                var path = Path()
                                path.move(to: toPoint(p1.x, p1.z)); path.addLine(to: toPoint(p2.x, p2.z))
                                context.stroke(path, with: .color(.white), lineWidth: wallStroke)
                            }
                            for door in room.doors {
                                let hw = door.dimensions.x / 2
                                let p1 = door.transform * SIMD4<Float>(-hw, 0, 0, 1)
                                let p2 = door.transform * SIMD4<Float>(hw, 0, 0, 1)
                                var path = Path()
                                path.move(to: toPoint(p1.x, p1.z)); path.addLine(to: toPoint(p2.x, p2.z))
                                context.stroke(path, with: .color(.red), lineWidth: max(2.0, wallStroke * 0.8))
                            }
                            for win in room.windows {
                                let hw = win.dimensions.x / 2
                                let p1 = win.transform * SIMD4<Float>(-hw, 0, 0, 1)
                                let p2 = win.transform * SIMD4<Float>(hw, 0, 0, 1)
                                var path = Path()
                                path.move(to: toPoint(p1.x, p1.z)); path.addLine(to: toPoint(p2.x, p2.z))
                                context.stroke(path, with: .color(.green), lineWidth: max(1.5, wallStroke * 0.6))
                            }
                            for obj in room.objects {
                                let hx = obj.dimensions.x / 2; let hz = obj.dimensions.z / 2
                                let corners = [
                                    obj.transform * SIMD4<Float>(-hx, 0, -hz, 1),
                                    obj.transform * SIMD4<Float>( hx, 0, -hz, 1),
                                    obj.transform * SIMD4<Float>( hx, 0,  hz, 1),
                                    obj.transform * SIMD4<Float>(-hx, 0,  hz, 1)
                                ]
                                var path = Path()
                                path.move(to: toPoint(corners[0].x, corners[0].z))
                                for c in corners.dropFirst() { path.addLine(to: toPoint(c.x, c.z)) }
                                path.closeSubpath()
                                context.stroke(path, with: .color(.cyan), lineWidth: 1.5)
                            }
                        }

                        for eq in scan.equipment {
                            let c = eq.worldPosition
                            let hw = eq.dimensions.x / 2; let hd = eq.dimensions.z / 2
                            let p1 = toPoint(c.x - hw, c.z - hd); let p2 = toPoint(c.x + hw, c.z - hd)
                            let p3 = toPoint(c.x + hw, c.z + hd); let p4 = toPoint(c.x - hw, c.z + hd)
                            var box = Path()
                            box.move(to: p1); box.addLine(to: p2); box.addLine(to: p3); box.addLine(to: p4); box.closeSubpath()
                            box.move(to: p1); box.addLine(to: p3); box.move(to: p2); box.addLine(to: p4)
                            context.stroke(box, with: .color(eq.category.previewColor), lineWidth: 2.0)
                            context.draw(Text("\(eq.tagID) \(eq.label)").font(.caption2.bold()).foregroundColor(.yellow), at: toPoint(c.x, c.z - hd - 0.15))
                        }

                        for spot in scan.spotElevations {
                            let pt = toPoint(spot.worldPosition.x, spot.worldPosition.z)
                            var cross = Path()
                            cross.move(to: CGPoint(x: pt.x - 5, y: pt.y)); cross.addLine(to: CGPoint(x: pt.x + 5, y: pt.y))
                            cross.move(to: CGPoint(x: pt.x, y: pt.y - 5)); cross.addLine(to: CGPoint(x: pt.x, y: pt.y + 5))
                            context.stroke(cross, with: .color(.green), lineWidth: 2.0)
                            let elIn = spot.worldPosition.y * 39.3700787
                            context.draw(Text(String(format: "%@ %+.1f\"", spot.tagID, elIn)).font(.caption2.bold()).foregroundColor(.green), at: CGPoint(x: pt.x + 28, y: pt.y - 8))
                        }
                    }
                    .background(Color.black)
                    .cornerRadius(12)
                }
                .padding(.horizontal)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(EquipmentCategory.allCases) { cat in
                            Label(cat.rawValue, systemImage: "square.fill").foregroundColor(cat.previewColor)
                        }
                        Label("Elevation", systemImage: "plus").foregroundColor(.green)
                    }
                    .font(.caption2.bold())
                    .padding(.horizontal)
                }
            } else {
                ZStack {
                    if let url = modelURL {
                        USDZPreviewView(url: url).cornerRadius(12)
                    } else if isLoading3D {
                        VStack(spacing: 10) {
                            ProgressView()
                            Text("Generating 3D USDZ preview...").font(.caption).foregroundColor(.secondary)
                        }
                    } else {
                        VStack(spacing: 8) {
                            Text("Unable to load 3D preview.").font(.subheadline).foregroundColor(.secondary)
                            Button("Retry") { load3DPreview() }.buttonStyle(.borderedProminent)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
                .padding(.horizontal)
            }

            VStack(spacing: 10) {
                Button("Rescan This Area (Add Data Points)") { onRescan() }
                    .buttonStyle(ActionButtonStyle(color: .green))
                    .disabled(controller.isLockedByOther(scan))

                HStack(spacing: 10) {
                    Button("Export DXF") { onExportDXF() }.buttonStyle(ActionButtonStyle(color: .orange))
                    Button("Export USDZ") { onExportUSDZ() }.buttonStyle(ActionButtonStyle(color: .blue))
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .navigationTitle(scan.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if scan.isImported {
                previewMode = .threeD
                load3DPreview()
            }
        }
    }

    private func load3DPreview() {
        isLoading3D = true
        Task {
            let url = await controller.exportSingleScanUSDZ(scan)
            await MainActor.run {
                self.modelURL = url
                self.isLoading3D = false
            }
        }
    }
}

// MARK: - 5. Controller (Session, Projects, Sync, Locks, Employee ID, Spot Elevations, ARMesh OBJ & CSV)
class RoomCaptureController: NSObject, ObservableObject, RoomCaptureViewDelegate, RoomCaptureSessionDelegate {
    @Published var savedScans: [SavedScan] = []
    @Published var currentEquipment: [TaggedEquipment] = []
    @Published var currentSpotElevations: [SpotElevation] = []
    @Published var isSpotElevationMode = false
    @Published var rescanTargetID: UUID? = nil
    @Published var isScanning = false
    @Published var isPaused = false
    @Published var statusMessage = "Point camera at walls to start scanning"
    
    @Published var syncFolderURL: URL? = nil
    @Published var activeLocks: [String: ScanLockInfo] = [:]
    @Published var projects: [ProjectRecord] = []
    @Published var activeProjectID: UUID? = nil
    
    private let syncBookmarkKey = "RoomToCAD_SyncFolderBookmark"
    private let projectsKey = "RoomToCAD_ProjectsList"
    private let activeProjectIDKey = "RoomToCAD_ActiveProjectID"
    private var pendingMeshObjURL: URL? = nil
    private var elevationCounter: Int = 1
    
    var activeProject: ProjectRecord? {
        projects.first(where: { $0.id == activeProjectID })
    }
    
    @Published var employeeID: String = UserDefaults.standard.string(forKey: "RoomToCAD_EmployeeID") ?? "" {
        didSet { UserDefaults.standard.set(employeeID.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "RoomToCAD_EmployeeID") }
    }
    var hasEmployeeID: Bool { !employeeID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    @Published var userName: String = UserDefaults.standard.string(forKey: "RoomToCAD_UserName") ?? UIDevice.current.name {
        didSet { UserDefaults.standard.set(userName, forKey: "RoomToCAD_UserName") }
    }
    
    private let deviceID: String = {
        let key = "RoomToCAD_DeviceID"
        if let existing = UserDefaults.standard.string(forKey: key) { return existing }
        let created = UUID().uuidString
        UserDefaults.standard.set(created, forKey: key)
        return created
    }()
    
    @Published var clientName: String = UserDefaults.standard.string(forKey: "RoomToCAD_ClientName") ?? "" {
        didSet { UserDefaults.standard.set(clientName, forKey: "RoomToCAD_ClientName") }
    }
    @Published var clientSiteLocation: String = UserDefaults.standard.string(forKey: "RoomToCAD_ClientSiteLocation") ?? "" {
        didSet { UserDefaults.standard.set(clientSiteLocation, forKey: "RoomToCAD_ClientSiteLocation") }
    }
    @Published var clientDivision: String = UserDefaults.standard.string(forKey: "RoomToCAD_ClientDivision") ?? "" {
        didSet { UserDefaults.standard.set(clientDivision, forKey: "RoomToCAD_ClientDivision") }
    }
    
    @Published var rooms: [String] = UserDefaults.standard.stringArray(forKey: "RoomToCAD_Rooms") ?? ["Unassigned"] {
        didSet { UserDefaults.standard.set(rooms, forKey: "RoomToCAD_Rooms") }
    }
    @Published var activeRoomName: String = UserDefaults.standard.string(forKey: "RoomToCAD_ActiveRoom") ?? "Unassigned" {
        didSet { UserDefaults.standard.set(activeRoomName, forKey: "RoomToCAD_ActiveRoom") }
    }
    
    @Published private var tagCounters: [EquipmentCategory: Int] = Dictionary(
        uniqueKeysWithValues: EquipmentCategory.allCases.map { ($0, 1) }
    )
    
    let roomCaptureView = RoomCaptureView()
    private var visionModel: VNCoreMLModel?
    private var lastMLCheckTime: TimeInterval = 0
    
    override init() {
        super.init()
        roomCaptureView.delegate = self
        roomCaptureView.captureSession.delegate = self
        setupCoreMLModel()
        loadProjects()
    }
    
    // Required by NSCoding (inherited from RoomCaptureViewDelegate)
    required init?(coder: NSCoder) {
        super.init()
        roomCaptureView.delegate = self
        roomCaptureView.captureSession.delegate = self
        setupCoreMLModel()
        loadProjects()
    }
    
    func encode(with coder: NSCoder) {
        // Not used for runtime capture controller
    }
    
    private func setupCoreMLModel() {
        guard let modelURL = Bundle.main.url(forResource: "IndustrialEquipmentDetector", withExtension: "mlmodelc"),
              let mlModel = try? MLModel(contentsOf: modelURL),
              let vnModel = try? VNCoreMLModel(for: mlModel) else { return }
        self.visionModel = vnModel
    }
    
    func sanitizeFolderName(_ raw: String) -> String {
        raw.trimmingCharacters(in: .whitespacesAndNewlines)
           .replacingOccurrences(of: "/", with: "-")
           .replacingOccurrences(of: ":", with: "-")
    }
    
    func safeBaseName(for scan: SavedScan) -> String {
        scan.name.replacingOccurrences(of: " ", with: "_")
    }
    
    func nextTagPreview(for category: EquipmentCategory) -> String {
        String(format: "%@-%02d", category.tagPrefix, tagCounters[category] ?? 1)
    }
    
    private func consumeNextTagID(for category: EquipmentCategory) -> String {
        let count = tagCounters[category] ?? 1
        tagCounters[category] = count + 1
        return String(format: "%@-%02d", category.tagPrefix, count)
    }
    
    // Multi-Project & Per-Project Save Location Management
    func loadProjects() {
        if let data = UserDefaults.standard.data(forKey: projectsKey),
           let decoded = try? JSONDecoder().decode([ProjectRecord].self, from: data) {
            self.projects = decoded
        }
        if let idStr = UserDefaults.standard.string(forKey: activeProjectIDKey),
           let id = UUID(uuidString: idStr),
           projects.contains(where: { $0.id == id }) {
            selectProject(id: id)
        } else if let first = projects.first {
            selectProject(id: first.id)
        } else {
            loadSavedSyncFolder()
        }
    }
    
    private func persistProjects() {
        if let data = try? JSONEncoder().encode(projects) {
            UserDefaults.standard.set(data, forKey: projectsKey)
        }
        UserDefaults.standard.set(activeProjectID?.uuidString, forKey: activeProjectIDKey)
    }
    
    private func resetWorkspaceForProjectSwitch() {
        savedScans.removeAll()
        activeLocks.removeAll()
        currentEquipment.removeAll()
        currentSpotElevations.removeAll()
        rooms = ["Unassigned"]
        activeRoomName = "Unassigned"
        rescanTargetID = nil
    }
    
    func selectProject(id: UUID) {
        guard let idx = projects.firstIndex(where: { $0.id == id }) else { return }
        resetWorkspaceForProjectSwitch()
        activeProjectID = id
        clientName = projects[idx].client
        clientSiteLocation = projects[idx].location
        clientDivision = projects[idx].division
        
        if let bookmark = projects[idx].bookmarkData {
            var isStale = false
            if let url = try? URL(resolvingBookmarkData: bookmark, options: [], relativeTo: nil, bookmarkDataIsStale: &isStale) {
                if isStale {
                    updateProjectSaveLocation(for: id, to: url)
                } else {
                    syncFolderURL = url
                    syncFromFolder()
                }
            }
        } else {
            syncFolderURL = nil
        }
        persistProjects()
    }
    
    func updateProjectSaveLocation(for projectID: UUID, to folderURL: URL) {
        let accessed = folderURL.startAccessingSecurityScopedResource()
        defer { if accessed { folderURL.stopAccessingSecurityScopedResource() } }
        
        guard let idx = projects.firstIndex(where: { $0.id == projectID }) else { return }
        let projectFolderName = projects[idx].name
        let targetURL = folderURL.appendingPathComponent(projectFolderName, isDirectory: true)
        let fm = FileManager.default
        
        do {
            if !fm.fileExists(atPath: targetURL.path) {
                try fm.createDirectory(at: targetURL, withIntermediateDirectories: true)
            }
            let bookmark = try targetURL.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
            projects[idx].bookmarkData = bookmark
            projects[idx].displayPath = folderURL.lastPathComponent
            persistProjects()
            
            if activeProjectID == projectID {
                DispatchQueue.main.async {
                    self.syncFolderURL = targetURL
                    self.statusMessage = "Save location updated for \(projectFolderName)"
                }
                syncFromFolder()
            }
        } catch {
            DispatchQueue.main.async {
                self.statusMessage = "Failed to set save location: \(error.localizedDescription)"
            }
        }
    }
    
    func formattedProjectFolderName(client: String, location: String, division: String) -> String {
        [sanitizeFolderName(client), sanitizeFolderName(location), sanitizeFolderName(division)]
            .filter { !$0.isEmpty }
            .joined(separator: " - ")
    }
    
    func createProjectFolder(client: String, location: String, division: String, baseFolder: URL? = nil) {
        let folderName = formattedProjectFolderName(client: client, location: location, division: division)
        guard !folderName.isEmpty else {
            statusMessage = "Enter Client Name, Site Location, and Division."
            return
        }
        clientName = client; clientSiteLocation = location; clientDivision = division
        
        let fm = FileManager.default
        let rootURL: URL
        var accessed = false
        if let chosen = baseFolder {
            accessed = chosen.startAccessingSecurityScopedResource()
            rootURL = chosen
        } else if let linkedURL = syncFolderURL {
            accessed = linkedURL.startAccessingSecurityScopedResource()
            rootURL = linkedURL
        } else {
            rootURL = fm.urls(for: .documentDirectory, in: .userDomainMask).first!
        }
        defer { if accessed { rootURL.stopAccessingSecurityScopedResource() } }
        
        let projectURL = rootURL.appendingPathComponent(folderName, isDirectory: true)
        do {
            if !fm.fileExists(atPath: projectURL.path) {
                try fm.createDirectory(at: projectURL, withIntermediateDirectories: true)
            }
            let bookmark = try projectURL.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
            let record = ProjectRecord(
                name: folderName,
                client: client,
                location: location,
                division: division,
                bookmarkData: bookmark,
                displayPath: rootURL.lastPathComponent
            )
            resetWorkspaceForProjectSwitch()
            projects.append(record)
            activeProjectID = record.id
            persistProjects()
            saveSyncFolder(projectURL)
            DispatchQueue.main.async { self.statusMessage = "Created project: \(folderName)" }
        } catch {
            DispatchQueue.main.async { self.statusMessage = "Folder creation failed: \(error.localizedDescription)" }
        }
    }
    
    func registerRoomIfNeeded(_ name: String) {
        let clean = sanitizeFolderName(name)
        guard !clean.isEmpty, !rooms.contains(clean) else { return }
        rooms.append(clean)
    }
    
    func createRoom(named rawName: String) {
        let clean = sanitizeFolderName(rawName)
        guard !clean.isEmpty else { statusMessage = "Enter a Room or Area name."; return }
        registerRoomIfNeeded(clean)
        activeRoomName = clean
        
        if let projectURL = syncFolderURL {
            let accessed = projectURL.startAccessingSecurityScopedResource()
            defer { if accessed { projectURL.stopAccessingSecurityScopedResource() } }
            try? FileManager.default.createDirectory(at: projectURL.appendingPathComponent(clean, isDirectory: true), withIntermediateDirectories: true)
        }
        statusMessage = "Active Room/Area: \(clean)"
    }
    
    func moveScan(_ scan: SavedScan, toRoom targetRoom: String) {
        let cleanTarget = sanitizeFolderName(targetRoom)
        guard !cleanTarget.isEmpty,
              let idx = savedScans.firstIndex(where: { $0.id == scan.id }),
              savedScans[idx].roomName != cleanTarget else { return }
        
        let oldRoom = savedScans[idx].roomName
        registerRoomIfNeeded(cleanTarget)
        savedScans[idx].roomName = cleanTarget
        
        if let projectURL = syncFolderURL {
            let accessed = projectURL.startAccessingSecurityScopedResource()
            defer { if accessed { projectURL.stopAccessingSecurityScopedResource() } }
            let fm = FileManager.default
            let oldDir = projectURL.appendingPathComponent(sanitizeFolderName(oldRoom), isDirectory: true)
            let newDir = projectURL.appendingPathComponent(cleanTarget, isDirectory: true)
            try? fm.createDirectory(at: newDir, withIntermediateDirectories: true)
            
            let base = safeBaseName(for: scan)
            let oldFile = oldDir.appendingPathComponent("\(base).roomcad")
            let newFile = newDir.appendingPathComponent("\(base).roomcad")
            let oldLock = oldDir.appendingPathComponent("\(base).roomcad.lock")
            let newLock = newDir.appendingPathComponent("\(base).roomcad.lock")
            
            if fm.fileExists(atPath: oldFile.path) {
                try? fm.removeItem(at: newFile)
                try? fm.moveItem(at: oldFile, to: newFile)
            } else {
                autoSaveToSyncFolder(savedScans[idx])
            }
            if fm.fileExists(atPath: oldLock.path) {
                try? fm.removeItem(at: newLock)
                try? fm.moveItem(at: oldLock, to: newLock)
            }
        }
        statusMessage = "Moved \(scan.name) to \(cleanTarget)"
    }
    
    // Cloud Folder Sync & Locks
    func loadSavedSyncFolder() {
        guard let data = UserDefaults.standard.data(forKey: syncBookmarkKey) else { return }
        var isStale = false
        guard let url = try? URL(resolvingBookmarkData: data, options: [], relativeTo: nil, bookmarkDataIsStale: &isStale) else { return }
        if isStale { saveSyncFolder(url) } else { syncFolderURL = url; syncFromFolder() }
    }
    
    func saveSyncFolder(_ url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        do {
            let bookmark = try url.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
            UserDefaults.standard.set(bookmark, forKey: syncBookmarkKey)
            DispatchQueue.main.async { self.syncFolderURL = url; self.statusMessage = "Sync folder linked: \(url.lastPathComponent)" }
            syncFromFolder()
        } catch {
            DispatchQueue.main.async { self.statusMessage = "Failed to link folder: \(error.localizedDescription)" }
        }
    }
    
    func syncFromFolder() {
        guard let folderURL = syncFolderURL else { return }
        let accessed = folderURL.startAccessingSecurityScopedResource()
        defer { if accessed { folderURL.stopAccessingSecurityScopedResource() } }
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(at: folderURL, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles]) else { return }
        var importedCount = 0
        for case let fileURL as URL in enumerator where fileURL.pathExtension.lowercased() == "roomcad" {
            let baseName = fileURL.deletingPathExtension().lastPathComponent
            if !savedScans.contains(where: { safeBaseName(for: $0) == baseName }) {
                importShareablePackage(from: fileURL)
                importedCount += 1
            }
        }
        refreshLocks()
        DispatchQueue.main.async {
            self.statusMessage = importedCount > 0 ? "Synced \(importedCount) new scan(s)" : "Up to date with \(folderURL.lastPathComponent)"
        }
    }
    
    func autoSaveToSyncFolder(_ scan: SavedScan) {
        guard let projectURL = syncFolderURL, let tempURL = exportShareablePackage(for: scan) else { return }
        let accessed = projectURL.startAccessingSecurityScopedResource()
        defer { if accessed { projectURL.stopAccessingSecurityScopedResource() } }
        let fm = FileManager.default
        let roomDir = projectURL.appendingPathComponent(sanitizeFolderName(scan.roomName), isDirectory: true)
        try? fm.createDirectory(at: roomDir, withIntermediateDirectories: true)
        let destURL = roomDir.appendingPathComponent(tempURL.lastPathComponent)
        try? fm.removeItem(at: destURL)
        try? fm.copyItem(at: tempURL, to: destURL)
    }
    
    func lockInfo(for scan: SavedScan) -> ScanLockInfo? { activeLocks[safeBaseName(for: scan)] }
    func isLockedByOther(_ scan: SavedScan) -> Bool { guard let l = lockInfo(for: scan) else { return false }; return l.deviceID != deviceID }
    func isLockedByMe(_ scan: SavedScan) -> Bool { guard let l = lockInfo(for: scan) else { return false }; return l.deviceID == deviceID }
    
    func refreshLocks() {
        guard let folderURL = syncFolderURL else { return }
        let accessed = folderURL.startAccessingSecurityScopedResource()
        defer { if accessed { folderURL.stopAccessingSecurityScopedResource() } }
        guard let enumerator = FileManager.default.enumerator(at: folderURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) else { return }
        var found: [String: ScanLockInfo] = [:]
        let decoder = JSONDecoder()
        for case let fileURL as URL in enumerator where fileURL.pathExtension.lowercased() == "lock" {
            if let data = try? Data(contentsOf: fileURL), let info = try? decoder.decode(ScanLockInfo.self, from: data) {
                found[info.scanBaseName] = info
            }
        }
        DispatchQueue.main.async { self.activeLocks = found }
    }
    
    @discardableResult
    func checkOutScan(_ scan: SavedScan) -> Bool {
        guard let projectURL = syncFolderURL else { statusMessage = "Link a cloud sync folder first."; return false }
        refreshLocks()
        if let existing = lockInfo(for: scan), existing.deviceID != deviceID {
            statusMessage = "Blocked: \(scan.name) is checked out by \(existing.lockedBy)."
            return false
        }
        let accessed = projectURL.startAccessingSecurityScopedResource()
        defer { if accessed { projectURL.stopAccessingSecurityScopedResource() } }
        let baseName = safeBaseName(for: scan)
        let displayName = userName.isEmpty ? UIDevice.current.name : userName
        let lockedByLabel = hasEmployeeID ? "\(displayName) (ID: \(employeeID))" : displayName
        let lock = ScanLockInfo(scanBaseName: baseName, lockedBy: lockedByLabel, deviceID: deviceID, timestamp: Date())
        let roomDir = projectURL.appendingPathComponent(sanitizeFolderName(scan.roomName), isDirectory: true)
        try? FileManager.default.createDirectory(at: roomDir, withIntermediateDirectories: true)
        do {
            try JSONEncoder().encode(lock).write(to: roomDir.appendingPathComponent("\(baseName).roomcad.lock"), options: .atomic)
            DispatchQueue.main.async { self.activeLocks[baseName] = lock; self.statusMessage = "Checked out \(scan.name)" }
            return true
        } catch {
            DispatchQueue.main.async { self.statusMessage = "Check-out failed: \(error.localizedDescription)" }
            return false
        }
    }
    
    func checkInScan(_ scan: SavedScan, force: Bool = false) {
        guard let projectURL = syncFolderURL else { return }
        let baseName = safeBaseName(for: scan)
        if !force, let existing = activeLocks[baseName], existing.deviceID != deviceID { return }
        let accessed = projectURL.startAccessingSecurityScopedResource()
        defer { if accessed { projectURL.stopAccessingSecurityScopedResource() } }
        let lockURL = projectURL.appendingPathComponent(sanitizeFolderName(scan.roomName), isDirectory: true).appendingPathComponent("\(baseName).roomcad.lock")
        try? FileManager.default.removeItem(at: lockURL)
        DispatchQueue.main.async { self.activeLocks.removeValue(forKey: baseName); self.statusMessage = "Checked in \(scan.name)" }
    }
    
    // Scanning Controls
    private func enableLiDARMeshReconstruction() {
        guard ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) else { return }
        let arConfig = ARWorldTrackingConfiguration()
        arConfig.sceneReconstruction = .mesh
        arConfig.planeDetection = [.horizontal, .vertical]
        roomCaptureView.captureSession.arSession.run(arConfig, options: [])
    }
    
    func startNewScan() {
        guard ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) else { statusMessage = "LiDAR is required on this device."; return }
        rescanTargetID = nil
        currentEquipment.removeAll()
        currentSpotElevations.removeAll()
        let config = RoomCaptureSession.Configuration()
        roomCaptureView.captureSession.run(configuration: config)
        enableLiDARMeshReconstruction()
        isScanning = true; isPaused = false
        statusMessage = "Scanning Area #\(savedScans.count + 1) in \(activeRoomName)..."
    }
    
    func startRescan(for scan: SavedScan) {
        guard ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) else { statusMessage = "LiDAR is required on this device."; return }
        if syncFolderURL != nil {
            if isLockedByOther(scan), let lock = lockInfo(for: scan) { statusMessage = "\(scan.name) is checked out by \(lock.lockedBy)."; return }
            checkOutScan(scan)
        }
        rescanTargetID = scan.id
        // Preserve previously tagged equipment and spot elevations during rescan
        currentEquipment = scan.equipment
        currentSpotElevations = scan.spotElevations
        let config = RoomCaptureSession.Configuration()
        // Keep the AR session running in the same world coordinate space when possible
        roomCaptureView.captureSession.run(configuration: config)
        enableLiDARMeshReconstruction()
        isScanning = true; isPaused = false
        statusMessage = "Continuing \(scan.name) (Pass \(scan.passCount + 1)) — \(scan.totalWallCount) walls, \(scan.equipment.count) eq loaded..."
    }
    
    func togglePause() {
        if isPaused {
            if let cfg = roomCaptureView.captureSession.arSession.configuration {
                roomCaptureView.captureSession.arSession.run(cfg, options: [])
            }
            isPaused = false; statusMessage = "Scan resumed."
        } else {
            roomCaptureView.captureSession.arSession.pause()
            isPaused = true; statusMessage = "Scan paused."
        }
    }
    
    func finishAndSaveCurrentScan() {
        let pendingName = rescanTargetID == nil ? "Scan_\(savedScans.count + 1)" : (savedScans.first(where: { $0.id == rescanTargetID })?.name ?? "Scan")
        pendingMeshObjURL = exportCurrentARMeshOBJ(baseName: pendingName)
        roomCaptureView.captureSession.stop()
        isScanning = false; isPaused = false
        statusMessage = "Processing and saving scan..."
    }
    
    func captureView(shouldPresent room: CapturedRoom, error: Error?) -> Bool { true }
    
    func captureView(didPresent room: CapturedRoom, error: Error?) {
        if let targetID = rescanTargetID, let idx = savedScans.firstIndex(where: { $0.id == targetID }) {
            // Preserve the original capturedRoom and append the new pass as an extra room
            if savedScans[idx].capturedRoom == nil {
                savedScans[idx].capturedRoom = room
            } else {
                savedScans[idx].extraRooms.append(room)
            }
            // Merge equipment & spot elevations without duplicating previously loaded tags
            let existingEquipIDs = Set(savedScans[idx].equipment.map { $0.id })
            let newEquip = currentEquipment.filter { !existingEquipIDs.contains($0.id) }
            savedScans[idx].equipment.append(contentsOf: newEquip)
            
            let existingSpotIDs = Set(savedScans[idx].spotElevations.map { $0.id })
            let newSpots = currentSpotElevations.filter { !existingSpotIDs.contains($0.id) }
            savedScans[idx].spotElevations.append(contentsOf: newSpots)
            
            if let meshURL = pendingMeshObjURL { savedScans[idx].meshObjURL = meshURL }
            savedScans[idx].timestamp = Date()
            statusMessage = "Updated \(savedScans[idx].name) (\(savedScans[idx].passCount) passes, \(savedScans[idx].totalWallCount) walls)"
            autoSaveToSyncFolder(savedScans[idx])
            checkInScan(savedScans[idx])
        } else {
            let newScan = SavedScan(
                name: "Scan_\(savedScans.count + 1)",
                timestamp: Date(),
                capturedRoom: room,
                equipment: currentEquipment,
                roomName: activeRoomName,
                spotElevations: currentSpotElevations,
                meshObjURL: pendingMeshObjURL
            )
            savedScans.append(newScan)
            statusMessage = "Saved \(newScan.name) in \(activeRoomName)!"
            autoSaveToSyncFolder(newScan)
        }
        rescanTargetID = nil
        currentEquipment.removeAll()
        currentSpotElevations.removeAll()
        pendingMeshObjURL = nil
    }
    
    // Imports, Twindo Debug .ZIP & .roomcad Packaging (Zero External Dependencies via Apple Compression)
    func importTwindoDebugZip(from url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        
        DispatchQueue.main.async {
            self.statusMessage = "Extracting Twindo .zip..."
        }
        
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("TwindoExtract_\(UUID().uuidString.prefix(8))", isDirectory: true)
        
        do {
            try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
            let zipData = try Data(contentsOf: url)
            let extractedFiles = try Self.extractZipEntries(from: zipData, to: tempDir)
            
            var importedCount = 0
            var skippedCount = 0
            let decoder = JSONDecoder()
            
            for fileURL in extractedFiles {
                let ext = fileURL.pathExtension.lowercased()
                let baseName = fileURL.deletingPathExtension().lastPathComponent
                
                if ext == "roomcad" {
                    importShareablePackage(from: fileURL)
                    importedCount += 1
                } else if ext == "json" {
                    // Attempt to decode Apple RoomPlan CapturedRoom JSON
                    if let data = try? Data(contentsOf: fileURL),
                       let room = try? decoder.decode(CapturedRoom.self, from: data) {
                        let newScan = SavedScan(
                            name: baseName,
                            timestamp: Date(),
                            capturedRoom: room,
                            roomName: activeRoomName
                        )
                        DispatchQueue.main.async {
                            self.savedScans.append(newScan)
                            self.autoSaveToSyncFolder(newScan)
                        }
                        importedCount += 1
                    } else {
                        skippedCount += 1
                    }
                } else if ["usdz", "obj", "stl", "ply", "dae", "dxf"].contains(ext) {
                    importExternalScan(from: fileURL)
                    importedCount += 1
                }
            }
            
            try? FileManager.default.removeItem(at: tempDir)
            
            DispatchQueue.main.async {
                if importedCount > 0 {
                    self.statusMessage = "Extracted & imported \(importedCount) item(s) from \(url.lastPathComponent)."
                } else {
                    self.statusMessage = "No supported .usdz, .obj, .roomcad, or CapturedRoom .json found in \(url.lastPathComponent)."
                }
            }
        } catch {
            try? FileManager.default.removeItem(at: tempDir)
            DispatchQueue.main.async {
                self.statusMessage = "ZIP extract failed: \(error.localizedDescription)"
            }
        }
    }
    
    /// Pure-Swift zero-dependency ZIP parser supporting Stored (0) and Deflate (8) entries.
    private static func extractZipEntries(from data: Data, to destinationDir: URL) throws -> [URL] {
        var results: [URL] = []
        let bytes = [UInt8](data)
        let count = bytes.count
        var offset = 0
        
        func readUInt16(_ idx: Int) -> UInt16 {
            guard idx + 1 < count else { return 0 }
            return UInt16(bytes[idx]) | (UInt16(bytes[idx + 1]) << 8)
        }
        func readUInt32(_ idx: Int) -> UInt32 {
            guard idx + 3 < count else { return 0 }
            return UInt32(bytes[idx]) |
                   (UInt32(bytes[idx + 1]) << 8) |
                   (UInt32(bytes[idx + 2]) << 16) |
                   (UInt32(bytes[idx + 3]) << 24)
        }
        
        // Local file header signature: 0x04034b50
        while offset + 30 <= count {
            let sig = readUInt32(offset)
            if sig != 0x04034b50 { break }
            
            let method = readUInt16(offset + 8)
            let compressedSize = Int(readUInt32(offset + 18))
            let uncompressedSize = Int(readUInt32(offset + 22))
            let nameLen = Int(readUInt16(offset + 26))
            let extraLen = Int(readUInt16(offset + 28))
            
            let nameStart = offset + 30
            let nameEnd = nameStart + nameLen
            let dataStart = nameEnd + extraLen
            let dataEnd = dataStart + compressedSize
            guard nameEnd <= count, dataEnd <= count else { break }
            
            let rawName = String(bytes: bytes[nameStart..<nameEnd], encoding: .utf8) ?? ""
            offset = dataEnd
            
            // Skip directories and macOS resource forks
            if rawName.isEmpty || rawName.hasSuffix("/") || rawName.contains("__MACOSX/") {
                continue
            }
            
            let safeName = (rawName as NSString).lastPathComponent
            guard !safeName.isEmpty else { continue }
            
            let payload: Data
            if method == 0 {
                // Stored (uncompressed)
                payload = data.subdata(in: dataStart..<dataEnd)
            } else if method == 8 {
                // Deflate compressed via Apple's native Compression framework
                let compressed = data.subdata(in: dataStart..<dataEnd)
                let dstCapacity = max(uncompressedSize, compressedSize * 4, 65536)
                guard let decoded = inflateDeflate(compressed, expectedSize: dstCapacity) else {
                    continue
                }
                payload = decoded
            } else {
                continue
            }
            
            let outURL = destinationDir.appendingPathComponent(safeName)
            try payload.write(to: outURL, options: .atomic)
            results.append(outURL)
        }
        return results
    }
    
    private static func inflateDeflate(_ compressed: Data, expectedSize: Int) -> Data? {
        var capacity = max(expectedSize, 65536)
        while capacity <= 128 * 1024 * 1024 {
            var dest = Data(count: capacity)
            let decodedCount = dest.withUnsafeMutableBytes { dstBuf in
                compressed.withUnsafeBytes { srcBuf -> Int in
                    guard let dstPtr = dstBuf.bindMemory(to: UInt8.self).baseAddress,
                          let srcPtr = srcBuf.bindMemory(to: UInt8.self).baseAddress else { return 0 }
                    return compression_decode_buffer(
                        dstPtr, capacity,
                        srcPtr, compressed.count,
                        nil,
                        COMPRESSION_ZLIB
                    )
                }
            }
            if decodedCount > 0 && decodedCount < capacity {
                dest.count = decodedCount
                return dest
            }
            capacity *= 2
        }
        return nil
    }
    
    // MARK: Project Backup (.ZIP), Restore & Free Up Space (Zero External Dependencies)
    func exportProjectBackupZIP() -> URL? {
        guard !savedScans.isEmpty else {
            statusMessage = "No scans in the active project to back up."
            return nil
        }
        
        let fm = FileManager.default
        let tempDir = fm.temporaryDirectory.appendingPathComponent("ProjectBackup_\(UUID().uuidString.prefix(8))", isDirectory: true)
        do {
            try fm.createDirectory(at: tempDir, withIntermediateDirectories: true)
            var entries: [(name: String, data: Data)] = []
            
            for scan in savedScans {
                if let pkgURL = exportShareablePackage(for: scan),
                   let pkgData = try? Data(contentsOf: pkgURL) {
                    entries.append((name: "\(safeBaseName(for: scan)).roomcad", data: pkgData))
                }
            }
            
            guard !entries.isEmpty else {
                try? fm.removeItem(at: tempDir)
                statusMessage = "Failed to package project scans."
                return nil
            }
            
            let rawProjName = activeProject?.name ?? (clientName.isEmpty ? "RoomToCAD_Project" : clientName)
            let safeProj = sanitizeFolderName(rawProjName).replacingOccurrences(of: " ", with: "_")
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            let dateStr = formatter.string(from: Date())
            
            let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first!
            let zipURL = docs.appendingPathComponent("\(safeProj)_Backup_\(dateStr).zip")
            try? fm.removeItem(at: zipURL)
            
            let zipData = Self.createZipArchive(entries: entries)
            try zipData.write(to: zipURL, options: .atomic)
            try? fm.removeItem(at: tempDir)
            
            DispatchQueue.main.async {
                self.statusMessage = "Backup ready: \(zipURL.lastPathComponent) (\(entries.count) scan(s))"
            }
            return zipURL
        } catch {
            try? fm.removeItem(at: tempDir)
            DispatchQueue.main.async {
                self.statusMessage = "Backup failed: \(error.localizedDescription)"
            }
            return nil
        }
    }
    
    func restoreProjectBackupZIP(from url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        
        DispatchQueue.main.async {
            self.statusMessage = "Restoring project backup..."
        }
        
        let fm = FileManager.default
        let tempDir = fm.temporaryDirectory.appendingPathComponent("ProjectRestore_\(UUID().uuidString.prefix(8))", isDirectory: true)
        
        do {
            try fm.createDirectory(at: tempDir, withIntermediateDirectories: true)
            let zipData = try Data(contentsOf: url)
            let extracted = try Self.extractZipEntries(from: zipData, to: tempDir)
            let roomcadFiles = extracted.filter { $0.pathExtension.lowercased() == "roomcad" }
            
            guard !roomcadFiles.isEmpty else {
                try? fm.removeItem(at: tempDir)
                DispatchQueue.main.async {
                    self.statusMessage = "No .roomcad scans found inside \(url.lastPathComponent)."
                }
                return
            }
            
            resetWorkspaceForProjectSwitch()
            for fileURL in roomcadFiles {
                importShareablePackage(from: fileURL)
            }
            try? fm.removeItem(at: tempDir)
            
            DispatchQueue.main.async {
                self.statusMessage = "Restored \(roomcadFiles.count) scan(s) from \(url.lastPathComponent)."
            }
        } catch {
            try? fm.removeItem(at: tempDir)
            DispatchQueue.main.async {
                self.statusMessage = "Restore failed: \(error.localizedDescription)"
            }
        }
    }
    
    func clearLocalProjectScans() {
        let fm = FileManager.default
        let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first!
        var deletedCount = 0
        
        for scan in savedScans {
            let base = safeBaseName(for: scan)
            let candidates = [
                docs.appendingPathComponent("\(base).roomcad"),
                scan.importedModelURL,
                scan.meshObjURL
            ].compactMap { $0 }
            for fileURL in candidates where fm.fileExists(atPath: fileURL.path) {
                try? fm.removeItem(at: fileURL)
                deletedCount += 1
            }
        }
        
        // Also clear local sync folder files if it's inside app Documents (never touch external iCloud folders unexpectedly)
        if let folderURL = syncFolderURL, folderURL.path.hasPrefix(docs.path) {
            if let enumerator = fm.enumerator(at: folderURL, includingPropertiesForKeys: nil) {
                for case let f as URL in enumerator where ["roomcad", "lock", "obj"].contains(f.pathExtension.lowercased()) {
                    try? fm.removeItem(at: f)
                }
            }
        }
        
        resetWorkspaceForProjectSwitch()
        DispatchQueue.main.async {
            self.statusMessage = "Cleared local scans (\(deletedCount) file(s) removed). Restore anytime from OneDrive backup."
        }
    }
    
    /// Pure-Swift zero-dependency ZIP writer using Stored (method 0) entries with CRC-32.
    private static func createZipArchive(entries: [(name: String, data: Data)]) -> Data {
        var archive = Data()
        var centralDirectory = Data()
        var localOffset: UInt32 = 0
        
        func appendUInt16(_ target: inout Data, _ v: UInt16) {
            var le = v.littleEndian
            withUnsafeBytes(of: &le) { target.append(contentsOf: $0) }
        }
        func appendUInt32(_ target: inout Data, _ v: UInt32) {
            var le = v.littleEndian
            withUnsafeBytes(of: &le) { target.append(contentsOf: $0) }
        }
        func crc32(_ data: Data) -> UInt32 {
            var crc: UInt32 = 0xFFFFFFFF
            for byte in data {
                crc ^= UInt32(byte)
                for _ in 0..<8 {
                    let mask = (crc & 1) != 0 ? UInt32(0xEDB88320) : 0
                    crc = (crc >> 1) ^ mask
                }
            }
            return ~crc
        }
        
        for entry in entries {
            let nameData = Data(entry.name.utf8)
            let checksum = crc32(entry.data)
            let size = UInt32(entry.data.count)
            
            // Local file header (0x04034b50)
            appendUInt32(&archive, 0x04034b50)
            appendUInt16(&archive, 20)        // version needed
            appendUInt16(&archive, 0)         // flags
            appendUInt16(&archive, 0)         // method: Stored (0)
            appendUInt16(&archive, 0)         // mod time
            appendUInt16(&archive, 0)         // mod date
            appendUInt32(&archive, checksum)
            appendUInt32(&archive, size)      // compressed size
            appendUInt32(&archive, size)      // uncompressed size
            appendUInt16(&archive, UInt16(nameData.count))
            appendUInt16(&archive, 0)         // extra length
            archive.append(nameData)
            archive.append(entry.data)
            
            // Central directory header (0x02014b50)
            appendUInt32(&centralDirectory, 0x02014b50)
            appendUInt16(&centralDirectory, 20) // version made by
            appendUInt16(&centralDirectory, 20) // version needed
            appendUInt16(&centralDirectory, 0)  // flags
            appendUInt16(&centralDirectory, 0)  // method: Stored (0)
            appendUInt16(&centralDirectory, 0)  // mod time
            appendUInt16(&centralDirectory, 0)  // mod date
            appendUInt32(&centralDirectory, checksum)
            appendUInt32(&centralDirectory, size)
            appendUInt32(&centralDirectory, size)
            appendUInt16(&centralDirectory, UInt16(nameData.count))
            appendUInt16(&centralDirectory, 0)  // extra length
            appendUInt16(&centralDirectory, 0)  // comment length
            appendUInt16(&centralDirectory, 0)  // disk number
            appendUInt16(&centralDirectory, 0)  // internal attrs
            appendUInt32(&centralDirectory, 0)  // external attrs
            appendUInt32(&centralDirectory, localOffset)
            centralDirectory.append(nameData)
            
            localOffset = UInt32(archive.count)
        }
        
        let cdOffset = UInt32(archive.count)
        let cdSize = UInt32(centralDirectory.count)
        archive.append(centralDirectory)
        
        // End of central directory record (0x06054b50)
        appendUInt32(&archive, 0x06054b50)
        appendUInt16(&archive, 0)
        appendUInt16(&archive, 0)
        appendUInt16(&archive, UInt16(entries.count))
        appendUInt16(&archive, UInt16(entries.count))
        appendUInt32(&archive, cdSize)
        appendUInt32(&archive, cdOffset)
        appendUInt16(&archive, 0)
        return archive
    }
    
    func importExternalScan(from url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let ext = url.pathExtension.isEmpty ? "usdz" : url.pathExtension
        let baseName = url.deletingPathExtension().lastPathComponent
        let destURL = docs.appendingPathComponent("Imported_\(UUID().uuidString.prefix(6))_\(baseName).\(ext)")
        do {
            try FileManager.default.copyItem(at: url, to: destURL)
            let newScan = SavedScan(name: baseName, timestamp: Date(), importedModelURL: destURL, roomName: activeRoomName)
            DispatchQueue.main.async { self.savedScans.append(newScan); self.statusMessage = "Imported \(baseName).\(ext)"; self.autoSaveToSyncFolder(newScan) }
        } catch {
            DispatchQueue.main.async { self.statusMessage = "Import failed: \(error.localizedDescription)" }
        }
    }
    
    func exportShareablePackage(for scan: SavedScan) -> URL? {
        let encoder = JSONEncoder()
        let codableEquip = scan.equipment.map {
            CodableEquipment(label: $0.label, categoryRaw: $0.category.rawValue, tagID: $0.tagID, posX: $0.worldPosition.x, posY: $0.worldPosition.y, posZ: $0.worldPosition.z, dimX: $0.dimensions.x, dimY: $0.dimensions.y, dimZ: $0.dimensions.z, detectedByML: $0.detectedByML)
        }
        let codableSpots = scan.spotElevations.map {
            CodableSpotElevation(tagID: $0.tagID, posX: $0.worldPosition.x, posY: $0.worldPosition.y, posZ: $0.worldPosition.z, note: $0.note)
        }
        let package = SharedScanPackage(
            name: scan.name,
            timestamp: scan.timestamp,
            roomName: scan.roomName,
            capturedRoomData: scan.capturedRoom.flatMap { try? encoder.encode($0) },
            extraRoomsData: scan.extraRooms.compactMap { try? encoder.encode($0) },
            importedFileExtension: scan.importedModelURL?.pathExtension,
            importedModelData: scan.importedModelURL.flatMap { try? Data(contentsOf: $0) },
            equipment: codableEquip,
            spotElevations: codableSpots
        )
        do {
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let url = docs.appendingPathComponent("\(safeBaseName(for: scan)).roomcad")
            try encoder.encode(package).write(to: url, options: .atomic)
            return url
        } catch {
            statusMessage = "Share export failed: \(error.localizedDescription)"
            return nil
        }
    }

    func importShareablePackage(from url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        do {
            let decoder = JSONDecoder()
            let package = try decoder.decode(SharedScanPackage.self, from: Data(contentsOf: url))
            let mainRoom = package.capturedRoomData.flatMap { try? decoder.decode(CapturedRoom.self, from: $0) }
            let extraRooms = package.extraRoomsData.compactMap { try? decoder.decode(CapturedRoom.self, from: $0) }
            var importedURL: URL? = nil
            if let modelData = package.importedModelData {
                let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                let dest = docs.appendingPathComponent("Shared_\(UUID().uuidString.prefix(6)).\(package.importedFileExtension ?? "usdz")")
                try modelData.write(to: dest, options: .atomic)
                importedURL = dest
            }
            let equip: [TaggedEquipment] = package.equipment.compactMap {
                guard let cat = EquipmentCategory(rawValue: $0.categoryRaw) else { return nil }
                return TaggedEquipment(label: $0.label, category: cat, tagID: $0.tagID, worldPosition: SIMD3($0.posX, $0.posY, $0.posZ), dimensions: SIMD3($0.dimX, $0.dimY, $0.dimZ), detectedByML: $0.detectedByML)
            }
            let spots: [SpotElevation] = (package.spotElevations ?? []).map {
                SpotElevation(tagID: $0.tagID, worldPosition: SIMD3($0.posX, $0.posY, $0.posZ), note: $0.note)
            }
            let room = (package.roomName?.isEmpty == false) ? package.roomName! : "Unassigned"
            let restored = SavedScan(name: package.name, timestamp: package.timestamp, capturedRoom: mainRoom, extraRooms: extraRooms, importedModelURL: importedURL, equipment: equip, roomName: room, spotElevations: spots)
            DispatchQueue.main.async {
                self.registerRoomIfNeeded(room)
                self.savedScans.append(restored)
                self.statusMessage = "Loaded shared scan: \(package.name) (\(room))"
            }
        } catch {
            DispatchQueue.main.async { self.statusMessage = "Could not read .roomcad file: \(error.localizedDescription)" }
        }
    }
    
    // Exports: DXF, USDZ, CSV, Raw ARMesh OBJ
    func exportSingleScanDXF(_ scan: SavedScan, wallThicknessInches: Float) -> URL? {
        writeTextFile(CapturedRoom.generateCombinedDXF(scans: [scan], wallThicknessInches: wallThicknessInches), filename: "\(safeBaseName(for: scan))_IN.dxf")
    }
    
    func exportCombinedDXF(wallThicknessInches: Float, filename: String = "Combined_FloorPlan_IN.dxf") -> URL? {
        guard !savedScans.isEmpty else { return nil }
        return writeTextFile(CapturedRoom.generateCombinedDXF(scans: savedScans, wallThicknessInches: wallThicknessInches), filename: filename)
    }
    
    func exportSingleScan3DDXF(_ scan: SavedScan, wallThicknessInches: Float) -> URL? {
        writeTextFile(CapturedRoom.generateCombined3DDXF(scans: [scan], wallThicknessInches: wallThicknessInches), filename: "\(safeBaseName(for: scan))_3D_IN.dxf")
    }
    
    func exportCombined3DDXF(wallThicknessInches: Float, filename: String = "Combined_Model_3D_IN.dxf") -> URL? {
        guard !savedScans.isEmpty else { return nil }
        return writeTextFile(CapturedRoom.generateCombined3DDXF(scans: savedScans, wallThicknessInches: wallThicknessInches), filename: filename)
    }
    
    func exportSingleScanUSDZ(_ scan: SavedScan) async -> URL? {
        if let importedURL = scan.importedModelURL { return importedURL }
        guard let room = scan.capturedRoom else { return nil }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let url = docs.appendingPathComponent("\(safeBaseName(for: scan))_3D.usdz")
        if scan.allRooms.count > 1, #available(iOS 17.0, *) {
            if let structure = try? await StructureBuilder(options: [.beautifyObjects]).capturedStructure(from: scan.allRooms) {
                try? structure.export(to: url, exportOptions: .parametric)
                return url
            }
        }
        try? room.export(to: url, exportOptions: .parametric)
        return url
    }
    
    func exportCombinedUSDZ(filename: String = "Combined_Model_3D.usdz") async -> URL? {
        let allRooms = savedScans.flatMap { $0.allRooms }
        guard !allRooms.isEmpty else { return nil }
        if allRooms.count == 1, let firstNative = savedScans.first(where: { !$0.isImported }) {
            return await exportSingleScanUSDZ(firstNative)
        }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let url = docs.appendingPathComponent(filename)
        if #available(iOS 17.0, *),
           let structure = try? await StructureBuilder(options: [.beautifyObjects]).capturedStructure(from: allRooms) {
            try? structure.export(to: url, exportOptions: .parametric)
            return url
        }
        if let firstNative = savedScans.first(where: { !$0.isImported }) { return await exportSingleScanUSDZ(firstNative) }
        return nil
    }
    
    func exportSingleScanCSV(_ scan: SavedScan) -> URL? {
        writeTextFile(generateEquipmentCSV(scans: [scan]), filename: "\(safeBaseName(for: scan))_Equipment_Schedule_IN.csv")
    }
    
    func exportCombinedCSV(filename: String = "Combined_Equipment_Schedule_IN.csv") -> URL? {
        guard !savedScans.isEmpty else { return nil }
        return writeTextFile(generateEquipmentCSV(scans: savedScans), filename: filename)
    }
    
    private func generateEquipmentCSV(scans: [SavedScan]) -> String {
        let m2in: Float = 39.3700787
        let esc: (String) -> String = { raw in
            (raw.contains(",") || raw.contains("\"") || raw.contains("\n")) ? "\"\(raw.replacingOccurrences(of: "\"", with: "\"\""))\"" : raw
        }
        var lines = ["Scan Name,Room/Area,Tag ID,Category,Label,DXF Layer,X (in),Y (in),Z (in),Width (in),Height (in),Depth (in),Source"]
        for scan in scans {
            for eq in scan.equipment {
                lines.append([
                    esc(scan.name), esc(scan.roomName), esc(eq.tagID), esc(eq.category.rawValue), esc(eq.label), esc(eq.category.dxfLayer),
                    String(format: "%.2f", eq.worldPosition.x * m2in), String(format: "%.2f", eq.worldPosition.y * m2in), String(format: "%.2f", eq.worldPosition.z * m2in),
                    String(format: "%.2f", eq.dimensions.x * m2in), String(format: "%.2f", eq.dimensions.y * m2in), String(format: "%.2f", eq.dimensions.z * m2in),
                    eq.detectedByML ? "CoreML" : "Manual"
                ].joined(separator: ","))
            }
            for spot in scan.spotElevations {
                lines.append([
                    esc(scan.name), esc(scan.roomName), esc(spot.tagID), "Spot Elevation", esc(spot.note.isEmpty ? "Grade Point" : spot.note), "ELEVATION",
                    String(format: "%.2f", spot.worldPosition.x * m2in), String(format: "%.2f", spot.worldPosition.y * m2in), String(format: "%.2f", spot.worldPosition.z * m2in),
                    "0.00", "0.00", "0.00", "Manual"
                ].joined(separator: ","))
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }
    
    func exportCurrentARMeshOBJ(baseName: String) -> URL? {
        guard let frame = roomCaptureView.captureSession.arSession.currentFrame else { return nil }
        let meshAnchors = frame.anchors.compactMap { $0 as? ARMeshAnchor }
        guard !meshAnchors.isEmpty else { return nil }
        let m2in: Float = 39.3700787
        var obj = "# RoomToCAD Raw LiDAR Surface Mesh (Imperial Inches)\no FloorGroundMesh\n"
        var vertexOffset = 1
        for anchor in meshAnchors {
            let geom = anchor.geometry
            let vertices = geom.vertices; let faces = geom.faces; let transform = anchor.transform
            for i in 0..<vertices.count {
                let ptr = vertices.buffer.contents().advanced(by: vertices.offset + vertices.stride * i)
                let localPos = ptr.assumingMemoryBound(to: SIMD3<Float>.self).pointee
                let worldPos = transform * SIMD4<Float>(localPos.x, localPos.y, localPos.z, 1.0)
                obj += String(format: "v %.4f %.4f %.4f\n", worldPos.x * m2in, worldPos.y * m2in, worldPos.z * m2in)
            }
            let indexSize = faces.bytesPerIndex; let indicesPerFace = faces.indexCountPerPrimitive
            for i in 0..<faces.count {
                let facePtr = faces.buffer.contents().advanced(by: i * indicesPerFace * indexSize)
                var indices: [Int] = []
                for j in 0..<indicesPerFace {
                    let elemPtr = facePtr.advanced(by: j * indexSize)
                    let rawIdx = indexSize == 4 ? Int(elemPtr.assumingMemoryBound(to: UInt32.self).pointee) : Int(elemPtr.assumingMemoryBound(to: UInt16.self).pointee)
                    indices.append(rawIdx + vertexOffset)
                }
                if indices.count == 3 { obj += "f \(indices[0]) \(indices[1]) \(indices[2])\n" }
            }
            vertexOffset += vertices.count
        }
        return writeTextFile(obj, filename: "\(baseName.replacingOccurrences(of: " ", with: "_"))_GradeMesh_IN.obj")
    }
    
    private func writeTextFile(_ content: String, filename: String) -> URL? {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let url = docs.appendingPathComponent(filename)
        try? content.write(to: url, atomically: true, encoding: .utf8)
        return url
    }
    
    // Raycasting & CoreML Detection
    func tagSpotElevationAtScreenPoint(_ point: CGPoint) {
        let arSession = roomCaptureView.captureSession.arSession
        guard let query = arSession.currentFrame?.raycastQuery(from: point, allowing: .estimatedPlane, alignment: .any),
              let hit = arSession.raycast(query).first else {
            statusMessage = "No surface hit — tap directly on the floor or ground."
            return
        }
        let pos = SIMD3<Float>(hit.worldTransform.columns.3.x, hit.worldTransform.columns.3.y, hit.worldTransform.columns.3.z)
        let tagID = String(format: "EL-%02d", elevationCounter)
        elevationCounter += 1
        DispatchQueue.main.async {
            self.currentSpotElevations.append(SpotElevation(tagID: tagID, worldPosition: pos))
            self.statusMessage = String(format: "Logged %@ (Y: %+.2f in)", tagID, pos.y * 39.3700787)
        }
    }
    
    func tagEquipmentAtScreenPoint(_ point: CGPoint, preset: EquipmentPreset) {
        let arSession = roomCaptureView.captureSession.arSession
        guard let query = arSession.currentFrame?.raycastQuery(from: point, allowing: .estimatedPlane, alignment: .any),
              let hit = arSession.raycast(query).first else {
            statusMessage = "No surface hit — tap directly on equipment."
            return
        }
        let pos = SIMD3<Float>(hit.worldTransform.columns.3.x, hit.worldTransform.columns.3.y, hit.worldTransform.columns.3.z)
        let tagID = consumeNextTagID(for: preset.category)
        let item = TaggedEquipment(label: preset.rawValue, category: preset.category, tagID: tagID, worldPosition: pos, dimensions: preset.defaultDimensions, detectedByML: false)
        DispatchQueue.main.async { self.currentEquipment.append(item); self.statusMessage = "Tagged \(preset.rawValue) (\(tagID))" }
    }
    
    func captureSession(_ session: RoomCaptureSession, didUpdate room: CapturedRoom) {
        guard !isPaused, let vnModel = visionModel, let frame = session.arSession.currentFrame else { return }
        guard frame.timestamp - lastMLCheckTime > 1.0 else { return }
        lastMLCheckTime = frame.timestamp
        let request = VNCoreMLRequest(model: vnModel) { [weak self] req, _ in
            guard let self = self, let obsList = req.results as? [VNRecognizedObjectObservation] else { return }
            for obs in obsList where obs.confidence > 0.70 {
                guard let label = obs.labels.first?.identifier else { continue }
                let pt = CGPoint(x: obs.boundingBox.midX * self.roomCaptureView.bounds.width, y: (1.0 - obs.boundingBox.midY) * self.roomCaptureView.bounds.height)
                self.addMLDetectionIfNew(label: label, at: pt, frame: frame, arSession: session.arSession)
            }
        }
        try? VNImageRequestHandler(cvPixelBuffer: frame.capturedImage, orientation: .right).perform([request])
    }
    
    private func addMLDetectionIfNew(label: String, at screenPoint: CGPoint, frame: ARFrame, arSession: ARSession) {
        let query = frame.raycastQuery(from: screenPoint, allowing: .estimatedPlane, alignment: .any)
        guard let hit = arSession.raycast(query).first else { return }
        let pos = SIMD3<Float>(hit.worldTransform.columns.3.x, hit.worldTransform.columns.3.y, hit.worldTransform.columns.3.z)
        guard !currentEquipment.contains(where: { $0.label == label && simd_distance($0.worldPosition, pos) < 0.75 }) else { return }
        let preset = EquipmentPreset.allCases.first { $0.rawValue.lowercased() == label.lowercased() }
        let cat = preset?.category ?? .electrical
        let item = TaggedEquipment(label: label, category: cat, tagID: "ML-\(cat.tagPrefix)\(currentEquipment.count + 1)", worldPosition: pos, dimensions: preset?.defaultDimensions ?? SIMD3(0.6096, 1.5240, 0.6096), detectedByML: true)
        DispatchQueue.main.async { self.currentEquipment.append(item); self.statusMessage = "Auto-detected: \(label)" }
    }
}

// MARK: - 6. DXF Generation (Imperial Inches, Layers, Spot Elevations)
extension CapturedRoom {
    private static let metersToInches: Float = 39.3700787
    
    static func generateCombinedDXF(scans: [SavedScan], wallThicknessInches: Float = 6.0) -> String {
        var dxf = "0\nSECTION\n2\nHEADER\n9\n$INSUNITS\n70\n1\n9\n$MEASUREMENT\n70\n0\n0\nENDSEC\n"
        dxf += "0\nSECTION\n2\nTABLES\n0\nTABLE\n2\nLAYER\n"
        dxf += createDXFLayer(name: "WALLS", colorIndex: 7)
        dxf += createDXFLayer(name: "DOORS", colorIndex: 1)
        dxf += createDXFLayer(name: "WINDOWS", colorIndex: 3)
        dxf += createDXFLayer(name: "OBJECTS", colorIndex: 4)
        dxf += createDXFLayer(name: "ELEVATION", colorIndex: 3)
        for cat in EquipmentCategory.allCases { dxf += createDXFLayer(name: cat.dxfLayer, colorIndex: cat.dxfColorIndex) }
        dxf += createDXFLayer(name: "LABELS", colorIndex: 2)
        dxf += "0\nENDTAB\n0\nENDSEC\n0\nSECTION\n2\nENTITIES\n"
        for scan in scans {
            for room in scan.allRooms { dxf += room.generateGeometryDXF(wallThicknessInches: wallThicknessInches) }
            dxf += generateEquipmentDXF(equipment: scan.equipment, areaPrefix: scan.name)
            dxf += generateSpotElevationsDXF(scan.spotElevations)
        }
        return dxf + "0\nENDSEC\n0\nEOF\n"
    }
    
    func generateGeometryDXF(wallThicknessInches: Float) -> String {
        let m2in = Self.metersToInches; let wt = wallThicknessInches / m2in
        var out = ""
        for wall in walls {
            out += Self.createThickRect(transform: wall.transform, width: wall.dimensions.x, thickness: wt, layer: "WALLS")
            let c = SIMD2<Float>(wall.transform.columns.3.x * m2in, -wall.transform.columns.3.z * m2in)
            out += Self.createDXFText(position: c, text: formatFeetInches(meters: wall.dimensions.x), height: 4.5, layer: "LABELS")
        }
        for door in doors { out += Self.createThickRect(transform: door.transform, width: door.dimensions.x, thickness: wt, layer: "DOORS") }
        for window in windows { out += Self.createThickRect(transform: window.transform, width: window.dimensions.x, thickness: max(0.0508, wt * 0.6), layer: "WINDOWS") }
        for object in objects {
            let c = SIMD2<Float>(object.transform.columns.3.x * m2in, -object.transform.columns.3.z * m2in)
            out += Self.createThickRect(transform: object.transform, width: object.dimensions.x, thickness: object.dimensions.z, layer: "OBJECTS")
            out += Self.createDXFText(position: c, text: formatCategory(object.category), height: 4.0, layer: "LABELS")
        }
        return out
    }
    
    static func generateEquipmentDXF(equipment: [TaggedEquipment], areaPrefix: String?) -> String {
        let m2in = Self.metersToInches; var out = ""
        for item in equipment {
            let layer = item.category.dxfLayer
            let c = SIMD2<Float>(item.worldPosition.x * m2in, -item.worldPosition.z * m2in)
            let hw = (item.dimensions.x * m2in) / 2.0; let hd = (item.dimensions.z * m2in) / 2.0
            let p1 = SIMD2(c.x - hw, c.y - hd); let p2 = SIMD2(c.x + hw, c.y - hd)
            let p3 = SIMD2(c.x + hw, c.y + hd); let p4 = SIMD2(c.x - hw, c.y + hd)
            out += createDXFLine(start: p1, end: p2, layer: layer) + createDXFLine(start: p2, end: p3, layer: layer)
            out += createDXFLine(start: p3, end: p4, layer: layer) + createDXFLine(start: p4, end: p1, layer: layer)
            out += createDXFLine(start: p1, end: p3, layer: layer) + createDXFLine(start: p2, end: p4, layer: layer)
            let prefix = areaPrefix != nil ? "[\(areaPrefix!)] " : ""
            out += createDXFText(position: c, text: "\(prefix)\(item.tagID) \(item.label)\(item.detectedByML ? " (ML)" : "")", height: 4.5, layer: "LABELS")
        }
        return out
    }
    
    static func generateSpotElevationsDXF(_ spots: [SpotElevation]) -> String {
        let m2in = Self.metersToInches; var out = ""
        for spot in spots {
            let pt = SIMD2<Float>(spot.worldPosition.x * m2in, -spot.worldPosition.z * m2in)
            let r: Float = 3.0
            out += createDXFLine(start: SIMD2(pt.x - r, pt.y), end: SIMD2(pt.x + r, pt.y), layer: "ELEVATION")
            out += createDXFLine(start: SIMD2(pt.x, pt.y - r), end: SIMD2(pt.x, pt.y + r), layer: "ELEVATION")
            let totalIn = (spot.worldPosition.y * m2in).rounded()
            let absIn = Int(abs(totalIn))
            out += createDXFText(position: SIMD2(pt.x + 4.0, pt.y + 4.0), text: "\(spot.tagID) EL \(totalIn >= 0 ? "+" : "-")\(absIn / 12)'-\(absIn % 12)\"", height: 4.0, layer: "ELEVATION")
        }
        return out
    }
    
    private func formatFeetInches(meters: Float) -> String {
        let total = Int((meters * Self.metersToInches).rounded())
        return "\(total / 12)'-\(total % 12)\""
    }
    
    private func formatCategory(_ category: CapturedRoom.Object.Category) -> String {
        switch category {
        case .storage: return "Storage"; case .refrigerator: return "Refrigerator"; case .stove: return "Stove"
        case .bed: return "Bed"; case .sink: return "Sink"; case .washerDryer: return "Washer/Dryer"
        case .toilet: return "Toilet"; case .bathtub: return "Bathtub"; case .oven: return "Oven"
        case .dishwasher: return "Dishwasher"; case .table: return "Table"; case .sofa: return "Sofa"
        case .chair: return "Chair"; case .fireplace: return "Fireplace"; case .television: return "TV"
        case .stairs: return "Stairs"; @unknown default: return "Object"
        }
    }
    
    private static func createDXFLayer(name: String, colorIndex: Int) -> String { "0\nLAYER\n2\n\(name)\n70\n0\n62\n\(colorIndex)\n6\nCONTINUOUS\n" }
    private static func createDXFLine(start: SIMD2<Float>, end: SIMD2<Float>, layer: String) -> String { "0\nLINE\n8\n\(layer)\n10\n\(start.x)\n20\n\(start.y)\n30\n0.0\n11\n\(end.x)\n21\n\(end.y)\n31\n0.0\n" }
    private static func createDXFText(position: SIMD2<Float>, text: String, height: Float, layer: String) -> String { "0\nTEXT\n8\n\(layer)\n10\n\(position.x)\n20\n\(position.y)\n30\n0.0\n40\n\(height)\n1\n\(text)\n" }
    
    private static func createThickRect(transform: simd_float4x4, width: Float, thickness: Float, layer: String) -> String {
        let m2in = Self.metersToInches; let hw = width / 2.0; let ht = thickness / 2.0
        let corners = [SIMD4<Float>(-hw, 0, -ht, 1), SIMD4<Float>(hw, 0, -ht, 1), SIMD4<Float>(hw, 0, ht, 1), SIMD4<Float>(-hw, 0, ht, 1)].map { transform * $0 }
        var out = ""
        for i in 0..<4 {
            out += createDXFLine(start: SIMD2(corners[i].x * m2in, -corners[i].z * m2in), end: SIMD2(corners[(i + 1) % 4].x * m2in, -corners[(i + 1) % 4].z * m2in), layer: layer)
        }
        return out
    }
    
    // MARK: 3D DXF Generation (AutoCAD 3DFACE solids, Imperial Inches, +Z Up)
    static func generateCombined3DDXF(scans: [SavedScan], wallThicknessInches: Float = 6.0) -> String {
        var dxf = "0\nSECTION\n2\nHEADER\n9\n$INSUNITS\n70\n1\n9\n$MEASUREMENT\n70\n0\n0\nENDSEC\n"
        dxf += "0\nSECTION\n2\nTABLES\n0\nTABLE\n2\nLAYER\n"
        dxf += createDXFLayer(name: "WALLS", colorIndex: 7)
        dxf += createDXFLayer(name: "DOORS", colorIndex: 1)
        dxf += createDXFLayer(name: "WINDOWS", colorIndex: 3)
        dxf += createDXFLayer(name: "OBJECTS", colorIndex: 4)
        dxf += createDXFLayer(name: "ELEVATION", colorIndex: 3)
        for cat in EquipmentCategory.allCases { dxf += createDXFLayer(name: cat.dxfLayer, colorIndex: cat.dxfColorIndex) }
        dxf += createDXFLayer(name: "LABELS", colorIndex: 2)
        dxf += "0\nENDTAB\n0\nENDSEC\n0\nSECTION\n2\nENTITIES\n"
        for scan in scans {
            for room in scan.allRooms { dxf += room.generateGeometry3DDXF(wallThicknessInches: wallThicknessInches) }
            dxf += generateEquipment3DDXF(equipment: scan.equipment, areaPrefix: scan.name)
            dxf += generateSpotElevations3DDXF(scan.spotElevations)
        }
        return dxf + "0\nENDSEC\n0\nEOF\n"
    }
    
    func generateGeometry3DDXF(wallThicknessInches: Float) -> String {
        let wt = wallThicknessInches / Self.metersToInches
        var out = ""
        for wall in walls {
            out += Self.create3DBox(transform: wall.transform, width: wall.dimensions.x, height: wall.dimensions.y, depth: wt, layer: "WALLS")
        }
        for door in doors {
            out += Self.create3DBox(transform: door.transform, width: door.dimensions.x, height: door.dimensions.y, depth: wt, layer: "DOORS")
        }
        for window in windows {
            out += Self.create3DBox(transform: window.transform, width: window.dimensions.x, height: window.dimensions.y, depth: max(0.0508, wt * 0.6), layer: "WINDOWS")
        }
        for object in objects {
            out += Self.create3DBox(transform: object.transform, width: object.dimensions.x, height: object.dimensions.y, depth: object.dimensions.z, layer: "OBJECTS")
        }
        return out
    }
    
    static func generateEquipment3DDXF(equipment: [TaggedEquipment], areaPrefix: String?) -> String {
        let m2in = Self.metersToInches; var out = ""
        for item in equipment {
            let layer = item.category.dxfLayer
            var transform = matrix_identity_float4x4
            transform.columns.3 = SIMD4<Float>(item.worldPosition.x, item.worldPosition.y + item.dimensions.y / 2.0, item.worldPosition.z, 1.0)
            out += create3DBox(transform: transform, width: item.dimensions.x, height: item.dimensions.y, depth: item.dimensions.z, layer: layer)
            let p = toCAD3D(item.worldPosition, m2in: m2in)
            let prefix = areaPrefix != nil ? "[\(areaPrefix!)] " : ""
            out += createDXFText3D(position: SIMD3(p.x, p.y, p.z + (item.dimensions.y * m2in) + 2.0), text: "\(prefix)\(item.tagID) \(item.label)", height: 4.5, layer: "LABELS")
        }
        return out
    }
    
    static func generateSpotElevations3DDXF(_ spots: [SpotElevation]) -> String {
        let m2in = Self.metersToInches; var out = ""
        for spot in spots {
            let pt = toCAD3D(spot.worldPosition, m2in: m2in)
            let r: Float = 3.0
            out += createDXFLine3D(start: SIMD3(pt.x - r, pt.y, pt.z), end: SIMD3(pt.x + r, pt.y, pt.z), layer: "ELEVATION")
            out += createDXFLine3D(start: SIMD3(pt.x, pt.y - r, pt.z), end: SIMD3(pt.x, pt.y + r, pt.z), layer: "ELEVATION")
            let totalIn = (spot.worldPosition.y * m2in).rounded()
            let absIn = Int(abs(totalIn))
            out += createDXFText3D(position: SIMD3(pt.x + 4.0, pt.y + 4.0, pt.z), text: "\(spot.tagID) EL \(totalIn >= 0 ? "+" : "-")\(absIn / 12)'-\(absIn % 12)\"", height: 4.0, layer: "ELEVATION")
        }
        return out
    }
    
    private static func toCAD3D(_ p: SIMD3<Float>, m2in: Float) -> SIMD3<Float> {
        // Maps ARKit (X right, Y up, Z out/south) -> AutoCAD (X right, Y north = -Z, Z up = Y)
        SIMD3<Float>(p.x * m2in, -p.z * m2in, p.y * m2in)
    }
    
    private static func createDXFLine3D(start: SIMD3<Float>, end: SIMD3<Float>, layer: String) -> String {
        "0\nLINE\n8\n\(layer)\n10\n\(start.x)\n20\n\(start.y)\n30\n\(start.z)\n11\n\(end.x)\n21\n\(end.y)\n31\n\(end.z)\n"
    }
    
    private static func createDXFText3D(position: SIMD3<Float>, text: String, height: Float, layer: String) -> String {
        "0\nTEXT\n8\n\(layer)\n10\n\(position.x)\n20\n\(position.y)\n30\n\(position.z)\n40\n\(height)\n1\n\(text)\n"
    }
    
    private static func create3DFace(_ p1: SIMD3<Float>, _ p2: SIMD3<Float>, _ p3: SIMD3<Float>, _ p4: SIMD3<Float>, layer: String) -> String {
        "0\n3DFACE\n8\n\(layer)\n" +
        "10\n\(p1.x)\n20\n\(p1.y)\n30\n\(p1.z)\n" +
        "11\n\(p2.x)\n21\n\(p2.y)\n31\n\(p2.z)\n" +
        "12\n\(p3.x)\n22\n\(p3.y)\n32\n\(p3.z)\n" +
        "13\n\(p4.x)\n23\n\(p4.y)\n33\n\(p4.z)\n"
    }
    
    private static func create3DBox(transform: simd_float4x4, width: Float, height: Float, depth: Float, layer: String) -> String {
        let m2in = Self.metersToInches
        let hx = width / 2.0; let hy = height / 2.0; let hz = depth / 2.0
        let localCorners = [
            SIMD4<Float>(-hx, -hy, -hz, 1), SIMD4<Float>( hx, -hy, -hz, 1),
            SIMD4<Float>( hx, -hy,  hz, 1), SIMD4<Float>(-hx, -hy,  hz, 1),
            SIMD4<Float>(-hx,  hy, -hz, 1), SIMD4<Float>( hx,  hy, -hz, 1),
            SIMD4<Float>( hx,  hy,  hz, 1), SIMD4<Float>(-hx,  hy,  hz, 1)
        ]
        let c = localCorners.map { w -> SIMD3<Float> in
            let wp = transform * w
            return toCAD3D(SIMD3<Float>(wp.x, wp.y, wp.z), m2in: m2in)
        }
        return create3DFace(c[0], c[1], c[2], c[3], layer: layer) + // Bottom
               create3DFace(c[4], c[7], c[6], c[5], layer: layer) + // Top
               create3DFace(c[0], c[4], c[5], c[1], layer: layer) + // Back
               create3DFace(c[1], c[5], c[6], c[2], layer: layer) + // Right
               create3DFace(c[2], c[6], c[7], c[3], layer: layer) + // Front
               create3DFace(c[3], c[7], c[4], c[0], layer: layer)   // Left
    }
}

// MARK: - 7. Employee ID, Project Folder & Room/Area Sheets
struct EmployeeIDSheet: View {
    @ObservedObject var controller: RoomCaptureController
    @Environment(\.dismiss) private var dismiss
    @State private var draftID = ""
    @State private var draftName = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Employee Identification"), footer: Text("Saved on this device and attached to file check-out locks. Tap the ID badge anytime to switch users.")) {
                    TextField("Employee ID (required)", text: $draftID).textInputAutocapitalization(.characters).autocorrectionDisabled()
                    TextField("Your Name (optional)", text: $draftName)
                }
            }
            .navigationTitle("Employee ID").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        controller.employeeID = draftID.trimmingCharacters(in: .whitespacesAndNewlines)
                        let cleanName = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !cleanName.isEmpty { controller.userName = cleanName }
                        dismiss()
                    }.disabled(draftID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear { draftID = controller.employeeID; draftName = controller.userName }
        }
    }
}

struct ProjectFolderSetupSheet: View {
    @ObservedObject var controller: RoomCaptureController
    @Environment(\.dismiss) private var dismiss
    var onCreated: (() -> Void)? = nil
    @State private var clientName = ""
    @State private var siteLocation = ""
    @State private var division = ""
    @State private var selectedBaseFolder: URL? = nil
    @State private var showLocationPicker = false
    
    private var previewName: String { controller.formattedProjectFolderName(client: clientName, location: siteLocation, division: division) }
    private var isValid: Bool { !clientName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !siteLocation.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !division.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Project Details")) {
                    TextField("Client Name", text: $clientName)
                    TextField("Client Site Location", text: $siteLocation)
                    TextField("Client Division", text: $division)
                }
                Section(header: Text("Project Save Location")) {
                    HStack {
                        Label(
                            selectedBaseFolder?.lastPathComponent ?? "Default (App Documents)",
                            systemImage: "folder.fill"
                        )
                        .foregroundColor(selectedBaseFolder == nil ? .secondary : .blue)
                        .lineLimit(1)
                        Spacer()
                        Button(selectedBaseFolder == nil ? "Choose..." : "Change") {
                            showLocationPicker = true
                        }
                        .font(.caption.bold())
                    }
                }
                Section(header: Text("Folder Name Preview")) {
                    Text(previewName.isEmpty ? "Client Name - Client Site Location - Client Division" : previewName)
                        .font(.subheadline.bold()).foregroundColor(isValid ? .primary : .secondary)
                }
            }
            .navigationTitle("New Project Folder").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create Folder") {
                        controller.createProjectFolder(
                            client: clientName,
                            location: siteLocation,
                            division: division,
                            baseFolder: selectedBaseFolder
                        )
                        dismiss(); onCreated?()
                    }.disabled(!isValid)
                }
            }
            .fileImporter(isPresented: $showLocationPicker, allowedContentTypes: [.folder], allowsMultipleSelection: false) { result in
                if case .success(let urls) = result, let folder = urls.first {
                    selectedBaseFolder = folder
                }
            }
            .onAppear { clientName = controller.clientName; siteLocation = controller.clientSiteLocation; division = controller.clientDivision }
        }
    }
}

struct CreateRoomSheet: View {
    @ObservedObject var controller: RoomCaptureController
    @Environment(\.dismiss) private var dismiss
    @State private var roomName = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("New Room / Area"), footer: Text("Created as a subfolder under \(controller.syncFolderURL?.lastPathComponent ?? "your active project").")) {
                    TextField("e.g. MCC Room 101, Substation A, Grain Mill", text: $roomName)
                }
            }
            .navigationTitle("Create Room / Area").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") { controller.createRoom(named: roomName); dismiss() }
                        .disabled(roomName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

// MARK: - 8. UIKit Bridge & Helpers
struct MeshOverlayView: UIViewRepresentable {
    let arSession: ARSession
    var isVisible: Bool

    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.backgroundColor = .clear
        scnView.isUserInteractionEnabled = false // Allow taps to pass through to RoomCaptureView
        scnView.scene = SCNScene()
        scnView.autoenablesDefaultLighting = true
        scnView.isHidden = !isVisible
        
        context.coordinator.startUpdating(session: arSession, in: scnView)
        return scnView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        uiView.isHidden = !isVisible
        if !isVisible {
            context.coordinator.clearNodes(in: uiView)
        }
    }

    static func dismantleUIView(_ uiView: SCNView, coordinator: Coordinator) {
        coordinator.stopUpdating()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator {
        private var timer: Timer?
        private var meshNodes: [UUID: SCNNode] = [:]

        func startUpdating(session: ARSession, in scnView: SCNView) {
            stopUpdating()
            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self, weak scnView] _ in
                guard let self = self, let scnView = scnView, !scnView.isHidden,
                      let frame = session.currentFrame, let root = scnView.scene?.rootNode else { return }

                if let cameraNode = scnView.pointOfView {
                    cameraNode.simdTransform = frame.camera.transform
                    cameraNode.camera?.projectionTransform = SCNMatrix4(frame.camera.projectionMatrix(for: .portrait, viewportSize: scnView.bounds.size, zNear: 0.01, zFar: 100.0))
                } else {
                    let cam = SCNCamera()
                    cam.zNear = 0.01
                    cam.zFar = 100.0
                    let camNode = SCNNode()
                    camNode.camera = cam
                    camNode.simdTransform = frame.camera.transform
                    root.addChildNode(camNode)
                    scnView.pointOfView = camNode
                }

                let currentAnchors = frame.anchors.compactMap { $0 as? ARMeshAnchor }
                let activeIDs = Set(currentAnchors.map { $0.identifier })

                for anchor in currentAnchors {
                    if let existing = self.meshNodes[anchor.identifier] {
                        existing.simdTransform = anchor.transform
                        existing.geometry = self.buildGeometry(from: anchor.geometry)
                    } else {
                        let node = SCNNode(geometry: self.buildGeometry(from: anchor.geometry))
                        node.simdTransform = anchor.transform
                        root.addChildNode(node)
                        self.meshNodes[anchor.identifier] = node
                    }
                }

                for (id, node) in self.meshNodes where !activeIDs.contains(id) {
                    node.removeFromParentNode()
                    self.meshNodes.removeValue(forKey: id)
                }
            }
        }

        func stopUpdating() {
            timer?.invalidate()
            timer = nil
        }

        func clearNodes(in scnView: SCNView) {
            for (_, node) in meshNodes {
                node.removeFromParentNode()
            }
            meshNodes.removeAll()
        }

        private func buildGeometry(from meshGeometry: ARMeshGeometry) -> SCNGeometry {
            let vertices = meshGeometry.vertices
            let normals = meshGeometry.normals
            let faces = meshGeometry.faces

            let vertexSource = SCNGeometrySource(
                buffer: vertices.buffer,
                vertexFormat: vertices.format,
                semantic: .vertex,
                vertexCount: vertices.count,
                dataOffset: vertices.offset,
                dataStride: vertices.stride
            )

            let normalSource = SCNGeometrySource(
                buffer: normals.buffer,
                vertexFormat: normals.format,
                semantic: .normal,
                vertexCount: normals.count,
                dataOffset: normals.offset,
                dataStride: normals.stride
            )

            let indexData = Data(bytes: faces.buffer.contents(), count: faces.buffer.length)
            let element = SCNGeometryElement(
                data: indexData,
                primitiveType: .triangles,
                primitiveCount: faces.count,
                bytesPerIndex: faces.bytesPerIndex
            )

            let geometry = SCNGeometry(sources: [vertexSource, normalSource], elements: [element])

            // Projected world-space cyan major/minor grid shader conforming to the LiDAR mesh
            let material = SCNMaterial()
            material.lightingModel = .constant
            material.diffuse.contents = UIColor.clear
            material.isDoubleSided = true
            material.writesToDepthBuffer = false
            material.blendMode = .alpha
            
            let surfaceShader = """
            float3 worldPos = (scn_frame.inverseViewTransform * float4(_surface.position, 1.0)).xyz;
            float3 worldNormal = normalize((scn_frame.inverseViewTransform * float4(_surface.normal, 0.0)).xyz);
            float3 n = abs(worldNormal);
            
            // Triplanar UV selection so floors, walls, and slopes all keep crisp grids
            float2 uv = (n.y >= n.x && n.y >= n.z) ? worldPos.xz : ((n.x >= n.z) ? worldPos.zy : worldPos.xy);
            
            // Convert world-space meters to feet (1 m = 3.28084 ft)
            float2 uvFeet = uv * 3.28084;
            
            // Minor grid: 1 in (1/12 ft = 12 subdivisions per major 1 ft square)
            float2 minorCoord = uvFeet * 12.0;
            float2 minorGrid = abs(fract(minorCoord - 0.5) - 0.5) / max(fwidth(minorCoord), 1e-4);
            float minorLine = 1.0 - min(min(minorGrid.x, minorGrid.y), 1.0);
            
            // Major grid: 1 ft
            float2 majorCoord = uvFeet;
            float2 majorGrid = abs(fract(majorCoord - 0.5) - 0.5) / (max(fwidth(majorCoord), 1e-4) * 2.2);
            float majorLine = 1.0 - min(min(majorGrid.x, majorGrid.y), 1.0);
            
            float3 minorColor = float3(0.0, 0.72, 0.84);
            float3 majorColor = float3(0.32, 0.96, 1.0);
            
            float alpha = max(minorLine * 0.45, majorLine * 0.95);
            float3 color = mix(minorColor, majorColor, majorLine);
            
            _surface.diffuse = float4(color, alpha);
            _surface.transparent = float4(alpha, alpha, alpha, 1.0);
            """
            material.shaderModifiers = [.surface: surfaceShader]
            geometry.materials = [material]

            return geometry
        }
    }
}

struct USDZPreviewView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> QLPreviewController {
        let controller = QLPreviewController(); controller.dataSource = context.coordinator; return controller
    }
    func updateUIViewController(_ uiViewController: QLPreviewController, context: Context) {
        context.coordinator.url = url; uiViewController.reloadData()
    }
    func makeCoordinator() -> Coordinator { Coordinator(url: url) }
    class Coordinator: NSObject, QLPreviewControllerDataSource {
        var url: URL; init(url: URL) { self.url = url }
        func numberOfPreviewItems(in controller: QLPreviewController) -> Int { 1 }
        func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem { url as NSURL }
    }
}

struct RoomCaptureViewRepresentable: UIViewRepresentable {
    let roomCaptureView: RoomCaptureView
    var onTap: (CGPoint) -> Void
    func makeUIView(context: Context) -> RoomCaptureView {
        roomCaptureView.addGestureRecognizer(UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:))))
        return roomCaptureView
    }
    func updateUIView(_ uiView: RoomCaptureView, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(onTap: onTap) }
    class Coordinator: NSObject {
        var onTap: (CGPoint) -> Void; init(onTap: @escaping (CGPoint) -> Void) { self.onTap = onTap }
        @objc func handleTap(_ gesture: UITapGestureRecognizer) { onTap(gesture.location(in: gesture.view)) }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    var activityItems: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct ActionButtonStyle: ButtonStyle {
    var color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding()
            .background(color).cornerRadius(12).scaleEffect(configuration.isPressed ? 0.96 : 1.0)
    }
}
