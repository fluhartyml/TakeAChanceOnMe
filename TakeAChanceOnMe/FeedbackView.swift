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
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var kind: Kind = .bug
    @State private var details = ""
    @State private var showingMail = false
    @State private var showingNoMailApp = false
    @State private var showingDiscard = false
    @State private var showingPicker = false
    @State private var pickedItem: PhotosPickerItem?
    @State private var screenshot: UIImage?
    @State private var isLoadingScreenshot = false
    @State private var showingScreenshotFailed = false
    @FocusState private var isTyping: Bool

    private let canAttach = MFMailComposeViewController.canSendMail()

    enum Kind: CaseIterable {
        case bug, feature

        var title: String { self == .bug ? "Bug Report" : "Feature Request" }
        var prompt: String {
            self == .bug
                ? "Describe what happened and what you expected..."
                : "Describe the feature you'd like to see..."
        }
    }

    private var hasDraft: Bool { !details.isEmpty || screenshot != nil }
    private var subject: String { "\(AppInfo.name) \(kind.title), \(AppInfo.version) (\(AppInfo.build))" }

    private var message: String {
        var info = utsname()
        uname(&info)
        let model = withUnsafeBytes(of: &info.machine) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
        return """
        \(details)

        --- Device Info ---
        App: \(AppInfo.name) \(AppInfo.version) (\(AppInfo.build))
        Device: \(model)
        System: \(UIDevice.current.systemName) \(UIDevice.current.systemVersion)
        Region: \(Locale.current.identifier)
        """
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Feedback Type", selection: $kind) {
                        ForEach(Kind.allCases, id: \.self) { Text($0.title) }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("feedback.type")

                    TextField("Feedback details", text: $details, prompt: Text(kind.prompt), axis: .vertical)
                        .lineLimit(3...8)
                        .focused($isTyping)
                        .accessibilityLabel("Feedback details")
                        .accessibilityHint(kind.prompt)
                        .accessibilityIdentifier("feedback.text")
                } footer: {
                    Text("Your device model, iOS version and region are added to the email. You can read it before you send it.")
                }

                // REM: His word 2026-12-06: "send feedback should allow a screenshot attachment".
                // Apple's PhotosPicker needs no photo-library permission: the app only receives
                // the one picture chosen.
                Section {
                    Button(screenshot == nil ? "Attach Screenshot" : "Change Screenshot", systemImage: "photo") {
                        // Put the keyboard away first, or it comes back over the picture.
                        isTyping = false
                        showingPicker = true
                    }
                    .accessibilityIdentifier("feedback.attach")
                    if isLoadingScreenshot {
                        ProgressView("Loading screenshot")
                    }
                    if let screenshot {
                        // REM: A small picture with Remove beside it, so the form fits without
                        // scrolling, on iPhone Duo too.
                        HStack {
                            Image(uiImage: screenshot)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: 96, maxHeight: 64)
                                .accessibilityLabel("Attached screenshot")
                            Spacer()
                            Button("Remove", role: .destructive) {
                                pickedItem = nil
                                AccessibilityNotification.Announcement("Screenshot removed").post()
                            }
                            .buttonStyle(.bordered)
                            .accessibilityLabel("Remove screenshot")
                            .accessibilityIdentifier("feedback.remove")
                        }
                        if !canAttach {
                            let picture = Image(uiImage: screenshot)
                            ShareLink("Share Screenshot", item: picture, preview: SharePreview("Screenshot", image: picture))
                                .accessibilityIdentifier("feedback.share")
                        }
                    }
                } footer: {
                    if screenshot != nil, !canAttach {
                        Text("Apple's Mail isn't set up, so send the picture with Share Screenshot.")
                    }
                }
            }
            // REM: On iPhone Duo the keyboard covers the screenshot buttons, and a multi-line box has
            // no Done key. Scrolling the form puts the keyboard away.
            .scrollDismissesKeyboard(.immediately)
            .compactScreen()
            .navigationTitle("Send Feedback")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if hasDraft { showingDiscard = true } else { dismiss() }
                    }
                    .accessibilityIdentifier("feedback.cancel")
                    .confirmationDialog("Discard this feedback?", isPresented: $showingDiscard, titleVisibility: .visible) {
                        Button("Discard Feedback", role: .destructive) { dismiss() }
                        Button("Keep Editing", role: .cancel) { }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    // REM: "Compose", because this opens the email. The email has its own Send.
                    Button("Compose", action: compose)
                        .disabled(details.isEmpty || isLoadingScreenshot)
                        .accessibilityIdentifier("feedback.compose")
                }
            }
            .interactiveDismissDisabled(hasDraft)
            .photosPicker(isPresented: $showingPicker, selection: $pickedItem, matching: .images)
            .task(id: pickedItem) { await loadScreenshot() }
            .alert("Couldn't Attach Screenshot", isPresented: $showingScreenshotFailed) {
                Button("OK") { }
            } message: {
                Text("Try picking the picture again, or choose a different one.")
            }
            .alert("No Mail App Found", isPresented: $showingNoMailApp) {
                Button("Copy Feedback") { UIPasteboard.general.string = message }
                Button("OK", role: .cancel) { }
            } message: {
                Text("Copy your feedback and send it to \(AppInfo.feedbackAddress).")
            }
            .sheet(isPresented: $showingMail) {
                // Re-encoding as JPEG leaves out the picture's location and camera details.
                MailComposeView(subject: subject, message: message,
                                attachment: screenshot?.jpegData(compressionQuality: 0.85)) { sent in
                    showingMail = false
                    if sent { dismiss() }
                }
                .ignoresSafeArea()
            }
        }
    }

    // REM: Without an account in Apple's Mail, this opens the person's own mail app. If there is
    // none, they can copy the feedback. It used to stop at an alert (audit 2 item 8).
    private func compose() {
        if canAttach {
            showingMail = true
            return
        }
        var mail = URLComponents()
        mail.scheme = "mailto"
        mail.path = AppInfo.feedbackAddress
        mail.queryItems = [URLQueryItem(name: "subject", value: subject), URLQueryItem(name: "body", value: message)]
        // A plain + in a mailto link can arrive as a space.
        mail.percentEncodedQuery = mail.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        guard let url = mail.url else {
            showingNoMailApp = true
            return
        }
        openURL(url) { accepted in
            if !accepted { showingNoMailApp = true }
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
        var image = data.flatMap { UIImage(data: $0) }
        // A full-size photo is far bigger than an email needs.
        if let full = image, max(full.size.width, full.size.height) > 3000 {
            let scale = 3000 / max(full.size.width, full.size.height)
            image = await full.byPreparingThumbnail(ofSize: CGSize(width: full.size.width * scale, height: full.size.height * scale)) ?? full
        }
        // A newer pick cancels this one and takes over.
        guard !Task.isCancelled else { return }
        screenshot = image
        isLoadingScreenshot = false
        if image == nil {
            pickedItem = nil
            showingScreenshotFailed = true
        } else {
            AccessibilityNotification.Announcement("Screenshot attached").post()
        }
    }
}

/// Apple's mail screen. SwiftUI has none of its own.
struct MailComposeView: UIViewControllerRepresentable {
    let subject: String
    let message: String
    let attachment: Data?
    let onFinish: (_ sent: Bool) -> Void

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let mail = MFMailComposeViewController()
        mail.setToRecipients([AppInfo.feedbackAddress])
        mail.setSubject(subject)
        mail.setMessageBody(message, isHTML: false)
        if let attachment {
            mail.addAttachmentData(attachment, mimeType: "image/jpeg", fileName: "Screenshot.jpg")
        }
        mail.mailComposeDelegate = context.coordinator
        return mail
    }

    func updateUIViewController(_ mail: MFMailComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    final class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let onFinish: (Bool) -> Void
        init(onFinish: @escaping (Bool) -> Void) { self.onFinish = onFinish }

        func mailComposeController(_ controller: MFMailComposeViewController,
                                   didFinishWith result: MFMailComposeResult, error: Error?) {
            onFinish(result == .sent)
        }
    }
}
