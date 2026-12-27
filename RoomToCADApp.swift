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