import SwiftUI

private enum ArchiveTab: String, CaseIterable {
    case home = "Главная", documents = "Документы", more = "Ещё"

    var icon: String {
        switch self {
        case .home: return "house"
        case .documents: return "folder"
        case .more: return "line.3.horizontal"
        }
    }
}

private struct ControlSurface<S: Shape>: ViewModifier {
    let shape: S
    @Environment(\.accessibilityReduceTransparency) private var opaque

    @ViewBuilder func body(content: Content) -> some View {
        if opaque {
            content.background(Color(uiColor: .secondarySystemGroupedBackground), in: shape)
        } else if #available(iOS 26, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content.background(.regularMaterial, in: shape)
                .shadow(color: .black.opacity(0.08), radius: 8, y: 3)
        }
    }
}

struct ArchiveHome: View {
    @Binding var theme: DemoTheme
    let accent: Color
    let leave: () -> Void
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var type
    @Environment(\.accessibilityReduceMotion) private var still
    @Environment(\.accessibilityReduceTransparency) private var opaque
    @FocusState private var composing: Bool
    @State private var tab = ArchiveTab.home
    @State private var draft = ""
    @State private var notice: String?
    @State private var rotation = 0.0

    private var dark: Bool { scheme == .dark }
    private var hasText: Bool { !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                if tab == .home {
                    dashboard
                } else {
                    ContentUnavailableView(tab.rawValue, systemImage: tab.icon,
                        description: Text("В этой демоверсии доступна только главная."))
                        .padding(.top, 56)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: 12) {
                    composer
                    if !composing { ArchiveNavigation(tab: $tab, accent: accent) }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
        }
        .background {
            ZStack {
                (dark ? Color(red: 0.035, green: 0.065, blue: 0.08) : Color.white)
                Aurora().opacity(0.36)
            }.ignoresSafeArea()
        }
        .alert(notice ?? "", isPresented: Binding(
            get: { notice != nil }, set: { if !$0 { notice = nil } }
        )) {
            Button("Закрыть", role: .cancel) {}
        } message: {
            Text("Это макет. Данные не отправляются, архив не меняется.")
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            ArchiveMark()
                .stroke(accent, style: .init(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
                .frame(width: 38, height: 38)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text("Мой архив").font(.title3.bold()).accessibilityAddTraits(.isHeader)
                if !type.isAccessibilitySize {
                    Text("Всё важное под рукой").font(.footnote).foregroundStyle(.secondary)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Spacer(minLength: 0)
            Button {
                withAnimation(still ? nil : .easeInOut(duration: 0.45)) { rotation += 360 }
                notice = "Обновление · Демо"
            } label: {
                Image(systemName: "arrow.clockwise").rotationEffect(.degrees(rotation))
                    .frame(width: 44, height: 44).contentShape(Circle())
            }
            .modifier(ControlSurface(shape: Circle()))
            .accessibilityLabel("Обновить")
            Menu {
                Picker("Тема", selection: $theme) {
                    ForEach(DemoTheme.allCases, id: \.self) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                Button("К экрану входа", systemImage: "rectangle.portrait.and.arrow.right") {
                    composing = false
                    leave()
                }
            } label: {
                Image(systemName: "person").frame(width: 44, height: 44).contentShape(Circle())
            }
            .modifier(ControlSurface(shape: Circle()))
            .accessibilityLabel("Профиль и тема")
        }
        .font(.system(size: 19, weight: .medium))
        .buttonStyle(.plain)
        .foregroundStyle(Color.primary)
        .padding(.horizontal, 16).padding(.vertical, 10)
    }

    private var dashboard: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label {
                        Text("Избранное")
                    } icon: {
                        Image(systemName: "bookmark.fill")
                            .foregroundStyle(dark ? Color(red: 1, green: 0.81, blue: 0.29)
                                                  : Color(red: 0.69, green: 0.45, blue: 0.01))
                    }
                    .font(.headline).accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 6)
                    Button("Изменить") {}.font(.subheadline).disabled(true)
                        .frame(minHeight: 44)
                }
                Text("Избранное пока недоступно.").foregroundStyle(.secondary)
            }
            VStack(alignment: .leading, spacing: 9) {
                Text("Последняя загрузка").font(.headline).accessibilityAddTraits(.isHeader)
                card("doc.text.fill", color: dark ? .cyan : .blue, "Последняя отправка", "Доставка")
            }
            VStack(alignment: .leading, spacing: 9) {
                Text("Требует решения").font(.headline).accessibilityAddTraits(.isHeader)
                Button { notice = "Предложения персон · Демо" } label: {
                    card("person.2.fill", color: dark ? Color(red: 0.75, green: 0.59, blue: 1) : .purple,
                         "Предложения персон", "Для подтверждения: 2", link: true)
                }.buttonStyle(.plain)
            }
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Text("Важные даты").font(.headline).accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 6)
                    Text("Планируется").font(.footnote).foregroundStyle(.secondary)
                }
                card("calendar", color: dark ? .orange : Color(red: 0.83, green: 0.34, blue: 0.02),
                     "Напоминания пока не подключены",
                     "Даты и сроки не подставляются автоматически.")
            }
            let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
            let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""
            Text("Демо · Версия \(version) (\(build))")
                .font(.footnote).foregroundStyle(.secondary).frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 24)
        .contentShape(Rectangle()).onTapGesture { composing = false }
    }

    private func card(_ icon: String, color: Color, _ title: String, _ detail: String, link: Bool = false) -> some View {
        let surface = dark ? Color(red: 0.135, green: 0.137, blue: 0.153) : Color.white
        return HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 21, weight: .medium))
                .foregroundStyle(color).frame(width: 28).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.body.weight(.semibold))
                Text(detail).font(.subheadline).foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if link {
                Image(systemName: "chevron.right").font(.footnote.bold())
                    .foregroundStyle(.secondary).accessibilityHidden(true)
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.horizontal, 15).padding(.vertical, 14)
        .background {
            RoundedRectangle(cornerRadius: 19, style: .continuous)
                .fill(surface.opacity(opaque ? 1 : 0.92))
                .shadow(color: Color.black.opacity(dark ? 0.14 : 0.055), radius: 10, y: 4)
        }
        .accessibilityElement(children: .combine)
    }

    private func send() {
        guard hasText else { return }
        composing = false
        notice = "Вопрос об архиве · Демо"
    }

    private var composer: some View {
        HStack(spacing: 9) {
            Button { composing = false; notice = "Добавить документ · Демо" } label: {
                Image(systemName: "plus").font(.system(size: 21, weight: .medium))
                    .frame(width: 46, height: 46).contentShape(Circle())
            }
            .modifier(ControlSurface(shape: Circle()))
            .accessibilityLabel("Добавить документ")
            TextField("Спросите об архиве", text: $draft, axis: .vertical)
                .textFieldStyle(.plain)
                .lineLimit(1...3)
                .focused($composing)
                .submitLabel(.send).onSubmit(send)
                .padding(.horizontal, 15).padding(.vertical, 9)
                .frame(maxWidth: .infinity, minHeight: 46)
                .modifier(ControlSurface(shape: RoundedRectangle(cornerRadius: 23, style: .continuous)))
            Button(action: send) {
                Image(systemName: "arrow.up").font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(hasText ? (dark ? Color.black : Color.white) : accent.opacity(0.48))
                    .frame(width: 46, height: 46)
                    .background(accent.opacity(hasText ? 1 : 0.10), in: Circle())
                    .contentShape(Circle())
            }
            .modifier(ControlSurface(shape: Circle()))
            .disabled(!hasText)
            .accessibilityLabel("Отправить вопрос")
        }
        .buttonStyle(.plain)
    }
}

// The rail and the lens are siblings so that the rail does not flatten the moving glass.
private struct ArchiveNavigation: View {
    @Binding var tab: ArchiveTab
    let accent: Color
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var still
    @Environment(\.accessibilityReduceTransparency) private var opaque
    @Environment(\.layoutDirection) private var direction
    @GestureState private var finger: CGFloat?

    private let tabs = ArchiveTab.allCases
    private var pressed: Bool { finger != nil }
    private var dark: Bool { scheme == .dark }
    private var selected: Int { tabs.firstIndex(of: tab) ?? 0 }

    var body: some View {
        GeometryReader { geo in
            let cell = max(1, geo.size.width / CGFloat(tabs.count))
            let position = finger ?? CGFloat(selected)
            let stretch = pressed && !still ? abs(position - position.rounded()) : 0
            let width = cell * (1 + stretch * 0.16)
            let height: CGFloat = pressed && !still ? 61 : 54
            let origin = position * cell + (cell - width) / 2
            let offset = direction == .rightToLeft ? -origin : origin

            ZStack(alignment: .leading) {
                Color.clear
                    .padding(5)
                    .modifier(ControlSurface(shape: Capsule()))
                    .padding(-5)
                lens
                    .frame(width: width, height: height)
                    .offset(x: offset)
                labels.foregroundStyle(dark ? Color.white : Color(white: 0.18))
                // Clip both glyph and caption to the actual position of the moving lens.
                labels.foregroundStyle(accent)
                    .mask(alignment: .leading) {
                        Capsule().frame(width: width, height: height)
                            .offset(x: offset)
                    }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Rectangle())
            .gesture(scrub(cell: cell))
            .animation(still ? nil : .spring(duration: 0.32, bounce: 0.15), value: pressed)
            .animation(still ? nil : .snappy(duration: 0.30), value: tab)
        }
        .frame(height: 54)
        .padding(5)
        .accessibilityRepresentation {
            HStack(spacing: 0) {
                ForEach(tabs, id: \.self) { item in
                    Button(item.rawValue) { tab = item }
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .accessibilityAddTraits(item == tab ? .isSelected : [])
                }
            }
        }
    }

    private var labels: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.self) { item in
                VStack(spacing: 4) {
                    Image(systemName: item.icon).font(.system(size: 20, weight: .medium))
                    Text(item.rawValue).font(.caption.weight(.semibold))
                        .lineLimit(1).minimumScaleFactor(0.78)
                }
                .frame(maxWidth: .infinity, minHeight: 54)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private var lens: some View {
        ZStack {
            if opaque {
                Capsule().fill(Color(white: dark ? 0.27 : 0.87))
            } else if #available(iOS 26, *) {
                Capsule().fill(Color.white.opacity(dark ? 0.09 : 0.32))
                    .glassEffect(.clear, in: Capsule())
            } else {
                Capsule().fill(.thinMaterial)
            }
        }
        .overlay {
            Capsule().strokeBorder(
                LinearGradient(colors: [.white.opacity(pressed ? 0.56 : 0.32), .white.opacity(0.05),
                                        .white.opacity(0.20)], startPoint: .topLeading, endPoint: .bottomTrailing),
                lineWidth: 0.8)
        }
        .shadow(color: .black.opacity(pressed ? 0.17 : 0.09), radius: pressed ? 7 : 3, y: 2)
    }

    private func scrub(cell: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($finger) { value, state, _ in
                state = position(for: value, cell: cell)
            }
            .onEnded { value in
                tab = tabs[Int(position(for: value, cell: cell).rounded())]
            }
    }

    // Keep the grab point when dragging the active tab from an edge.
    private func position(for value: DragGesture.Value, cell: CGFloat) -> CGFloat {
        let rtl = direction == .rightToLeft
        let last = CGFloat(tabs.count - 1)
        let start = value.startLocation.x / cell - 0.5
        let logicalStart = rtl ? last - start : start
        let travel = value.translation.width / cell * (rtl ? -1 : 1)
        let grab = logicalStart - CGFloat(selected)
        let correction = abs(grab) < 0.5 ? grab * max(0, 1 - abs(travel) * 2) : 0
        return min(last, max(0, logicalStart + travel - correction))
    }
}
