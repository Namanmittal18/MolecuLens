import Foundation

struct MoleculeOfTheDayEntry: Codable, Identifiable {
    let id: String          
    let moleculeId: String
    let headline: String    
    let funFact: String     
}
