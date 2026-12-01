import SwiftUI

@main
struct MaplesNookApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
        }
    }
}

struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var model = model

        VStack(spacing: 0) {
            HeaderBar()
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 10)

            ZStack(alignment: .topTrailing) {
                RoomScene()
                SpeechBubble(text: model.speech)
                    .padding(10)
            }
            .animation(.easeInOut(duration: 0.25), value: model.speech)
            .padding(.horizontal, 12)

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
        .sheet(item: $model.reward) { reward in
            CompleteSheet(reward: reward)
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
            if phase == .active { model.tick() }
        }
        .task {
            // Maple says something now and then while idle.
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(14))
                model.chatter()
            }
        }
    }
}

#Preview {
    RootView()
        .environment(AppModel())
}
