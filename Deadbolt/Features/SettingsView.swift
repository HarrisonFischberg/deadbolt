import SwiftUI

struct SettingsView: View {
    @Environment(ProgressStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Appearance.storageKey) private var appearance: Appearance = .default
    private var catalog: Catalog { ContentStore.shared.catalog }

    var body: some View {
        NavigationStack {
            List { Group {
                Section {
                    Picker("Appearance", selection: $appearance) {
                        ForEach(Appearance.allCases) { Text($0.name).tag($0) }
                    }
                    .pickerStyle(.inline).labelsHidden()
                } header: { Text("Appearance") } footer: { Text("Match System follows your iPhone's Light or Dark setting.") }
                Section {
                    Label("Everything stays on this iPhone. DeadBolt has no account and never connects to the internet. Emails you choose to send and files you choose to export are the only exceptions.", systemImage: "lock.iphone")
                } header: { Text("Privacy") }
                Section {
                    ShareLink(item: ProgressExport(store: store), preview: SharePreview("DeadBolt progress")) { Label("Export my progress", systemImage: "square.and.arrow.up") }
                    Button(role: .destructive) { store.reset(); dismiss() } label: { Label("Delete all my data", systemImage: "trash") }
                } header: { Text("Your data") } footer: { Text("Deleting removes your level, progress, appearance choice and any unsent support note. You can undo your level and progress for a few seconds.") }
                SendDebugLogsSection()
                Section {
                    NavigationLink("Privacy policy") { PolicyView() }
                    LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")
                    LabeledContent("Settings paths checked on", value: catalog.verifiedOn.map { "iOS \($0)" } ?? "Not yet")
                } header: { Text("About") } footer: { Text("DeadBolt gives general information, not legal or professional advice. It can't see your settings, so you mark each step yourself.") }
            }.listRowBackground(DB.card) }   // rows on the card token, like every other list
            .scrollContentBackground(.hidden).background(DB.paper)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Settings").navigationBarTitleDisplayMode(.inline).dbHeaderBar()
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .onDisappear { try? FileManager.default.removeItem(at: ProgressStore.exportURL) }   // the export copy is made when you share, and removed when Settings closes
        }
        .tint(DB.accentText)   // dynamic: indigo in light mode, light indigo in dark so toolbar and list text stays readable
    }
}

struct PolicyView: View {
    private var text: AttributedString {
        guard let url = Bundle.main.url(forResource: "privacy-policy", withExtension: "md"),
              let raw = try? String(contentsOf: url, encoding: .utf8),
              let attr = try? AttributedString(markdown: raw, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)) else {
            return AttributedString("The privacy policy could not be loaded.")
        }
        return attr
    }
    var body: some View {
        ScrollView { Text(text).padding(DB.Space.xl).frame(maxWidth: .infinity, alignment: .leading) }
            .background(DB.paper)
            .navigationTitle("Privacy policy").navigationBarTitleDisplayMode(.inline).dbHeaderBar()
    }
}

/// The progress file, made only when you pick where to share it.
struct ProgressExport: Transferable {
    let store: ProgressStore
    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .json) { e in
            guard let url = await MainActor.run(body: { e.store.exportFile() }) else { throw CocoaError(.fileWriteUnknown) }
            return SentTransferredFile(url)
        }
    }
}
