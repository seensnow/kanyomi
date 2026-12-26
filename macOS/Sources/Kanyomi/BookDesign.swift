import SwiftUI

enum BookDesign {
    static let ink = Color(red: 0.105, green: 0.115, blue: 0.115)
    static let paper = Color(red: 0.97, green: 0.94, blue: 0.86)
    static let seal = Color(red: 0.65, green: 0.22, blue: 0.16)
    static let vermilion = Color(red: 0.92, green: 0.54, blue: 0.42)
}

/// A small landscape printed across the foot of the binding.
struct RiverHills: View {
    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 200, y: size.height / 90)
            context.fill(Path(ellipseIn: CGRect(x: 126, y: 8, width: 31, height: 31)),
                         with: .color(BookDesign.vermilion))
            let banks: [[CGPoint]] = [
                [.init(x: 0, y: 50), .init(x: 38, y: 34), .init(x: 54, y: 37),
                 .init(x: 90, y: 19), .init(x: 145, y: 48), .init(x: 200, y: 26)],
                [.init(x: 0, y: 69), .init(x: 54, y: 53), .init(x: 89, y: 58),
                 .init(x: 158, y: 35), .init(x: 200, y: 54)],
                [.init(x: 0, y: 48), .init(x: 40, y: 55), .init(x: 92, y: 75),
                 .init(x: 137, y: 70), .init(x: 200, y: 58)]
            ]
            for (index, bank) in banks.enumerated() {
                var ridge = Path()
                ridge.addLines(bank)
                ridge.addLine(to: CGPoint(x: 200, y: 90))
                ridge.addLine(to: CGPoint(x: 0, y: 90))
                ridge.closeSubpath()
                let pigment = index == 2 ? BookDesign.ink.opacity(0.66) : BookDesign.paper.opacity(0.21)
                context.fill(ridge, with: .color(pigment))
            }
        }
        .aspectRatio(200.0 / 90, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

struct ClothCover: View {
    let title: String
    var miniature = false

    private var usesSlip: Bool {
        title.range(of: #"^[\p{Han}\p{Hiragana}\p{Katakana}]{1,5}$"#, options: .regularExpression) != nil
    }

    var body: some View {
        let cloth = [Color(red: 0.17, green: 0.27, blue: 0.30),
                     Color(red: 0.29, green: 0.31, blue: 0.23),
                     Color(red: 0.34, green: 0.22, blue: 0.21)]
        cloth[title.utf8.reduce(0) { ($0 + Int($1)) % cloth.count }]
            .overlay(alignment: .bottom) { RiverHills() }
            .overlay(alignment: .top) {
                if usesSlip {
                    Text(title.map(String.init).joined(separator: "\n"))
                        .font(.system(size: miniature ? 7 : 19, design: .serif))
                        .foregroundStyle(BookDesign.ink)
                        .padding(.horizontal, miniature ? 2 : 6)
                        .padding(.vertical, miniature ? 3 : 10)
                        .background(BookDesign.paper)
                        .overlay(Rectangle().inset(by: 2).stroke(BookDesign.ink.opacity(0.4), lineWidth: miniature ? 0 : 1))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding([.top, .trailing], miniature ? 6 : 22)
                } else {
                    Text(title)
                        .font(.system(size: miniature ? 10 : 22, design: .serif))
                        .multilineTextAlignment(.center)
                        .lineLimit(miniature ? 2 : 4)
                        .foregroundStyle(BookDesign.paper)
                        .padding(miniature ? 5 : 18)
                }
            }
            .overlay(alignment: .leading) {
                Rectangle().fill(BookDesign.paper.opacity(0.32)).frame(width: 1)
                    .padding(.leading, miniature ? 3 : 9)
            }
            .accessibilityHidden(true)
    }
}
