import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            FeatureView()
                .tabItem { Label("Feature", systemImage: "sparkles") }
                .tag(0)
            AccountView()
                .tabItem { Label("Account", systemImage: "person.crop.circle.fill") }
                .tag(1)
        }
        .tint(ATHTheme.green)
        .preferredColorScheme(.dark)
    }
}

private struct FeatureView: View {
    @EnvironmentObject private var maintenanceSync: MaintenanceSyncService

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    HStack(spacing: 12) {
                        Image("ATHExternalLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 54, height: 54)
                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 15).stroke(ATHTheme.green.opacity(0.65), lineWidth: 1))
                        VStack(alignment: .leading, spacing: 3) {
                            Text("ATH ELITE")
                                .font(.system(size: 23, weight: .black, design: .rounded))
                                .tracking(1.5)
                                .foregroundStyle(ATHTheme.lightGreen)
                            Text("ELITE EDITION")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .tracking(2.1)
                                .foregroundStyle(ATHTheme.muted)
                        }
                        Spacer()
                        HStack(spacing: 6) {
                            Circle().fill(maintenanceSync.lastError == nil ? ATHTheme.green : .orange).frame(width: 7, height: 7)
                            Text(maintenanceSync.isConfigured ? (maintenanceSync.lastError == nil ? "LIVE" : "OFFLINE") : "LOCAL")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(ATHTheme.lightGreen)
                        }
                        .padding(.horizontal, 10).padding(.vertical, 7)
                        .background(ATHTheme.card, in: Capsule())
                    }
                    MaintenanceStatusView()
                    HStack(spacing: 10) {
                        metricCard(value: "2", label: "GAME PROFILES")
                        metricCard(value: "5013", label: "CONFIG FORMAT")
                        metricCard(value: "SAFE", label: "RESTORE")
                    }
                    HStack {
                        Text("SELECT GAME")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .tracking(1.8)
                            .foregroundStyle(ATHTheme.muted)
                        Rectangle().fill(ATHTheme.green.opacity(0.25)).frame(height: 1)
                    }
                    gameCard(title: "Free Fire", subtitle: "Global Edition", detail: "Manage your ATH ELITE configuration files", icon: "scope", accent: ATHTheme.green, game: .freeFire)
                    gameCard(title: "Free Fire Max", subtitle: "Max Edition", detail: "Manage your ATH ELITE configuration files", icon: "flame.fill", accent: ATHTheme.lightGreen, game: .freeFireMax)
                    Text("Select a .5013 package, Apply writes into the game container (needs access backend). Restore rolls the last receipt back. Website sync stages packages live while the app is open.")
                        .font(.system(size: 11))
                        .foregroundStyle(ATHTheme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2)
                }
                .padding(18)
            }
            .background(ATHTheme.midnight.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func metricCard(value: String, label: String) -> some View {
        VStack(spacing: 5) {
            Text(value).font(.system(size: 17, weight: .black, design: .rounded)).foregroundStyle(ATHTheme.lightGreen)
            Text(label).font(.system(size: 8, weight: .bold, design: .monospaced)).tracking(0.8).foregroundStyle(ATHTheme.muted)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 13)
        .background(ATHTheme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(ATHTheme.green.opacity(0.2), lineWidth: 1))
    }

    private func gameCard(title: String, subtitle: String, detail: String, icon: String, accent: Color, game: ATHGameProfile) -> some View {
        NavigationLink(destination: GameConfigurationView(game: game)) {
            VStack(alignment: .leading, spacing: 15) {
                HStack(spacing: 12) {
                    Image(systemName: icon).font(.system(size: 23, weight: .bold)).foregroundStyle(.white)
                        .frame(width: 52, height: 52)
                        .background(LinearGradient(colors: [accent, accent.opacity(0.45)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 15))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(subtitle.uppercased()).font(.system(size: 9, weight: .bold, design: .monospaced)).tracking(1.2).foregroundStyle(accent)
                        Text(title).font(.system(size: 22, weight: .black, design: .rounded)).foregroundStyle(.white)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(accent)
                }
                Text(detail).font(.system(size: 12)).foregroundStyle(ATHTheme.muted)
                HStack {
                    HStack(spacing: 6) {
                        Circle().fill(ATHTheme.green).frame(width: 7, height: 7)
                        Text("CONFIGURATION READY").font(.system(size: 9, weight: .bold, design: .monospaced)).tracking(0.8).foregroundStyle(ATHTheme.lightGreen)
                    }
                    Spacer()
                    Text("OPEN PROFILE  →").font(.system(size: 10, weight: .black, design: .monospaced)).foregroundStyle(accent)
                }
            }
            .padding(17)
            .background(LinearGradient(colors: [ATHTheme.card, ATHTheme.midnight], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 21, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 21).stroke(accent.opacity(0.48), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

private enum ATHGameProfile: String, Identifiable {
    case freeFire = "Free Fire"
    case freeFireMax = "Free Fire Max"
    var id: String { rawValue }
    var folderName: String { self == .freeFire ? "FreeFire" : "FreeFireMax" }
    var icon: String { self == .freeFire ? "scope" : "flame.fill" }
    /// Bundle IDs accepted by the real container apply path for this deck.
    var expectedBundleIDs: Set<String> {
        switch self {
        case .freeFire: return ["com.dts.freefireth"]
        case .freeFireMax: return ["com.dts.freefiremax"]
        }
    }
}

private struct ATHConfigurationFile: Identifiable, Hashable {
    let url: URL
    var id: String { url.lastPathComponent }
    var name: String { url.deletingPathExtension().lastPathComponent }
    var size: String {
        let bytes = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        return ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file)
    }
}

private struct GameConfigurationView: View {
    let game: ATHGameProfile
    @EnvironmentObject private var maintenanceSync: MaintenanceSyncService
    @State private var files: [ATHConfigurationFile] = []
    @State private var selectedFile: String?
    @State private var activeFile: String?
    @State private var statusMessage: String?
    @State private var showingImporter = false
    @State private var isWorking = false

    private let fileManager = FileManager.default
    private let packageType = UTType(filenameExtension: "5013") ?? .data

    var body: some View {
        ZStack {
            ATHTheme.midnight.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 17) {
                    HStack(spacing: 12) {
                        Image(systemName: game.icon).font(.system(size: 20, weight: .bold)).foregroundStyle(ATHTheme.lightGreen)
                            .frame(width: 46, height: 46).background(ATHTheme.card, in: RoundedRectangle(cornerRadius: 14))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(game.rawValue).font(.system(size: 22, weight: .black, design: .rounded)).foregroundStyle(.white)
                            Text("ATH ELITE · CONFIGURATION DECK").font(.system(size: 9, weight: .bold, design: .monospaced)).tracking(0.8).foregroundStyle(ATHTheme.muted)
                        }
                        Spacer()
                        Button { refreshAll() } label: {
                            Image(systemName: "arrow.clockwise").font(.system(size: 16, weight: .bold)).foregroundStyle(ATHTheme.lightGreen).padding(12).background(ATHTheme.card, in: Circle())
                        }
                        .disabled(isWorking || maintenanceSync.isSyncing)
                    }
                    HStack(spacing: 10) {
                        statusMetric(title: "FILES", value: "\(files.count)")
                        statusMetric(title: "ACTIVE", value: activeFile == nil ? "NONE" : "1")
                        statusMetric(title: "RESTORE", value: "READY")
                    }
                    HStack {
                        Text("LIVE CONFIGURATIONS · .5013").font(.system(size: 10, weight: .bold, design: .monospaced)).tracking(1).foregroundStyle(ATHTheme.muted)
                        Spacer()
                        if maintenanceSync.isSyncing { ProgressView().tint(ATHTheme.green).scaleEffect(0.8) }
                    }
                    if files.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "shippingbox").font(.system(size: 30)).foregroundStyle(ATHTheme.muted)
                            Text("No configuration files yet").font(.system(size: 15, weight: .bold)).foregroundStyle(.white)
                            Text("Import a .5013 file, or refresh after publishing a package to your connected ATH ELITE website.")
                                .font(.system(size: 12)).multilineTextAlignment(.center).foregroundStyle(ATHTheme.muted)
                        }
                        .frame(maxWidth: .infinity).padding(25).background(ATHTheme.card, in: RoundedRectangle(cornerRadius: 18))
                    } else {
                        ForEach(files) { file in configurationRow(file) }
                    }
                    Button { showingImporter = true } label: {
                        Label("IMPORT .5013 FILE", systemImage: "plus.square.on.square")
                            .font(.system(size: 12, weight: .black, design: .monospaced)).tracking(0.7)
                            .frame(maxWidth: .infinity).padding(15)
                            .background(ATHTheme.green.opacity(0.18), in: RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(ATHTheme.green.opacity(0.45), lineWidth: 1))
                    }.foregroundStyle(ATHTheme.lightGreen)
                    HStack(spacing: 10) {
                        Button { applySelected() } label: {
                            Label("APPLY", systemImage: "checkmark.circle.fill").frame(maxWidth: .infinity).padding(14)
                        }
                        .background(ATHTheme.green, in: RoundedRectangle(cornerRadius: 13)).foregroundStyle(ATHTheme.midnight)
                        .disabled(selectedFile == nil || isWorking)
                        Button { restoreLast() } label: {
                            Label("RESTORE", systemImage: "arrow.uturn.backward").frame(maxWidth: .infinity).padding(14)
                        }
                        .background(ATHTheme.card, in: RoundedRectangle(cornerRadius: 13)).foregroundStyle(ATHTheme.lightGreen)
                        .disabled(isWorking)
                    }
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    if let statusMessage {
                        Text(statusMessage).font(.system(size: 11)).foregroundStyle(ATHTheme.lightGreen).fixedSize(horizontal: false, vertical: true)
                            .padding(12).frame(maxWidth: .infinity, alignment: .leading).background(ATHTheme.card, in: RoundedRectangle(cornerRadius: 12))
                    }
                    Text("Apply decrypts the .5013 package and uses DevicePatchService to replace the target files inside the Free Fire / Free Fire Max container. Restore uses the last transaction receipt. Website-staged packages appear after sync.")
                        .font(.system(size: 10)).foregroundStyle(ATHTheme.muted).fixedSize(horizontal: false, vertical: true)
                }
                .padding(17)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(game.rawValue)
        .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Refresh") { refreshAll() }.foregroundStyle(ATHTheme.lightGreen) } }
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [packageType], allowsMultipleSelection: true, onCompletion: importFiles)
        .onAppear(perform: loadFiles)
        .task { await maintenanceSync.syncNow(); loadFiles() }
    }

    private func statusMetric(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.system(size: 15, weight: .black, design: .rounded)).foregroundStyle(ATHTheme.lightGreen)
            Text(title).font(.system(size: 8, weight: .bold, design: .monospaced)).foregroundStyle(ATHTheme.muted)
        }.frame(maxWidth: .infinity).padding(12).background(ATHTheme.card, in: RoundedRectangle(cornerRadius: 13))
    }

    private func configurationRow(_ file: ATHConfigurationFile) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.zipper").font(.system(size: 20)).foregroundStyle(ATHTheme.lightGreen).frame(width: 42, height: 42).background(ATHTheme.green.opacity(0.13), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 4) {
                Text(file.name).font(.system(size: 13, weight: .bold)).foregroundStyle(.white).lineLimit(1)
                Text(".5013 · \(file.size)\(activeFile == file.id ? " · ACTIVE IN WORKSPACE" : "")")
                    .font(.system(size: 9, weight: .medium, design: .monospaced)).foregroundStyle(activeFile == file.id ? ATHTheme.lightGreen : ATHTheme.muted).lineLimit(1)
            }
            Spacer(minLength: 4)
            Toggle("Select \(file.name)", isOn: Binding(get: { selectedFile == file.id }, set: { selectedFile = $0 ? file.id : nil }))
                .labelsHidden().tint(ATHTheme.green)
        }
        .padding(12).background(ATHTheme.card, in: RoundedRectangle(cornerRadius: 15))
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(selectedFile == file.id ? ATHTheme.green.opacity(0.65) : ATHTheme.green.opacity(0.16), lineWidth: 1))
        .contentShape(Rectangle()).onTapGesture { selectedFile = selectedFile == file.id ? nil : file.id }
    }

    private func workspace() throws -> URL {
        let base = try fileManager.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            .appendingPathComponent("ATHConfigurations", isDirectory: true)
        try fileManager.createDirectory(at: base, withIntermediateDirectories: true)
        return base
    }

    private func sourceDirectory() throws -> URL {
        let url = try workspace().appendingPathComponent("Packages", isDirectory: true)
        try fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private func loadFiles() {
        do {
            let local = try fileManager.contentsOfDirectory(at: sourceDirectory(), includingPropertiesForKeys: [.fileSizeKey])
            let remoteRoot = try fileManager.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true).appendingPathComponent("ATHMaintenance", isDirectory: true)
            let gameRemote = remoteRoot.appendingPathComponent(game.folderName, isDirectory: true)
            let remote = (try? fileManager.contentsOfDirectory(at: remoteRoot, includingPropertiesForKeys: [.fileSizeKey])) ?? []
            let gameRemoteFiles = (try? fileManager.contentsOfDirectory(at: gameRemote, includingPropertiesForKeys: [.fileSizeKey])) ?? []
            var unique: [String: URL] = [:]
            for url in local + remote + gameRemoteFiles where url.pathExtension.lowercased() == "5013" { unique[url.lastPathComponent] = url }
            files = unique.values.map { ATHConfigurationFile(url: $0) }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            let active = try workspace().appendingPathComponent(game.folderName, isDirectory: true)
            activeFile = (try? fileManager.contentsOfDirectory(at: active, includingPropertiesForKeys: nil).first)?.lastPathComponent
        } catch { statusMessage = error.localizedDescription }
    }

    private func importFiles(_ result: Result<[URL], Error>) {
        do {
            let urls = try result.get()
            let destination = try sourceDirectory()
            for url in urls {
                guard url.pathExtension.lowercased() == "5013" else { continue }
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                let target = destination.appendingPathComponent(url.lastPathComponent)
                if fileManager.fileExists(atPath: target.path) { try fileManager.removeItem(at: target) }
                try fileManager.copyItem(at: url, to: target)
            }
            statusMessage = "Configuration file(s) imported into ATH ELITE workspace."
            loadFiles()
        } catch { statusMessage = "Import failed: \(error.localizedDescription)" }
    }

    private func refreshAll() {
        Task { await maintenanceSync.syncNow(); loadFiles(); statusMessage = maintenanceSync.lastError.map { "Website sync: \($0)" } ?? "Website sync complete. New staged .5013 files are listed here." }
    }

    private func applySelected() {
        guard let selectedFile, let file = files.first(where: { $0.id == selectedFile }) else { return }
        isWorking = true
        defer { isWorking = false }
        do {
            let data = try Data(contentsOf: file.url)
            let decoded = try PatchPackageCodec.decode(data, password: nil)
            let project = decoded.project
            let targets = Set(project.allBundleIdentifiers)
            guard !targets.isEmpty, targets.isSubset(of: game.expectedBundleIDs) else {
                statusMessage = "Package targets \(targets.sorted().joined(separator: ", ")) — not valid for \(game.rawValue)."
                return
            }
            guard SandboxAccess.hasDirectFileAccessBackend else {
                statusMessage = "No container access backend (kernel / bad_query / worse_query). Cannot write into the game sandbox."
                return
            }
            let receipt = try DevicePatchService.apply(project: project) { progress in
                // UI is main-thread; keep status lightweight
            }
            // Keep a workspace marker of the active package for the deck UI
            let root = try workspace()
            let destination = root.appendingPathComponent(game.folderName, isDirectory: true)
            let backups = root.appendingPathComponent("Backups/\(game.folderName)", isDirectory: true)
            try fileManager.createDirectory(at: destination, withIntermediateDirectories: true)
            try fileManager.createDirectory(at: backups, withIntermediateDirectories: true)
            for existing in try fileManager.contentsOfDirectory(at: destination, includingPropertiesForKeys: nil) {
                let backup = backups.appendingPathComponent("\(Int(Date().timeIntervalSince1970))-\(existing.lastPathComponent)")
                try? fileManager.copyItem(at: existing, to: backup)
                try? fileManager.removeItem(at: existing)
            }
            let target = destination.appendingPathComponent(file.url.lastPathComponent)
            try fileManager.copyItem(at: file.url, to: target)
            // Persist last applied project id for restore
            UserDefaults.standard.set(project.id.uuidString, forKey: "ATHGameActiveProject.\(game.folderName)")
            UserDefaults.standard.set(file.url.lastPathComponent, forKey: "ATHGameActivePackage.\(game.folderName)")
            activeFile = target.lastPathComponent
            statusMessage = "Applied \(file.name) into \(game.rawValue) container. Receipt \(receipt.id.uuidString.prefix(8))… saved for restore."
        } catch {
            statusMessage = "Apply failed: \(error.localizedDescription)"
        }
    }

    private func restoreLast() {
        isWorking = true
        defer { isWorking = false }
        do {
            guard SandboxAccess.hasDirectFileAccessBackend else {
                statusMessage = "No container access backend. Cannot restore game files."
                return
            }
            let key = "ATHGameActiveProject.\(game.folderName)"
            guard let idString = UserDefaults.standard.string(forKey: key),
                  let projectID = UUID(uuidString: idString),
                  let receipt = DevicePatchService.latestReceipt(projectID: projectID) else {
                // Fall back to workspace-only restore of the staged marker
                let root = try workspace()
                let destination = root.appendingPathComponent(game.folderName, isDirectory: true)
                let backups = root.appendingPathComponent("Backups/\(game.folderName)", isDirectory: true)
                try fileManager.createDirectory(at: destination, withIntermediateDirectories: true)
                let saved = (try? fileManager.contentsOfDirectory(at: backups, includingPropertiesForKeys: [.contentModificationDateKey]).sorted {
                    let a = (try? $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                    let b = (try? $1.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                    return a > b
                }) ?? []
                guard let backup = saved.first else {
                    for item in try fileManager.contentsOfDirectory(at: destination, includingPropertiesForKeys: nil) { try fileManager.removeItem(at: item) }
                    activeFile = nil
                    statusMessage = "No patch receipt and no workspace backup. Cleared active marker only."
                    return
                }
                for item in try fileManager.contentsOfDirectory(at: destination, includingPropertiesForKeys: nil) { try fileManager.removeItem(at: item) }
                let originalName = backup.lastPathComponent.components(separatedBy: "-").dropFirst().joined(separator: "-")
                try fileManager.copyItem(at: backup, to: destination.appendingPathComponent(originalName))
                activeFile = originalName
                statusMessage = "Workspace marker restored (no device receipt available)."
                return
            }
            try DevicePatchService.restore(receipt: receipt, allowChangedTargets: false)
            activeFile = nil
            UserDefaults.standard.removeObject(forKey: key)
            UserDefaults.standard.removeObject(forKey: "ATHGameActivePackage.\(game.folderName)")
            // Clear active workspace marker
            let root = try workspace()
            let destination = root.appendingPathComponent(game.folderName, isDirectory: true)
            if fileManager.fileExists(atPath: destination.path) {
                for item in try fileManager.contentsOfDirectory(at: destination, includingPropertiesForKeys: nil) {
                    try? fileManager.removeItem(at: item)
                }
            }
            statusMessage = "Restored \(game.rawValue) container from last receipt."
        } catch {
            statusMessage = "Restore failed: \(error.localizedDescription)"
        }
    }

}

struct AccountView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationView {
            List {
                Section {
                    Label("ATH ELITE", systemImage: "person.crop.circle.fill").font(.headline)
                    accountRow("Status", value: licenseManager.licenseStatus)
                    if let expiry = licenseManager.expirationDate {
                        accountRow("Valid until", value: expiry.formatted(date: .abbreviated, time: .shortened))
                        accountRow("Time remaining", value: remainingValidity(until: expiry, now: Date()))
                    }
                } header: { Text("Account") }
                Section {
                    if let key = licenseManager.activeLicenseKey {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("License key").font(.subheadline).foregroundStyle(.secondary)
                            Text(key).font(.system(.body, design: .monospaced)).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                        }.padding(.vertical, 2)
                    }
                    accountRow("Injection", value: licenseManager.injectionAllowed ? "Allowed" : "Disabled")
                } header: { Text("License") }
                Section {
                    HStack {
                        Text("Support status")
                        Spacer()
                        Text(appState.isSupported ? "Verified" : "Unsupported").foregroundStyle(appState.isSupported ? ATHTheme.green : .red)
                    }
                    accountRow("Device", value: AppInfo.displayMachineName)
                    accountRow("iOS", value: "\(AppInfo.osVersion) (\(AppInfo.osBuild))")
                    accountRow("Backend", value: SandboxAccess.backend.displayName)
                    if let reason = appState.unsupportedMessage {
                        Text(reason).font(.footnote).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                } header: { Text("Verified Device") }
                Section {
                    Button(role: .destructive) { licenseManager.deactivate() } label: {
                        Text("Remove activation").foregroundStyle(ATHTheme.green)
                    }
                }
            }
            .navigationTitle("Account").tint(ATHTheme.green)
            .background(ATHTheme.midnight.ignoresSafeArea()).foregroundStyle(ATHTheme.lightGreen)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func accountRow(_ title: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
            Spacer(minLength: 12)
            Text(value).multilineTextAlignment(.trailing).foregroundColor(.secondary)
        }
    }

    private func remainingValidity(until expiry: Date, now: Date) -> String {
        let seconds = expiry.timeIntervalSince(now)
        guard seconds > 0 else { return "Expired" }
        let totalMinutes = Int(seconds / 60)
        let days = totalMinutes / (24 * 60)
        let hours = (totalMinutes % (24 * 60)) / 60
        let minutes = totalMinutes % 60
        if days > 0 { return "\(days) day\(days == 1 ? "" : "s") \(hours) hour\(hours == 1 ? "" : "s") remaining" }
        if hours > 0 { return "\(hours) hour\(hours == 1 ? "" : "s") \(minutes) minute\(minutes == 1 ? "" : "s") remaining" }
        return "\(max(minutes, 1)) minute\(minutes == 1 ? "" : "s") remaining"
    }
}
