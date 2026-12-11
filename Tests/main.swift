import Foundation
let expected: [(Double, HeatLevel)] = [(30.9,.below),(31,.interest),(32.9,.interest),(33,.caution),(34.9,.caution),(35,.warning),(37.9,.warning),(38,.danger)]
for (v,level) in expected { precondition(HeatCalculator.classify(v) == level) }
for (t,h) in [(19.9,50.0),(30,4.9),(30,100.1),(Double.nan,50),(30,Double.infinity)] { precondition(HeatCalculator.calculate(t,h) == nil) }
precondition(HeatCalculator.calculate(50,99)?.level != .outside)
precondition(HeatCalculator.calculate(50.1,50)?.level == .outside)
precondition(HeatCalculator.calculate(30,99.1)?.level == .outside)
precondition(HeatCalculator.calculate(30,100)?.level == .outside)
precondition(HeatCalculator.calculate(100,50)?.level == .outside)
if CommandLine.arguments.contains("--csv") {
    for t in 200...500 { for h in 5...100 {
        let ta = Double(t)/10, rh = Double(h)
        guard let r = HeatCalculator.calculate(ta,rh) else { fatalError("Unexpected nil") }
        print("\(ta),\(rh),\(r.apparent),\(r.level.rawValue)")
    } }
} else { print("Calculation boundary and validation tests passed.") }
