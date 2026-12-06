//
//  ScreenStyle.swift
//  TakeAChanceOnMe
//
//  The few settings every screen shares, all Apple's own.
//

import SwiftUI

// REM: His word 2026-12-06: "dont do custom code is should comply with apples HIG", and his pick
// on audit 2 item 6: Apple's plain background instead of the purple gradient. Light and Dark
// Mode, Increase Contrast and Reduce Transparency now come from the system.
extension View {
    /// Small title and close sections, so a screen fits without scrolling when it can.
    func compactScreen() -> some View {
        scrollBounceBehavior(.basedOnSize)
            .listSectionSpacing(.compact)
            .contentMargins(.top, 8, for: .scrollContent)
            .navigationBarTitleDisplayMode(.inline)
    }

    // REM: Build 15 on his iPhone, 2026-12-06: the tab bar covered Generate, because it scrolled
    // with the page. Apple's safeAreaBar keeps it directly above the tab bar at every text size.
    func generateButton(id: String, isEnabled: Bool, action: @escaping () -> Void) -> some View {
        safeAreaBar(edge: .bottom) {
            Button(action: action) {
                // REM: White on the deep blue, black on Dark Mode's pale blue. The system's label
                // is white in both, which is too faint on the pale blue.
                Text("Generate")
                    .font(.headline)
                    .foregroundStyle(isEnabled ? Color(.systemBackground) : Color.secondary)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut(.defaultAction)
            .disabled(!isEnabled)
            .accessibilityIdentifier(id)
            .frame(maxWidth: 560)
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }
}

extension View {
    // REM: A tap on the left of a number box put the cursor in front of the number, where delete
    // does nothing. Selecting it all means the next digit replaces it.
    // REM: This listens for editing to begin instead of keeping a second FocusState in the box.
    // With two, the number pad sometimes stayed up after Generate.
    func selectsNumberWhenEditing() -> some View {
        onReceive(NotificationCenter.default.publisher(for: UITextField.textDidBeginEditingNotification)) { note in
            guard let field = note.object as? UITextField else { return }
            DispatchQueue.main.async { field.selectAll(nil) }
        }
    }
}

/// The blue die on Take A Chance and About.
struct HeroDie: View {
    /// Grows to fit the space it is given, instead of About's small die.
    var fills = false

    var body: some View {
        Image(systemName: "die.face.6.fill")
            .resizable()
            .scaledToFit()
            .frame(maxWidth: fills ? .infinity : 60, maxHeight: fills ? .infinity : 60)
            .foregroundStyle(.tint)
            .frame(maxWidth: .infinity)
            .listRowBackground(Color.clear)
            .listRowInsets(.vertical, 0)
            .accessibilityHidden(true)
    }
}

/// A box for a whole number from 1 to 100.
struct NumberField: View {
    let title: String
    @Binding var number: Int?
    @State private var text: String
    // Room for "100" at every text size.
    @ScaledMetric(relativeTo: .body) private var minimumWidth: CGFloat = 50

    init(title: String, number: Binding<Int?>) {
        self.title = title
        _number = number
        _text = State(initialValue: number.wrappedValue.map(String.init) ?? "")
    }

    var body: some View {
        TextField(title, text: $text, prompt: Text("1–100"))
            // REM: The box always shows the number the app will use: type 500 and it reads 100.
            .onChange(of: text) { _, typed in
                number = NumberRule.number(from: typed)
                let shown = number.map(String.init) ?? ""
                if shown != typed { text = shown }
            }
            .textFieldStyle(.roundedBorder)
            .multilineTextAlignment(.trailing)
            .keyboardType(.numberPad)
            .frame(minWidth: minimumWidth)
            .accessibilityLabel(title)
            .accessibilityHint("Enter a whole number from 1 to 100")
    }
}
