import SwiftUI
import WidgetKit

/// Shows the message whose time has come from those `widget_gateway.dart` saved.
@main
struct MessageWidget: Widget {
  private var families: [WidgetFamily] {
    if #available(iOS 16.0, *) {
      return [.systemSmall, .systemMedium, .accessoryRectangular]
    }
    return [.systemSmall, .systemMedium]
  }

  var body: some WidgetConfiguration {
    // The kind is also in `widget_gateway.dart`.
    StaticConfiguration(kind: "MessageWidget", provider: MessageProvider()) { entry in
      MessageWidgetView(entry: entry)
    }
    .configurationDisplayName("Your message")
    .description("Changes at each message time.")
    .supportedFamilies(families)
  }
}

struct MessageEntry: TimelineEntry {
  let date: Date
  let title: String
  let body: String
  var link: URL?

  static let example = MessageEntry(
    date: Date(),
    title: "Trust the timing",
    body: "What is meant for you is already on its way.")

  /// Shown until the app has been opened once.
  static let empty = MessageEntry(
    date: Date(),
    title: "Angel Messages",
    body: "Open the app to see your message here.")
}

struct MessageProvider: TimelineProvider {
  private struct SavedMessage: Decodable {
    /// In milliseconds since 1970.
    let from: Double
    let title: String
    let body: String
    let link: String
  }

  func placeholder(in context: Context) -> MessageEntry { .example }

  func getSnapshot(in context: Context, completion: @escaping (MessageEntry) -> Void) {
    completion(context.isPreview ? .example : entries()[0])
  }

  /// The app asks for a new timeline when its messages change. Until then the
  /// last entry stays.
  func getTimeline(in context: Context, completion: @escaping (Timeline<MessageEntry>) -> Void) {
    completion(Timeline(entries: entries(), policy: .never))
  }

  /// The current message and the ones planned after it. Never empty.
  private func entries() -> [MessageEntry] {
    let defaults = UserDefaults(suiteName: "group.com.iGurgi.angelMessages")
    guard let json = defaults?.string(forKey: "messages"),
      let saved = try? JSONDecoder().decode([SavedMessage].self, from: Data(json.utf8)),
      !saved.isEmpty
    else { return [.empty] }
    let all = saved.map {
      MessageEntry(
        date: Date(timeIntervalSince1970: $0.from / 1000),
        title: $0.title,
        body: $0.body,
        link: URL(string: $0.link))
    }
    // If the clock was set back, nothing has started yet. Use the first one.
    let current = all.lastIndex { $0.date <= Date() } ?? 0
    return Array(all[current...])
  }
}

struct MessageWidgetView: View {
  let entry: MessageEntry

  @Environment(\.widgetFamily) private var family
  @Environment(\.colorScheme) private var colorScheme
  @Environment(\.dynamicTypeSize) private var textSize

  var body: some View {
    content
      .accessibilityElement(children: .combine)
      .widgetURL(entry.link)
  }

  @ViewBuilder
  private var content: some View {
    if family == .systemSmall || family == .systemMedium {
      onSky(homeScreen)
    } else if #available(iOS 17.0, *) {
      lockScreen.containerBackground(.clear, for: .widget)
    } else {
      lockScreen
    }
  }

  private var homeScreen: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(entry.title)
        .font(.system(.headline, design: .serif))
        .foregroundColor(colors.title)
        .minimumScaleFactor(0.7)
        .layoutPriority(1)
      // Very large text leaves no room for the body in the small size.
      if family == .systemMedium || !textSize.isAccessibilitySize {
        Text(entry.body)
          .font(.subheadline)
          .foregroundColor(colors.body)
          .minimumScaleFactor(0.8)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
  }

  /// The system chooses the colors here.
  private var lockScreen: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text(entry.title)
        .font(.headline)
        .lineLimit(1)
      Text(entry.body)
        .font(.caption)
        .lineLimit(2)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
  }

  @ViewBuilder
  private func onSky(_ content: some View) -> some View {
    let sky = LinearGradient(colors: colors.sky, startPoint: .top, endPoint: .bottom)
    if #available(iOS 17.0, *) {
      content.containerBackground(for: .widget) { sky }
    } else {
      content.padding().background(sky)
    }
  }

  private var colors: WidgetColors { colorScheme == .dark ? .night : .dawn }
}

/// The same colors as `lib/app/theme.dart`.
private struct WidgetColors {
  let sky: [Color]
  let title: Color
  let body: Color

  static let dawn = WidgetColors(
    sky: [Color(hex: 0xE3DFF8), Color(hex: 0xF6E8F1), Color(hex: 0xFFF2DB)],
    title: Color(hex: 0x1F1A3D),
    body: Color(hex: 0x4A4466))

  static let night = WidgetColors(
    sky: [Color(hex: 0x0A0D2C), Color(hex: 0x1A1A4A), Color(hex: 0x38275F)],
    title: Color(hex: 0xF0ECFF),
    body: Color(hex: 0xCDC6E6))
}

extension Color {
  fileprivate init(hex: UInt32) {
    self.init(
      red: Double(hex >> 16 & 0xFF) / 255,
      green: Double(hex >> 8 & 0xFF) / 255,
      blue: Double(hex & 0xFF) / 255)
  }
}
