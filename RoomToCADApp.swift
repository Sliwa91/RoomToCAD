import SwiftUI
import RoomPlan
import ARKit
import RealityKit
import SceneKit
import Vision
import CoreML
import QuickLook
import UniformTypeIdentifiers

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
        case .groundTestWell:  return SIMD3<Float>(0.254