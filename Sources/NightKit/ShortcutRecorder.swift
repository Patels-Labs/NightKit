// SPDX-License-Identifier: MIT
import AppKit
import SwiftUI

/// The shortcut recorder (§7): the shortcut as bare keycaps; click, and a capsule reading "Press keys…" with an
/// ink light running around it listens. The next key down is offered to `record`, which says whether it took
/// it (a refused one beeps and keeps listening). ⌫ calls `clear` (false: it beeps); Esc keeps the old keys. The keys drop back in
/// and the new ones glint. While it listens nothing else in the app sees the keys, so the old shortcut can't fire.
/// Disabling it (its page left) stops listening; so does starting another.
public struct ShortcutRecorder: View {
    let caps: [String]
    let record: (NSEvent) -> Bool
    let clear: () -> Bool
    @State private var model = RecorderModel()
    @Environment(\.isEnabled) private var enabled

    public init(caps: [String], record: @escaping (NSEvent) -> Bool, clear: @escaping () -> Bool) {
        self.caps = caps
        self.record = record
        self.clear = clear
    }

    public var body: some View {
        Button { model.recording ? model.stop() : model.start(record: record, clear: clear) } label: {
            Group {
                if model.recording {
                    Text("Press keys…").nightText(.body).foregroundStyle(.secondary)
                        .padding(.horizontal, Space.s12)
                        .frame(height: Height.h24)
                        .overlay { RunningBorder() }
                        .transition(.opacity)
                } else {
                    KeycapRow(caps, dropsIn: model.started).transition(.opacity)
                }
            }
            .frame(minHeight: Height.h24)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .glint(trigger: model.recorded, in: RoundedRectangle(cornerRadius: Radius.xs, style: .continuous))
        .animation(Motion.quick.animation, value: model.recording)
        .help("Click, then press the new keys")
        .accessibilityLabel(model.recording ? "Press keys" : caps.joined(separator: " "))
        .accessibilityHint("Records a new shortcut")
        .onChange(of: enabled) { if !enabled { model.stop() } }
        .onDisappear { model.stop() }
    }
}

/// An ink light running once round the capsule every 1.2 s: the only loop the system allows.
/// Reduce Motion: a still ink border.
private struct RunningBorder: View {
    var body: some View {
        let ink = Ink.ink.color
        if Motion.reduced {
            Capsule().strokeBorder(ink, lineWidth: 1.5)
        } else {
            TimelineView(.animation) { t in
                let turn = t.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1.2) / 1.2
                Capsule().strokeBorder(AngularGradient(stops: [.init(color: ink.opacity(0), location: 0.6), .init(color: ink, location: 0.85),
                                                               .init(color: ink.opacity(0), location: 1)],
                                                       center: .center, angle: .degrees(turn * 360)), lineWidth: 1.5)
            }
        }
    }
}

@MainActor @Observable
private final class RecorderModel {
    var recording = false
    /// Has listened at least once: from then on the keys drop back in when it stops.
    var started = false
    /// Counts recordings, for the glint.
    var recorded = 0
    @ObservationIgnored private var monitor: Any?
    /// The one listening, so starting another stops it.
    @ObservationIgnored private static weak var active: RecorderModel?

    func start(record: @escaping (NSEvent) -> Bool, clear: @escaping () -> Bool) {
        Self.active?.stop()
        Self.active = self
        started = true
        recording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] e in
            guard let self else { return e }
            switch Int(e.keyCode) {
            case 53: self.stop()                     // Esc
            case 51, 117: if !clear() { NSSound.beep() }; self.stop()  // ⌫, ⌦
            default:
                guard record(e) else { NSSound.beep(); return nil }
                self.stop()
                // Glint once the keys have landed.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { self.recorded += 1 }
            }
            return nil
        }
    }

    func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        recording = false
        if Self.active === self { Self.active = nil }
    }
}
