import SwiftUI

struct PetSelectionView: View {
    @Environment(\.dismiss) private var dismiss

    ///Binding to reflect a selected pet identifier/name (placeholder)
    @Binding var selectedPet: String?

    ///Callbacks
    let onConfirm: () -> Void
    
    //MARK: - pet button
    @ViewBuilder
    ///changes view when the button is pressed on
    private func petButton(_ name: String) -> some View {
        Button {
            selectedPet = name
        } label: {
            Image(name)
                .interpolation(.none) /// keeps pixel art clean at any size
                .font(.custom("Pixelify Sans", size: 18))
                .padding()
                .frame(maxWidth: .infinity)
                .scaleEffect(selectedPet == name ? 3 : 2)
//                .background(
//                    RoundedRectangle(cornerRadius: 12)
//                        .fill(selectedPet == name ? Color.accentColor.opacity(0.2) : Color.secondary.opacity(0.1))
//                        .scaleEffect(selectedPet == name ? 1.2 : 0.95)
//                )
        }
        .buttonStyle(.plain)
        .scaledToFit()
    }
    

    //MARK: - layout of the view
    var body: some View {
            VStack(spacing: 24) {
                Spacer()
                Text("Choose your starter pet")
                    .font(.custom("Pixelify Sans", size: 32))

                ///Simple placeholder choices
                HStack(spacing: 16) {
                    petButton("cat")
                    petButton("dog")
                    petButton("egg")
                }

                Spacer()

                Button {
                    if selectedPet != nil {
                        onConfirm()
                        dismiss()
                    }
                } label: {
                    Text("Confirm selection")
                        .font(.custom("Pixelify Sans", size: 20))
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(PixelButtonStyle())
                .disabled(selectedPet == nil)

            }
            .padding()
    }
}

#Preview {
    PetSelectionView(selectedPet: .constant(nil)) { }
}
