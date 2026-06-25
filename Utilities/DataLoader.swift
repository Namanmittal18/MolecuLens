import Foundation

struct DataLoader {

    static func load<T: Decodable>(_ filename: String) -> T {
        
        let parts = filename.split(separator: ".", maxSplits: 1)
        let name = parts.count > 0 ? String(parts[0]) : filename
        let ext  = parts.count > 1 ? String(parts[1]) : ""
        guard let url = Bundle.main.url(forResource: name, withExtension: ext) else {
            fatalError("[DataLoader] Could not find \(filename) in bundle. Ensure Package.swift has resources: [.process(\"Data\")].")
        }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            fatalError("[DataLoader] Failed to decode \(filename): \(error)")
        }
    }
}

@MainActor
final class MoleculeStore: ObservableObject {
    static let shared = MoleculeStore()

    let allMolecules: [Molecule]
    let allElements: [String: Element]     
    let reactions: [Reaction]
    let objectMap: [String: [String]]      
    let moleculeOfTheDayList: [MoleculeOfTheDayEntry]

    var moleculesById: [String: Molecule]

    private init() {
        allMolecules = DataLoader.load("MoleculeDatabase.json")
        let elements: [Element] = DataLoader.load("ElementDatabase.json")
        allElements = Dictionary(uniqueKeysWithValues: elements.map { ($0.symbol, $0) })
        reactions = DataLoader.load("ReactionDatabase.json")
        let rawMap: [ObjectMoleculeMapEntry] = DataLoader.load("ObjectMoleculeMap.json")
        objectMap = Dictionary(uniqueKeysWithValues: rawMap.map { ($0.objectLabel, $0.moleculeIds) })
        moleculeOfTheDayList = DataLoader.load("MoleculeOfTheDay.json")
        moleculesById = Dictionary(uniqueKeysWithValues: allMolecules.map { ($0.id, $0) })
    }

    var moleculeOfTheDay: (entry: MoleculeOfTheDayEntry, molecule: Molecule)? {
        guard !moleculeOfTheDayList.isEmpty else { return nil }
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let index = (dayOfYear - 1) % moleculeOfTheDayList.count
        let entry = moleculeOfTheDayList[index]
        guard let molecule = moleculesById[entry.moleculeId] else { return nil }
        return (entry, molecule)
    }

    func molecule(forFormula formula: String) -> Molecule? {
        let normalized = formula.uppercased().replacingOccurrences(of: " ", with: "")
        return allMolecules.first {
            $0.formula.uppercased() == normalized
        }
    }

    func molecules(in category: MoleculeCategory) -> [Molecule] {
        allMolecules.filter { $0.category == category }
    }
}

private struct ObjectMoleculeMapEntry: Codable {
    let objectLabel: String
    let moleculeIds: [String]
}
