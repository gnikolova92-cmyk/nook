import SwiftUI
import UIKit

@main
struct MaplesNookApp: App {
    @State private var model = AppModel()
    @State private var store = Store()

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-widgetGallery") {
                WidgetGalleryView()
            } else {
                RootView().environment(model).environment(store)
            }
            #else
            RootView().environment(model).environment(store)
            #endif
        }
    }
}

struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(Store.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var keyboardVisible = false

    var body: some View {
        @Bindable var model = model

        VStack(spacing: 0) {
            HeaderBar()
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 10)

            // The room steps aside while you type, so the task card stays in view.
            if !keyboardVisible {
                ZStack(alignment: .topTrailing) {
                    RoomScene()
                    SpeechBubble(text: model.speech, speaker: model.companion.name)
                        .padding(10)
                }
                .animation(.easeInOut(duration: 0.25), value: model.speech)
                .padding(.horizontal, 12)
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            TabView(selection: $model.tab) {
                FocusView()
                    .tabItem { Label("Focus", systemImage: "timer") }
                    .tag(AppTab.focus)
                RoomView()
                    .tabItem { Label("Room", systemImage: "house") }
                    .tag(AppTab.room)
                JourneyView()
                    .tabItem { Label("Journey", systemImage: "chart.bar") }
                    .tag(AppTab.journey)
            }
            .tint(Theme.accent)
        }
        .background(Theme.surface)
        .animation(.easeInOut(duration: 0.25), value: keyboardVisible)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            keyboardVisible = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            keyboardVisible = false
        }
        .sheet(item: $model.reward) { reward in
            CompleteSheet(reward: reward)
        }
        .sheet(isPresented: $model.showPlus) {
            PlusPaywall()
        }
        .fullScreenCover(isPresented: Binding(
            get: { !model.state.introSeen },
            set: { presented in if !presented { model.state.introSeen = true } }
        )) {
            IntroView()
        }
        .onChange(of: model.state) {
            model.save()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                model.tick()
                model.refreshWidgets()
                // Purchases can change while the app is away (a restore, a trial ending).
                if store.isReady {
                    Task { await store.refreshPurchases() }
                }
            }
        }
        .task {
            await store.start()
        }
        // If a friend's purchase is refunded, Maple takes the cushion back.
        .onChange(of: store.purchasedIDs) { keepChosenFriendOwned() }
        .onChange(of: store.isReady) { keepChosenFriendOwned() }
        .task {
            // The companion says something now and then while idle.
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(14))
                model.chatter()
            }
        }
    }

    private func keepChosenFriendOwned() {
        // Screenshot mode shows Plus content without a subscription.
        guard store.isReady, !AppModel.isScreenshotMode else { return }
        if !store.owns(model.companion) {
            model.state.chosenCompanion = nil
        }
        if !store.hasPlus {
            model.dropPlusContent()
        }
    }
}

#Preview {
    RootView()
        .environment(AppModel())
        .environment(Store())
}
