import SwiftUI

struct SettingsView: View {
    @Environment(ProgressStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var exportURL: URL?
    @AppStorage(ThemeChoice.storageKey) private var theme: ThemeChoice = .default
    @AppStorage(Appearance.storageKey) private var appearance: Appearance = .default
    private var catalog: Catalog { ContentStore.shared.catalog }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Theme", selection: $theme) {
                        ForEach(ThemeChoice.allCases) { t in
                            HStack(spacing: DB.Space.m) {
                                HStack(spacing: -6) {
                                    ForEach(Array(t.palette.swatches.enumerated()), id: \.offset) { _, c in
                                        Circle().fill(c).frame(width: 22, height: 22).overlay(Circle().stroke(Color(.secondarySystemGroupedBackground), lineWidth: 2))
                                    }
                                }.accessibilityHidden(true)
                                Text(t == .default ? "\(t.name) (default)" : t.name)
                            }.tag(t)
                        }
                    }
                    .pickerStyle(.inline).labelsHidden()
                } header: { Text("Theme") }
                Section {
                    Picker("Appearance", selection: $appearance) {
                        ForEach(Appearance.allCases) { Text($0.name).tag($0) }
                    }
                    .pickerStyle(.inline).labelsHidden()
                } header: { Text("Appearance") } footer: { Text("Match System follows your iPhone's Light or Dark setting.") }
                Section {
                    Label("Everything stays on this iPhone. DeadBolt has no account and sends nothing anywhere.", systemImage: "lock.iphone")
                } header: { Text("Privacy") }
                Section {
                    if let exportURL {
                        ShareLink(item: exportURL) { Label("Export my progress", systemImage: "square.and.arrow.up") }
                    }
                    Button(role: .destructive) { store.reset(); dismiss() } label: { Label("Delete all my data", systemImage: "trash") }
                } header: { Text("Your data") } footer: { Text("Deleting removes your level and progress. You can undo for a few seconds.") }
                SendDebugLogsSection()
                Section {
                    NavigationLink("Privacy policy") { PolicyView() }
                    LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")
                    LabeledContent("Settings paths checked on", value: catalog.verifiedOn.map { "iOS \($0)" } ?? "Not yet")
                } header: { Text("About") } footer: { Text("DeadBolt gives general information, not legal or professional advice. It can't see your settings, so you mark each step yourself.") }
            }
            .scrollContentBackground(.hidden).background(DB.paper)
            .navigationTitle("Settings").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .onAppear { exportURL = store.exportFile() }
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
            .navigationTitle("Privacy policy").navigationBarTitleDisplayMode(.inline)
    }
}
