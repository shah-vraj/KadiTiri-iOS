import SwiftUI

struct HomeBottomNavigationView: View {

    let items: [BottomNavigationItemData]
    let selectedType: HomeScreenType

    var body: some View {
        HStack {
            ForEach(items, id: \.type) { item in
                BottomNavigationItemView(data: item, isSelected: item.type == selectedType)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(16)
        .background(
            TopRoundedRectangle(radius: 18)
                .fill(.appOnPrimary)
        )
        .padding(.bottom, 0)
    }
}

private struct BottomNavigationItemView: View {

    let data: BottomNavigationItemData
    let isSelected: Bool

    var body: some View {
        Button(action: data.onClick) {
            VStack(spacing: 2) {
                switch data.image {
                case .systemImage(let name):
                    Image(systemName: name)
                        .foregroundStyle(
                            isSelected
                                ? .appPrimary
                                : .appPrimary.opacity(0.5)
                        )
                        .imageScale(.large)

                case .customImage(let name):
                    Image(name)
                        .foregroundStyle(
                            isSelected
                                ? .appPrimary
                                : .appPrimary.opacity(0.5)
                        )
                }

                Text(data.text)
                    .font(.kadiBodyMedium)
                    .foregroundStyle(.appPrimary)
            }
            .padding(5)
        }
        .buttonStyle(.plain)
    }
}

private struct TopRoundedRectangle: Shape {
    let radius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.maxY))
        path.addLine(to: CGPoint(x: 0, y: radius))
        path.addQuadCurve(
            to: CGPoint(x: radius, y: 0),
            control: CGPoint(x: 0, y: 0)
        )
        path.addLine(to: CGPoint(x: rect.maxX - radius, y: 0))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: radius),
            control: CGPoint(x: rect.maxX, y: 0)
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

//#Preview {
//    HomeBottomNavigationView(
//        items: [
//            BottomNavigationItemData(
//                type: .availableRooms,
//                image: .systemImage("house.fill"),
//                text: AppStrings.rooms,
//                onClick: {}
//            ),
//            BottomNavigationItemData(
//                type: .history,
//                image: .systemImage("clock.fill"),
//                text: AppStrings.history,
//                onClick: {}
//            ),
//            BottomNavigationItemData(
//                type: .profile,
//                image: .systemImage("person.fill"),
//                text: AppStrings.profile,
//                onClick: {}
//            ),
//        ],
//        selectedType: .availableRooms
//    )
//}
