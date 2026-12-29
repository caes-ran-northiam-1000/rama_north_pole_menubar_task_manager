import SwiftUI
import UniformTypeIdentifiers
import AppKit

struct SettingsView: View {
    @AppStorage("selectedTheme") private var selectedThemeRaw: String = AppTheme.system.rawValue
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @AppStorage("panelEdge") private var panelEdge: String = "right"
    @AppStorage("panelWidth") private var panelWidth: Double = 420
    @AppStorage("hoverToOpen") private var hoverToOpen: Bool = true
    @AppStorage("hotkeyEnabled") private var hotkeyEnabled: Bool = true

    @EnvironmentObject var store: TaskStore
    @State private var showingFilePicker = false
    @State private var showingFileExporter = false
    @State private var exportError: String?
    @State private var importError: String?
    @State private var showingExportPreview = false
    @State private var showingImportPreview = false
    @State private var importPreviewData: ImportPreviewData?
    @State private var exportDataToSave: Data?

    private var selectedTheme: AppTheme {
        AppTheme(rawValue: selectedThemeRaw) ?? .system
    }

    private var theme: ThemeColors {
        ThemeColors.theme(for: AppTheme(rawValue: selectedThemeRaw)?.colorScheme ?? colorScheme)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [theme.canvasGradientStart, theme.canvasGradientEnd],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 14) {
                    header
                    themeSection
                    FontSettingsSection(theme: theme)
                    panelSection
                    aboutSection
                }
                .padding(16)
            }
        }
        .frame(minWidth: 340, maxWidth: .infinity, minHeight: 460, maxHeight: .infinity)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Settings")
                .appFont(24, .bold)
                .foregroundStyle(theme.primaryText)
            Text("Customize your experience")
                .appFont(12)
                .foregroundStyle(theme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var themeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Appearance")
                .appFont(15, .semibold)
                .foregroundStyle(theme.primaryText)

            VStack(spacing: 8) {
                ForEach(AppTheme.allCases) { themeOption in
                    ThemeOptionCard(
                        themeOption: themeOption,
                        isSelected: selectedTheme == themeOption,
                        themeColors: theme
                    ) {
                        selectedThemeRaw = themeOption.rawValue
                    }
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(theme.cardBorder, lineWidth: 1)
                )
        )
    }

    private var panelSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Side Panel")
                .appFont(15, .semibold)
                .foregroundStyle(theme.primaryText)

            Picker("Screen edge", selection: $panelEdge) {
                Text("Right").tag("right")
                Text("Left").tag("left")
            }
            .pickerStyle(.segmented)

            Toggle("Open when pointer touches the edge", isOn: $hoverToOpen)
                .foregroundStyle(theme.primaryText)

            VStack(alignment: .leading, spacing: 6) {
                Text("Width: \(Int(panelWidth)) pt")
                    .appFont(12)
                    .foregroundStyle(theme.secondaryText)
                Slider(value: $panelWidth, in: 340...600, step: 10)
            }

            Toggle("Open with shortcut (⌃⌥Space)", isOn: $hotkeyEnabled)
                .foregroundStyle(theme.primaryText)

            Text(!hoverToOpen && !hotkeyEnabled
                 ? "Menu bar icon only: click the icon to open or close the panel."
                 : "The menu bar icon always works. Esc or clicking another app closes the panel.")
                .appFont(12)
                .foregroundStyle(theme.secondaryText)

            Button("Done") { dismiss() }
                .keyboardShortcut(.defaultAction)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(theme.cardBackground)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(theme.cardBorder, lineWidth: 1))
        )
    }

    private var exportFilename: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let timestamp = dateFormatter.string(from: Date())
        return "RamaNorthPoleTasks_\(timestamp).ramanpolembartasksbackup"
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("About")
                .appFont(15, .semibold)
                .foregroundStyle(theme.primaryText)

            VStack(alignment: .leading, spacing: 8) {
                InfoRow(label: "App Name", value: "Rama North Pole Tasks", theme: theme)
                InfoRow(label: "Version", value: "1.0.0", theme: theme)
                InfoRow(label: "Bundle ID", value: "com.ramanorthpolemenubartaskmanager.rama", theme: theme)
            }

            Divider()
                .background(theme.cardBorder)

            VStack(alignment: .leading, spacing: 8) {
                Text("Data")
                    .appFont(13, .semibold)
                    .foregroundStyle(theme.primaryText)

                HStack(spacing: 12) {
                    Button(action: { showingExportPreview = true }) {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 14))
                            Text("Export")
                                .appFont(13, .medium)
                        }
                    }
                    .buttonStyle(.bordered)
                    .foregroundStyle(theme.primaryText)

                    Button(action: { showingFilePicker = true }) {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.down")
                                .font(.system(size: 14))
                            Text("Import")
                                .appFont(13, .medium)
                        }
                    }
                    .buttonStyle(.bordered)
                    .foregroundStyle(theme.primaryText)
                }

                if let error = exportError {
                    Text(error)
                        .appFont(11)
                        .foregroundStyle(theme.danger)
                }

                if let error = importError {
                    Text(error)
                        .appFont(11)
                        .foregroundStyle(theme.danger)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(theme.cardBorder, lineWidth: 1)
                )
        )
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: [.data],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                // Validate file extension
                if url.pathExtension == "ramanpolembartasksbackup" {
                    do {
                        let data = try Data(contentsOf: url)
                        let imported = try JSONDecoder().decode(AppData.self, from: data)

                        // Create preview data
                        let newFolders = imported.folders.filter { folder in
                            !store.folders.contains { $0.name == folder.name }
                        }
                        let newTasks = imported.tasks.filter { task in
                            !store.tasks.contains { $0.title == task.title }
                        }

                        importPreviewData = ImportPreviewData(
                            url: url,
                            folders: imported.folders,
                            tasks: imported.tasks,
                            newFolders: newFolders,
                            newTasks: newTasks
                        )
                        importError = nil
                        showingImportPreview = true
                    } catch {
                        importError = "Import failed: \(error.localizedDescription)"
                    }
                } else {
                    importError = "Please select a .ramanpolembartasksbackup file"
                }
            case .failure:
                importError = "Failed to import file"
            }
        }
        .sheet(isPresented: $showingExportPreview) {
            ExportPreviewView(store: store, theme: theme) { data in
                exportDataToSave = data
                showingExportPreview = false
                showingFileExporter = true
            }
        }
        .fileExporter(
            isPresented: $showingFileExporter,
            document: ExportDocument(data: exportDataToSave ?? Data()),
            contentType: .data,
            defaultFilename: exportFilename
        ) { result in
            switch result {
            case .success(let url):
                exportError = nil
                NSWorkspace.shared.activateFileViewerSelecting([url])
            case .failure:
                exportError = "Export failed"
            }
        }
        .sheet(isPresented: $showingImportPreview) {
            if let previewData = importPreviewData {
                ImportPreviewView(previewData: previewData, theme: theme) {
                    showingImportPreview = false
                    // Perform the actual import
                    do {
                        try store.importData(from: previewData.url)
                        importError = nil
                    } catch {
                        importError = "Import failed: \(error.localizedDescription)"
                    }
                }
            }
        }
    }
}

struct ThemeOptionCard: View {
    let themeOption: AppTheme
    let isSelected: Bool
    let themeColors: ThemeColors
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                themeIcon
                VStack(alignment: .leading, spacing: 4) {
                    Text(themeOption.displayName)
                        .appFont(13, .medium)
                        .foregroundStyle(themeColors.primaryText)
                    Text(themeDescription)
                        .appFont(12)
                        .foregroundStyle(themeColors.secondaryText)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(themeColors.accent)
                }
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? themeColors.accent.opacity(0.15) : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(isSelected ? themeColors.accent : themeColors.cardBorder, lineWidth: isSelected ? 2 : 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private var themeIcon: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(iconBackground)
                .frame(width: 34, height: 34)
            Image(systemName: iconName)
                .font(.system(size: 17))
                .foregroundStyle(iconForeground)
        }
    }

    private var iconName: String {
        switch themeOption {
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        case .system: return "circle.lefthalf.filled"
        }
    }

    private var iconBackground: Color {
        switch themeOption {
        case .light: return Color.yellow.opacity(0.2)
        case .dark: return Color.purple.opacity(0.2)
        case .system: return Color.blue.opacity(0.2)
        }
    }

    private var iconForeground: Color {
        switch themeOption {
        case .light: return Color.yellow
        case .dark: return Color.purple
        case .system: return Color.blue
        }
    }

    private var themeDescription: String {
        switch themeOption {
        case .light: return "Always use light appearance"
        case .dark: return "Always use dark appearance"
        case .system: return "Follow system appearance"
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    let theme: ThemeColors

    var body: some View {
        HStack {
            Text(label)
                .appFont(12)
                .foregroundStyle(theme.secondaryText)
            Spacer()
            Text(value)
                .appFont(12, .medium)
                .foregroundStyle(theme.primaryText)
        }
    }
}

struct ExportDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.data] }
    var data: Data

    init(data: Data = Data()) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        self.data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        return FileWrapper(regularFileWithContents: data)
    }
}

struct ImportPreviewData {
    let url: URL
    let folders: [Folder]
    let tasks: [TaskItem]
    let newFolders: [Folder]
    let newTasks: [TaskItem]
}

struct ExportPreviewView: View {
    @ObservedObject var store: TaskStore
    let theme: ThemeColors
    let onConfirm: (Data) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var exportData: Data?

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [theme.canvasGradientStart, theme.canvasGradientEnd],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                header
                content
                buttons
            }
            .padding(24)
        }
        .frame(width: 500, height: 440)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(theme.cardBorder, lineWidth: 1)
                )
        )
        .onAppear {
            // Prepare export data when view appears
            exportData = try? store.exportData()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Export Preview")
                .appFont(24, .bold)
                .foregroundStyle(theme.primaryText)
            Text("Review what will be exported")
                .appFont(12)
                .foregroundStyle(theme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack(spacing: 16) {
                    statCard(icon: "folder.fill", label: "Folders", count: store.folders.count)
                    statCard(icon: "checkmark.circle.fill", label: "Tasks", count: store.tasks.count)
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Folders")
                        .appFont(15, .semibold)
                        .foregroundStyle(theme.primaryText)
                    ForEach(store.folders) { folder in
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(theme.cardBackground)
                                    .frame(width: 36, height: 36)
                                Image(systemName: "folder")
                                    .font(.system(size: 18))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [theme.accent, theme.accent.opacity(0.7)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            }
                            Text(folder.name)
                                .appFont(15, .medium)
                                .foregroundStyle(theme.primaryText)
                            Spacer()
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(theme.cardBackground)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .stroke(theme.cardBorder, lineWidth: 1)
                                )
                        )
                    }
                }
            }
        }
    }

    private var buttons: some View {
        HStack(spacing: 12) {
            Button("Cancel") { dismiss() }
                .buttonStyle(.bordered)
                .foregroundStyle(theme.primaryText)
            Button("Export") {
                if let data = exportData {
                    onConfirm(data)
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(theme.accent)
            .disabled(exportData == nil)
        }
    }

    private func statCard(icon: String, label: String, count: Int) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundStyle(
                    LinearGradient(
                        colors: [theme.accent, theme.accent.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text("\(count)")
                .appFont(32, .bold)
                .foregroundStyle(theme.primaryText)
            Text(label)
                .appFont(13)
                .foregroundStyle(theme.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(theme.cardBorder, lineWidth: 1)
                )
        )
    }
}

struct ImportPreviewView: View {
    let previewData: ImportPreviewData
    let theme: ThemeColors
    let onConfirm: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [theme.canvasGradientStart, theme.canvasGradientEnd],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                header
                content
                buttons
            }
            .padding(24)
        }
        .frame(width: 500, height: 500)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(theme.cardBorder, lineWidth: 1)
                )
        )
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Import Preview")
                .appFont(24, .bold)
                .foregroundStyle(theme.primaryText)
            Text("Review what will be imported")
                .appFont(12)
                .foregroundStyle(theme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack(spacing: 16) {
                    statCard(icon: "folder.fill", label: "Total Folders", count: previewData.folders.count)
                    statCard(icon: "checkmark.circle.fill", label: "Total Tasks", count: previewData.tasks.count)
                }

                if !previewData.newFolders.isEmpty || !previewData.newTasks.isEmpty {
                    if !previewData.newFolders.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("New Folders")
                                .appFont(15, .semibold)
                                .foregroundStyle(theme.success)
                            ForEach(previewData.newFolders) { folder in
                                HStack(spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(theme.cardBackground)
                                            .frame(width: 36, height: 36)
                                        Image(systemName: "folder.badge.plus")
                                            .font(.system(size: 18))
                                            .foregroundStyle(
                                                LinearGradient(
                                                    colors: [theme.success, Color(red: 0.4, green: 0.8, blue: 0.4)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                    }
                                    Text(folder.name)
                                        .appFont(15, .medium)
                                        .foregroundStyle(theme.primaryText)
                                    Spacer()
                                }
                                .padding(20)
                                .frame(maxWidth: .infinity)
                                .background(
                                    RoundedRectangle(cornerRadius: 18)
                                        .fill(theme.cardBackground)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 18)
                                                .stroke(theme.success.opacity(0.5), lineWidth: 1)
                                        )
                                )
                            }
                        }
                    }

                    if !previewData.newTasks.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("New Tasks")
                                .appFont(15, .semibold)
                                .foregroundStyle(theme.success)
                            ForEach(previewData.newTasks.prefix(8)) { task in
                                HStack(spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(theme.cardBackground)
                                            .frame(width: 36, height: 36)
                                        Image(systemName: "checkmark.circle.badge.plus")
                                            .font(.system(size: 18))
                                            .foregroundStyle(
                                                LinearGradient(
                                                    colors: [theme.success, Color(red: 0.4, green: 0.8, blue: 0.4)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                    }
                                    Text(task.title)
                                        .appFont(15, .medium)
                                        .foregroundStyle(theme.primaryText)
                                    Spacer()
                                }
                                .padding(20)
                                .frame(maxWidth: .infinity)
                                .background(
                                    RoundedRectangle(cornerRadius: 18)
                                        .fill(theme.cardBackground)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 18)
                                                .stroke(theme.success.opacity(0.5), lineWidth: 1)
                                        )
                                )
                            }
                            if previewData.newTasks.count > 8 {
                                Text("... and \(previewData.newTasks.count - 8) more")
                                    .appFont(12)
                                    .foregroundStyle(theme.secondaryText)
                                    .padding(.leading, 12)
                            }
                        }
                    }
                } else {
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(theme.cardBackground)
                                .frame(width: 64, height: 64)
                            Image(systemName: "checkmark.circle")
                                .font(.system(size: 36))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [theme.success, Color(red: 0.4, green: 0.8, blue: 0.4)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        Text("No new items to import")
                            .appFont(16, .semibold)
                            .foregroundStyle(theme.primaryText)
                        Text("All items already exist in your current data")
                            .appFont(13)
                            .foregroundStyle(theme.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    .padding(32)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(theme.cardBackground)
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(theme.cardBorder, lineWidth: 1)
                            )
                    )
                }
            }
        }
    }

    private var buttons: some View {
        HStack(spacing: 12) {
            Button("Cancel") { dismiss() }
                .buttonStyle(.bordered)
                .foregroundStyle(theme.primaryText)
            Button("Import") {
                onConfirm()
            }
            .buttonStyle(.borderedProminent)
            .tint(theme.accent)
            .disabled(previewData.newFolders.isEmpty && previewData.newTasks.isEmpty)
        }
    }

    private func statCard(icon: String, label: String, count: Int) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundStyle(
                    LinearGradient(
                        colors: [theme.accent, theme.accent.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text("\(count)")
                .appFont(32, .bold)
                .foregroundStyle(theme.primaryText)
            Text(label)
                .appFont(13)
                .foregroundStyle(theme.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(theme.cardBorder, lineWidth: 1)
                )
        )
    }
}
