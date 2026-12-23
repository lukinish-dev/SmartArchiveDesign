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
    @Namespace private var selection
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
                    if !composing { navigation }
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
                    Label("Избранное", systemImage: "bookmark")
                        .font(.headline).accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 6)
                    Button("Изменить") {}.font(.subheadline).disabled(true)
                        .frame(minHeight: 44)
                }
                Text("Избранное пока недоступно.").foregroundStyle(.secondary)
            }
            VStack(alignment: .leading, spacing: 9) {
                Text("Последняя загрузка").font(.headline).accessibilityAddTraits(.isHeader)
                card("doc.text", "Последняя отправка", "Доставка")
            }
            VStack(alignment: .leading, spacing: 9) {
                Text("Требует решения").font(.headline).accessibilityAddTraits(.isHeader)
                Button { notice = "Предложения персон · Демо" } label: {
                    card("person.2", "Предложения персон", "Для подтверждения: 2", link: true)
                }.buttonStyle(.plain)
            }
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Text("Важные даты").font(.headline).accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 6)
                    Text("Планируется").font(.footnote).foregroundStyle(.secondary)
                }
                card("calendar", "Напоминания пока не подключены",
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

    private func card(_ icon: String, _ title: String, _ detail: String, link: Bool = false) -> some View {
        let surface = dark ? Color(red: 0.095, green: 0.155, blue: 0.168) : Color.white
        return HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 21, weight: .medium))
                .foregroundStyle(accent).frame(width: 28).accessibilityHidden(true)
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

    private var navigation: some View {
        HStack(spacing: 0) {
            ForEach(ArchiveTab.allCases, id: \.self) { item in
                let selected = item == tab
                Button {
                    withAnimation(still ? nil : .snappy(duration: 0.32)) { tab = item }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon).font(.system(size: 20, weight: .medium))
                        Text(item.rawValue).font(.caption.weight(.semibold))
                            .lineLimit(1).minimumScaleFactor(0.78)
                    }
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .foregroundStyle(selected ? accent : Color.secondary)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .contentShape(Capsule())
                    .background {
                        if selected {
                            Capsule().fill(Color.mint.opacity(dark ? 0.20 : 0.19))
                                .matchedGeometryEffect(id: "tab", in: selection)
                        }
                    }
                }
                .accessibilityLabel(item.rawValue)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .buttonStyle(.plain)
        .padding(5)
        .modifier(ControlSurface(shape: Capsule()))
    }
}
