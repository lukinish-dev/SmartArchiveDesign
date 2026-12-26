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

struct ControlSurface<S: Shape>: ViewModifier {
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
    @State private var showingUpload = false
    @State private var filters = ArchiveFilters()
    @State private var favorites = DemoDocument.favorites
    @State private var editFavorites = false
    @State private var rotation = 0.0

    private var dark: Bool { scheme == .dark }
    private var hasText: Bool { !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        TabView(selection: $tab) {
            ForEach(ArchiveTab.allCases, id: \.self) { item in
                Tab(item.rawValue, systemImage: item.icon, value: item) {
                    NavigationStack {
                        page(item)
                            .toolbar(.hidden, for: .navigationBar)
                            .navigationDestination(for: DemoDocument.self) { document in
                                DocumentDetails(document: document, accent: accent)
                            }
                    }
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        if tab == item {
                            composer
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                        }
                    }
                    .toolbar(composing ? .hidden : .visible, for: .tabBar)
                }
            }
        }
        .tint(accent)
        .sheet(isPresented: $editFavorites) {
            FavoritesOrder(documents: $favorites)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingUpload) {
            UploadOptions(accent: accent)
                .presentationDetents(type.isAccessibilitySize ? [.large] : [.fraction(0.55), .large])
                .presentationDragIndicator(.visible)
        }
        .alert(notice ?? "", isPresented: Binding(
            get: { notice != nil }, set: { if !$0 { notice = nil } }
        )) {
            Button("Закрыть", role: .cancel) {}
        } message: {
            Text("Это макет. Данные не отправляются, архив не меняется.")
        }
    }

    private func page(_ item: ArchiveTab) -> some View {
        let content = ScrollView {
            if item == .home {
                dashboard
            } else if item == .documents {
                DocumentRows(filters: $filters)
            } else {
                ContentUnavailableView(item.rawValue, systemImage: item.icon,
                    description: Text("Этот раздел пока недоступен в демоверсии."))
                    .padding(.top, 56)
            }
        }
        .id(item == .documents ? filters : ArchiveFilters())
        .scrollDismissesKeyboard(.interactively)

        return Group {
            if #available(iOS 26, *) {
                content
                    .safeAreaBar(edge: .top, spacing: 0) { topBar(item) }
                    .scrollEdgeEffectStyle(.soft, for: .top)
            } else {
                content.safeAreaInset(edge: .top, spacing: 0) {
                    topBar(item).background(.thinMaterial, ignoresSafeAreaEdges: .top)
                }
            }
        }
        .background {
            ZStack {
                (dark ? Color(red: 0.035, green: 0.065, blue: 0.08) : Color.white)
                Aurora().opacity(0.36)
            }.ignoresSafeArea()
        }
    }

    private func topBar(_ item: ArchiveTab) -> some View {
        VStack(spacing: 0) {
            header(item)
            if item == .documents {
                DocumentFilters(filters: $filters, accent: accent)
            }
        }
    }

    private func header(_ item: ArchiveTab) -> some View {
        HStack(spacing: 10) {
            ArchiveMark()
                .stroke(accent, style: .init(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
                .frame(width: 38, height: 38)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(item == .home ? "Мой архив" : item.rawValue).font(.title3.bold()).accessibilityAddTraits(.isHeader)
                if !type.isAccessibilitySize && item != .more {
                    Text(item == .documents ? "Документы и оригиналы" : "Всё важное под рукой").font(.footnote).foregroundStyle(.secondary)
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
                    Button("Изменить") { composing = false; editFavorites = true }.font(.subheadline)
                        .frame(minHeight: 44)
                }
                FavoriteCards(documents: favorites)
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
            Button {
                composing = false
                showingUpload = true
            } label: {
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
            if composing {
                Button { composing = false } label: {
                    Image(systemName: "keyboard.chevron.compact.down")
                        .font(.system(size: 19, weight: .medium))
                        .frame(width: 46, height: 46).contentShape(Circle())
                }
                .modifier(ControlSurface(shape: Circle()))
                .accessibilityLabel("Скрыть клавиатуру")
            }
        }
        .buttonStyle(.plain)
    }
}

private struct UploadOptions: View {
    let accent: Color
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @State private var selection: String?

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Text("Загрузить документ")
                    .font(.title2.bold())
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 44, height: 44)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .modifier(ControlSurface(shape: Circle()))
                .accessibilityLabel("Закрыть")
            }
            .padding(.horizontal, 18)
            .padding(.top, 20).padding(.bottom, 10)

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("До 20 страниц за отправку. Остальные останутся в черновике, который вмещает до 200 страниц.")
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Для разделения документов ИИ проверит фрагменты текста до отправки оригиналов.")
                        .font(.footnote).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    source("Сканер Apple", symbol: "doc.viewfinder", tint: accent)
                    Text("Для ручного затвора нажмите «Авто» и выберите ручной режим. Перед сохранением проверьте порядок страниц.")
                        .font(.footnote).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 4)
                    source("Фото", symbol: "photo.on.rectangle.angled",
                           tint: scheme == .dark ? Color(red: 1, green: 0.53, blue: 0.69) : .pink)
                    source("Файлы", symbol: "folder.fill", tint: scheme == .dark ? .cyan : .blue)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 18).padding(.top, 4).padding(.bottom, 22)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .tint(accent)
        .alert(selection ?? "", isPresented: Binding(
            get: { selection != nil }, set: { if !$0 { selection = nil } }
        )) {
            Button("Закрыть", role: .cancel) {}
        } message: {
            Text("Демо интерфейса. Сканирование, выбор и отправка документов отключены.")
        }
    }

    private func source(_ title: String, symbol: String, tint: Color) -> some View {
        Button { selection = title } label: {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(tint)
                    .frame(width: 30)
                    .accessibilityHidden(true)
                Text(title).font(.body.weight(.semibold))
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.footnote.bold()).foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 18).padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 58)
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .modifier(ControlSurface(shape: RoundedRectangle(cornerRadius: 20, style: .continuous)))
    }
}
