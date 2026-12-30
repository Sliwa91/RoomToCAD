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
                                .foregroundColor(.blue)
                                .lineLimit(1)
                            Spacer()
                            Button("Sync Now") {
                                controller.syncFromFolder()
                            }
                            .buttonStyle(.borderedProminent)
                            .font(.caption.bold())
                        }
                        Button("Change Sync Folder") {
                            showFolderPicker = true
                        }
                        .font(.caption)
                    } else {
                        Button {
                            showFolderPicker = true
                        } label: {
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
                                    
                                    let elText = scan.spotElevations.isEmpty ? "No elevations" : "EL:\(scan.spotElevations.count)"
                                    
                                    Text(scan.isImported
                                         ? "Imported file (\(scan.importedModelURL?.pathExtension.uppercased() ?? "3D"))"
                                         : "Walls: \(scan.totalWallCount) • \(elText)")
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
                        Button("Export Combined Elevations (.CSV)") {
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

                HStack(spacing: 12) {
                    Label("Walls", systemImage: "line.diagonal").foregroundColor(.primary)
                    Label("Doors", systemImage: "line.diagonal").foregroundColor(.red)
                    Label("Windows", systemImage: "line.diagonal").foregroundColor(.green)
                    Label("Objects", systemImage: "square").foregroundColor(.cyan)
                    Label("Elevation", systemImage: "plus").foregroundColor(.green)
                }
                .font(.caption2.bold())
                .padding(.horizontal)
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
    
    let roomCaptureView = RoomCaptureView()
    
    override init() {
        super.init()
        roomCaptureView.delegate = self
        roomCaptureView.captureSession.delegate = self
        loadProjects()
    }
    
    // Required by NSCoding (inherited from RoomCaptureViewDelegate)
    required init?(coder: NSCoder) {
        super.init()
        roomCaptureView.delegate = self
        roomCaptureView.captureSession.delegate = self
        loadProjects()
    }
    
    func encode(with coder: NSCoder) {
        // Not used for runtime capture controller
    }
    
    func sanitizeFolderName(_ raw: String) -> String {
        raw.trimmingCharacters(in: .whitespacesAndNewlines)
           .replacingOccurrences(of: "/", with: "-")
           .replacingOccurrences(of: ":", with: "-")
    }
    
    func safeBaseName(for scan: SavedScan) -> String {
        scan.name.replacingOccurrences(of: " ", with: "_")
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
        guard let enumerator = fm.enumerator(
            at: folderURL,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) else { return }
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
        guard let enumerator = FileManager.default.enumerator(
            at: folderURL,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else { return }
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
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.meshWithClassification) {
            arConfig.sceneReconstruction = .meshWithClassification
        } else {
            arConfig.sceneReconstruction = .mesh
        }
        arConfig.planeDetection = [.horizontal, .vertical]
        arConfig.environmentTexturing = .automatic
        roomCaptureView.captureSession.arSession.run(arConfig, options: [])
    }
    
    func startNewScan() {
        guard ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) else { statusMessage = "LiDAR is required on this device."; return }
        rescanTargetID = nil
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
        // Preserve previously logged spot elevations during rescan
        currentSpotElevations = scan.spotElevations
        let config = RoomCaptureSession.Configuration()
        // Keep the AR session running in the same world coordinate space when possible
        roomCaptureView.captureSession.run(configuration: config)
        enableLiDARMeshReconstruction()
        isScanning = true; isPaused = false
        statusMessage = "Continuing \(scan.name) (Pass \(scan.passCount + 1)) — \(scan.totalWallCount) walls loaded..."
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
            // Merge spot elevations without duplicating previously loaded tags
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
                roomName: activeRoomName,
                spotElevations: currentSpotElevations,
                meshObjURL: pendingMeshObjURL
            )
            savedScans.append(newScan)
            statusMessage = "Saved \(newScan.name) in \(activeRoomName)!"
            autoSaveToSyncFolder(newScan)
        }
        rescanTargetID = nil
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