import Charts
import SwiftUI

struct JourneyView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let streak = model.streak
        let week = model.weekTotals
        let tags = model.tagTotals
        let maxTag = max(tags.map(\.minutes).max() ?? 0, 1)

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    StatTile(value: model.todayMinutes, label: "min today")
                    StatTile(value: model.todaySessions.count,
                             label: model.todaySessions.count == 1 ? "round today" : "rounds today")
                    StatTile(value: streak.days, label: "day streak")
                }

                VStack(alignment: .leading, spacing: 10) {
                    Eyebrow("This week")
                    if week.allSatisfy({ $0.minutes == 0 }) {
                        Text("Finish your first round and it shows up here.")
                            .font(.subheadline)
                            .foregroundStyle(Theme.muted)
                    }
                    Chart(week) { day in
                        BarMark(x: .value("Day", day.label), y: .value("Minutes", day.minutes))
                            .foregroundStyle(day.isToday ? Theme.accent : Tones.rug.color)
                            .cornerRadius(6)
                            .annotation(position: .top) {
                                if day.minutes > 0 {
                                    Text("\(day.minutes)")
                                        .font(.caption2.bold())
                                        .foregroundStyle(Theme.muted)
                                }
                            }
                    }
                    .chartYAxis(.hidden)
                    .chartYScale(domain: 0...max(60, week.map(\.minutes).max() ?? 0))
                    .frame(height: 150)
                }
                .card()

                VStack(alignment: .leading, spacing: 10) {
                    Eyebrow("Where your focus went")
                    ForEach(tags) { item in
                        HStack(spacing: 10) {
                            Text(item.tag.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                                .frame(width: 70, alignment: .leading)
                            ProgressView(value: Double(item.minutes), total: Double(maxTag))
                                .tint(item.tag.color)
                            Text("\(item.minutes) min")
                                .font(.system(size: 13).monospacedDigit())
                                .foregroundStyle(Theme.muted)
                                .frame(width: 64, alignment: .trailing)
                        }
                        .foregroundStyle(Theme.ink)
                    }
                }
                .card()

                VStack(alignment: .leading, spacing: 8) {
                    Eyebrow("Gentle streak")
                    Text("Missed a day? \(model.companion.name) keeps your streak with a cozy pass.")
                        .font(.hand(17))
                        .foregroundStyle(Theme.ink)
                    Text(streak.passUsed ? "Cozy pass used on this streak." : "Your cozy pass is ready.")
                        .font(.subheadline.bold())
                        .foregroundStyle(Theme.accent)
                }
                .card()
            }
            .padding(16)
        }
        .background(Theme.surface)
    }
}

private struct StatTile: View {
    let value: Int
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("\(value)").font(.display(26).monospacedDigit()).foregroundStyle(Theme.ink)
            Text(label).font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.muted)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface2, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
