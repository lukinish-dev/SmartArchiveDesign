import SwiftUI

@main
struct DesignApp: App {
    var body: some Scene {
        WindowGroup { Login() }
    }
}

struct Aurora: View {
    @Environment(\.accessibilityReduceMotion) var still
    @Environment(\.colorScheme) var scheme
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: still)) { tick in
            let phase = still ? 0.0 : tick.date.timeIntervalSinceReferenceDate * .pi / 12
            let x = Float(sin(phase * 2)) * 0.19
            let y = Float(cos(phase * 2)) * 0.17
            let dark = scheme == .dark
            let milk = dark ? Color(red: 0.055, green: 0.105, blue: 0.115) : Color(red: 1, green: 0.995, blue: 0.97)
            let mint = dark ? Color(red: 0.075, green: 0.25, blue: 0.215) : Color(red: 0.79, green: 0.97, blue: 0.90)
            let sky = dark ? Color(red: 0.08, green: 0.175, blue: 0.265) : Color(red: 0.85, green: 0.93, blue: 1)
            let jade = dark ? Color(red: 0.04, green: 0.335, blue: 0.275) : Color(red: 0.49, green: 0.84, blue: 0.73)
            let mesh: [SIMD2<Float>] = [
                [0,0], [0.5-y,0], [1,0],
                [0,0.5+x], [0.5+x,0.5+y], [1,0.5-x],
                [0,1], [0.5+y,1], [1,1]
            ]
            MeshGradient(width: 3, height: 3, points: mesh,
                         colors: [sky, milk, mint, mint, milk, sky, milk, jade, mint])
        }.ignoresSafeArea()
    }
}

struct ArchiveMark: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        // Keep the side walls behind the sheets, with one continuous front edge.
        p.addRoundedRect(in: CGRect(x: 6, y: 48, width: 88, height: 42),
                         cornerSize: CGSize(width: 9, height: 9))
        p.addRoundedRect(in: CGRect(x: 36, y: 62, width: 28, height: 10),
                         cornerSize: CGSize(width: 5, height: 5))
        p.move(to: CGPoint(x: 7, y: 53))
        p.addLine(to: CGPoint(x: 19, y: 32))
        p.move(to: CGPoint(x: 93, y: 53))
        p.addLine(to: CGPoint(x: 81, y: 32))

        p.move(to: CGPoint(x: 29, y: 19))
        p.addLine(to: CGPoint(x: 29, y: 15))
        p.addQuadCurve(to: CGPoint(x: 35, y: 9), control: CGPoint(x: 29, y: 9))
        p.addLine(to: CGPoint(x: 69, y: 9))
        p.addQuadCurve(to: CGPoint(x: 75, y: 15), control: CGPoint(x: 75, y: 9))
        p.addLine(to: CGPoint(x: 75, y: 28))

        p.move(to: CGPoint(x: 19, y: 48))
        p.addLine(to: CGPoint(x: 19, y: 26))
        p.addQuadCurve(to: CGPoint(x: 26, y: 19), control: CGPoint(x: 19, y: 19))
        p.addLine(to: CGPoint(x: 65, y: 19))
        p.addLine(to: CGPoint(x: 81, y: 34))
        p.addLine(to: CGPoint(x: 81, y: 48))
        p.move(to: CGPoint(x: 65, y: 19))
        p.addLine(to: CGPoint(x: 65, y: 31))
        p.addQuadCurve(to: CGPoint(x: 68, y: 34), control: CGPoint(x: 65, y: 34))
        p.addLine(to: CGPoint(x: 81, y: 34))
        p.move(to: CGPoint(x: 30, y: 34))
        p.addLine(to: CGPoint(x: 52, y: 34))
        return p.applying(.init(scaleX: rect.width / 100, y: rect.height / 100))
    }
}

private struct ActionStyle: ViewModifier {
    @ViewBuilder func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content.buttonStyle(.glass)
        } else {
            content.buttonStyle(.bordered)
        }
    }
}

enum DemoTheme: String, CaseIterable {
    case system, light, dark

    var scheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var title: String {
        switch self {
        case .system: return "Системная"
        case .light: return "Светлая"
        case .dark: return "Тёмная"
        }
    }
}

private struct Login: View {
    @AppStorage("demo.theme") private var theme: DemoTheme = .system
    @Environment(\.accessibilityReduceMotion) private var reducedMotion
    @Environment(\.dynamicTypeSize) private var textSize
    @Environment(\.colorScheme) var scheme
    #if targetEnvironment(simulator)
    @State private var home = ProcessInfo.processInfo.arguments.contains("-previewHome")
    #else
    @State private var home = false
    #endif
    @State private var returning = false
    @State private var password = false
    @State private var notice: String?
    @State private var email = "demo@example.invalid"
    @State private var secret = "sample"
    @FocusState private var focus: Field?
    enum Field { case email, secret }

    private var accent: Color {
        scheme == .dark ? Color(red: 0.37, green: 0.93, blue: 0.74) : Color(red: 0.01, green: 0.36, blue: 0.26)
    }

    var body: some View {
        Group {
            if home {
                ArchiveHome(theme: $theme, accent: accent) { home = false }
            } else {
                loginScreen
            }
        }
        .tint(accent)
        .preferredColorScheme(theme.scheme)
    }

    private func enterDemo() {
        focus = nil
        password = false
        email = "demo@example.invalid"
        secret = "sample"
        home = true
    }

    private var loginScreen: some View {
        NavigationStack {
            GeometryReader { geo in
                ScrollView {
                    VStack(spacing: 18) {
                        Spacer(minLength: 4)
                        if focus == nil {
                            ArchiveMark().stroke(accent, style: .init(lineWidth: 3.2, lineCap: .round, lineJoin: .round))
                                .frame(width: 86, height: 86).accessibilityHidden(true)
                        }
                        VStack(spacing: 8) {
                            Text("Умный архив").font(.largeTitle.bold())
                            if focus == nil {
                                Text("Все важные документы\nв одном месте").font(.body)
                                    .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                            }
                        }.multilineTextAlignment(.center)
                        Spacer(minLength: 14)
                        // Both panels participate in layout so switching never moves the brand.
                        ZStack(alignment: .top) {
                            VStack(spacing: 12) {
                                choices
                                recovery
                                legalLinks
                            }
                            .opacity(password ? 0 : 1)
                            .offset(x: password && !reducedMotion ? -32 : 0)
                            .allowsHitTesting(!password)
                            .accessibilityHidden(password)

                            VStack(spacing: 12) {
                                fields
                                recovery
                            }
                            .opacity(password ? 1 : 0)
                            .offset(x: !password && !reducedMotion ? 32 : 0)
                            .allowsHitTesting(password)
                            .accessibilityHidden(!password)
                        }
                        .animation(reducedMotion ? nil : .easeInOut(duration: 0.30), value: password)
                    }
                    .padding(.horizontal, 22).padding(.vertical, 16)
                    .frame(maxWidth: 520).frame(minHeight: geo.size.height)
                    .frame(maxWidth: .infinity)
                }.scrollDismissesKeyboard(.interactively)
            }
            .background { Aurora() }
            .toolbar {
                if password {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Назад", systemImage: "chevron.left") {
                            focus = nil
                            password = false
                            email = "demo@example.invalid"
                            secret = "sample"
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu("Демо", systemImage: "slider.horizontal.3") {
                        Picker("Тема", selection: $theme) {
                            ForEach(DemoTheme.allCases, id: \.self) { mode in
                                Text(mode.title).tag(mode)
                            }
                        }.pickerStyle(.inline)
                        if !password {
                            Divider()
                            Toggle("Сохранённая сессия", isOn: $returning)
                        }
                    }.accessibilityLabel("Демо и тема оформления")
                }
            }
            .alert(notice ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
                Button("Закрыть", role: .cancel) {}
            } message: { Text("Демонстрация интерфейса. Внешние действия отключены.") }
        }
    }

    private var recovery: some View {
        Button { notice = "Восстановление пароля" } label: {
            Text("Забыли пароль?").frame(minHeight: 44)
        }
    }

    private var legalLinks: some View {
        let layout = textSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 0))
            : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            ForEach(["Условия использования", "Политика конфиденциальности"], id: \.self) { text in
                Button { notice = text } label: {
                    Text(text).underline().multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
            }
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
    }

    private func passwordButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text("Войти по паролю").font(.headline).foregroundStyle(.primary)
                .frame(maxWidth: .infinity, minHeight: 40)
        }
        .modifier(ActionStyle())
        .buttonBorderShape(.capsule)
    }

    private var choices: some View {
        VStack(spacing: 12) {
            if returning {
                Button { enterDemo() } label: {
                    Label("Разблокировать архив", systemImage: "faceid")
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, minHeight: 40)
                }.modifier(ActionStyle())
            } else {
                Button { enterDemo() } label: {
                    HStack {
                        Text("Я").font(.headline).frame(width: 26, height: 26).background(.red, in: Circle())
                        Text("Войти с Яндекс ID")
                    }.foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 56)
                        .background(.black, in: Capsule())
                }.buttonStyle(.plain)
            }
            passwordButton { password = true }
        }.font(.headline).buttonBorderShape(.capsule)
    }

    private var fieldEdge: Color {
        scheme == .dark
            ? Color(red: 0.53, green: 0.67, blue: 0.68)
            : Color(red: 0.28, green: 0.42, blue: 0.41)
    }

    private func fieldRow<Control: View>(_ title: String, field: Field,
                                         @ViewBuilder control: () -> Control) -> some View {
        let stacked = textSize >= .xLarge
        let layout = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(focus == field ? accent : Color.primary.opacity(0.82))
                .frame(width: stacked ? nil : 66, alignment: .leading)
                .accessibilityHidden(true)
            control()
                .textFieldStyle(.plain)
                .foregroundStyle(Color.primary)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        }
        .padding(.vertical, stacked ? 10 : 5)
        .contentShape(Rectangle())
        .onTapGesture { focus = field }
    }

    private var fields: some View {
        let outline = RoundedRectangle(cornerRadius: 20, style: .continuous)
        let surface = scheme == .dark ? Color(red: 0.065, green: 0.12, blue: 0.14) : Color.white
        return VStack(spacing: 12) {
            Text("Демо · Используйте только вымышленные данные").font(.footnote)
                .foregroundStyle(.secondary).multilineTextAlignment(.center)
            VStack(spacing: 0) {
                fieldRow("Email", field: .email) {
                    TextField("Email", text: $email, prompt: Text("Адрес почты"))
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .focused($focus, equals: .email).submitLabel(.next)
                        .onSubmit { focus = .secret }
                }
                Rectangle().fill(fieldEdge.opacity(0.72)).frame(height: 1)
                fieldRow("Пароль", field: .secret) {
                    SecureField("Пароль", text: $secret, prompt: Text("Введите пароль"))
                        .focused($focus, equals: .secret)
                        .submitLabel(.done).onSubmit { focus = nil }
                }
            }
            .padding(.horizontal, 18)
            .background(surface.opacity(0.86), in: outline)
            .background(.thinMaterial, in: outline)
            .overlay {
                outline.strokeBorder(focus == nil ? fieldEdge : accent, lineWidth: focus == nil ? 1 : 2)
                    .allowsHitTesting(false)
            }
            .disabled(!password)
            passwordButton { enterDemo() }
                .disabled(!password || email.isEmpty || secret.isEmpty)
        }
    }
}
