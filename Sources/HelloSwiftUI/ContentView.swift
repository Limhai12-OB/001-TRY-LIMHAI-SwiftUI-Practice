import SwiftUI

struct ContentView: View {
    @State private var store = MiseStore()
    var body: some View {
        TabView {
            BrowseView(store: store).tabItem { Label("Browse", systemImage: "square.grid.2x2") }
            FavoritesView(store: store).tabItem { Label("Favorites", systemImage: "heart") }
            PlanView(store: store).tabItem { Label("Plan", systemImage: "calendar") }
            ShoppingView(store: store).tabItem { Label("Shopping", systemImage: "list.bullet") }
        }.tint(MiseStyle.accent).preferredColorScheme(.light)
    }
}
struct BrowseView: View {
    let store: MiseStore
    @State private var search = ""
    @State private var category = "All"
    @State private var creating = false
    private var filtered: [Recipe] {
        store.recipes.filter { (category == "All" || (category == "Quick" ? $0.minutes <= 20 : $0.category == category)) && (search.isEmpty || $0.name.localizedCaseInsensitiveContains(search)) }
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()).uppercased()).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                            Text("What’s cooking?").font(MiseStyle.title())
                        }
                        Spacer()
                        Button { creating = true } label: { Image(systemName: "plus").font(.title2).foregroundStyle(.white).frame(width: 44, height: 44).background(MiseStyle.accent, in: Circle()) }.accessibilityLabel("Create recipe")
                    }
                    HStack { Image(systemName: "magnifyingglass").foregroundStyle(.secondary); TextField("Search recipes", text: $search).autocorrectionDisabled() }
                        .padding(12).background(.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(["All", "Breakfast", "Lunch", "Dinner", "Quick"], id: \.self) { item in
                                Button { category = item } label: { Text(item).font(.subheadline.weight(.medium)).padding(.horizontal, 14).padding(.vertical, 8).background(category == item ? MiseStyle.accent : .white, in: Capsule()).foregroundStyle(category == item ? .white : MiseStyle.ink) }
                            }
                        }
                    }
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 18) {
                        ForEach(filtered) { recipe in
                            VStack(alignment: .leading, spacing: 8) {
                                NavigationLink(value: recipe) { RecipePhoto(recipe: recipe).frame(height: 148) }
                                    .overlay(alignment: .topTrailing) {
                                        Button { store.toggleFavorite(recipe.id) } label: { Image(systemName: store.favorites.contains(recipe.id) ? "heart.fill" : "heart").foregroundStyle(MiseStyle.accent).frame(width: 34, height: 34).background(.regularMaterial, in: Circle()) }.padding(8).accessibilityLabel("Toggle favorite for \(recipe.name)")
                                    }
                                NavigationLink(value: recipe) { VStack(alignment: .leading, spacing: 3) { Text(recipe.name).font(.subheadline.weight(.semibold)).foregroundStyle(MiseStyle.ink); Text(recipe.meta).font(.caption).foregroundStyle(.secondary) } }
                            }
                        }
                    }
                    if filtered.isEmpty { ContentUnavailableView.search(text: search) }
                }.padding(20)
            }.background(MiseStyle.cream).toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: Recipe.self) { RecipeDetail(store: store, recipe: $0) }
                .sheet(isPresented: $creating) { CreateRecipeView(store: store) }
        }
    }
}
struct FavoritesView: View {
    let store: MiseStore
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Favorites").font(MiseStyle.title())
                    Text("\(store.favorites.count) recipes to come back to").foregroundStyle(.secondary)
                    ForEach(store.recipes.filter { store.favorites.contains($0.id) }) { recipe in
                        HStack {
                            NavigationLink(value: recipe) { RecipeRow(recipe: recipe) }
                            Button { store.toggleFavorite(recipe.id) } label: { Image(systemName: "heart.fill").foregroundStyle(MiseStyle.accent).padding(10) }.accessibilityLabel("Remove \(recipe.name) from favorites")
                        }.padding(12).background(.white, in: RoundedRectangle(cornerRadius: 18))
                    }
                    if store.favorites.isEmpty { ContentUnavailableView("No favorites yet", systemImage: "heart", description: Text("Tap the heart on any recipe to keep it here.")) }
                }.padding(20)
            }.background(MiseStyle.cream).toolbar(.hidden, for: .navigationBar).navigationDestination(for: Recipe.self) { RecipeDetail(store: store, recipe: $0) }
        }
    }
}
struct RecipeRow: View {
    let recipe: Recipe
    var body: some View {
        HStack(spacing: 14) {
            RecipePhoto(recipe: recipe).frame(width: 60, height: 60)
            VStack(alignment: .leading, spacing: 4) { Text(recipe.name).font(.headline).foregroundStyle(MiseStyle.ink); Text(recipe.meta).font(.caption).foregroundStyle(.secondary) }
            Spacer()
        }
    }
}
