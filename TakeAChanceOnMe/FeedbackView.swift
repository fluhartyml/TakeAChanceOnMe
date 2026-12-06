//
//  FeedbackView.swift
//  TakeAChanceOnMe
//
//  Created by Michael Fluharty on 4/6/26.
//

import SwiftUI
import MessageUI

struct FeedbackView: View {
    let appName: String
    @Environment(\.dismiss) private var dismiss
    @State private var feedbackType: FeedbackType = .bug
    @State private var feedbackText = ""
    @State private var showingMailSheet = false
    @State private var showingMailUnavailable = false

    enum FeedbackType: String, CaseIterable {
        case bug = "Bug Report"
        case feature = "Feature Request"
    }

    private var version: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        return "v\(v) (\(b))"
    }

    private var deviceInfo: String {
        let device = UIDevice.current
        var sysinfo = utsname()
        uname(&sysinfo)
        let model = withUnsafePointer(to: &sysinfo.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) { String(validatingCString: $0) ?? "Unknown" }
        }
        let storage: String = {
            guard let attrs = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()),
                  let free = attrs[.systemFreeSize] as? Int64 else { return "Unknown" }
            return ByteCountFormatter.string(fromByteCount: free, countStyle: .file)
        }()
        return """

        --- Device Info ---
        App: \(appName) \(version)
        Device: \(model)
        System: \(device.systemName) \(device.systemVersion)
        Storage Available: \(storage)
        Locale: \(Locale.current.identifier)
        """
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // REM: HIG review 2026-12-06 — shared higher-contrast gradient (Theme.swift).
                ThemeBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        Picker("Feedback Type", selection: $feedbackType) {
                            ForEach(FeedbackType.allCases, id: \.self) { type in
                                Text(type.rawValue).tag(type)
                            }
                        }
                        .pickerStyle(.segmented)

                        // REM: HIG review 2026-12-06. The hint used to sit on the box by a -190 pt
                        // nudge, which drifts at other text sizes. Now it is an overlay pinned to the
                        // box's top-left corner, so it moves with the box at any size.
                        TextEditor(text: $feedbackText)
                            .font(.body.monospaced())
                            .frame(minHeight: 200)
                            .scrollContentBackground(.hidden)
                            .foregroundStyle(.white)
                            .accessibilityLabel(feedbackType == .bug ? "Bug report" : "Feature request")
                            .overlay(alignment: .topLeading) {
                                if feedbackText.isEmpty {
                                    Text(feedbackType == .bug
                                         ? "Describe what happened and what you expected..."
                                         : "Describe the feature you'd like to see...")
                                        .font(.body.monospaced())
                                        .foregroundStyle(.white.opacity(0.75))
                                        .padding(.top, 8)
                                        .padding(.leading, 5)
                                        .allowsHitTesting(false)
                                        .accessibilityHidden(true)
                                }
                            }
                            .padding(12)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        Button {
                            if MFMailComposeViewController.canSendMail() {
                                showingMailSheet = true
                            } else {
                                showingMailUnavailable = true
                            }
                        } label: {
                            HStack {
                                Image(systemName: "paperplane.fill")
                                    .font(.body)
                                    .accessibilityHidden(true)
                                Text("Send")
                                    .font(.body.weight(.semibold).monospaced())
                            }
                            .foregroundStyle(Theme.onWhite)
                            .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.roundedRectangle(radius: 10))
                        .controlSize(.large)
                        .tint(.white)
                        .disabled(feedbackText.isEmpty)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Send Feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $showingMailSheet) {
                MailComposeView(
                    subject: "\(appName) \(feedbackType.rawValue) — \(version)",
                    body: feedbackText + "\n\n" + deviceInfo,
                    recipient: "michael.fluharty@mac.com"
                )
            }
            .alert("Mail Not Available", isPresented: $showingMailUnavailable) {
                Button("OK") { }
            } message: {
                Text("Please configure a mail account in Settings, or email michael.fluharty@mac.com directly.")
            }
        }
    }
}

struct MailComposeView: UIViewControllerRepresentable {
    let subject: String
    let body: String
    let recipient: String
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.setToRecipients([recipient])
        vc.setSubject(subject)
        vc.setMessageBody(body, isHTML: false)
        vc.mailComposeDelegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(dismiss: dismiss) }

    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let dismiss: DismissAction
        init(dismiss: DismissAction) { self.dismiss = dismiss }
        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            dismiss()
        }
    }
}
