import SwiftData
import SwiftUI

struct ScratchpadView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var draft = ScratchpadDraft()
    @State private var savedDraftText: String?
    @State private var draftSaveFailed = false
    @State private var submissionFailed = false
    @State private var restoreFailed = false
    @State private var confirmationID: UUID?
    @FocusState private var isEditorFocused: Bool

    var body: some View {
        TextEditor(text: $draft.text)
            .disabled(savedDraftText == nil)
            .focused($isEditorFocused)
            .overlay(alignment: .topLeading) {
                if draft.text.isEmpty {
                    Text("Jot something down…")
                        .foregroundStyle(.secondary)
                        .padding(.leading, 5)
                        .padding(.top, 8)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .font(.body)
            .padding(.horizontal, 16)
            .accessibilityLabel("Scratchpad")
            .safeAreaInset(edge: .top) {
                if restoreFailed {
                    Button("Couldn’t load your draft. Retry", action: restoreDraft)
                        .font(.callout)
                } else if submissionFailed {
                    VStack(spacing: 6) {
                        Text(draftSaveFailed
                             ? "Couldn’t save this jot or back up your draft. Keep Jot open while you check device storage."
                             : "Couldn’t save this jot. Your text is still here.")
                            .font(.callout)
                        Button("Retry submission", action: submit)
                    }
                    .padding(.horizontal)
                } else if draftSaveFailed {
                    Button("Draft not saved on this device. Retry", action: saveDraft)
                        .font(.callout)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if confirmationID != nil {
                    Label("Saved", systemImage: "checkmark")
                        .font(.subheadline.weight(.medium))
                        .frame(minHeight: 96)
                } else {
                    SubmissionHandle(submit: submit)
                        .disabled(!draft.canSubmit)
                }
            }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: confirmationID)
            .sensoryFeedback(.success, trigger: confirmationID) { _, newID in
                newID != nil
            }
            .task(id: confirmationID) {
                guard confirmationID != nil else { return }
                do {
                    try await Task.sleep(for: .seconds(1.5))
                    confirmationID = nil
                } catch {
                    // A newer confirmation or a dismissed view cancels this timer.
                }
            }
            .onChange(of: draft.text) {
                submissionFailed = false
                if draft.text == savedDraftText { draftSaveFailed = false }
                if !draft.text.isEmpty { confirmationID = nil }
            }
            .task(id: draft.text) {
                guard draft.text != savedDraftText else { return }
                if !draft.text.isEmpty {
                    do {
                        try await Task.sleep(for: .milliseconds(250))
                    } catch { return }
                }
                saveDraft()
            }
            .onChange(of: scenePhase) {
                if scenePhase != .active { saveDraft() }
            }
            .onDisappear(perform: saveDraft)
            .navigationTitle("Jot")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        CaptureHistoryView()
                    } label: {
                        Label("Capture history", systemImage: "clock.arrow.circlepath")
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isEditorFocused = false
                    }
                    .accessibilityHint("Dismisses the keyboard without submitting your jot")
                }
            }
            .onAppear {
                if savedDraftText == nil {
                    restoreDraft()
                } else {
                    isEditorFocused = true
                }
            }
    }

    private func restoreDraft() {
        do {
            let restored = try ScratchpadDraft.restored(from: modelContext.container)
            restoreFailed = false
            savedDraftText = restored.text
            draft = restored
            isEditorFocused = true
        } catch {
            // Keep editing disabled until Retry can read the existing draft.
            restoreFailed = true
        }
    }

    private func saveDraft() {
        guard let savedDraftText else {
            return
        }
        guard savedDraftText != draft.text else {
            draftSaveFailed = false
            return
        }
        do {
            try draft.saveDraft(in: modelContext.container)
            self.savedDraftText = draft.text
            draftSaveFailed = false
        } catch {
            draftSaveFailed = true
        }
    }

    private func submit() {
        guard draft.canSubmit else { return }
        do {
            try draft.save(in: modelContext.container)
            savedDraftText = ""
            draftSaveFailed = false
            isEditorFocused = true
            confirmationID = UUID()
            AccessibilityNotification.Announcement("Jot saved").post()
        } catch {
            // A submit can fail before the debounced draft write has run.
            saveDraft()
            submissionFailed = true
            AccessibilityNotification.Announcement("Couldn’t save jot. Retry submission.").post()
        }
    }
}

// Keep the drag target outside the editor so scrolling never submits a note.
private struct SubmissionHandle: View {
    let submit: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled
    @ScaledMetric(relativeTo: .title2) private var buttonSize: CGFloat = 54
    @GestureState private var translation: CGSize = .zero

    var body: some View {
        let swipe = SubmissionSwipe(translation: translation)
        VStack(spacing: 8) {
            Image(systemName: swipe.isReady ? "checkmark" : "arrow.up")
                .font(.title2.bold())
                .frame(width: max(44, buttonSize), height: max(44, buttonSize))
                .foregroundStyle(Color(.systemBackground))
                .background(isEnabled ? Color.primary : Color(.systemGray3), in: Circle())
                .offset(y: reduceMotion ? 0 : -36 * swipe.progress)
                .animation(reduceMotion || translation != .zero ? nil : .snappy(duration: 0.22),
                           value: translation)
                .contentShape(Circle())
                .gesture(submissionGesture)
                .accessibilityLabel("Submit jot")
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { submit() }

            Text(swipe.isReady ? "release to submit" : "press and swipe to submit")
                .font(.footnote)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
    }

    // Once dragging begins, a cancelled swipe must never count as a tap.
    private var submissionGesture: some Gesture {
        DragGesture(minimumDistance: 8, coordinateSpace: .global)
            .updating($translation) { value, state, _ in
                state = value.translation
            }
            .exclusively(before: TapGesture())
            .onEnded { result in
                switch result {
                case .first(let drag):
                    if SubmissionSwipe(translation: drag.translation).isReady { submit() }
                case .second:
                    submit()
                }
            }
    }
}

#Preview("Empty scratchpad") {
    NavigationStack {
        ScratchpadView()
    }
    .modelContainer(for: [Capture.self, UnfinishedJot.self], inMemory: true)
}
