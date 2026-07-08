//
//  HomeView.swift
//
//
//  Created by Su-Yeon Lee on 7/3/26.
//
import SwiftUI

struct HomeView: View {
    @State private var isBlockingAppsEnabled = false
    @State private var liveActivityController = FocusLiveActivityController()
    /// reflects the pet chosen in PetSelectionView
    @Binding var selectedPet: String? //in homeview here its only binding cuz we don't need to save it to disk -> it only reads the data from rootview which already survives the app relaunch
    
    /// friendly display name per pet identifier — falls back to bird1's name for anything unrecognized
    private var petDisplayName: String {
        switch selectedPet {
        case "cat1": return "cat pal"
        case "dog1": return "dog pal"
        default: return "chicky balls"
        }
    }
    
    var body: some View {
        ZStack {
            PixelShape()
                .fill(Color.honey.opacity(0.4))
                .frame(width: 300, height: 240)
                .offset(x: 0, y: -160)
            
            VStack {
                Spacer()
                
                Text(petDisplayName) //changed this to get the petdisplayname cuz it already matches and changes according to the petselection
                    .foregroundStyle(Color.ink)
                    .font(.custom("Pixelify Sans", size: 36))
                    .padding()
                
                Image(selectedPet ?? "bird1") //selectedPet here gets the binding we got from rootview to call the image
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150, height: 150)
                
                Spacer()
                
                progressSection
                    .padding(.vertical, 10)
                
                //MARK: - Button
                
                Button {
                    liveActivityController.start(durationSeconds: 2 * 60, petName: petDisplayName, petImageName: selectedPet ?? "bird1")
                    // it calls the LiveActivity
                    ///later: activate timer
                } label: {
                    Text("Start focus")
                        .font(.custom("Pixelify Sans", size: 20))
                        .foregroundStyle(.white)
                        .fontWeight(.bold)
                        .frame(maxWidth: 200)
                        .padding(.vertical, 15)
                }
                .background(Color.sage)
                .clipShape(PixelShape())
                .buttonBorderShape(.automatic)
                .shadow(color: Color.primary.opacity(0.25), radius: 18, x:0, y:4)
                .padding(.vertical, 20)
                
                
                blockAppsSection
                Spacer()
            }
            .padding(.horizontal, 44)
        }
        .background(Color.cream)
    }
    
    
    //MARK: - progress Section
    private var progressSection: some View {
        VStack(spacing: 4) {
            HStack {
                Text("First Form")
                Spacer()
                Text("Next Form")
            }
            .font(.custom("Pixelify Sans", size: 12))
            
            ZStack {
                Rectangle()
                    .foregroundStyle(Color.honey.opacity(0.35))
                    .frame(height:32)
                    .clipShape(PixelShape())
                
                Text("0 / 2 Hours")
                    .font(.custom("Pixelify Sans", size: 16))
                
                
            }
            
        }
    }
    
    //MARK: - BlockApps Section
    private var blockAppsSection: some View {
        VStack(spacing: 18) {
            
            HStack {
                Text("Block Apps")
                    .font(.custom("Pixelify Sans", size: 20))
                Spacer()
                
                Toggle("", isOn: $isBlockingAppsEnabled)
                    .labelsHidden()
                    .tint(Color.leaf)
            }
            if isBlockingAppsEnabled {
                VStack {
                    HStack {
                        Text("Selection")
                        Spacer()
                        Text("No Apps Selected")
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 12)
                        
                    }
                    Divider()
                        .padding(.horizontal, 18)
                    Button {
                        ///later for app selection
                    }
                    label: {
                        HStack {
                            Image(systemName: "plus.square")
                                .foregroundStyle(Color.ink)
                            Text("Choose App")
                                .foregroundStyle(Color.ink)
                            
                            Spacer()
                        }
                        .padding(.vertical, 11)
                        
                        
                    }
                    Divider()
                        .padding(.horizontal, 18)
                    
                    Button(role: .destructive) {
                        //later for clear selection
                    }
                    label: {
                        HStack {
                            Image(systemName: "trash.fill")
                                .foregroundStyle(Color.red)
                            Text("Clear Selection")
                                .foregroundStyle(Color.ink)
                            
                            Spacer()
                        }
                        .padding(.vertical, 11)
                        
                        
                    }
                    Divider()
                        .padding(.horizontal, 18)
                        .padding(.bottom, 11)
                    
                }
                .padding(15)
                .background(.white)
                .clipShape(PixelShape())
            }
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 22)
        .background(Color.honey.opacity(0.35))
        .clipShape(PixelShape())
    }
}

#Preview {
    HomeView(selectedPet: .constant("bird1")) //this is just a preview, you can try out the different pets here, try changing cat1 to dog1 or to bird1
}
