import SwiftUI
import Observation

struct Ingredient: Codable, Hashable {
    var quantity: Double
    var unit: String
    var name: String
    var aisle: String
    var key: String { "\(name.lowercased())|\(unit.lowercased())" }
    func amount(multiplier: Double = 1) -> String {
        let value = quantity * multiplier
        return "\(value.formatted(.number.precision(.fractionLength(0...2)))) \(unit)".trimmingCharacters(in: .whitespaces)
    }
}
struct CookingStep: Codable, Hashable { var text: String; var seconds: Int }
struct Recipe: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var category: String
    var minutes: Int
    var servings: Int
    var image: String?
    var description: String
    var ingredients: [Ingredient]
    var steps: [CookingStep]
    var meta: String { "\(minutes) min · \(category)" }
}
struct PlannedMeal: Codable, Identifiable {
    var id = UUID()
    var recipeID: String
    var servings: Int
}
@Observable final class MiseStore {
    var recipes: [Recipe] = []
    var favorites: Set<String> = ["shak", "cannelloni", "teriyaki"]
    var plan: [[PlannedMeal]] = Array(repeating: [], count: 7)
    var checked: Set<String> = []
    private struct Snapshot: Codable {
        var recipes: [Recipe]; var favorites: Set<String>; var plan: [[PlannedMeal]]; var checked: Set<String>
    }
    init() {
        if let data = UserDefaults.standard.data(forKey: "mise.data"), let saved = try? JSONDecoder().decode(Snapshot.self, from: data), saved.plan.count == 7 {
            recipes = saved.recipes; favorites = saved.favorites; plan = saved.plan; checked = saved.checked
        } else if let url = Bundle.module.url(forResource: "recipes", withExtension: "json"), let data = try? Data(contentsOf: url), let seed = try? JSONDecoder().decode([Recipe].self, from: data) {
            recipes = seed
            for (day, id) in [(0, "shak"), (2, "penne"), (3, "salad"), (5, "benedict")] {
                plan[day] = [PlannedMeal(recipeID: id, servings: 2)]
            }
        }
    }
    func save() {
        if let data = try? JSONEncoder().encode(Snapshot(recipes: recipes, favorites: favorites, plan: plan, checked: checked)) { UserDefaults.standard.set(data, forKey: "mise.data") }
    }
    func toggleFavorite(_ id: String) {
        if favorites.contains(id) { favorites.remove(id) } else { favorites.insert(id) }; save()
    }
    func add(_ recipe: Recipe, day: Int, servings: Int? = nil) {
        plan[day].append(PlannedMeal(recipeID: recipe.id, servings: servings ?? recipe.servings)); save()
    }
    var shopping: [Ingredient] {
        var result: [String: Ingredient] = [:]
        for meal in plan.flatMap({ $0 }) {
            guard let recipe = recipes.first(where: { $0.id == meal.recipeID }) else { continue }
            for ingredient in recipe.ingredients {
                var item = ingredient
                item.quantity *= Double(meal.servings) / Double(recipe.servings)
                if let old = result[item.key] { item.quantity += old.quantity }
                result[item.key] = item
            }
        }
        return result.values.sorted { $0.name < $1.name }
    }
}
enum MiseStyle {
    static let cream = Color(red: 246/255, green: 242/255, blue: 236/255)
    static let accent = Color(red: 196/255, green: 80/255, blue: 47/255)
    static let ink = Color(red: 29/255, green: 27/255, blue: 24/255)
    static func title(_ size: CGFloat = 34) -> Font { .system(size: size, weight: .semibold, design: .serif) }
}
struct RecipePhoto: View {
    let recipe: Recipe
    var body: some View {
        GeometryReader { proxy in
            if let image = recipe.image {
                Image("\(image).jpg", bundle: .module).resizable().scaledToFill().frame(width: proxy.size.width, height: proxy.size.height).clipped()
            } else {
                MiseStyle.accent.overlay(Text(String(recipe.name.prefix(1))).font(MiseStyle.title(48)).foregroundStyle(.white))
            }
        }.clipShape(RoundedRectangle(cornerRadius: 18))
    }
}
