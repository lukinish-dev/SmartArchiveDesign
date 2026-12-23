import SwiftUI

@main
struct DesignApp: App {
    var body: some Scene {
        WindowGroup { Login() }
    }
}

private struct Aurora: View {
    @Environment(\.accessibilityReduceMotion) var still
    @Environment(\.colorScheme) var scheme
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: still)) { tick in
            let phase = still ? 0.0 : tick.date.timeIntervalSinceReferenceDate * .pi / 24
            let x = Float(sin(phase * 2)) * 0.19
            let y = Float(cos(phase * 2)) * 0.17
            let dark = scheme == .dark
            let milk = dark ? Color(red: 0.035, green: 0.075, blue: 0.08) : Color(red: 1, green: 0.995, blue: 0.97)
            let mint = dark ? Color(red: 0.06, green: 0.21, blue: 0.18) : Color(red: 0.79, green: 0.97, blue: 0.90)
            let sky = dark ? Color(red: 0.06, green: 0.14, blue: 0.22) : Color(red: 0.85, green: 0.93, blue: 1)
            let jade = dark ? Color(red: 0.02, green: 0.29, blue: 0.23) : Color(red: 0.49, green: 0.84, blue: 0.73)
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

private struct ArchiveMark: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.addRoundedRect(in: CGRect(x: 5,y: 46,width: 90,height: 44), cornerSize: CGSize(width: 7,height: 7))
        p.addRoundedRect(in: CGRect(x: 36,y: 60,width: 28,height: 10), cornerSize: CGSize(width: 3,height: 3))
        for line: [CGPoint] in [
            [.init(x:6,y:49),.init(x:18,y:30)],
            [.init(x:94,y:49),.init(x:82,y:30)],
            [.init(x:18,y:46),.init(x:18,y:19),.init(x:64,y:19),.init(x:82,y:35),.init(x:82,y:46)],
            [.init(x:64,y:19),.init(x:64,y:35),.init(x:81,y:35)],
            [.init(x:28,y:19),.init(x:28,y:8),.init(x:74,y:8),.init(x:74,y:26)],
            [.init(x:28,y:34),.init(x:52,y:34)]
        ] { p.addLines(line) }
        return p.applying(.init(scaleX: rect.width / 100, y: rect.height / 100))
    }
}

private struct ActionStyle: ViewModifier {
    let primary: Bool
    @ViewBuilder func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            if primary { content.buttonStyle(.glassProminent) }
            else { content.buttonStyle(.glass) }
        } else {
            if primary { content.buttonStyle(.borderedProminent) }
            else { content.buttonStyle(.bordered) }
        }
    }
}

private struct Login: View {
    @Environment(\.colorScheme) var scheme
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
        NavigationStack {
            GeometryReader { geo in
                ScrollView {
                    VStack(spacing: 18) {
                        Spacer(minLength: 4)
                        if focus == nil {
                            ArchiveMark().stroke(accent, style: .init(lineWidth: 4, lineCap: .round, lineJoin: .round))
                                .frame(width: 86, height: 86).accessibilityHidden(true)
                        }
                        VStack(spacing: 8) {
                            Text("Умный архив").font(.largeTitle.bold())
                            if focus == nil {
                                Text("Все важные документы в одном месте").font(.body)
                                    .foregroundStyle(.secondary).frame(maxWidth: 280)
                            }
                        }.multilineTextAlignment(.center)
                        Spacer(minLength: 14)
                        if password { fields } else { choices }
                        Button("Забыли пароль?") { notice = "Восстановление пароля" }
                        if !password {
                            VStack(spacing: 0) {
                                ForEach(["Условия использования", "Политика конфиденциальности"], id: \.self) { text in
                                    Button { notice = text } label: {
                                        Text(text).underline().frame(minHeight: 44)
                                    }
                                }
                            }.font(.footnote).foregroundStyle(.secondary)
                        }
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
                        Toggle("Сохранённая сессия", isOn: $returning)
                    }.labelStyle(.titleAndIcon).disabled(password)
                }
            }
            .alert(notice ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
                Button("Закрыть", role: .cancel) {}
            } message: { Text("Демонстрация интерфейса. Внешние действия отключены.") }
        }.tint(accent)
    }

    private var choices: some View {
        VStack(spacing: 12) {
            if returning {
                Button { notice = "Разблокировка · Демо" } label: {
                    Label("Разблокировать архив", systemImage: "faceid")
                        .frame(maxWidth: .infinity, minHeight: 40)
                }.modifier(ActionStyle(primary: true))
            } else {
                Button { notice = "Яндекс ID · Демо" } label: {
                    HStack {
                        Text("Я").font(.headline).frame(width: 26, height: 26).background(.red, in: Circle())
                        Text("Войти с Яндекс ID")
                    }.foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 56)
                        .background(.black, in: Capsule())
                }.buttonStyle(.plain)
            }
            Button { password = true } label: {
                Text("Войти по паролю").foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, minHeight: 40)
            }.modifier(ActionStyle(primary: false))
        }.font(.headline).buttonBorderShape(.capsule)
    }

    private var fields: some View {
        VStack(spacing: 12) {
            Text("Демо · Используйте только вымышленные данные").font(.footnote)
                .foregroundStyle(.secondary).multilineTextAlignment(.center)
            VStack(spacing: 0) {
                TextField("Email", text: $email).keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                    .focused($focus, equals: .email).submitLabel(.next)
                    .onSubmit { focus = .secret }.padding(.vertical, 16)
                Divider()
                SecureField("Пароль", text: $secret).focused($focus, equals: .secret)
                    .submitLabel(.done).onSubmit { focus = nil }.padding(.vertical, 16)
            }.padding(.horizontal, 18).background(Color(uiColor: .systemBackground).opacity(0.82), in: RoundedRectangle(cornerRadius: 20))
            Button { focus = nil; notice = "Вход · Демо" } label: {
                Text("Войти по паролю").font(.headline).frame(maxWidth: .infinity, minHeight: 40)
            }.modifier(ActionStyle(primary: true)).disabled(email.isEmpty || secret.isEmpty)
        }
    }
}
