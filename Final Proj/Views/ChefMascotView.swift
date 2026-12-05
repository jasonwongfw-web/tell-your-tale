import SwiftUI

/// A simple hand-drawn (via SwiftUI shapes) mascot - a friendly sous chef -
/// used to warm up empty states and the welcome screen without relying on
/// any image assets.
struct ChefMascotView: View {
    var size: CGFloat = 120
    var tint: Color = .orange

    var body: some View {
        VStack(spacing: -size * 0.06) {
            hat
            face
        }
        .frame(width: size, height: size * 1.25)
        .accessibilityHidden(true)
    }

    private var hat: some View {
        VStack(spacing: -size * 0.04) {
            HStack(spacing: -size * 0.14) {
                Circle().frame(width: size * 0.26, height: size * 0.26)
                Circle().frame(width: size * 0.32, height: size * 0.34)
                Circle().frame(width: size * 0.26, height: size * 0.26)
            }
            RoundedRectangle(cornerRadius: size * 0.06)
                .frame(width: size * 0.58, height: size * 0.14)
        }
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.08), radius: 1.5, y: 1)
        .zIndex(1)
    }

    private var face: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [tint, tint.opacity(0.85)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: size * 0.78, height: size * 0.78)
            .overlay {
                VStack(spacing: size * 0.1) {
                    HStack(spacing: size * 0.18) {
                        eye
                        eye
                    }
                    smile
                }
            }
            .overlay {
                HStack(spacing: size * 0.56) {
                    cheek
                    cheek
                }
                .offset(y: size * 0.1)
            }
    }

    private var eye: some View {
        Circle()
            .fill(.black)
            .frame(width: size * 0.06, height: size * 0.06)
    }

    private var cheek: some View {
        Circle()
            .fill(Color.pink.opacity(0.35))
            .frame(width: size * 0.12, height: size * 0.08)
    }

    private var smile: some View {
        Capsule()
            .trim(from: 0.0, to: 0.5)
            .stroke(.black, style: StrokeStyle(lineWidth: size * 0.018, lineCap: .round))
            .frame(width: size * 0.24, height: size * 0.16)
            .rotationEffect(.degrees(180))
    }
}

#Preview {
    ChefMascotView()
        .padding()
}
