//
//  HomeView.swift
//
//
//  Created by Su-Yeon Lee on 7/3/26.
//
import SwiftUI

struct HomeView: View {
    @State private var isBlockingAppsEnabled = false
    
    var body: some View {
        ZStack {
            Color.cream
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                
                
                Text("Chicky Balls")
                    .foregroundStyle(Color.ink)
                    .font(.custom("Minecraft", size: 36))
                    .padding()
                Image("egg")
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150, height: 150)
                
                progressSection
                    .padding(.vertical, 10)
                //MARK: - Button
                
                Button("Start Focus") {
                    //later: activate timer
                }
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 200, height: 55)
                .background(Color.sage)
                .clipShape(Capsule())
                .shadow(color: Color.primary.opacity(0.25), radius: 18, x:0, y:4)
                
                .padding(.vertical, 10)
                
                blockAppsSection
                Spacer()
            }
            .padding(.horizontal, 44)
            
        }
    }
    
    
    
    //MARK: - Progress Section
    private var progressSection: some View {
        VStack(spacing: 4) {
            HStack {
                Text("First Form")
                Spacer()
                Text("Next Form")
            }
            .font(.custom("Minecraft", size: 12))
            
            ZStack {
                Rectangle()
                    .foregroundStyle(Color.honey.opacity(0.35))
                    .frame(height:32)
                    .clipShape(Capsule())
                
                Text("0 / 2 Hours")
                    .font(.custom("Minecraft", size: 16))
                
                
            }
            
        }
    }
    
    //MARK: - BlockApps Section
    private var blockAppsSection: some View {
        VStack(spacing: 18) {
            
            HStack {
                Text("Block Apps")
                    .font(.custom("Minecraft", size: 20))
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
                        //later for app selection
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
                .clipShape(RoundedRectangle(cornerRadius: 18))
                
                //                .background(Color.honey)
            }
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 22)
        .background(Color.honey.opacity(0.35))
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }
    
}

#Preview {
    HomeView()
}
