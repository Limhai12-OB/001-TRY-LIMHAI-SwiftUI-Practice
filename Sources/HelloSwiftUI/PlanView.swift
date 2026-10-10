import SwiftUI

struct PlanView: View {
    let store: MiseStore
    static let days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
    @State private var pickingDay: Int?
    private var week: [Date] {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        let start = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        return (0..<7).map { calendar.date(byAdding: .day, value: $0, to: start) ?? start }
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("This week").font(MiseStyle.title())
                    Text("\(store.plan.flatMap { $0 }.count) meals planned · \(week[0].formatted(.dateTime.month(.abbreviated).day()))–\(week[6].formatted(.dateTime.day()))").font(.subheadline).foregroundStyle(.secondary)
                    ForEach(0..<7) { day in
                        HStack(alignment: .top, spacing: 12) {
                            VStack(spacing: 4) {
                                Text(String(Self.days[day].prefix(3)).uppercased()).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                                Text(week[day].formatted(.dateTime.day())).font(MiseStyle.title(24))
                            }.frame(width: 44).padding(.top, 10)
                            VStack(spacing: 8) {
                                ForEach(store.plan[day]) { meal in
                                    if let recipe = store.recipes.first(where: { $0.id == meal.recipeID }) {
                                        HStack {
                                            NavigationLink(value: recipe) { RecipeRow(recipe: recipe) }
                                            Button { store.plan[day].removeAll { $0.id == meal.id }; store.save() } label: { Image(systemName: "minus.circle").foregroundStyle(.secondary) }.accessibilityLabel("Remove \(recipe.name) from \(Self.days[day])")
                                        }.padding(8).background(.white, in: RoundedRectangle(cornerRadius: 14))
                                    }
                                }
                                Button { pickingDay = day } label: {
                                    Label(store.plan[day].isEmpty ? "Add a meal" : "Add another", systemImage: "plus").font(.subheadline).foregroundStyle(.secondary).frame(maxWidth: .infinity).padding(12).background(RoundedRectangle(cornerRadius: 12).strokeBorder(.gray.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [5])))
                                }
                            }.dropDestination(for: String.self) { ids, _ in
                                guard let id = ids.first, let recipe = store.recipes.first(where: { $0.id == id }) else { return false }
                                store.add(recipe, day: day); return true
                            }
                        }
                    }
                }.padding(20)
            }.background(MiseStyle.cream).toolbar(.hidden, for: .navigationBar)
                .safeAreaInset(edge: .bottom) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("FAVORITES · DRAG ONTO A DAY, OR TAP").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(store.recipes.filter { store.favorites.contains($0.id) }) { recipe in
                                    Menu { ForEach(0..<7) { day in Button(Self.days[day]) { store.add(recipe, day: day) } } } label: {
                                        RecipePhoto(recipe: recipe).frame(width: 56, height: 56)
                                    }.draggable(recipe.id).accessibilityLabel("Plan \(recipe.name)")
                                }
                                if store.favorites.isEmpty { Text("Favorite recipes to keep them here.").font(.caption).foregroundStyle(.secondary) }
                            }
                        }
                    }.padding(16).background(Color(red: 239/255, green: 233/255, blue: 225/255))
                }
                .navigationDestination(for: Recipe.self) { RecipeDetail(store: store, recipe: $0) }
                .sheet(isPresented: Binding(get: { pickingDay != nil }, set: { if !$0 { pickingDay = nil } })) {
                    NavigationStack {
                        List(store.recipes.sorted { store.favorites.contains($0.id) && !store.favorites.contains($1.id) }) { recipe in
                            Button { if let day = pickingDay { store.add(recipe, day: day) }; pickingDay = nil } label: { RecipeRow(recipe: recipe) }
                        }.navigationTitle("Add to \(Self.days[pickingDay ?? 0])").navigationBarTitleDisplayMode(.inline).toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { pickingDay = nil } } }
                    }
                }
        }
    }
}
struct ShoppingView: View {
    let store: MiseStore
    private let aisles = ["Produce", "Bakery", "Dairy & Eggs", "Seafood", "Pantry", "Other"]
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Shopping list").font(MiseStyle.title())
                    Text("\(store.shopping.filter { store.checked.contains($0.key) }.count) of \(store.shopping.count) items checked · from your weekly plan").font(.subheadline).foregroundStyle(.secondary)
                    if store.shopping.isEmpty { ContentUnavailableView("Your list is empty", systemImage: "basket", description: Text("Add meals to your plan to build a shopping list.")) }
                    ForEach(aisles, id: \.self) { aisle in
                        let items = store.shopping.filter { $0.aisle == aisle }
                        if !items.isEmpty {
                            Text(aisle.uppercased()).font(.caption.weight(.semibold)).foregroundStyle(.secondary).padding(.top, 8)
                            VStack(spacing: 0) {
                                ForEach(items, id: \.key) { item in
                                    Button {
                                        if store.checked.contains(item.key) { store.checked.remove(item.key) } else { store.checked.insert(item.key) }; store.save()
                                    } label: {
                                        HStack(spacing: 12) {
                                            Image(systemName: store.checked.contains(item.key) ? "checkmark.circle.fill" : "circle").font(.title2).foregroundStyle(store.checked.contains(item.key) ? MiseStyle.accent : .gray.opacity(0.4))
                                            Text(item.name.capitalized).strikethrough(store.checked.contains(item.key)).foregroundStyle(store.checked.contains(item.key) ? .secondary : MiseStyle.ink)
                                            Spacer(); Text(item.amount()).font(.subheadline).foregroundStyle(.secondary)
                                        }.padding(14)
                                    }.accessibilityLabel("\(item.name), \(item.amount()), \(store.checked.contains(item.key) ? "checked" : "unchecked")")
                                    if item.key != items.last?.key { Divider().padding(.leading, 48) }
                                }
                            }.background(.white, in: RoundedRectangle(cornerRadius: 18))
                        }
                    }
                    if !store.checked.isEmpty { Button("Reset checkmarks") { store.checked.removeAll(); store.save() }.padding(.vertical) }
                }.padding(20)
            }.background(MiseStyle.cream).toolbar(.hidden, for: .navigationBar)
        }
    }
}
