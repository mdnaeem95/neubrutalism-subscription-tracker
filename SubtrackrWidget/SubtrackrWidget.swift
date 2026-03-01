import WidgetKit
import SwiftUI

struct SubtrackrWidgetEntryView: View {
    @Environment(\.widgetFamily) var widgetFamily
    let entry: SubtrackrEntry

    var body: some View {
        switch widgetFamily {
        case .systemMedium:
            MediumWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

struct SubtrackrWidget: Widget {
    let kind = "SubtrackrWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SubtrackrProvider()) { entry in
            SubtrackrWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("SubTrack")
        .description("Track your subscription spending.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
