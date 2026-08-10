import SwiftUI

struct RecipeListView: View {
    @ObservedObject var store = RecipeStore.shared
    @State var searchText = ""
    @State var showFavOnly = false
    @State var poppedHeart = ""

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.99, green: 0.96, blue: 0.90), Color(red: 0.97, green: 0.92, blue: 0.82)],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Pasta Projects")
                                .font(.system(size: 34, weight: .heavy, design: .rounded))
                                .foregroundStyle(Color(red: 0.55, green: 0.15, blue: 0.10))
                            Text("Handmade recipes, from scratch")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundStyle(.secondary)
                                .italic()
                        }
                        .padding(.top, 8)
                        .padding(.horizontal, 20)

                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass")
                                .foregroundStyle(.secondary)
                            TextField("Search pasta recipes", text: $searchText)
                                .font(.system(size: 16, design: .rounded))
                            if searchText != "" {
                                Button {
                                    searchText = ""
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)
                        )
                        .padding(.horizontal, 20)

                        HStack(spacing: 10) {
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                    showFavOnly = false
                                }
                            } label: {
                                Text("All")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule().fill(showFavOnly ? Color.white : Color(red: 0.80, green: 0.20, blue: 0.16))
                                    )
                                    .foregroundStyle(showFavOnly ? Color.primary : Color.black)
                                    .overlay(Capsule().stroke(Color.black.opacity(0.06), lineWidth: showFavOnly ? 1 : 0))
                            }
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                    showFavOnly = true
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "heart.fill")
                                        .font(.system(size: 12))
                                    Text("Favorites")
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule().fill(showFavOnly ? Color(red: 0.80, green: 0.20, blue: 0.16) : Color.white)
                                )
                                .foregroundStyle(showFavOnly ? Color.white : Color.primary)
                                .overlay(Capsule().stroke(Color.black.opacity(0.06), lineWidth: showFavOnly ? 0 : 1))
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 20)

                        if getList().isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: showFavOnly ? "heart.slash" : "text.magnifyingglass")
                                    .font(.system(size: 34))
                                    .foregroundStyle(.secondary)
                                Text(showFavOnly ? "No favorites yet" : "No recipes match \"\(searchText)\"")
                                    .font(.system(size: 15, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 60)
                        } else {
                            LazyVStack(spacing: 14) {
                                ForEach(getList().indices, id: \.self) { i in
                                    let r = getList()[i]
                                    NavigationLink {
                                        RecipeDetailView(recipe: r)
                                    } label: {
                                        recipeCard(r: r, i: i)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 24)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }

    func recipeCard(r: Recipe, i: Int) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [store.themeColor(for: r.name), store.themeColorLight(for: r.name)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 58, height: 58)
                Image(systemName: r.imageSystemName)
                    .font(.system(size: 22))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(r.name)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                Text(r.summary)
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    HStack(spacing: 3) {
                        Image(systemName: "clock")
                        Text("\(r.cookTimeMinutes) min")
                    }
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.black.opacity(0.05)))

                    Text(store.difficultyText(for: r.cookTimeMinutes))
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(store.difficultyColor(for: r.cookTimeMinutes).opacity(0.15)))
                        .foregroundStyle(store.difficultyColor(for: r.cookTimeMinutes))
                }
                .padding(.top, 2)
            }

            Spacer(minLength: 4)

            Button {
                store.toggleFav(at: i)
                poppedHeart = r.name
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    poppedHeart = ""
                }
            } label: {
                Image(systemName: r.isFav ? "heart.fill" : "heart")
                    .font(.system(size: 20))
                    .foregroundStyle(r.isFav ? Color(red: 0.80, green: 0.20, blue: 0.16) : .secondary)
                    .scaleEffect(poppedHeart == r.name ? 1.35 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.4), value: poppedHeart)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
        )
    }

    // Filters + searches the recipe list. Gets called a few times per
    // render since the view doesn't cache the result anywhere.
    func getList() -> [Recipe] {
        var result = store.recipes
        if showFavOnly {
            result = result.filter { $0.isFav }
        }
        if searchText != "" {
            var filtered: [Recipe] = []
            for r in result {
                if r.name.lowercased().contains(searchText.lowercased()) {
                    filtered.append(r)
                }
            }
            result = filtered
        }
        return result
    }
}

#Preview {
    RecipeListView()
}
