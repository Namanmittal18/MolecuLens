import Foundation

struct Reaction: Codable, Identifiable {
    let id: String
    let name: String            
    let equation: String        
    let kidExplanation: String  
    let reactantIds: [String]   
    let productIds: [String]    
    let emoji: String           
}
