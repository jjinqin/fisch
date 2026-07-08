import SwiftUI

struct PetSelectionView: View {
//    @Environment(\.dismiss) private var dismiss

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
        }
        .buttonStyle(.plain)
//        .scaledToFit()
    }
    

    //MARK: - layout of the view
    var body: some View {
            VStack(spacing: 24) {
                Spacer()
                Text("Choose your starter pet")
                    .font(.custom("Pixelify Sans", size: 32))

                ///Simple placeholder choices
                HStack(spacing: 16) {
                    petButton("cat1")
                    petButton("dog1")
                    petButton("bird1")
                }

                Spacer()
                
//                Button("confirm selection") {
//                    guard selectedPet != nil else { return }
//                    isOnboardingCompleted = true /// parent will push & present Homeview based on selected pet
//                }
//                .disabled(selectedPet == nil)
//                .font(.custom("Pixelify Sans", size: 20))
//                .fontWeight(.bold)
                Button {
                    guard selectedPet != nil else { return }
                    onConfirm()
                } label: {
                    Text("Confirm selection")
                        .font(.custom("Pixelify Sans", size: 20))
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                }
                .buttonStyle(PixelButtonStyle())
                .disabled(selectedPet == nil)

            }
            .padding()
            .background(Color.cream.ignoresSafeArea())
    }
}

#Preview {
    PetSelectionView(selectedPet: .constant(nil)) { }
}
