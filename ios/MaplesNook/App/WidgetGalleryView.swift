#if DEBUG
import SwiftUI

/// Debug-only screen that draws the Home Screen and Lock Screen widgets with the data
/// the app saved for them. Launch the app with `-widgetGallery` to see it.
/// UI tests use it because they can't add widgets to the Home Screen.
struct WidgetGalleryView: View {
    private let saved = WidgetSnapshot.load()

    var body: some View {
        let snapshot = (saved ?? .empty).asOf(.now)
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Widget gallery").font(.title2.bold())
                Text(saved == nil ? "No saved data yet. Showing zeros." : "Showing the data the app saved for widgets.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Text("Small").font(.headline)
                tile(width: 158) { TodaySmallView(snapshot: snapshot) }

                Text("Medium").font(.headline)
                tile(width: 338) { TodayMediumView(snapshot: snapshot, date: .now) }

                Text("Lock Screen").font(.headline)
                HStack(spacing: 12) {
                    TodayCircularView(minutes: snapshot.todayMinutes)
                        .frame(width: 72, height: 72)
                    TodayRectangularView(snapshot: snapshot)
                        .frame(width: 170, height: 72)
                }
                .padding(12)
                .foregroundStyle(.white)
                .background(Color(white: 0.15), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .environment(\.colorScheme, .dark)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func tile<Content: View>(width: CGFloat, @ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(16)
            .frame(width: width, height: 158)
            .background(WidgetPalette.background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
    }
}
#endif
