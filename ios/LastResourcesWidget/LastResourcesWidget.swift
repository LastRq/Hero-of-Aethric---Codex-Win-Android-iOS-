import WidgetKit
import SwiftUI

struct TowerEntry: TimelineEntry {
    let date: Date
    let towerName: String
    let towerFloor: Int
    let matActive: Bool
    let matName: String
    let matGuild: String
    let matTime: String
}

struct LastResourcesProvider: TimelineProvider {
    private let baseFloors = [35, 30, 25, 20, 15]
    private let towerNames = ["Torre de Selene", "Torre de Eos", "Torre de Oceanus", "Torre de Themis", "Torre de Prometheus"]

    private func computeHighestTower(at date: Date) -> (String, Int) {
        var comps = DateComponents()
        comps.year = 2023; comps.month = 12; comps.day = 7; comps.hour = 0
        comps.timeZone = TimeZone(secondsFromGMT: 0)
        let baseDate = Calendar(identifier: .gregorian).date(from: comps) ?? Date()
        let minutes35Days = 35.0 * 24.0 * 60.0
        let diff = date.timeIntervalSince(baseDate)
        var minutes = (abs(diff) / 60.0).truncatingRemainder(dividingBy: minutes35Days)
        if diff < 0 { minutes = minutes35Days - minutes }

        let day = Int(floor(minutes / 1440.0))
        let hour = Int(floor((minutes - Double(day) * 1440.0) / 60.0))
        let minute = Int(floor(minutes - Double(day) * 1440.0 - Double(hour) * 60.0))

        var point = 0
        if hour > 0 { point += 1 }
        if hour > 4 { point += 1 }
        if hour > 9 { point += 1 }
        if hour > 14 { point += 2 }
        if hour == 15 && minute <= 35 { point -= 1 }
        if hour > 19 { point += 1 }

        var bestName = towerNames[0]
        var bestFloor = 15
        for i in 0..<baseFloors.count {
            let raw = ((abs(baseFloors[i] - 15 + day * 6) + point) % 35) + 15
            let fl = (raw >= 48 || (raw == 15 && !(day % 35 == 0 && hour == 0))) ? 50 : raw
            if fl > bestFloor {
                bestFloor = fl
                bestName = towerNames[i]
            }
        }
        return (bestName, bestFloor)
    }

    private func buildEntry(at date: Date) -> TowerEntry {
        let (name, floor) = computeHighestTower(at: date)
        let defaults = UserDefaults(suiteName: "group.com.lastresources.app")
        return TowerEntry(
            date: date,
            towerName: name,
            towerFloor: floor,
            matActive: defaults?.bool(forKey: "mat_active") ?? false,
            matName: defaults?.string(forKey: "mat_name") ?? "Sin recordatorios",
            matGuild: defaults?.string(forKey: "mat_guild") ?? "",
            matTime: defaults?.string(forKey: "mat_time") ?? "--"
        )
    }

    func placeholder(in context: Context) -> TowerEntry {
        buildEntry(at: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (TowerEntry) -> Void) {
        completion(buildEntry(at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TowerEntry>) -> Void) {
        let now = Date()
        let entry = buildEntry(at: now)
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now.addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

struct LastResourcesWidgetView: View {
    var entry: TowerEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(entry.towerName)
                    .font(.headline)
                    .foregroundColor(Color(red: 0.94, green: 0.65, blue: 0.0))
                Spacer()
                Text("\(entry.towerFloor)/50F")
                    .font(.caption.bold())
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.yellow.opacity(0.2))
                    .cornerRadius(6)
            }
            if entry.matActive {
                Divider()
                Text(entry.matName).font(.subheadline.bold())
                Text("\(entry.matGuild) · \(entry.matTime)").font(.caption).foregroundColor(.secondary)
            }
        }
        .padding()
        .containerBackground(Color(red: 0.12, green: 0.12, blue: 0.12), for: .widget)
    }
}

@main
struct LastResourcesWidget: Widget {
    let kind: String = "LastResourcesWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LastResourcesProvider()) { entry in
            LastResourcesWidgetView(entry: entry)
        }
        .configurationDisplayName("LastResources")
        .description("Torres Celestiales y recordatorios de materiales.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
