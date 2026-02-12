import Foundation

enum SampleData {
    static let drinks: [MenuItem] = [
        .init(id: UUID(), title: "Еспресо", subtitle: "Кафе • топло", imageName: "espresso"),
        .init(id: UUID(), title: "Лимонада", subtitle: "Освежително • ладно", imageName: "lemonade"),
        .init(id: UUID(), title: "Кока-Кола", subtitle: "Газирано • 0.33L", imageName: "coke")
    ]

    static let food: [MenuItem] = [
        .init(id: UUID(), title: "Пица", subtitle: "Печено • сирење/сос", imageName: "pizza"),
        .init(id: UUID(), title: "Бургер", subtitle: "Сендвич • говедско", imageName: "burger"),
        .init(id: UUID(), title: "Салата", subtitle: "Здрава • свежа", imageName: "salad")
    ]
}
