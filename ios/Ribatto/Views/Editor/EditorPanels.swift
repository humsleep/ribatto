import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

/// The tool's controls, in place of the tool bar. The timeline stays visible
/// above, so every change is seen against the clip.
struct EditorPanel: View {
    @ObservedObject var m: EditorModel
    @EnvironmentObject var store: SessionStore
    @AppStorage("rc_lang") private var lang = "en"
    let tool: EditorTool
    let session: Session?
    var onError: (String) -> Void
    /// "Use on every clip": the host saves what is pending, then applies.
    var onApplyAll: () -> Void
    @FocusState private var typing: Bool
    @State private var importing = false
    @State private var photo: PhotosPickerItem?
    @State private var contentHeight: CGFloat = 120

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(L.s(tool.label, lang)).font(.headline)
                    .foregroundStyle(Theme.primaryText)
                Spacer()
                Button {
                    typing = false
                    m.checkpoint()
                    m.tool = nil
                } label: {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.primaryText)
                        .frame(width: 32, height: 32)
                        .background(Theme.surfaceHigh, in: Circle())
                }
                .accessibilityLabel(L.s("done", lang))
            }
            .padding(.horizontal, 16)
            .frame(height: 48)
            // As tall as the controls, scrolling once they outgrow the cap
            // (large text): a fixed height left a two-option panel half empty,
            // and no cap ran the text panel off the bottom of the screen.
            ScrollView {
                padded.onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
            }
            .frame(height: min(max(contentHeight, 44), 230))
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Theme.surface, in: UnevenRoundedRectangle(topLeadingRadius: 20, topTrailingRadius: 20))
    }

    private var padded: some View {
        content
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var content: some View {
        switch tool {
        case .fx: fxPanel
        case .text: textPanel
        case .trim: trimPanel
        case .frame: framePanel
        case .speed: speedPanel
        case .look: lookPanel
        case .zoom: zoomPanel
        case .sound: soundPanel
        case .background:
            EditorSegmented(selection: binding(\.look.backdrop),
                            options: [(Backdrop.blur, L.s("backdrop_blur", lang)),
                                      (Backdrop.black, L.s("backdrop_black", lang))])
        case .split: EmptyView()
        }
    }

    /// Writes the draft and makes the tap one undo step.
    private func binding<T>(_ key: WritableKeyPath<EditDraft, T>) -> Binding<T> {
        Binding(get: { m.draft[keyPath: key] },
                set: { m.draft[keyPath: key] = $0; m.checkpoint() })
    }

    // MARK: Text

    @ViewBuilder private var textPanel: some View {
        // Each panel binding falls back to the value it was drawn with: deleting the
        // last item re-reads it once before the panel goes (min(i, count - 1) was -1).
        if let i = m.selectedImage {
            let picNow = m.draft.images[i]
            let pic = Binding(get: { m.draft.images.indices.contains(i) ? m.draft.images[i] : picNow },
                              set: { if m.draft.images.indices.contains(i) { m.draft.images[i] = $0 } })
            VStack(alignment: .leading, spacing: 12) {
                fxBack("text_photo")
                HStack(spacing: 10) {
                    Image(systemName: "photo").foregroundStyle(Theme.secondaryText)
                    Slider(value: pic.size, in: 0.3...3) { editing in if !editing { m.checkpoint() } }
                        .tint(.white)
                        .accessibilityLabel(L.s("size", lang))
                    Image(systemName: "photo.fill").foregroundStyle(Theme.secondaryText)
                }
                Button {
                    Task { if !(await m.toggleCutout()) { onError(L.s("cutout_failed", lang)) } }
                } label: {
                    HStack(spacing: 8) {
                        if m.cutting { ProgressView().tint(.white) }
                        else { Image(systemName: "person.crop.rectangle.badge.plus") }
                        Text(L.s("photo_cutout", lang))
                    }
                    .font(.subheadline.weight(.semibold))
                    .chip(active: pic.wrappedValue.original != nil)
                }
                .buttonStyle(.plain)
                .disabled(m.cutting)
                .accessibilityAddTraits(pic.wrappedValue.original != nil ? .isSelected : [])
                Text(L.s("photo_hint", lang)).font(.caption).foregroundStyle(Theme.tertiaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else if let i = m.selectedSubtitle {
            let subNow = m.draft.subtitles[i]
            let sub = Binding(get: { m.draft.subtitles.indices.contains(i) ? m.draft.subtitles[i] : subNow },
                              set: { if m.draft.subtitles.indices.contains(i) { m.draft.subtitles[i] = $0 } })
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    // Vertical, so Return starts a second line.
                    TextField(L.s("ed_type_here", lang), text: sub.caption.text, axis: .vertical)
                        .lineLimit(1...3)
                        .focused($typing)
                        .onChange(of: typing) { _, on in if !on { m.checkpoint() } }
                        .padding(.horizontal, 12).padding(.vertical, 9).frame(minHeight: 40)
                        .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 10))
                    Button(role: .destructive) { m.deleteSelection() } label: {
                        Image(systemName: "trash").frame(width: 40, height: 40)
                            .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .foregroundStyle(Theme.danger)
                    .accessibilityLabel(L.s("delete", lang))
                }
                row(L.s("font", lang)) {
                    ForEach(CaptionFont.allCases) { f in
                        Button { sub.wrappedValue.caption.font = f; m.checkpoint() } label: {
                            Text(L.s("font_" + f.rawValue, lang))
                                .font(f.font(size: 15))
                                .chip(active: sub.wrappedValue.caption.font == f)
                        }
                        .buttonStyle(.plain)
                    }
                }
                row(L.s("color", lang)) {
                    ForEach(CaptionColor.allCases) { c in
                        let on = sub.wrappedValue.caption.color == c
                        Button { sub.wrappedValue.caption.color = c; m.checkpoint() } label: {
                            Circle().fill(c.swiftUI).frame(width: 30, height: 30)
                                .overlay(Circle().strokeBorder(.white.opacity(0.25), lineWidth: 1))
                                .padding(3)
                                .overlay(Circle().strokeBorder(on ? Theme.accent : .clear, lineWidth: 2))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(c.rawValue)
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
                EditorSegmented(selection: sub.caption.style.onSet { m.checkpoint() },
                                options: [(CaptionStyle.plain, L.s("style_plain", lang)),
                                          (.bar, L.s("style_bar", lang)),
                                          (.accent, L.s("style_accent", lang)),
                                          (.outline, L.s("style_outline", lang))])
                EditorSegmented(selection: sub.anim.onSet { m.checkpoint() },
                                options: [(TextAnim?.none, L.s("anim_none", lang)),
                                          (.fade, L.s("anim_fade", lang)),
                                          (.pop, L.s("anim_pop", lang)),
                                          (.slide, L.s("anim_slide", lang))])
                    .accessibilityLabel(L.s("anim_title", lang))
                HStack(spacing: 10) {
                    Image(systemName: "textformat.size.smaller").foregroundStyle(Theme.secondaryText)
                    Slider(value: sub.caption.size, in: 0.6...3) { editing in
                        if !editing { m.checkpoint() }
                    }
                    .tint(.white)
                    .accessibilityLabel(L.s("size", lang))
                    Image(systemName: "textformat.size.larger").foregroundStyle(Theme.secondaryText)
                }
                Text(L.s("drag_hint", lang)).font(.caption).foregroundStyle(Theme.tertiaryText)
            }
            .onAppear {
                if sub.wrappedValue.caption.text == L.s("ed_type_here", lang) {
                    sub.wrappedValue.caption.text = ""
                    typing = true
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    addButton(L.s("subs_add", lang), "plus") { m.addSubtitle(placeholder: L.s("ed_type_here", lang)) }
                    addButton(L.s("text_name", lang), "person.text.rectangle") {
                        m.addNameTag(placeholder: L.s("ed_type_here", lang))
                    }
                }
                HStack(spacing: 8) {
                    PhotosPicker(selection: $photo, matching: .images) {
                        Label(L.s("text_photo", lang), systemImage: "photo.badge.plus")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 24)
                    }
                    .rcSecondary()
                    Button {
                        Task {
                            do { _ = try await m.autoCaptions(lang: lang) } catch {
                                switch error as? AutoCaptions.Failure {
                                case .denied: onError(L.s("auto_denied", lang))
                                case .unavailable: onError(L.s("auto_unavailable", lang))
                                case .nothingHeard: onError(L.s("auto_none", lang))
                                default: onError(L.s("auto_failed", lang))
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            if m.captioning { ProgressView().tint(.white) }
                            else { Image(systemName: "captions.bubble") }
                            Text(L.s("auto_captions", lang))
                        }
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 24)
                    }
                    .rcSecondary()
                    .disabled(m.captioning)
                }
                .onChange(of: photo) { _, item in
                    guard let item else { return }
                    photo = nil
                    Task {
                        let data = try? await item.loadTransferable(type: Data.self)
                        if !(data.map { m.addPicture($0) } ?? false) { onError(L.s("photo_failed", lang)) }
                    }
                }
                Text(L.s("auto_note", lang)).font(.caption).foregroundStyle(Theme.tertiaryText)
                    .fixedSize(horizontal: false, vertical: true)
                row(L.s("text_sticker", lang)) {
                    ForEach(["🔥", "👏", "💪", "🎯", "💥", "⭐️", "😂", "😱", "🎾", "🏸", "🏓"], id: \.self) { e in
                        Button { m.addSticker(e) } label: {
                            Text(e).font(.title2).frame(width: 44, height: 44)
                                .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
                // The way in for VoiceOver, where the bars cannot be tapped.
                ForEach(m.draft.subtitles) { s in
                    Button {
                        m.selection = .subtitle(s.id)
                        m.scrub(to: s.start, exact: true)
                    } label: {
                        HStack {
                            Text(s.caption.text.isEmpty ? L.s("subs_new", lang) : s.caption.text)
                                .foregroundStyle(Theme.primaryText).lineLimit(1)
                            Spacer()
                            Text(timecode(m.clock(s.start))).monospacedDigit()
                                .foregroundStyle(Theme.tertiaryText)
                        }
                        .padding(.horizontal, 12).frame(minHeight: 40)
                        .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func row<C: View>(_ title: String, @ViewBuilder _ items: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption).foregroundStyle(Theme.tertiaryText)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) { items() }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    private func addButton(_ title: String, _ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 24)
        }
        .rcSecondary()
    }

    // MARK: Trim

    private var trimPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            stepper(L.s("trim_start", lang), value: \.start,
                    range: m.lower...max(m.lower, m.draft.end - m.minClip))
            stepper(L.s("trim_end", lang), value: \.end,
                    range: min(m.upper, m.draft.start + m.minClip)...m.upper)
            HStack {
                Text(L.s("length", lang)).font(.caption).foregroundStyle(Theme.secondaryText)
                Spacer()
                Text(fmtDur(m.duration)).font(.subheadline.monospacedDigit().weight(.semibold))
            }
            if !m.hits.isEmpty {
                addButton(L.s("trim_fit_hits", lang), "arrow.right.and.line.vertical.and.arrow.left") {
                    m.fitToHits()
                }
            }
            Text(L.s("trim_ticks_hint", lang)).font(.caption).foregroundStyle(Theme.tertiaryText)
        }
    }

    private func stepper(_ title: String, value: WritableKeyPath<EditDraft, Double>,
                         range: ClosedRange<Double>) -> some View {
        Stepper {
            HStack {
                Text(title).font(.subheadline).foregroundStyle(Theme.secondaryText)
                Spacer()
                Text(fmtPos(m.draft[keyPath: value])).font(.subheadline.monospacedDigit())
            }
        } onIncrement: {
            nudge(value, by: 0.25, in: range)
        } onDecrement: {
            nudge(value, by: -0.25, in: range)
        }
    }

    private func nudge(_ key: WritableKeyPath<EditDraft, Double>, by d: Double, in range: ClosedRange<Double>) {
        m.draft[keyPath: key] = min(max(m.draft[keyPath: key] + d, range.lowerBound), range.upperBound)
        m.checkpoint()
        m.scrub(to: key == \EditDraft.end ? m.draft.end - 0.05 : m.draft.start, exact: true)
    }

    // MARK: Speed

    private var speedPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                ForEach([0.5, 0.75, 1.0, 1.5, 2.0], id: \.self) { v in
                    Button { binding(\.speed).wrappedValue = v } label: {
                        Text(v == 0.75 ? "0.75×" : String(format: "%g×", v))
                            .font(.subheadline.monospacedDigit().weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .chip(active: m.draft.speed == v)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(m.draft.speed == v ? .isSelected : [])
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            HStack {
                Text(L.s("length", lang)).font(.caption).foregroundStyle(Theme.secondaryText)
                Spacer()
                Text(fmtDur(m.duration)).font(.subheadline.monospacedDigit().weight(.semibold))
            }
            if m.draft.speed < 1 {
                Text(L.s("speed_hint", lang)).font(.caption).foregroundStyle(Theme.tertiaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Look

    private var lookPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(ClipFilter.allCases) { f in
                        let on = m.draft.look.filter == f
                        Button { binding(\.look.filter).wrappedValue = f } label: {
                            VStack(spacing: 6) {
                                Group {
                                    if let cg = m.lookThumbs[f] {
                                        Image(decorative: cg, scale: 1).resizable().scaledToFill()
                                    } else {
                                        Theme.surfaceHigh
                                    }
                                }
                                .frame(width: 64, height: 64)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .padding(2)
                                .overlay(RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(on ? Theme.accent : .clear, lineWidth: 2))
                                Text(L.s("filter_" + f.rawValue, lang))
                                    .font(.caption.weight(on ? .semibold : .regular))
                                    .foregroundStyle(on ? Theme.primaryText : Theme.tertiaryText)
                                    .lineLimit(1)
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            adjust("adj_brightness", "sun.max", \.look.brightness)
            adjust("adj_contrast", "circle.lefthalf.filled", \.look.contrast)
            adjust("adj_saturation", "drop", \.look.saturation)
            adjust("adj_warmth", "thermometer.medium", \.look.warmth)
            level
            HStack(spacing: 8) {
                Button { binding(\.look.flip).wrappedValue.toggle() } label: {
                    Label(L.s("adj_flip", lang), systemImage: "arrow.left.and.right.righttriangle.left.righttriangle.right")
                        .font(.subheadline.weight(.semibold))
                        .chip(active: m.draft.look.flip)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(m.draft.look.flip ? .isSelected : [])
                if m.draft.look.adjusted || m.draft.look.tilt != 0 {
                    Button {
                        m.draft.look.brightness = 0; m.draft.look.contrast = 0
                        m.draft.look.saturation = 0; m.draft.look.warmth = 0
                        m.draft.look.tilt = 0
                        m.checkpoint()
                    } label: {
                        Text(L.s("reset", lang)).font(.subheadline.weight(.semibold)).chip(active: false)
                    }
                    .buttonStyle(.plain)
                }
            }
            Button(action: onApplyAll) {
                Label(L.s("look_apply_all", lang), systemImage: "square.stack.3d.down.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.primaryText)
            }
            .buttonStyle(.plain)
        }
    }

    /// Straighten, −10…10°, snapping to level with a tick as it lands there.
    private var level: some View {
        let tilt = m.draft.look.tilt
        let set: (Double) -> Void = { v in
            let snapped = abs(v) < 0.3 ? 0 : (v * 10).rounded() / 10
            if snapped == 0 && m.draft.look.tilt != 0 { UISelectionFeedbackGenerator().selectionChanged() }
            m.draft.look.tilt = snapped
        }
        return HStack(spacing: 10) {
            Image(systemName: "level").foregroundStyle(Theme.secondaryText).frame(width: 22)
                .accessibilityHidden(true)
            Slider(value: Binding(get: { tilt }, set: set), in: -10...10) { editing in
                m.leveling = editing
                if !editing { m.checkpoint() }
            }
            .tint(tilt != 0 ? Theme.accent : .white)
            .accessibilityLabel(L.s("adj_level", lang))
            .accessibilityValue(String(format: "%+.1f°", tilt))
            .accessibilityAdjustableAction { dir in
                switch dir {
                case .increment: set(min(10, tilt + 0.5)); m.checkpoint()
                case .decrement: set(max(-10, tilt - 0.5)); m.checkpoint()
                @unknown default: break
                }
            }
            Text(String(format: "%+.1f°", tilt))
                .font(.caption.monospacedDigit()).foregroundStyle(Theme.secondaryText)
                .frame(width: 44, alignment: .trailing)
                .accessibilityHidden(true)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    /// One manual adjustment, −1…1 around the preset.
    private func adjust(_ title: String, _ icon: String,
                        _ key: WritableKeyPath<EditDraft, Double>) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundStyle(Theme.secondaryText).frame(width: 22)
                .accessibilityHidden(true)
            Slider(value: Binding(get: { m.draft[keyPath: key] },
                                  set: { m.draft[keyPath: key] = abs($0) < 0.04 ? 0 : $0 }),
                   in: -1...1) { editing in if !editing { m.checkpoint() } }
                .tint(.white)
                .accessibilityLabel(L.s(title, lang))
            Text(String(format: "%+.0f", m.draft[keyPath: key] * 100))
                .font(.caption.monospacedDigit()).foregroundStyle(Theme.secondaryText)
                .frame(width: 38, alignment: .trailing)
                .accessibilityHidden(true)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    // MARK: Effects

    /// One-tap moves aimed at the strike nearest the playhead; a move that is
    /// selected shows its own controls instead.
    @ViewBuilder private var fxPanel: some View {
        if let i = m.selectedSpan {
            let spanNow = m.draft.spans[i]
            let span = Binding(get: { m.draft.spans.indices.contains(i) ? m.draft.spans[i] : spanNow },
                               set: { if m.draft.spans.indices.contains(i) { m.draft.spans[i] = $0; m.checkpoint() } })
            VStack(alignment: .leading, spacing: 12) {
                fxBack(span.wrappedValue.hold != nil ? "fx_freeze" : "fx_slow")
                if span.wrappedValue.hold != nil {
                    EditorSegmented(selection: Binding(get: { span.wrappedValue.hold ?? 1.5 },
                                                       set: { span.wrappedValue.hold = $0 }),
                                    options: [1.0, 1.5, 2.0, 3.0].map { ($0, String(format: "%g s", $0)) })
                        .accessibilityLabel(L.s("fx_hold", lang))
                } else {
                    EditorSegmented(selection: span.rate,
                                    options: [(0.25, "0.25×"), (0.5, "0.5×"), (0.75, "0.75×")])
                    Text(L.s("speed_hint", lang)).font(.caption).foregroundStyle(Theme.tertiaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        } else if let i = m.selectedMark {
            let markNow = m.draft.marks[i]
            let mark = Binding(get: { m.draft.marks.indices.contains(i) ? m.draft.marks[i] : markNow },
                               set: { if m.draft.marks.indices.contains(i) { m.draft.marks[i] = $0 } })
            VStack(alignment: .leading, spacing: 12) {
                fxBack("fx_freeze")
                EditorSegmented(selection: mark.kind.onSet { m.checkpoint() },
                                options: [(Mark.Kind.ring, L.s("fx_ring", lang)),
                                          (.arrow, L.s("fx_arrow", lang))])
                HStack(spacing: 10) {
                    Image(systemName: "circle.dotted").foregroundStyle(Theme.secondaryText)
                    Slider(value: mark.size, in: 0.5...2.5) { editing in if !editing { m.checkpoint() } }
                        .tint(.white)
                        .accessibilityLabel(L.s("size", lang))
                    Image(systemName: "circle").foregroundStyle(Theme.secondaryText)
                }
                Text(L.s("fx_drag_hint", lang)).font(.caption).foregroundStyle(Theme.tertiaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            VStack(alignment: .leading, spacing: 10) {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible())], spacing: 8) {
                    fxButton("fx_punch", "plus.magnifyingglass", on: false) { m.addPunchIn() }
                    fxButton("fx_slow", "tortoise", on: false) { m.addSlowMo() }
                    fxButton("fx_freeze", "pause.circle", on: false) { m.addFreeze() }
                    fxButton("fx_replay", "arrow.counterclockwise", on: m.draft.replay != nil) { m.toggleReplay() }
                }
                Text(L.s("fx_hint", lang)).font(.caption).foregroundStyle(Theme.tertiaryText)
                    .fixedSize(horizontal: false, vertical: true)
                // What is on the clip, for VoiceOver and for finding it again.
                ForEach(m.draft.spans) { s in
                    Button {
                        m.selection = .span(s.id)
                        m.scrub(to: s.start, exact: true)
                    } label: {
                        HStack {
                            Image(systemName: s.hold != nil ? "pause.circle" : "tortoise")
                            Text(L.s(s.hold != nil ? "fx_freeze" : "fx_slow", lang))
                                .foregroundStyle(Theme.primaryText).lineLimit(1)
                            Spacer()
                            Text(timecode(m.clock(s.start))).monospacedDigit()
                                .foregroundStyle(Theme.tertiaryText)
                        }
                        .foregroundStyle(Theme.secondaryText)
                        .padding(.horizontal, 12).frame(minHeight: 40)
                        .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func fxButton(_ title: String, _ icon: String, on: Bool,
                          action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon).font(.system(size: 17))
                    .foregroundStyle(on ? Theme.accent : Theme.primaryText)
                Text(L.s(title, lang)).font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.primaryText)
                    .lineLimit(2).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if on { Image(systemName: "checkmark").font(.caption.weight(.bold)).foregroundStyle(Theme.accent) }
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
            .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 12))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Back to the list of moves, and the selected one's bin.
    private func fxBack(_ title: String) -> some View {
        HStack {
            Button { m.selection = nil } label: {
                Label(L.s(title, lang), systemImage: "chevron.left")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.primaryText)
                    .frame(minHeight: 40)
            }
            .buttonStyle(.plain)
            Spacer()
            Button(role: .destructive) { m.deleteSelection() } label: {
                Image(systemName: "trash").frame(width: 40, height: 40)
                    .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 10))
            }
            .foregroundStyle(Theme.danger)
            .accessibilityLabel(L.s("delete", lang))
        }
    }

    // MARK: Sound

    /// The match's own level, and one added sound: a voiceover recorded over
    /// the clip, or a file.
    private var soundPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            EditorSegmented(selection: binding(\.look.volume),
                            options: [(1.0, L.s("sound_full", lang)), (0.4, L.s("sound_low", lang)),
                                      (0.0, L.s("sound_off", lang))])
            if m.recording {
                Button { m.stopRecording() } label: {
                    Label(L.s("voice_stop", lang), systemImage: "stop.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.danger)
                        .frame(maxWidth: .infinity, minHeight: 24)
                }
                .rcSecondary()
            } else if m.draft.voice != nil {
                HStack(spacing: 10) {
                    Image(systemName: "waveform").foregroundStyle(Theme.secondaryText)
                    Slider(value: Binding(get: { m.draft.voice?.volume ?? 1 },
                                          set: { m.draft.voice?.volume = $0 }),
                           in: 0...1.5) { editing in if !editing { m.checkpoint() } }
                        .tint(.white)
                        .accessibilityLabel(L.s("voice_volume", lang))
                    Button(role: .destructive) {
                        m.pause()
                        m.draft.voice = nil
                        m.checkpoint()
                    } label: {
                        Image(systemName: "trash").frame(width: 40, height: 40)
                            .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .foregroundStyle(Theme.danger)
                    .accessibilityLabel(L.s("delete", lang))
                }
            } else {
                HStack(spacing: 8) {
                    addButton(L.s("voice_record", lang), "mic") {
                        Task { if !(await m.startRecording()) { onError(L.s("voice_denied", lang)) } }
                    }
                    addButton(L.s("voice_import", lang), "waveform.badge.plus") { importing = true }
                }
                Text(L.s("voice_note", lang)).font(.caption).foregroundStyle(Theme.tertiaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.audio]) { result in
            if case .success(let url) = result, !m.importAudio(url) {
                onError(L.s("voice_failed", lang))
            }
        }
    }

    // MARK: Zoom

    /// The shape this clip is made in. The match's own choice first, then the
    /// two shapes people post to; picking the match's shape stores nothing.
    private var framePanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            frameRow(nil, L.s("frame_match", lang), m.matchFrame.label, "rectangle.on.rectangle")
            frameRow(OutputFrame.vertical.rawValue, "Instagram · Shorts", "9:16", "rectangle.portrait")
            frameRow(OutputFrame.landscape.rawValue, "YouTube", "16:9", "rectangle")
            Text(L.s("frame_clip_note", lang)).font(.caption).foregroundStyle(Theme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
            // A wide match in a tall frame sits small over blur until framed.
            if m.blurFill {
                addButton(L.s("ed_frame_compose", lang), "crop") { m.startFraming() }
            }
        }
    }

    private func frameRow(_ value: String?, _ title: String, _ detail: String, _ icon: String) -> some View {
        // By shape: with a 16:9 match, "YouTube" is that shape too.
        let on = value.map { m.frame == OutputFrame($0) } ?? (m.draft.frame == nil)
        return Button {
            m.pause()
            m.draft.frame = value.flatMap { OutputFrame($0) == m.matchFrame ? nil : $0 }
            m.checkpoint()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon).font(.system(size: 17))
                    .foregroundStyle(on ? Theme.accent : Theme.secondaryText)
                    .frame(width: 26)
                Text(title).font(.subheadline.weight(on ? .semibold : .regular))
                    .foregroundStyle(Theme.primaryText)
                Spacer(minLength: 6)
                Text(detail).font(.subheadline.monospacedDigit()).foregroundStyle(Theme.secondaryText)
                Image(systemName: on ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(on ? Theme.accent : Theme.tertiaryText)
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 12))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Jumps to the previous or next zoom key: the diamonds are small to hit.
    private func keyStep(after: Bool) -> some View {
        let k = m.neighbourKey(after: after)
        return Button { if let k { m.goToKey(k) } } label: {
            Image(systemName: after ? "chevron.right" : "chevron.left")
                .font(.body.weight(.semibold))
                .frame(width: 44, height: 50)
                .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 14))
        }
        .foregroundStyle(k == nil ? Theme.tertiaryText : Theme.primaryText)
        .disabled(k == nil)
        .accessibilityLabel(L.s(after ? "ed_key_next" : "ed_key_prev", lang))
    }

    private var zoomPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L.s("ed_zoom_hint", lang)).font(.caption).foregroundStyle(Theme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                Image(systemName: "minus.magnifyingglass").foregroundStyle(Theme.secondaryText)
                // The slider sets the key at the playhead, making one if needed:
                // the same thing a pinch on the preview does, for VoiceOver.
                Slider(value: Binding(get: { min(m.zoomNow, m.maxZoom) },
                                      set: { v in let i = m.keyAtPlayhead(); m.draft.zoomKeys[i].zoom = m.snappedZoom(v) }),
                       in: 1...m.maxZoom) { editing in if !editing { m.checkpoint() } }
                    .tint(.white)
                    .accessibilityLabel(L.s("edit_zoom", lang))
                    .accessibilityValue(String(format: "%.1f×", m.zoomNow))
                Image(systemName: "plus.magnifyingglass").foregroundStyle(Theme.secondaryText)
            }
            HStack(spacing: 10) {
                keyStep(after: false)
                // Filled when the playhead is on a key, like Edits and CapCut.
                if m.keyAtTime != nil {
                    Label(L.s("ed_key_here", lang), systemImage: "diamond.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 14))
                        .accessibilityElement(children: .combine)
                } else {
                    addButton(L.s("zoom_add", lang), "diamond") {
                        m.pause()
                        _ = m.keyAtPlayhead()
                        m.checkpoint()
                    }
                }
                keyStep(after: true)
                if m.selectedKey != nil {
                    Button(role: .destructive) { m.deleteSelection() } label: {
                        Image(systemName: "trash").frame(width: 50, height: 50)
                            .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .foregroundStyle(Theme.danger)
                    .accessibilityLabel(L.s("delete", lang))
                }
            }
            if m.approximateFraming {
                Text(L.s("ed_approx", lang)).font(.caption).foregroundStyle(Theme.tertiaryText)
            }
        }
    }
}

/// A choice between a few values. Grey, not volt: a segment is a choice, not
/// an action.
struct EditorSegmented<T: Hashable>: View {
    @Binding var selection: T
    let options: [(T, String)]

    var body: some View {
        HStack(spacing: 2) {
            ForEach(options, id: \.0) { value, title in
                let on = value == selection
                Button { selection = value } label: {
                    Text(title)
                        .font(.subheadline.weight(on ? .semibold : .regular))
                        .foregroundStyle(on ? Theme.primaryText : Theme.secondaryText)
                        .lineLimit(1).minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .background(on ? Color(white: 0.235) : .clear, in: RoundedRectangle(cornerRadius: 8))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(2)
        .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 10))
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

extension Binding {
    /// The same binding, calling `action` after each write.
    func onSet(_ action: @escaping () -> Void) -> Binding {
        Binding(get: { wrappedValue }, set: { wrappedValue = $0; action() })
    }
}
