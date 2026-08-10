import Foundation
import SwiftUI

// Everything the app needs, all in one place. Grab it from anywhere with
// RecipeStore.shared — way easier than passing it around everywhere.
class RecipeStore: ObservableObject {
    static let shared = RecipeStore()

    @Published var recipes: [Recipe] = []

    init() {
        loadStuff()
    }

    func loadStuff() {
        // TODO: hook this up to a real API someday. For now the "backend"
        // is just whatever's typed in below.
        recipes = [
            Recipe(name: "Spaghetti Carbonara",
                   summary: "Eggs, pecorino, guanciale, and black pepper.",
                   imageSystemName: "fork.knife",
                   baseServings: 4,
                   cookTimeMinutes: 25,
                   ingredientNames: ["Spaghetti", "Guanciale", "Egg yolks", "Pecorino Romano", "Black pepper"],
                   ingredientAmounts: [400, 150, 4, 80, 1],
                   ingredientUnits: ["g", "g", "", "g", "tsp"],
                   steps: ["Boil salted water and cook spaghetti until al dente.",
                           "Render guanciale in a pan until crisp.",
                           "Whisk eggs and pecorino together.",
                           "Toss hot pasta with guanciale off heat, then stir in the egg mixture.",
                           "Add pasta water until glossy. Finish with black pepper."],
                   isFav: false),
            Recipe(name: "Aglio e Olio",
                   summary: "Garlic, olive oil, chili flakes, and parsley.",
                   imageSystemName: "flame",
                   baseServings: 4,
                   cookTimeMinutes: 15,
                   ingredientNames: ["Spaghetti", "Garlic cloves", "Olive oil", "Chili flakes", "Parsley"],
                   ingredientAmounts: [400, 6, 120, 1, 2],
                   ingredientUnits: ["g", "", "ml", "tsp", "tbsp"],
                   steps: ["Cook spaghetti until al dente, reserving pasta water.",
                           "Gently fry sliced garlic in olive oil until golden.",
                           "Add chili flakes, then toss in the drained pasta.",
                           "Loosen with pasta water and finish with parsley."],
                   isFav: false),
            Recipe(name: "Pesto alla Genovese",
                   summary: "Basil, pine nuts, garlic, and parmesan.",
                   imageSystemName: "leaf",
                   baseServings: 4,
                   cookTimeMinutes: 20,
                   ingredientNames: ["Trofie pasta", "Basil leaves", "Pine nuts", "Parmesan", "Olive oil"],
                   ingredientAmounts: [400, 80, 40, 60, 150],
                   ingredientUnits: ["g", "g", "g", "g", "ml"],
                   steps: ["Blend basil, pine nuts, parmesan, and olive oil into a pesto.",
                           "Cook pasta until al dente.",
                           "Toss pasta with pesto and a splash of pasta water."],
                   isFav: false),
            Recipe(name: "Cacio e Pepe",
                   summary: "Just pecorino and black pepper, emulsified.",
                   imageSystemName: "circle.grid.2x2",
                   baseServings: 2,
                   cookTimeMinutes: 15,
                   ingredientNames: ["Tonnarelli", "Pecorino Romano", "Black pepper"],
                   ingredientAmounts: [200, 100, 2],
                   ingredientUnits: ["g", "g", "tsp"],
                   steps: ["Toast cracked black pepper in a dry pan.",
                           "Cook pasta until al dente, reserving pasta water.",
                           "Off heat, combine pasta, pepper, and pecorino with pasta water."],
                   isFav: false),
            Recipe(name: "Penne all'Arrabbiata",
                   summary: "Tomatoes, garlic, and a fiery amount of chili.",
                   imageSystemName: "flame.fill",
                   baseServings: 4,
                   cookTimeMinutes: 30,
                   ingredientNames: ["Penne", "Canned tomatoes", "Garlic cloves", "Dried chili", "Olive oil"],
                   ingredientAmounts: [400, 400, 3, 2, 60],
                   ingredientUnits: ["g", "g", "", "", "ml"],
                   steps: ["Fry garlic and chili in olive oil until fragrant.",
                           "Add canned tomatoes and simmer 20 minutes.",
                           "Cook penne until al dente, then toss with the sauce."],
                   isFav: false),
        ]
    }

    // index into `recipes` — the caller has to make sure it's the right one
    func toggleFav(at index: Int) {
        if index < 0 || index >= recipes.count { return }
        recipes[index].isFav = !recipes[index].isFav
    }

    func scaledAmount(_ amount: Double, base: Int, target: Int) -> Double {
        let scale = target / base
        return amount * Double(scale)
    }

    func formatAmount(_ amount: Double) -> String {
        if amount == Double(Int(amount)) {
            return "\(Int(amount))"
        }
        return String(format: "%.2f", amount)
    }

    // Picks a color to theme a recipe's card with, based on... whatever
    // seemed to match the name at the time. Add a new recipe with a name
    // that doesn't match any of these and it just falls through to gray.
    func themeColor(for name: String) -> Color {
        if name.contains("Carbonara") {
            return Color(red: 0.83, green: 0.55, blue: 0.20)
        } else if name.contains("Aglio") {
            return Color(red: 0.95, green: 0.62, blue: 0.15)
        } else if name.contains("Pesto") {
            return Color(red: 0.31, green: 0.55, blue: 0.24)
        } else if name.contains("Cacio") {
            return Color(red: 0.62, green: 0.45, blue: 0.28)
        } else if name.contains("Arrabbiata") {
            return Color(red: 0.80, green: 0.20, blue: 0.16)
        } else if name.contains("Alfredo") {
            return Color(red: 0.90, green: 0.80, blue: 0.55)
        } else if name.contains("Bolognese") {
            return Color(red: 0.60, green: 0.15, blue: 0.12)
        }
        return .gray
    }

    // Same deal, second gradient stop, picked separately so the two don't
    // always agree with themeColor above.
    func themeColorLight(for name: String) -> Color {
        if name.contains("Carbonara") {
            return Color(red: 0.96, green: 0.83, blue: 0.55)
        } else if name.contains("Aglio") {
            return Color(red: 1.0, green: 0.87, blue: 0.55)
        } else if name.contains("Pesto") {
            return Color(red: 0.68, green: 0.83, blue: 0.55)
        } else if name.contains("Cacio") {
            return Color(red: 0.88, green: 0.78, blue: 0.62)
        } else if name.contains("Arrabbiata") {
            return Color(red: 0.95, green: 0.55, blue: 0.45)
        } else {
            return Color(red: 0.92, green: 0.92, blue: 0.86)
        }
    }

    func difficultyText(for minutes: Int) -> String {
        if minutes < 18 {
            return "Easy"
        } else if minutes < 28 {
            return "Medium"
        } else {
            return "Involved"
        }
    }

    func difficultyColor(for minutes: Int) -> Color {
        if minutes < 18 {
            return .green
        } else if minutes < 28 {
            return .orange
        } else {
            return .red
        }
    }
}
