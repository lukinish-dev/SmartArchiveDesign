import SwiftUI
import UIKit
import PDFKit
import UniformTypeIdentifiers

enum ArchiveCategory: String, CaseIterable {
    case health = "Здоровье"
    case family = "Личное и семья"
    case property = "Недвижимость и имущество"
    case vehicles = "Транспорт"
    case money = "Финансы"
    case law = "Договоры и право"
    case shopping = "Покупки и гарантии"
    case house = "Дом, ремонт и ЖКХ"
    case work = "Работа, налоги и пенсия"
    case education = "Образование"
    case other = "Прочее"
    case unsorted = "Нерассортированное"
}

enum ArchiveOwner: String, CaseIterable {
    case unassigned = "Без подтверждённой персоны"
    case anna = "Соколова Анна Игоревна"
    case vera = "Соколова Вера Олеговна"
    case max = "Соколов Максим Игоревич"
}

struct ArchiveFilters: Hashable {
    var category: ArchiveCategory?
    var owner: ArchiveOwner?

    func includes(_ item: DemoDocument) -> Bool {
        (category == nil || item.category == category) && (owner == nil || item.owner == owner)
    }
}

// Offline examples only. No account data or document scans are used.
struct DemoDocument: Identifiable, Hashable {
    let title: String
    let category: ArchiveCategory
    let owner: ArchiveOwner
    let summary: String
    var id: String { title }
    var failed: Bool { summary.isEmpty }
    var status: String { failed ? "Не удалось завершить обработку" : "Документ готов" }

    init(_ title: String, _ category: ArchiveCategory, _ owner: ArchiveOwner, _ summary: String) {
        self.title = title
        self.category = category
        self.owner = owner
        self.summary = summary
    }

    static let favorites: [DemoDocument] = [
        .init("Паспорт", .family, .max, "Паспорт гражданина Российской Федерации.\n\nВладелец — **Максим Соколов**. Дата выдачи — **14 марта 2022 года**.\n\nСерия и номер скрыты в демонстрационном образце."),
        .init("СНИЛС", .family, .max, "Уведомление о регистрации в системе индивидуального учёта.\n\nПолучатель — **Максим Соколов**. Страховой номер в образце не указан."),
        .init("ОСАГО", .vehicles, .max, "Полис обязательного страхования гражданской ответственности владельца автомобиля.\n\nСтрахователь — **Максим Соколов**. Срок действия — с **1 сентября 2026 года** по **31 августа 2027 года**.\n\nК управлению допущены два водителя.")
    ]

    static let all: [DemoDocument] = [
        .init("Товарный чек", .shopping, .anna, "Покупка беспроводных наушников **18 декабря 2026 года**.\n\nСумма — **12 490 ₽**. Оплата банковской картой."),
        .init("Документ", .unsorted, .unassigned, ""),
        .init("Товарный чек с условиями гарантии", .shopping, .max, "Кофемашина приобретена **9 декабря 2026 года** за **34 900 ₽**.\n\nСрок гарантии — **24 месяца** со дня покупки. Для обращения в сервисный центр сохраните чек."),
        .init("Гарантийное обязательство", .shopping, .unassigned, ""),
        .init("Договор клубного членства на оказание фитнес-услуг", .health, .max, """
        Договор от **23 ноября 2026 года** заключён между клубом «Север» и Максимом Соколовым.

        Клуб предоставляет доступ в тренажёрный зал и бассейн на **365 дней** с момента активации клубной карты.

        Стоимость членства со скидкой составляет **24 900 ₽**. Оплата вносится единовременно.

        Абонемент можно приостановить на **30 дней** в течение срока действия договора. Для этого нужно подать заявление в клуб.

        В договоре также описаны правила посещения, ответственность за ущерб и условия досрочного расторжения.
        """),
        .init("Договор о предоставлении услуг связи", .money, .vera, "Домашний интернет со скоростью до **500 Мбит/с**.\n\nАбонентская плата — **650 ₽ в месяц**. Расчётный период начинается первого числа каждого месяца."),
        .init("Заявление на денежный перевод", .money, .unassigned, ""),
        .init("Справка об осуществлении операций с наличной валютой и чеками", .money, .anna, "Справка выдана **4 ноября 2026 года**. В ней указаны дата операции, валюта и курс обмена."),
        .init("Чек продажи товаров", .shopping, .vera, "Две настольные лампы и комплект светодиодных ламп. Сумма покупки — **5 780 ₽**."),
        .init("Гарантия на ремонт автомобиля", .vehicles, .max, "После замены тормозных дисков сервис предоставляет гарантию на работы сроком **6 месяцев**."),
        .init("Выписка из ЕГРН", .property, .vera, "Выписка содержит сведения о квартире площадью **68,4 м²**. Дата формирования — **12 октября 2026 года**."),
        .init("Договор аренды кладовой", .law, .anna, "Срок аренды — **11 месяцев**. Ежемесячная плата составляет **3 500 ₽**."),
        .init("Квитанция за коммунальные услуги", .house, .vera, "Начислено за ноябрь **6 145 ₽**. В сумму входят отопление, водоснабжение и содержание дома."),
        .init("Справка о доходах", .work, .anna, "Справка за **2025 год** содержит сведения о начисленном доходе и удержанном налоге."),
        .init("Сертификат об окончании курса", .education, .max, "Курс «Основы фотографии» пройден **20 августа 2026 года**. Продолжительность — **36 часов**."),
        .init("Программа выставки", .other, .unassigned, "В программе — открытие в **11:00** и встреча с авторами в **15:30**.")
    ] + favorites
}

struct DocumentFilters: View {
    @Binding var filters: ArchiveFilters
    let accent: Color
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        HStack(spacing: 8) {
            ScrollViewReader { reader in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        chip(nil)
                        ForEach(ArchiveCategory.allCases, id: \.self) { item in
                            chip(item)
                        }
                    }
                    .padding(.horizontal, 4)
                    .padding(.vertical, 5)
                }
                .onChange(of: filters.category) { _, value in
                    withAnimation(still ? nil : .snappy) {
                        reader.scrollTo(value?.rawValue ?? "Все", anchor: .center)
                    }
                }
            }
            Menu {
                Picker("Персона", selection: $filters.owner) {
                    Text("Все документы").tag(ArchiveOwner?.none)
                    ForEach(ArchiveOwner.allCases, id: \.self) { owner in
                        Text(owner.rawValue).tag(Optional(owner))
                    }
                }
            } label: {
                Image(systemName: filters.owner == nil ? "person.crop.circle" : "person.crop.circle.fill")
                    .font(.system(size: 23, weight: .medium))
                    .foregroundStyle(filters.owner == nil ? Color.primary : accent)
                    .frame(width: 44, height: 44).contentShape(Circle())
            }
            .modifier(ControlSurface(shape: Circle()))
            .accessibilityLabel("Фильтр по персоне")
            .accessibilityValue(filters.owner?.rawValue ?? "Все документы")
        }
        .padding(.leading, 12).padding(.trailing, 16).padding(.bottom, 5)
    }

    private func chip(_ category: ArchiveCategory?) -> some View {
        let active = filters.category == category
        let name = category?.rawValue ?? "Все"
        return Button {
            filters.category = category
        } label: {
            Text(name)
                .font(.subheadline.weight(.semibold))
                .fixedSize(horizontal: true, vertical: false)
                .foregroundStyle(active ? (scheme == .dark ? Color.black : Color.white) : Color.primary)
                .padding(.horizontal, 16).padding(.vertical, 8)
                .frame(minHeight: 44)
                .background(active ? accent : Color.clear, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .modifier(ControlSurface(shape: Capsule()))
        .accessibilityAddTraits(active ? .isSelected : [])
        .id(name)
    }
}

struct DocumentRows: View {
    @Binding var filters: ArchiveFilters

    var body: some View {
        let rows = DemoDocument.all.filter(filters.includes)
        VStack(alignment: .leading, spacing: 12) {
            if let owner = filters.owner {
                Button { filters.owner = nil } label: {
                    HStack {
                        Text(owner.rawValue).multilineTextAlignment(.leading)
                        Text("×").font(.title3)
                    }.font(.subheadline.weight(.medium)).frame(minHeight: 44)
                }.accessibilityLabel("Снять фильтр по персоне. \(owner.rawValue)")
            }
            if rows.isEmpty {
                VStack(spacing: 8) {
                    Text("Документов не найдено").font(.headline)
                    Text("Попробуйте другую категорию или персону.")
                        .font(.subheadline).foregroundStyle(.secondary)
                    Button("Сбросить фильтры") { filters = ArchiveFilters() }.frame(minHeight: 44)
                }
                .multilineTextAlignment(.center).padding(24)
                .frame(maxWidth: .infinity)
                .modifier(DocumentSurface())
            } else {
                VStack(spacing: 0) {
                    ForEach(rows) { item in
                        if item.id != rows.first?.id { Divider().padding(.leading, 16) }
                        NavigationLink(value: item) {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(item.title).font(.body.weight(.semibold))
                                Text("\(item.category.rawValue) · \(Text(item.status).foregroundColor(item.failed ? .red : .secondary))")
                                    .font(.footnote).foregroundStyle(.secondary)
                            }
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16).padding(.vertical, 13)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .modifier(DocumentSurface())
            }
        }
        .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 20)
    }
}

private struct DocumentSurface: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceTransparency) private var opaque

    func body(content: Content) -> some View {
        let dark = scheme == .dark
        let color = dark ? Color(red: 0.135, green: 0.137, blue: 0.153) : Color.white
        content.background {
            RoundedRectangle(cornerRadius: 19, style: .continuous)
                .fill(color.opacity(opaque ? 1 : 0.92))
                .shadow(color: .black.opacity(dark ? 0.14 : 0.055), radius: 10, y: 4)
        }
    }
}

struct FavoriteCards: View {
    let documents: [DemoDocument]
    @Environment(\.dynamicTypeSize) private var type

    var body: some View {
        let layout = type.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 10))
            : AnyLayout(HStackLayout(spacing: 10))
        layout {
            ForEach(documents) { item in
                NavigationLink(value: item) {
                    WalletCard(item: item)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.title)
            }
        }
    }
}

private struct WalletCard: View {
    let item: DemoDocument

    private var style: (symbol: String, light: Color, deep: Color) {
        switch item.title {
        case "Паспорт":
            return ("globe.europe.africa.fill", Color(red: 0.71, green: 0.22, blue: 0.34),
                    Color(red: 0.31, green: 0.035, blue: 0.12))
        case "СНИЛС":
            return ("person.text.rectangle.fill", Color(red: 0.13, green: 0.62, blue: 0.44),
                    Color(red: 0.02, green: 0.27, blue: 0.20))
        default:
            return ("car.fill", Color(red: 0.16, green: 0.49, blue: 0.91),
                    Color(red: 0.065, green: 0.18, blue: 0.46))
        }
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        VStack(alignment: .leading, spacing: 17) {
            Image(systemName: style.symbol)
                .font(.system(size: 23, weight: .medium))
                .frame(height: 26).accessibilityHidden(true)
            Text(item.title).font(.subheadline.bold()).minimumScaleFactor(0.75)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12).padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            LinearGradient(colors: [style.light, style.deep], startPoint: .topLeading, endPoint: .bottomTrailing)
                .overlay {
                    Canvas { context, size in
                        for i in 0..<12 {
                            let radius = size.height * (0.32 + CGFloat(i) * 0.045)
                            let ring = CGRect(x: size.width - radius, y: -radius * 0.85,
                                              width: radius * 2, height: radius * 2)
                            context.stroke(Path(ellipseIn: ring), with: .color(.white.opacity(0.14)), lineWidth: 0.75)
                        }
                    }
                }
        }
        .clipShape(shape)
        .overlay { shape.strokeBorder(.white.opacity(0.16), lineWidth: 0.8) }
        .shadow(color: style.deep.opacity(0.19), radius: 5, y: 3)
    }
}

struct FavoritesOrder: View {
    @Binding var documents: [DemoDocument]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(documents) { item in Text(item.title) }
                    .onMove { from, to in documents.move(fromOffsets: from, toOffset: to) }
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle("Порядок избранного")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                }
            }
        }
    }
}

struct DocumentDetails: View {
    let document: DemoDocument
    let accent: Color
    @Environment(\.colorScheme) private var scheme
    @State private var preview = false
    @State private var exporting = false
    @State private var info = false
    @State private var message: String?

    private var summary: AttributedString {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: document.summary, options: options)) ?? AttributedString(document.summary)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(document.title).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                Text(document.status)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(document.failed ? Color.red : accent)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background((document.failed ? Color.red : accent).opacity(0.12),
                                in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                if document.failed {
                    Text("Сводка недоступна. В демоверсии повторная обработка отключена.")
                        .foregroundStyle(.secondary)
                } else {
                    Text(summary).font(.body).lineSpacing(3).textSelection(.enabled)
                    actions
                    Text("Это демонстрационный пример. Для просмотра и скачивания доступен PDF с вымышленными данными.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .modifier(DocumentSurface())
            .padding(16)
        }
        .background {
            ZStack {
                (scheme == .dark ? Color(red: 0.035, green: 0.065, blue: 0.08) : Color.white)
                Aurora().opacity(0.36)
            }.ignoresSafeArea()
        }
        .navigationTitle("Документ")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Обновить", systemImage: "arrow.clockwise") {
                    message = "Это локальный пример. Обновление из архива отключено."
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu("Ещё", systemImage: "ellipsis") {
                    Button("Сведения и источники", systemImage: "info.circle") { info = true }
                }
            }
        }
        .sheet(isPresented: $info) {
            NavigationStack {
                List {
                    LabeledContent("Категория", value: document.category.rawValue)
                    LabeledContent("Персона", value: document.owner.rawValue)
                    LabeledContent("Источник", value: "Демо · вымышленный пример")
                }
                .navigationTitle("Сведения и источники").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { info = false }
                }}
            }
            .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $preview) {
            NavigationStack {
                DemoPreview(data: sample.data)
                    .navigationTitle("Просмотр · Демо")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .confirmationAction) {
                        Button("Готово") { preview = false }
                    }}
            }
        }
        .fileExporter(isPresented: $exporting, document: exporting ? sample : nil,
                      contentType: .pdf, defaultFilename: "Демо — " + document.title) { result in
            if case .failure = result { message = "Не удалось сохранить PDF." }
        }
        .alert("Документ", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button("Закрыть", role: .cancel) {}
        } message: { Text(message ?? "") }
    }

    private var actions: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) { actionButtons }.fixedSize(horizontal: true, vertical: false)
            VStack(alignment: .leading, spacing: 10) { actionButtons }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private var actionButtons: some View {
        Button { preview = true } label: {
            Label("Просмотр", systemImage: "eye").padding(.horizontal, 14).frame(minHeight: 46)
        }.modifier(ControlSurface(shape: Capsule()))
        Button { exporting = true } label: {
            Label("Скачать", systemImage: "arrow.down.to.line").padding(.horizontal, 14).frame(minHeight: 46)
        }.modifier(ControlSurface(shape: Capsule()))
    }

    // Only demo text is rendered. The user chooses where to save it in the system exporter.
    private var sample: SamplePDF {
        let page = CGRect(x: 0, y: 0, width: 595, height: 842)
        let data = UIGraphicsPDFRenderer(bounds: page).pdfData { context in
            context.beginPage()
            let ink = UIColor(red: 0.07, green: 0.14, blue: 0.19, alpha: 1)
            let green = UIColor(red: 0.03, green: 0.39, blue: 0.29, alpha: 1)
            func draw(_ string: String, _ y: CGFloat, _ font: UIFont, _ color: UIColor) -> CGFloat {
                let box = CGRect(x: 44, y: y, width: 507, height: 760 - y)
                let value = NSAttributedString(string: string, attributes: [.font: font, .foregroundColor: color])
                value.draw(in: box)
                return ceil(value.boundingRect(with: box.size, options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil).height) + y + 20
            }
            _ = draw("УМНЫЙ АРХИВ     /     ДЕМО", 46, .boldSystemFont(ofSize: 13), green)
            let top = draw(document.title, 100, .boldSystemFont(ofSize: 26), ink)
            let bodyY = draw(document.category.rawValue, top, .systemFont(ofSize: 15), green)
            _ = draw(String(summary.characters), bodyY, .systemFont(ofSize: 17), ink)
            _ = draw("Вымышленный пример. Не является документом.", 730, .systemFont(ofSize: 12), green)
        }
        return SamplePDF(data: data)
    }
}

private struct SamplePDF: FileDocument {
    static var readableContentTypes: [UTType] { [.pdf] }
    let data: Data
    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else { throw CocoaError(.fileReadCorruptFile) }
        self.data = data
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

private struct DemoPreview: UIViewRepresentable {
    let data: Data
    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.document = PDFDocument(data: data)
        view.autoScales = true
        return view
    }
    func updateUIView(_ uiView: PDFView, context: Context) {}
}
