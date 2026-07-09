import SwiftUI

struct PetSelectionView: View {
//    @Environment(\.dismiss) private var dismiss

    @ObservedObject var petStore: PetStore
    @State private var selectedSpecies: PetSpecies?

    ///Callbacks
    let onConfirm: () -> Void
    
    //MARK: - pet button
    @ViewBuilder
    ///changes view when the button is pressed on
    private func petButton(_ species: PetSpecies) -> some View {
        let previewPet = PetProgress(species: species)

        Button {
            selectedSpecies = species
        } label: {
            Image(previewPet.assetName)
                .interpolation(.none) /// keeps pixel art clean at any size
                .font(.custom("Pixelify Sans", size: 18))
                .padding()
                .frame(maxWidth: .infinity)
                .scaleEffect(selectedSpecies == species ? 3 : 2)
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
                    petButton(.cat)
                    petButton(.dog)
                    petButton(.bird)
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
                    guard let selectedSpecies else { return }
                    petStore.selectStarter(selectedSpecies)
                    onConfirm()
                } label: {
                    Text("Confirm selection")
                        .font(.custom("Pixelify Sans", size: 20))
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                }
                .buttonStyle(PixelButtonStyle())
                .disabled(selectedSpecies == nil)

            }
            .padding()
            .background(Color.cream.ignoresSafeArea())
            .onAppear {
                selectedSpecies = petStore.selectedSpecies
            }
    }
}

#Preview {
    PetSelectionView(petStore: PetStore()) { }
}
