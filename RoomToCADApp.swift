import SwiftUI
import RoomPlan
import ARKit
import RealityKit
import SceneKit
import QuickLook
import UniformTypeIdentifiers
import Compression

// MARK: - 1. Data Models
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
    var spotElevations: [CodableSpotElevation]? = nil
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

    var body: some View {
        ZStack {
            RoomCaptureViewRepresentable(
                roomCaptureView: controller.roomCaptureView,
                onTap: { location in
                    if controller.isScanning && !controller.isPaused && controller.isSpotElevationMode {
                        controller.tagSpotElevationAtScreenPoint(location)
                    }
                }
            )
            .edgesIgnoringSafeArea(.all)
            
            // Live RealityKit LiDAR scan tracking mesh overlay (.showSceneUnderstanding)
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
                                showMeshOverlay ? "Scan Mesh ON" : "Mesh OFF",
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
                    
                    if controller.isSpotElevationMode {
                        Text("Tap floor/ground to log elevation (EL-\(String(format: "%02d", controller.currentSpotElevations.count + 1))) • Room: \(controller.activeRoomName)")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .padding(6)
                            .background(Color.black.opacity(0.55))
                            .cornerRadius(8)
                    }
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
                            
                            Button(controller.rescanTargetID != nil ? "Save Rescan" : "Finish & Save (\(controller.currentSpotElevations.count) el)") {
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