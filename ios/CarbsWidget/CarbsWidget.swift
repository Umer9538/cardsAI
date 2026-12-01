import SwiftUI
import WidgetKit

/// The home-screen widget: today's calories left and a camera button.
///
/// The app writes the figures into the shared App Group whenever the diary
/// changes (`HomeWidgetBridge.publish` in Dart). A snapshot from an earlier
/// day is read as a fresh day — nothing eaten, the whole target left — so
/// the morning never opens on yesterday's total; the timeline also asks to
/// be rebuilt just after midnight for the same reason.
private let appGroup = "group.com.carbsai.app"

struct DayEntry: TimelineEntry {
  let date: Date
  let eaten: Int
  let target: Int
  let meals: Int
  /// The app's words, in its language (WidgetSnapshot.labels in Dart).
  var caption: String? = nil
  var mealsText: String? = nil
  var noneText: String? = nil
  var startText: String? = nil

  var left: Int { max(target - eaten, 0) }
}

struct DayProvider: TimelineProvider {
  func placeholder(in context: Context) -> DayEntry {
    DayEntry(date: Date(), eaten: 830, target: 2000, meals: 2)
  }

  func getSnapshot(in context: Context, completion: @escaping (DayEntry) -> Void) {
    completion(context.isPreview ? placeholder(in: context) : read(Date()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<DayEntry>) -> Void) {
    let now = Date()
    let midnight = Calendar.current.startOfDay(
      for: Calendar.current.date(byAdding: .day, value: 1, to: now)!)
    // Now, and a fresh day at midnight. The app reloads it on every change.
    completion(
      Timeline(
        entries: [read(now), read(midnight.addingTimeInterval(1))],
        policy: .after(midnight.addingTimeInterval(60))))
  }

  private func read(_ date: Date) -> DayEntry {
    let defaults = UserDefaults(suiteName: appGroup)
    let target = defaults?.integer(forKey: "target") ?? 0
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "yyyy-MM-dd"
    let fresh = defaults?.string(forKey: "day") == formatter.string(from: date)
    return DayEntry(
      date: date,
      eaten: fresh ? defaults?.integer(forKey: "eaten") ?? 0 : 0,
      target: target,
      meals: fresh ? defaults?.integer(forKey: "meals") ?? 0 : 0,
      caption: defaults?.string(forKey: "label_caption"),
      mealsText: fresh ? defaults?.string(forKey: "label_meals") : nil,
      noneText: defaults?.string(forKey: "label_none"),
      startText: defaults?.string(forKey: "label_start"))
  }
}

private let ground = Color(red: 0x12 / 255, green: 0x12 / 255, blue: 0x12 / 255)
private let orange = Color(red: 1, green: 0x5A / 255, blue: 0x16 / 255)
private let muted = Color(red: 0xC3 / 255, green: 0xC3 / 255, blue: 0xC3 / 255)

struct CarbsWidgetView: View {
  let entry: DayEntry
  @Environment(\.widgetFamily) private var family

  private var mealsLine: String {
    if entry.meals == 0 { return entry.noneText ?? "Nothing logged yet" }
    if let text = entry.mealsText { return text }
    return entry.meals == 1 ? "1 meal today" : "\(entry.meals) meals today"
  }

  var body: some View {
    let snap = Link(destination: URL(string: "carbsai://widget/snap?homeWidget")!) {
      ZStack {
        Circle().fill(orange)
        Image(systemName: "camera.fill")
          .font(.system(size: family == .systemSmall ? 16 : 20, weight: .semibold))
          .foregroundColor(.white)
      }
      .frame(
        width: family == .systemSmall ? 40 : 56,
        height: family == .systemSmall ? 40 : 56)
      .accessibilityLabel("Snap a meal")
    }

    let figures = VStack(alignment: .leading, spacing: 2) {
      if entry.target > 0 {
        Text(entry.left.formatted())
          .font(.system(size: family == .systemSmall ? 30 : 34, weight: .bold))
          .foregroundColor(.white)
          .minimumScaleFactor(0.6)
          .lineLimit(1)
        Text(entry.caption ?? "kcal left of \(entry.target.formatted())")
          .font(.system(size: 12))
          .foregroundColor(muted)
          .lineLimit(1)
          .minimumScaleFactor(0.8)
        Text(mealsLine)
          .font(.system(size: 12, weight: .medium))
          .foregroundColor(orange)
          .padding(.top, 4)
          .lineLimit(1)
      } else {
        Text("Carbs AI")
          .font(.system(size: 22, weight: .bold))
          .foregroundColor(.white)
        Text(entry.startText ?? "Open the app to start")
          .font(.system(size: 12))
          .foregroundColor(muted)
      }
    }

    Group {
      if family == .systemSmall {
        VStack(alignment: .leading) {
          figures
          Spacer(minLength: 0)
          HStack {
            Spacer()
            snap
          }
        }
      } else {
        HStack {
          figures
          Spacer()
          snap
        }
      }
    }
    .widgetURL(URL(string: "carbsai://widget/open?homeWidget"))
    .modifier(GroundBackground())
  }
}

/// iOS 17 draws a widget's background through `containerBackground`, and
/// without it the widget shows "Please adopt containerBackground API".
private struct GroundBackground: ViewModifier {
  func body(content: Content) -> some View {
    if #available(iOS 17.0, *) {
      content.containerBackground(ground, for: .widget)
    } else {
      content.padding().background(ground)
    }
  }
}

@main
struct CarbsWidget: Widget {
  let kind = "CarbsWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: DayProvider()) { entry in
      CarbsWidgetView(entry: entry)
    }
    .configurationDisplayName("Carbs AI")
    .description("Calories left today, and the camera one tap away.")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
