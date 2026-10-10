import SwiftUI

struct RecipeDetail: View {
    let store: MiseStore
    let recipe: Recipe
    @State private var servings: Int
    @State private var cooking = false
    @State private var planned = false
    init(store: MiseStore, recipe: Recipe) { self.store = store; self.recipe = recipe; _servings = State(initialValue: recipe.servings) }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                RecipePhoto(recipe: recipe).frame(height: 260)
                Text(recipe.name).font(MiseStyle.title())
                Text(recipe.meta).foregroundStyle(MiseStyle.accent)
                Text(recipe.description).foregroundStyle(.secondary)
                HStack {
                    Button { store.toggleFavorite(recipe.id) } label: { Label("Favorite", systemImage: store.favorites.contains(recipe.id) ? "heart.fill" : "heart") }
                    Spacer()
                    Menu { ForEach(0..<7) { day in Button(PlanView.days[day]) { store.add(recipe, day: day, servings: servings); planned = true } } } label: { Label("Add to plan", systemImage: "calendar.badge.plus") }
                }
                HStack { Text("Ingredients").font(MiseStyle.title(24)); Spacer(); Stepper("\(servings) servings", value: $servings, in: 1...16).fixedSize() }
                VStack(spacing: 0) {
                    ForEach(recipe.ingredients, id: \.self) { item in
                        HStack { Text(item.name.capitalized); Spacer(); Text(item.amount(multiplier: Double(servings) / Double(recipe.servings))).foregroundStyle(.secondary) }.padding(.vertical, 12)
                        Divider()
                    }
                }
                Text("Method").font(MiseStyle.title(24))
                ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 14) {
                        Text("\(index + 1)").font(.headline).foregroundStyle(MiseStyle.accent).frame(width: 30, height: 30).background(MiseStyle.accent.opacity(0.1), in: Circle())
                        VStack(alignment: .leading, spacing: 8) { Text(step.text); if step.seconds > 0 { Label("\(step.seconds / 60) min", systemImage: "timer").font(.caption).foregroundStyle(MiseStyle.accent) } }
                    }
                }
            }.padding(20)
        }.background(MiseStyle.cream).navigationTitle("").navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) { Button { cooking = true } label: { Label("Start cooking", systemImage: "play.fill").font(.headline).frame(maxWidth: .infinity).padding(16).background(MiseStyle.accent, in: Capsule()).foregroundStyle(.white) }.padding().background(MiseStyle.cream) }
            .sheet(isPresented: $cooking) { CookingView(recipe: recipe) }
            .alert("Added to your plan", isPresented: $planned) { Button("OK", role: .cancel) {} }
    }
}
struct CookingView: View {
    let recipe: Recipe
    @Environment(\.dismiss) private var dismiss
    @State private var index = 0
    @State private var deadline: Date?
    @State private var remaining = 0
    @State private var timerFinished = false
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let seconds = deadline.map { max(0, Int(ceil($0.timeIntervalSince(context.date)))) } ?? remaining
            VStack(alignment: .leading, spacing: 28) {
                HStack { Text(recipe.name).font(.headline); Spacer(); Button("Close") { dismiss() } }
                HStack(spacing: 5) { ForEach(recipe.steps.indices, id: \.self) { i in Capsule().fill(i <= index ? MiseStyle.accent : .white.opacity(0.16)).frame(height: 4) } }
                Text("STEP \(index + 1) OF \(recipe.steps.count)").font(.caption.weight(.semibold)).foregroundStyle(.white.opacity(0.6))
                Text(recipe.steps[index].text).font(MiseStyle.title(32))
                if recipe.steps[index].seconds > 0 {
                    Text(String(format: "%02d:%02d", seconds / 60, seconds % 60)).font(.system(size: 64, weight: .light, design: .monospaced))
                    Button(deadline == nil ? (remaining == 0 ? "Start timer" : "Resume timer") : "Pause timer") {
                        if deadline != nil { remaining = seconds; deadline = nil }
                        else { deadline = Date.now.addingTimeInterval(Double(remaining > 0 ? remaining : recipe.steps[index].seconds)) }
                    }.buttonStyle(.bordered).tint(.white)
                    if timerFinished { Label("Timer finished", systemImage: "bell.fill").foregroundStyle(.orange) }
                }
                Spacer()
                if index + 1 < recipe.steps.count { Text("Up next: \(recipe.steps[index + 1].text)").foregroundStyle(.white.opacity(0.5)) }
                HStack {
                    Button("Previous") { move(-1) }.disabled(index == 0)
                    Spacer()
                    Button(index == recipe.steps.count - 1 ? "Finish" : "Next step") { if index == recipe.steps.count - 1 { dismiss() } else { move(1) } }.buttonStyle(.borderedProminent).tint(MiseStyle.accent)
                }
            }.padding(28).foregroundStyle(.white).frame(maxWidth: .infinity, maxHeight: .infinity).background(MiseStyle.ink)
                .onChange(of: seconds) { _, value in if value == 0 && deadline != nil { deadline = nil; remaining = 0; timerFinished = true } }
        }.onAppear { remaining = recipe.steps[0].seconds }
    }
    private func move(_ delta: Int) { index += delta; deadline = nil; remaining = recipe.steps[index].seconds; timerFinished = false }
}
struct CreateRecipeView: View {
    let store: MiseStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var category = "Dinner"
    @State private var minutes = 30
    @State private var servings = 2
    @State private var ingredients = ""
    @State private var steps = ""
    @State private var discard = false
    private var ingredientLines: [String] { ingredients.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty } }
    private var stepLines: [String] { steps.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty } }
    var body: some View {
        NavigationStack {
            Form {
                Section("Recipe") {
                    TextField("Recipe name", text: $name)
                    Picker("Category", selection: $category) { ForEach(["Breakfast", "Lunch", "Dinner"], id: \.self) { Text($0) } }
                    Stepper("\(minutes) minutes", value: $minutes, in: 1...240)
                    Stepper("\(servings) servings", value: $servings, in: 1...16)
                }
                Section("Ingredients · one per line (e.g. 200 g rice)") { TextEditor(text: $ingredients).frame(minHeight: 110) }
                Section("Method · one step per line") { TextEditor(text: $steps).frame(minHeight: 140) }
            }.scrollContentBackground(.hidden).background(MiseStyle.cream).navigationTitle("New recipe").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { if !name.isEmpty || !ingredients.isEmpty || !steps.isEmpty { discard = true } else { dismiss() } } }
                    ToolbarItem(placement: .confirmationAction) { Button("Save") { save() }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || ingredientLines.isEmpty || stepLines.isEmpty) }
                }.confirmationDialog("Discard this recipe?", isPresented: $discard, titleVisibility: .visible) { Button("Discard", role: .destructive) { dismiss() } }.interactiveDismissDisabled(!name.isEmpty || !ingredients.isEmpty || !steps.isEmpty)
        }
    }
    private func save() {
        let items = ingredientLines.map { line -> Ingredient in
            let parts = line.split(separator: " ").map(String.init)
            guard let first = parts.first, let qty = Double(first), parts.count > 1 else { return Ingredient(quantity: 1, unit: "", name: line, aisle: "Other") }
            let hasUnit = ["g", "kg", "ml", "l", "tsp", "tbsp", "cup", "cups", "clove", "cloves", "can", "bunch"].contains(parts[1].lowercased()) && parts.count > 2
            return Ingredient(quantity: qty, unit: hasUnit ? parts[1] : "", name: parts.dropFirst(hasUnit ? 2 : 1).joined(separator: " "), aisle: "Other")
        }
        store.recipes.insert(Recipe(id: UUID().uuidString, name: name.trimmingCharacters(in: .whitespaces), category: category, minutes: minutes, servings: servings, image: nil, description: "Your own recipe.", ingredients: items, steps: stepLines.map { CookingStep(text: $0, seconds: 0) }), at: 0)
        store.save(); dismiss()
    }
}
