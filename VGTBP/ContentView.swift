//
//  ContentView.swift
//  VGTBP
//
//  Created by 11144136 on 2026/6/1.
//

import SwiftUI

private let vegetableKeywords: [String] = [
    "菜", "甘藍", "花椰", "蘿蔔", "胡瓜", "絲瓜", "苦瓜", "南瓜", "冬瓜", "小黃瓜",
    "番茄", "茄", "蔥", "蒜", "薑", "椒", "筍", "玉米", "芹", "韭", "菇", "豆"
]

private let fruitKeywords: [String] = [
    "蘋果", "香蕉", "鳳梨", "芒果", "葡萄", "梨", "桃", "李", "柑", "橘", "柳橙", "西瓜",
    "香瓜", "木瓜", "番石榴", "蓮霧", "棗", "荔枝", "龍眼", "百香果"
]

struct ContentView: View {
    @State private var viewModel = MarketBoardViewModel()

    var body: some View {
        ZStack {
            Color(red: 0.02, green: 0.025, blue: 0.035)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                tickerTape
                quoteHeader

                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(viewModel.quotes) { quote in
                            QuoteRow(quote: quote)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                }
                .refreshable {
                    await viewModel.loadQuotes()
                }
            }

            if viewModel.isLoading && viewModel.quotes.isEmpty {
                ProgressView("讀取農產行情")
                    .tint(.white)
                    .foregroundStyle(.white)
                    .padding(20)
                    .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 8))
            }
        }
        .task {
            await viewModel.loadQuotes()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("VEGEX")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(.white)

                    Text("農業產銷資料開放平台 / 蔬菜行情看盤")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.64))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(viewModel.marketStatus)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(viewModel.hasError ? .yellow : .green)

                    Text(viewModel.lastUpdatedText)
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.55))
                }
            }

            if let errorMessage = viewModel.errorMessage {
                Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(.yellow)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 18)
        .padding(.bottom, 12)
    }

    private var tickerTape: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(viewModel.topMovers) { quote in
                    HStack(spacing: 6) {
                        Text(quote.cropName)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)

                        Text(quote.changeText)
                            .font(.caption.monospacedDigit().weight(.semibold))
                            .foregroundStyle(quote.changeColor)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 6))
                }
            }
            .padding(.horizontal, 14)
        }
        .frame(height: 42)
        .background(Color.black.opacity(0.45))
    }

    private var quoteHeader: some View {
        HStack(spacing: 8) {
            Text("商品")
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("均價")
                .frame(width: 70, alignment: .trailing)
            Text("漲跌")
                .frame(width: 72, alignment: .trailing)
            Text("量")
                .frame(width: 78, alignment: .trailing)
        }
        .font(.caption2.monospaced().weight(.bold))
        .foregroundStyle(.white.opacity(0.45))
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.04))
    }
}

private struct QuoteRow: View {
    let quote: MarketQuote

    private let priceColumnWidth: CGFloat = 70
    private let changeColumnWidth: CGFloat = 72
    private let volumeColumnWidth: CGFloat = 78

    var body: some View {
        HStack(spacing: 8) {
            cropColumn
            priceColumn
            changeColumn
            volumeColumn
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(rowBackground)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(quote.changeColor)
                .frame(width: 4)
                .clipShape(RoundedRectangle(cornerRadius: 3))
        }
    }

    private var cropColumn: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Text(quote.cropName)
                    .font(.system(.body, design: .rounded).weight(.bold))
                    .foregroundStyle(Color.white)
                    .lineLimit(1)

                Text(quote.marketName)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.48))
                    .lineLimit(1)
            }

            Text(quote.tradingDate)
                .font(.caption2.monospacedDigit())
                .foregroundStyle(Color.white.opacity(0.38))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var priceColumn: some View {
        VStack(alignment: .trailing, spacing: 3) {
            Text(quote.averagePriceText)
                .font(.system(.body, design: .monospaced).weight(.bold))
                .foregroundStyle(Color.white)

            Text("元/公斤")
                .font(.caption2)
                .foregroundStyle(Color.white.opacity(0.35))
        }
        .frame(width: priceColumnWidth, alignment: .trailing)
    }

    private var changeColumn: some View {
        VStack(alignment: .trailing, spacing: 3) {
            HStack(spacing: 3) {
                Image(systemName: quote.changeIcon)
                Text(quote.changeText)
            }
            .font(.caption.monospacedDigit().weight(.black))
            .foregroundStyle(quote.changeColor)

            Text(quote.changePercentText)
                .font(.caption2.monospacedDigit().weight(.semibold))
                .foregroundStyle(quote.changeColor.opacity(0.82))
        }
        .frame(width: changeColumnWidth, alignment: .trailing)
    }

    private var volumeColumn: some View {
        VStack(alignment: .trailing, spacing: 3) {
            Text(quote.volumeText)
                .font(.caption.monospacedDigit().weight(.bold))
                .foregroundStyle(Color.white.opacity(0.9))

            Text("kg")
                .font(.caption2)
                .foregroundStyle(Color.white.opacity(0.35))
        }
        .frame(width: volumeColumnWidth, alignment: .trailing)
    }

    private var rowBackground: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(
                LinearGradient(
                    colors: [quote.changeColor.opacity(0.16), Color.white.opacity(0.055)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
    }
}

@Observable
private final class MarketBoardViewModel {
    private let service = FarmTransDataService()

    var quotes: [MarketQuote] = []
    var isLoading = false
    var errorMessage: String?
    var lastUpdated: Date?

    var topMovers: [MarketQuote] {
        let movableQuotes = quotes.filter { quote in
            quote.hasChangeData
        }
        return Array(movableQuotes.sorted { lhs, rhs in
            abs(lhs.change) > abs(rhs.change)
        }.prefix(8))
    }

    var marketStatus: String {
        hasError ? "資料異常" : "OPEN"
    }

    var hasError: Bool {
        errorMessage != nil
    }

    var lastUpdatedText: String {
        guard let lastUpdated else { return "--:--" }
        return lastUpdated.formatted(date: .omitted, time: .shortened)
    }

    @MainActor
    func loadQuotes() async {
        guard !isLoading else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            let records = try await service.fetchRecords()
            let boardQuotes = MarketQuote.makeQuotes(from: records)
            quotes = boardQuotes
            errorMessage = boardQuotes.isEmpty ? "目前沒有可顯示的蔬菜交易資料" : nil
            lastUpdated = Date()
        } catch {
            errorMessage = "API 讀取失敗，請稍後再試"
        }
    }
}

private struct FarmTransDataService {
    private let calendar = Calendar(identifier: .gregorian)

    func fetchRecords() async throws -> [FarmTransRecord] {
        var request = URLRequest(url: makeEndpoint())
        request.timeoutInterval = 20
        request.cachePolicy = .reloadIgnoringLocalCacheData

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode([FarmTransRecord].self, from: data)
    }

    private func makeEndpoint(referenceDate: Date = Date()) -> URL {
        let startDate = calendar.date(byAdding: .day, value: -14, to: referenceDate) ?? referenceDate
        var components = URLComponents(string: "https://data.moa.gov.tw/Service/OpenData/FromM/FarmTransData.aspx")!
        components.queryItems = [
            URLQueryItem(name: "IsTransData", value: "1"),
            URLQueryItem(name: "UnitId", value: "037"),
            URLQueryItem(name: "$top", value: "10000"),
            URLQueryItem(name: "$skip", value: "0"),
            URLQueryItem(name: "StartDate", value: rocDateString(for: startDate)),
            URLQueryItem(name: "EndDate", value: rocDateString(for: referenceDate))
        ]
        return components.url!
    }

    private func rocDateString(for date: Date) -> String {
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: date)
        let year = (dateComponents.year ?? 1911) - 1911
        let month = dateComponents.month ?? 1
        let day = dateComponents.day ?? 1
        return String(format: "%03d.%02d.%02d", year, month, day)
    }
}

private struct FarmTransRecord: Decodable {
    let tradingDate: String
    let typeCode: String
    let cropCode: String
    let cropName: String
    let marketCode: String
    let marketName: String
    let upperPrice: Double
    let middlePrice: Double
    let lowerPrice: Double
    let averagePrice: Double
    let volume: Double

    enum CodingKeys: String, CodingKey {
        case tradingDate = "交易日期"
        case typeCode = "種類代碼"
        case cropCode = "作物代號"
        case cropName = "作物名稱"
        case marketCode = "市場代號"
        case marketName = "市場名稱"
        case upperPrice = "上價"
        case middlePrice = "中價"
        case lowerPrice = "下價"
        case averagePrice = "平均價"
        case volume = "交易量"
        case upperPriceWithUnit = "上價(元_公斤)"
        case middlePriceWithUnit = "中價(元_公斤)"
        case lowerPriceWithUnit = "下價(元_公斤)"
        case averagePriceWithUnit = "平均價(元_公斤)"
        case volumeWithUnit = "交易量(公斤)"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        tradingDate = try container.decodeFlexibleString(forKey: .tradingDate)
        typeCode = try container.decodeFlexibleString(forKey: .typeCode)
        cropCode = try container.decodeFlexibleString(forKey: .cropCode)
        cropName = try container.decodeFlexibleString(forKey: .cropName).trimmingCharacters(in: .whitespacesAndNewlines)
        marketCode = try container.decodeFlexibleString(forKey: .marketCode)
        marketName = try container.decodeFlexibleString(forKey: .marketName)
        upperPrice = container.decodeFlexibleDouble(forKeys: [.upperPrice, .upperPriceWithUnit])
        middlePrice = container.decodeFlexibleDouble(forKeys: [.middlePrice, .middlePriceWithUnit])
        lowerPrice = container.decodeFlexibleDouble(forKeys: [.lowerPrice, .lowerPriceWithUnit])
        averagePrice = container.decodeFlexibleDouble(forKeys: [.averagePrice, .averagePriceWithUnit])
        volume = container.decodeFlexibleDouble(forKeys: [.volume, .volumeWithUnit])
    }
}

private struct MarketQuote: Identifiable {
    let id: String
    let cropName: String
    let marketName: String
    let tradingDate: String
    let averagePrice: Double
    let previousPrice: Double?
    let volume: Double

    var hasChangeData: Bool {
        previousPrice != nil
    }

    var change: Double {
        guard let previousPrice else { return 0 }
        return averagePrice - previousPrice
    }

    var changePercent: Double {
        guard let previousPrice, previousPrice > 0 else { return 0 }
        return change / previousPrice * 100
    }

    var averagePriceText: String {
        averagePrice.formatted(.number.precision(.fractionLength(1)))
    }

    var changeText: String {
        guard hasChangeData else { return "--" }

        let prefix = change > 0 ? "+" : ""
        return prefix + change.formatted(.number.precision(.fractionLength(1)))
    }

    var changePercentText: String {
        guard hasChangeData else { return "--" }

        let prefix = changePercent > 0 ? "+" : ""
        return prefix + changePercent.formatted(.number.precision(.fractionLength(1))) + "%"
    }

    var volumeText: String {
        volume.formatted(.number.notation(.compactName).precision(.fractionLength(1)))
    }

    var changeIcon: String {
        guard hasChangeData else { return "minus" }

        if change > 0 { return "arrowtriangle.up.fill" }
        if change < 0 { return "arrowtriangle.down.fill" }
        return "minus"
    }

    var changeColor: Color {
        guard hasChangeData else { return .gray }

        if change > 0 { return .red }
        if change < 0 { return .green }
        return .gray
    }

    static func makeQuotes(from records: [FarmTransRecord]) -> [MarketQuote] {
        let filteredRecords = records.filter { record in
            record.averagePrice > 0 && record.volume > 0 && record.isVegetableRecord
        }
        let groupedByCrop = Dictionary(grouping: filteredRecords) { record in
            record.normalizedCropName
        }

        var quotes: [MarketQuote] = []
        for (cropName, cropRecords) in groupedByCrop {
            if let quote = makeQuote(cropName: cropName, records: cropRecords) {
                quotes.append(quote)
            }
        }

        quotes.sort { lhs, rhs in
            if lhs.tradingDate == rhs.tradingDate {
                return lhs.volume > rhs.volume
            }
            return lhs.tradingDate > rhs.tradingDate
        }

        return Array(quotes.prefix(30))
    }

    private static func makeQuote(cropName: String, records: [FarmTransRecord]) -> MarketQuote? {
        let recordsByDate = Dictionary(grouping: records) { record in
            record.tradingDate
        }
        let dates = recordsByDate.keys.sorted(by: >)

        guard let latestDate = dates.first,
              let latestRecords = recordsByDate[latestDate] else {
            return nil
        }

        let previousDate = dates.dropFirst().first
        let previousRecords = previousDate.flatMap { recordsByDate[$0] } ?? []
        let latestVolume = latestRecords.totalVolume
        let previousVolume = previousRecords.totalVolume
        let latestAverage = latestRecords.weightedAveragePrice(totalVolume: latestVolume)
        let previousAverage = previousRecords.isEmpty ? nil : previousRecords.weightedAveragePrice(totalVolume: previousVolume)
        let marketName = latestRecords.highestVolumeMarketName ?? "全市場"

        return MarketQuote(
            id: cropName,
            cropName: cropName,
            marketName: marketName,
            tradingDate: latestDate,
            averagePrice: latestAverage,
            previousPrice: previousAverage,
            volume: latestVolume
        )
    }
}

private extension FarmTransRecord {
    var normalizedCropName: String {
        cropName
            .components(separatedBy: "-")
            .first?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? cropName
    }

    var isVegetableRecord: Bool {
        let name = normalizedCropName
        var hasVegetableKeyword = false

        for keyword in vegetableKeywords where name.contains(keyword) {
            hasVegetableKeyword = true
            break
        }

        guard hasVegetableKeyword else { return false }

        for keyword in fruitKeywords where name.contains(keyword) {
            return false
        }

        return true
    }
}

private extension Array where Element == FarmTransRecord {
    var totalVolume: Double {
        reduce(0) { total, record in
            total + record.volume
        }
    }

    var highestVolumeMarketName: String? {
        self.max { lhs, rhs in
            lhs.volume < rhs.volume
        }?.marketName
    }

    func weightedAveragePrice(totalVolume: Double) -> Double {
        guard totalVolume > 0 else { return 0 }

        let weightedPrice = reduce(0) { total, record in
            total + (record.averagePrice * record.volume)
        }
        return weightedPrice / totalVolume
    }
}

private extension KeyedDecodingContainer where K == FarmTransRecord.CodingKeys {
    func decodeFlexibleString(forKey key: K) throws -> String {
        if let stringValue = try? decode(String.self, forKey: key) {
            return stringValue
        }
        if let doubleValue = try? decode(Double.self, forKey: key) {
            return String(doubleValue)
        }
        if let intValue = try? decode(Int.self, forKey: key) {
            return String(intValue)
        }
        return ""
    }

    func decodeFlexibleDouble(forKeys keys: [K]) -> Double {
        for key in keys {
            if let doubleValue = try? decode(Double.self, forKey: key) {
                return doubleValue
            }
            if let intValue = try? decode(Int.self, forKey: key) {
                return Double(intValue)
            }
            if let stringValue = try? decode(String.self, forKey: key) {
                let normalizedValue = stringValue.replacingOccurrences(of: ",", with: "")
                if let doubleValue = Double(normalizedValue) {
                    return doubleValue
                }
            }
        }
        return 0
    }
}

#Preview {
    ContentView()
}
