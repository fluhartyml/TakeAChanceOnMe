//
//  FeedbackView.swift
//  TakeAChanceOnMe
//
//  Created by Michael Fluharty on 4/6/26.
//

import SwiftUI
import MessageUI
import PhotosUI

struct FeedbackView: View {
    let appName: String
    @Environment(\.dismiss) private var dismiss
    @State private var feedbackType: FeedbackType = .bug
    @State private var feedbackText = ""
    @State private var showingMailSheet = false
    @State private var showingMailUnavailable = false
    @State private var pickedItem: PhotosPickerItem?
    @State private var screenshot: UIImage?
    @State private var isLoadingScreenshot = false
    @State private var showingScreenshotFailed = false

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
            Form {
                Picker("Feedback Type", selection: $feedbackType) {
                    ForEach(FeedbackType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }

                Section {
                    TextField(feedbackType == .bug
                              ? "Describe what happened and what you expected..."
                              : "Describe the feature you'd like to see...",
                              text: $feedbackText, axis: .vertical)
                        .lineLimit(6...)
                        .accessibilityLabel(feedbackType == .bug ? "Bug report" : "Feature request")
                }

                // REM: His word 2026-12-06: "send feedback should allow a screenshot attachment".
                // Apple's PhotosPicker: no photo-library permission, the app only receives the
                // one picture chosen. Optional, with a preview and a way to remove it.
                Section {
                    PhotosPicker(selection: $pickedItem, matching: .images) {
                        Label(screenshot == nil ? "Attach Screenshot" : "Change Screenshot", systemImage: "photo")
                    }
                    if isLoadingScreenshot {
                        ProgressView()
                    }
                    if let screenshot {
                        Image(uiImage: screenshot)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: 200)
                            .accessibilityLabel("Attached screenshot")
                        Button("Remove Screenshot", role: .destructive) { pickedItem = nil }
                    }
                }
                .tint(.primary)
            }
            .navigationTitle("Send Feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") {
                        if MFMailComposeViewController.canSendMail() {
                            showingMailSheet = true
                        } else {
                            showingMailUnavailable = true
                        }
                    }
                    .disabled(feedbackText.isEmpty || isLoadingScreenshot)
                }
            }
            .task(id: pickedItem) { await loadScreenshot() }
            .alert("Couldn't Attach Screenshot", isPresented: $showingScreenshotFailed) {
                Button("OK") { }
            } message: {
                Text("Try picking the picture again, or choose a different one.")
            }
            .sheet(isPresented: $showingMailSheet) {
                MailComposeView(
                    subject: "\(appName) \(feedbackType.rawValue) — \(version)",
                    body: feedbackText + "\n\n" + deviceInfo,
                    recipient: "michael.fluharty@mac.com",
                    // REM: Re-encoding as JPEG leaves out the photo's location and camera details.
                    attachment: screenshot?.jpegData(compressionQuality: 0.85)
                )
            }
            .alert("Mail Not Available", isPresented: $showingMailUnavailable) {
                Button("OK") { }
            } message: {
                Text("Please configure a mail account in Settings, or email michael.fluharty@mac.com directly.")
            }
        }
    }

    private func loadScreenshot() async {
        screenshot = nil
        guard let item = pickedItem else {
            isLoadingScreenshot = false
            return
        }
        isLoadingScreenshot = true
        let data = try? await item.loadTransferable(type: Data.self)
        // A newer pick cancels this one and takes over.
        guard !Task.isCancelled else { return }
        screenshot = data.flatMap { UIImage(data: $0) }
        isLoadingScreenshot = false
        if screenshot == nil {
            pickedItem = nil
            showingScreenshotFailed = true
        }
    }
}

struct MailComposeView: UIViewControllerRepresentable {
    let subject: String
    let body: String
    let recipient: String
    var attachment: Data?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.setToRecipients([recipient])
        vc.setSubject(subject)
        vc.setMessageBody(body, isHTML: false)
        if let attachment {
            vc.addAttachmentData(attachment, mimeType: "image/jpeg", fileName: "Screenshot.jpg")
        }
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
