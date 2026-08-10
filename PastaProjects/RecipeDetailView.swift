import SwiftUI

struct RecipeDetailView: View {
    var recipe: Recipe
    @State var servings: Int = 0
    @ObservedObject var store = RecipeStore.shared
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            Color(red: 0.99, green: 0.96, blue: 0.90)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ZStack(alignment: .bottomLeading) {
                        RoundedRectangle(cornerRadius: 28)
                            .fill(
                                LinearGradient(
                                    colors: [store.themeColor(for: recipe.name), store.themeColorLight(for: recipe.name)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                )
                            )
                            .frame(height: 190)
                            .overlay(
                                Image(systemName: recipe.imageSystemName)
                                    .font(.system(size: 90))
                                    .foregroundStyle(.white.opacity(0.18))
                                    .offset(x: 90, y: -10)
                            )

                        VStack(alignment: .leading, spacing: 6) {
                            Text(recipe.name)
                                .font(.system(size: 26, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                            HStack(spacing: 8) {
                                badge(icon: "clock", text: "\(recipe.cookTimeMinutes) min")
                                badge(icon: "gauge.medium", text: store.difficultyText(for: recipe.cookTimeMinutes))
                            }
                        }
                        .padding(20)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    Text(recipe.summary)
                        .font(.system(size: 15, design: .rounded))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 24)

                    // Servings picker
                    VStack(alignment: .leading, spacing: 10) {
                        sectionTitle("Servings")
                        HStack {
                            Text("\(servings) \(servings == 1 ? "serving" : "servings")")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                            Spacer()
                            HStack(spacing: 0) {
                                Button {
                                    if servings > 1 {
                                        servings = servings - 1
                                    }
                                } label: {
                                    Image(systemName: "minus")
                                        .frame(width: 40, height: 36)
                                }
                                Rectangle().fill(Color.black.opacity(0.08)).frame(width: 1, height: 24)
                                Button {
                                    if servings < 12 {
                                        servings = servings + 1
                                    }
                                } label: {
                                    Image(systemName: "plus")
                                        .frame(width: 40, height: 36)
                                }
                            }
                            .foregroundStyle(.primary)
                            .background(Capsule().fill(Color.white))
                            .overlay(Capsule().stroke(Color.black.opacity(0.06), lineWidth: 1))
                        }
                    }
                    .padding(.horizontal, 24)

                    // Ingredients
                    VStack(alignment: .leading, spacing: 10) {
                        sectionTitle("Ingredients")
                        VStack(spacing: 0) {
                            ForEach(0..<recipe.ingredientNames.count, id: \.self) { i in
                                // scaling math, copy-pasted here instead of reusing
                                // RecipeStore.scaledAmount / formatAmount
                                let scale = servings / recipe.baseServings
                                let amt = recipe.ingredientAmounts[i] * Double(scale)
                                let amtText = amt == Double(Int(amt)) ? "\(Int(amt))" : String(format: "%.2f", amt)

                                HStack {
                                    Circle()
                                        .fill(store.themeColor(for: recipe.name))
                                        .frame(width: 6, height: 6)
                                    Text(recipe.ingredientNames[i])
                                        .font(.system(size: 15, design: .rounded))
                                    Spacer()
                                    Text("\(amtText) \(recipe.ingredientUnits[i])")
                                        .font(.system(size: 14, weight: .medium, design: .rounded))
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 10)

                                if i < recipe.ingredientNames.count - 1 {
                                    Divider()
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                        )
                    }
                    .padding(.horizontal, 24)

                    // Steps
                    VStack(alignment: .leading, spacing: 10) {
                        sectionTitle("Steps")
                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(0..<recipe.steps.count, id: \.self) { i in
                                HStack(alignment: .top, spacing: 12) {
                                    Text("\(i + 1)")
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .foregroundStyle(.white)
                                        .frame(width: 24, height: 24)
                                        .background(Circle().fill(store.themeColor(for: recipe.name)))
                                    Text(recipe.steps[i])
                                        .font(.system(size: 15, design: .rounded))
                                }
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                        )
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            servings = recipe.baseServings
        }
    }

    func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundStyle(.secondary)
            .textCase(.uppercase)
            .tracking(0.5)
    }

    func badge(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
            Text(text)
        }
        .font(.system(size: 12, weight: .semibold, design: .rounded))
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(Color.black.opacity(0.22)))
    }
}

#Preview {
    NavigationStack {
        RecipeDetailView(recipe: RecipeStore.shared.recipes[0])
    }
}
