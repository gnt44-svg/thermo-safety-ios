import SwiftUI
import UIKit

private let navy = Color(red: 0.035, green: 0.075, blue: 0.13)
private let panel = Color(red: 0.075, green: 0.13, blue: 0.20)
private let ice = Color(red: 0.36, green: 0.77, blue: 1)
private let amber = Color(red: 1, green: 0.55, blue: 0.18)
private let muted = Color(red: 0.68, green: 0.75, blue: 0.83)

@main struct ThermoApp: App {
    var body: some Scene { WindowGroup { RootView().preferredColorScheme(.light) } }
}
struct RootView: View {
    @State private var intro = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        ZStack {
            CalculatorView()
            if intro && !reduceMotion {
                IntroView().environment(\.colorScheme, .dark).transition(.opacity).zIndex(1)
                    .onTapGesture { withAnimation(.easeOut(duration: 0.2)) { intro = false } }
                    .accessibilityLabel("THERMO SAFETY 시작 화면")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { intro = false }
            }
        }
        .task {
            if reduceMotion { intro = false; return }
            try? await Task.sleep(nanoseconds: 1_250_000_000)
            withAnimation(.easeOut(duration: 0.25)) { intro = false }
        }
    }
}
struct IntroView: View {
    @State private var animate = false
    var body: some View {
        ZStack {
            navy.ignoresSafeArea()
            RadialGradient(colors: [ice.opacity(0.15), navy], center: .center, startRadius: 10, endRadius: 280).ignoresSafeArea()
            VStack(spacing: 26) {
                ZStack {
                    Circle().stroke(ice.opacity(0.12), lineWidth: 1).frame(width: 208, height: 208)
                    Circle().trim(from: 0.05, to: 0.66).stroke(AngularGradient(colors: [ice.opacity(0.1), ice, amber, ice.opacity(0.1)], center: .center), style: StrokeStyle(lineWidth: 2, lineCap: .round)).frame(width: 188, height: 188).rotationEffect(.degrees(animate ? 90 : -90))
                    Circle().stroke(amber.opacity(0.24), style: StrokeStyle(lineWidth: 1, dash: [3, 7])).frame(width: 170, height: 170)
                    Image("Brand").resizable().scaledToFit().frame(width: 126, height: 126).clipShape(RoundedRectangle(cornerRadius: 29)).scaleEffect(animate ? 1 : 0.87)
                }
                VStack(spacing: 10) {
                    Text("THERMO SAFETY").foregroundStyle(.white).font(.system(size: 28, weight: .heavy, design: .monospaced)).tracking(3).minimumScaleFactor(0.6).lineLimit(1)
                    Text("HEAT STRESS  /  FIELD TOOLS").font(.system(size: 10, weight: .semibold, design: .monospaced)).tracking(2).foregroundStyle(ice)
                    Capsule().fill(LinearGradient(colors: [ice, amber], startPoint: .leading, endPoint: .trailing)).frame(width: animate ? 128 : 8, height: 3).padding(.top, 10)
                }.opacity(animate ? 1 : 0.2).offset(y: animate ? 0 : 8)
            }.padding(24)
            VStack { Spacer(); Text("SOVEREIGN  /  FIELD & LIFE").font(.system(size: 10, weight: .medium, design: .monospaced)).tracking(2).foregroundStyle(muted); Text("Developed by 심재훈").font(.caption2).foregroundStyle(muted).padding(.bottom, 24) }
        }.onAppear { withAnimation(.easeOut(duration: 0.85)) { animate = true } }
    }
}

// Native layout follows the original offline v1.3.0 HTML/CSS palette.
private func rgb(_ hex: UInt32) -> Color {
    Color(red: Double((hex >> 16) & 255)/255, green: Double((hex >> 8) & 255)/255, blue: Double(hex & 255)/255)
}
private let paper = rgb(0xF3F6F9)
private let ink = rgb(0x163247)
private let blue = rgb(0x005486)
private let gray = rgb(0x64748B)
private let line = rgb(0xDCE3EA)

extension HeatLevel {
    var tint: Color {
        switch self {
        case .below: return gray
        case .interest: return blue
        case .caution: return rgb(0x997000)
        case .warning, .outside: return rgb(0xC2410C)
        case .danger: return rgb(0xC62828)
        }
    }
    var surface: Color {
        switch self {
        case .below: return rgb(0xF8FAFC)
        case .interest: return rgb(0xEFF6FF)
        case .caution: return rgb(0xFFFBEB)
        case .warning, .outside: return rgb(0xFFF7ED)
        case .danger: return rgb(0xFFF1F2)
        }
    }
    var symbol: String {
        switch self {
        case .below, .interest: return "info.circle"
        case .caution: return "exclamationmark.circle"
        case .warning, .outside: return "exclamationmark.triangle"
        case .danger: return "exclamationmark.octagon"
        }
    }
}
struct CalculatorView: View {
    @State private var ta = ""
    @State private var rh = ""
    @State private var result: HeatResult?
    @State private var error = ""
    @State private var showGuide = false
    @State private var showOffline = false
    @FocusState private var focus: Field?
    private enum Field { case temperature, humidity }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                header
                HStack(alignment: .top, spacing: 8) {
                    Text("온열환경 관리 · 체감온도 안내").foregroundStyle(gray)
                    Spacer(minLength: 0)
                    Text("오프라인 준비 완료").fontWeight(.semibold).foregroundStyle(blue).multilineTextAlignment(.trailing)
                }.font(.system(size: 13)).padding(.vertical, 4)
                HStack(alignment: .top, spacing: 10) {
                    input("기온 (℃)", placeholder: "기온 입력", value: $ta, field: .temperature)
                    input("습도 (%)", placeholder: "습도 입력", value: $rh, field: .humidity)
                }
                Button { focus = nil; compute() } label: {
                    Text("체감온도 계산").font(.system(size: 16, weight: .bold)).foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 46).background(blue, in: RoundedRectangle(cornerRadius: 10))
                }.buttonStyle(.plain)
                if !error.isEmpty {
                    Text(error).font(.system(size: 14)).foregroundStyle(rgb(0x9B2424)).frame(maxWidth: .infinity, alignment: .leading).padding(12).background(rgb(0xFFF1F2), in: RoundedRectangle(cornerRadius: 10))
                }
                if let result { resultCard(result) }
                Text("복사열·작업강도·보호구 미반영. 작업 허용시간 산정 및 WBGT 측정을 대체하지 않습니다. 작업 허가 판단에는 사용하지 마세요.").font(.system(size: 13)).foregroundStyle(gray).lineSpacing(4).fixedSize(horizontal: false, vertical: true).padding(.vertical, 3)
                section("체감온도 단계별 기준", expanded: $showGuide) {
                    VStack(spacing: 0) {
                        ForEach([HeatLevel.interest, .caution, .warning, .danger], id: \.self) { level in
                            HStack(spacing: 6) {
                                Label(level.rawValue, systemImage: level.symbol).font(.system(size: 15, weight: .bold)).foregroundStyle(level.tint)
                                Spacer(minLength: 4)
                                Text(level.range).font(.system(size: 13)).multilineTextAlignment(.trailing)
                            }.padding(.vertical, 12)
                            Rectangle().fill(line).frame(height: 1)
                        }
                        small("참고 분류이며 공식 기상특보와는 별개입니다.").padding(.top, 10)
                    }
                }
                section("오프라인 사용 방법", expanded: $showOffline) {
                    small("이 앱은 기기 내에서 직접 계산합니다. 인터넷 연결 없이 실행하고 계산할 수 있으며, 출처 링크는 인터넷 연결이 필요합니다.")
                }
                footer.padding(.top, 10)
            }.padding(.horizontal, 16).padding(.vertical, 24).frame(maxWidth: 640).frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .foregroundStyle(ink).background(paper.ignoresSafeArea())
        .onChange(of: ta) { _ in clear() }.onChange(of: rh) { _ in clear() }
        .toolbar { ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("완료") { focus = nil } } }
    }
    private var header: some View {
        HStack(spacing: 12) {
            Image("Brand").resizable().scaledToFit().frame(width: 54, height: 54).clipShape(RoundedRectangle(cornerRadius: 12)).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text("THERMO SAFETY").font(.system(size: 21, weight: .heavy)).tracking(0.5).foregroundStyle(blue).lineLimit(1).minimumScaleFactor(0.65)
                Text("체감온도 계산기 · v1.0.2-iOS").font(.system(size: 13)).foregroundStyle(gray)
            }
            Spacer(minLength: 0)
        }
    }
    private func input(_ label: String, placeholder: String, value: Binding<String>, field: Field) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.system(size: 14, weight: .semibold))
            TextField(placeholder, text: value).keyboardType(.decimalPad).focused($focus, equals: field).font(.system(size: 18)).padding(12).frame(minHeight: 48).background(.white, in: RoundedRectangle(cornerRadius: 9)).overlay(RoundedRectangle(cornerRadius: 9).stroke(focus == field ? blue : line, lineWidth: 1)).accessibilityLabel(label)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
    private func small(_ text: String) -> some View {
        Text(text).font(.system(size: 13)).foregroundStyle(gray).lineSpacing(4).fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
    }
    private func section<Content: View>(_ title: String, expanded: Binding<Bool>, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Button { withAnimation(.easeInOut(duration: 0.18)) { expanded.wrappedValue.toggle() } } label: {
                HStack(spacing: 8) {
                    Image(systemName: expanded.wrappedValue ? "chevron.down" : "chevron.right").font(.system(size: 10, weight: .semibold))
                    Text(title).font(.system(size: 15, weight: .semibold))
                    Spacer(minLength: 0)
                }.foregroundStyle(ink).contentShape(Rectangle())
            }.buttonStyle(.plain).accessibilityValue(expanded.wrappedValue ? "펼쳐짐" : "접힘")
            if expanded.wrappedValue { content() }
        }.padding(15).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 12)).overlay(RoundedRectangle(cornerRadius: 12).stroke(line, lineWidth: 1))
    }
    private func resultCard(_ r: HeatResult) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(spacing: 5) {
                Text(r.level == .outside ? "외삽 추정 체감온도" : "추정 체감온도").font(.system(size: 14))
                Text(String(format: "%.1f ℃", r.apparent)).font(.system(size: 43, weight: .bold)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.4)
                Label(r.level.rawValue, systemImage: r.level.symbol).font(.system(size: 19, weight: .bold))
            }.foregroundStyle(r.level.tint).frame(maxWidth: .infinity).padding(.vertical, 22).padding(.horizontal, 18).background(r.level.surface, in: RoundedRectangle(cornerRadius: 14)).overlay(RoundedRectangle(cornerRadius: 14).stroke(r.level.tint, lineWidth: 1))
            small("계산에 사용한 값: \(String(format: "%.1f", r.temperature))℃ · \(String(format: "%.1f", r.humidity))% / \(r.level == .outside ? "검증되지 않은 추정값 · 안전 판정 불가" : "소수점 첫째 자리 반올림값 기준 · 참고 분류")")
            VStack(alignment: .leading, spacing: 8) {
                Text("예방조치 안내").font(.system(size: 14, weight: .bold)).foregroundStyle(blue)
                Text(r.level.action).font(.system(size: 15)).lineSpacing(4).fixedSize(horizontal: false, vertical: true)
            }.padding(15).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 12)).overlay(RoundedRectangle(cornerRadius: 12).stroke(line, lineWidth: 1))
        }.padding(.top, 4).accessibilityElement(children: .contain)
    }
    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            Rectangle().fill(line).frame(height: 1).padding(.bottom, 4)
            Link("산출식 출처: 기상청 기상자료개방포털 (온라인 링크)", destination: URL(string: "https://data.kma.go.kr/climate/windChill/selectWindChillChart.do")!).font(.system(size: 13)).foregroundStyle(blue)
            small("Stull(2011) 습구온도 추정식 · 단계 기준 참고: 한국산업안전보건공단")
            small("기온 50℃ 초과 또는 습도 99% 초과는 외삽 추정값이며 위험 단계 판정을 제공하지 않습니다.")
            Text("Developed by 심재훈\nTHERMO SAFETY · v1.0.2-iOS").font(.system(size: 13)).foregroundStyle(gray).multilineTextAlignment(.center).lineSpacing(4).frame(maxWidth: .infinity).padding(.top, 10)
        }
    }
    private func clear() { result = nil; error = "" }
    private func compute() {
        clear()
        guard !ta.isEmpty, !rh.isEmpty else { error = "기온과 습도를 모두 입력하세요."; return }
        guard let t = Double(ta.replacingOccurrences(of: ",", with: ".")), let h = Double(rh.replacingOccurrences(of: ",", with: ".")), let r = HeatCalculator.calculate(t, h) else { error = "기온 20℃ 이상, 상대습도 5~100% 범위의 측정값을 입력하세요."; return }
        result = r
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}
