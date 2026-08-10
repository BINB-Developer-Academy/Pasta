import Foundation

struct Recipe {
    var id = UUID()
    var name: String
    var summary: String
    var imageSystemName: String
    var baseServings: Int
    var cookTimeMinutes: Int
    // Three parallel arrays that are always supposed to stay the same
    // length and line up index-for-index. What could go wrong.
    var ingredientNames: [String]
    var ingredientAmounts: [Double]
    var ingredientUnits: [String]
    var steps: [String]
    var isFav: Bool
}
