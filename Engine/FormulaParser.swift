import Foundation

struct FormulaParser {

    enum ParseError: Error, LocalizedError {
        case emptyFormula
        case invalidCharacter(Character)
        case unknownElement(String)

        var errorDescription: String? {
            switch self {
            case .emptyFormula:          return "Please enter a formula."
            case .invalidCharacter(let c): return "Unexpected character '\(c)' in formula."
            case .unknownElement(let s): return "Unknown element '\(s)'."
            }
        }
    }

    struct ElementCount: Equatable {
        let symbol: String
        let count: Int
    }

    static func parse(_ raw: String) throws -> [ElementCount] {
        let formula = normalizeSubscripts(raw).trimmingCharacters(in: .whitespaces)
        guard !formula.isEmpty else { throw ParseError.emptyFormula }

        var result: [String: Int] = [:]
        var i = formula.startIndex

        while i < formula.endIndex {
            let ch = formula[i]

            guard ch.isUppercase else { throw ParseError.invalidCharacter(ch) }

            var symbol = String(ch)
            i = formula.index(after: i)
            if i < formula.endIndex && formula[i].isLowercase {
                symbol.append(formula[i])
                i = formula.index(after: i)
            }

            var countStr = ""
            while i < formula.endIndex && formula[i].isNumber {
                countStr.append(formula[i])
                i = formula.index(after: i)
            }
            let count = Int(countStr) ?? 1

            result[symbol, default: 0] += count
        }

        let sorted = result.sorted { a, b in
            if a.key == "C" { return true }
            if b.key == "C" { return false }
            if a.key == "H" { return true }
            if b.key == "H" { return false }
            return a.key < b.key
        }

        return sorted.map { ElementCount(symbol: $0.key, count: $0.value) }
    }

    static func normalizeSubscripts(_ s: String) -> String {
        let map: [Character: Character] = [
            "₀":"0","₁":"1","₂":"2","₃":"3","₄":"4",
            "₅":"5","₆":"6","₇":"7","₈":"8","₉":"9"
        ]
        return String(s.map { map[$0] ?? $0 })
    }

    static func displayFormula(from counts: [ElementCount]) -> String {
        let superscriptMap: [Character: String] = [
            "0":"₀","1":"₁","2":"₂","3":"₃","4":"₄",
            "5":"₅","6":"₆","7":"₇","8":"₈","9":"₉"
        ]
        return counts.map { ec in
            if ec.count == 1 {
                return ec.symbol
            } else {
                let sub = String(String(ec.count).map { superscriptMap[$0] ?? String($0) }.joined())
                return ec.symbol + sub
            }
        }.joined()
    }
}
