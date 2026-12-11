import Foundation

enum HeatLevel: String, CaseIterable {
    case below = "관심 기준 미만", interest = "관심", caution = "주의", warning = "경고", danger = "위험", outside = "검증 범위 초과"
    var action: String {
        switch self {
        case .below: return "작업환경 및 복사열 위험 별도 확인"
        case .interest: return "냉방·통풍 및 온열질환 예방조치 확인"
        case .caution: return "작업시간대 조정 또는 옥외작업 단축 권고"
        case .warning: return "무더위 시간대 옥외작업 중지 권고"
        case .danger: return "긴급조치 작업 외 옥외작업 중지 권고"
        case .outside: return "산출식의 적용 범위를 초과했습니다. 고열 작업환경을 별도로 평가하세요."
        }
    }
    var range: String {
        switch self {
        case .below: return "31℃ 미만"
        case .interest: return "31℃ 이상 ~ 33℃ 미만"
        case .caution: return "33℃ 이상 ~ 35℃ 미만"
        case .warning: return "35℃ 이상 ~ 38℃ 미만"
        case .danger: return "38℃ 이상"
        case .outside: return "기온 > 50℃ 또는 습도 > 99%"
        }
    }
}
struct HeatResult {
    let temperature: Double
    let humidity: Double
    let apparent: Double
    let level: HeatLevel
}
enum HeatCalculator {
    static func raw(_ ta: Double, _ rh: Double) -> Double {
        let tw = ta * atan(0.151977 * sqrt(rh + 8.313659)) + atan(ta + rh) - atan(rh - 1.67633) + 0.00391838 * pow(rh, 1.5) * atan(0.023101 * rh) - 4.686035
        return -0.2442 + 0.55399 * tw + 0.45535 * ta - 0.0022 * tw * tw + 0.00278 * tw * ta + 3.0
    }
    static func classify(_ at: Double) -> HeatLevel {
        if at >= 38 { return .danger }
        if at >= 35 { return .warning }
        if at >= 33 { return .caution }
        if at >= 31 { return .interest }
        return .below
    }
    static func calculate(_ ta: Double, _ rh: Double) -> HeatResult? {
        guard ta.isFinite, rh.isFinite, ta >= 20, rh >= 5, rh <= 100 else { return nil }
        let value = raw(ta, rh)
        guard value.isFinite, let at = Double(String(format: "%.1f", locale: Locale(identifier: "en_US_POSIX"), value)), at.isFinite else { return nil }
        return HeatResult(temperature: ta, humidity: rh, apparent: at, level: ta > 50 || rh > 99 ? .outside : classify(at))
    }
}
