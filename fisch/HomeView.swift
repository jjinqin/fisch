//
//  HomeView.swift
//
//
//  Created by Su-Yeon Lee on 7/3/26.
//
import SwiftUI
import FamilyControls
import ManagedSettings /// needed for ApplicationToken / ActivityCategoryToken -- FamilyControls uses these types but doesn't re-export them, so referencing them directly here requires this import too

/// defining the screens for the tabview

struct HomeView: View {
    @Environment(\.colorScheme) private var colorScheme /// color scheme for dark mode
    
    private var backgroundImageName: String {
        colorScheme == .dark ? "main bg dark" : "main bg"
    } /// dark mode background
    
    private var foregroundTextColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.86) : Color.ink
    }
    
    private var homeTabTint: Color {
        colorScheme == .dark ? Color.ink : Color.sky
    }

    private var pawTabTint: Color {
        colorScheme == .dark ? Color.ink.opacity(0.85) : Color.white
    }
    
    private var toggleTrackColor: Color {
        if focusBlockManager.isBlockingAppsEnabled {
            return colorScheme == .dark ? Color.leaf.opacity(0.75) : Color.leaf
        } else {
            return colorScheme == .dark ? Color.gray.opacity(0.45) : Color.gray.opacity(0.35)
        }
    }

    private var toggleKnobColor: Color {
        colorScheme == .dark ? Color.gray.opacity(0.85) : Color.white.opacity(0.9)
    }
    
    
    @ObservedObject var focusBlockManager: FocusBlockManager /// now passed in from RootView instead of created here -- keeps it as one persistent instance across tab switches, and lets the fisch:// deep links (Pause/Stop from the Live Activity) reach this exact running session
    @ObservedObject var petStore: PetStore
    @State private var isAppPickerPresented = false /// used to open apppicker
    @State private var pickerSelection = FamilyActivitySelection() /// the picker's own local copy -> purely used to show the picked app in the ui
    
    @Binding var appState: AppState ///this was passed on from rootview so we can change the appstate
    @State private var selectedMinutes = 15
    
    @State private var showReminder = false
    
    private var selectedPet: PetProgress {
        petStore.selectedPet
    }

    private var selectedPetImageName: String {
        selectedPet.assetName
    }

    private var petDisplayName: String {
        selectedPet.displayName
    }
    
    var body: some View {
        ZStack {
            Image(backgroundImageName)
                .resizable()
                .scaledToFill()
                .scaleEffect(1.1)
                .offset(y: -50)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
                        
            VStack(spacing: 0) {
                Text(petDisplayName) ///changed this to get the petdisplayname cuz it already matches and changes according to the petselection
                    .foregroundStyle(foregroundTextColor)
                    .font(.custom("Pixelify Sans", size: 36))
                    .padding(.top, -70)
                
                Image(selectedPetImageName) ///the image now comes from PetModels, so it can evolve from stage 1 -> 2 -> 3
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150, height: 150)
                    .padding(.top, -20)
                    .padding(.bottom, 70)
                
                progressSection
                    .padding(.bottom, 20)
                
                ZStack {
                    TimePicker(selectedMinutes: $selectedMinutes)
                        .padding(.vertical, 15)
                        .disabled(focusBlockManager.isFocusSessionActive)
                        .opacity(focusBlockManager.isFocusSessionActive ? 0 : 1)
                    
                    //MARK: - TIMER
                    ZStack {
                        Text(focusBlockManager.isFocusSessionActive ? "\(focusBlockManager.formattedRemainingTime)" : "?")
                            .font(.custom("Pixelify Sans", size: 90))
                            .foregroundStyle(Color.black.opacity(0.8))
                            .padding(70)
                            .padding(.bottom, 10)
                            .fontWeight(.semibold)
                    }
                        .opacity(focusBlockManager.isFocusSessionActive ? 1 : 0)
                }
                .padding(-80)
                
                
                //MARK: - Button
                if focusBlockManager.isFocusSessionActive {
                    HStack(spacing: 12) {
                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                focusBlockManager.togglePauseFocusSession() /// pauses if running, resumes if paused -- this is the in-app control the Live Activity's Pause button now just opens the app to reach
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: focusBlockManager.isSessionPaused ? "play.fill" : "pause.fill")
                                Text(focusBlockManager.isSessionPaused ? "Resume" : "Pause")
                            }
                            .font(.custom("Pixelify Sans", size: 18))
                            .foregroundStyle(.white)
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                        }
                        .background(Color.leaf)
                        .clipShape(PixelShape())
                        .shadow(color: Color.primary.opacity(0.2), radius: 12, x: 0, y: 3)
                        
                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                focusBlockManager.endFocusSession() /// stops the timer and immediately clears the shield, unblocking apps -- same as what the Live Activity's Stop button now opens the app to trigger
                            }
                        } label: {
                            HStack {
                                Image(systemName: "stop.fill")
                                Text("Stop")
                            }
                            .font(.custom("Pixelify Sans", size: 18))
                            .foregroundStyle(.white)
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                        }
                        .background(Color.coral)
                        .clipShape(PixelShape())
                        .shadow(color: Color.primary.opacity(0.25), radius: 18, x: 0, y: 4)
                    }
                    .padding(.bottom, 20)
                } else {
                    Button {
                        showReminder = true

                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                            withAnimation {
                                showReminder = false
                            }
                            
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                focusBlockManager.startFocusSession(duration: TimeInterval(selectedMinutes * 60), petName: petDisplayName, petImageName: selectedPetImageName) ///-> this now actually uses the pet selected in PetModels, so the Live Activity shows the right animal
                            }
                        }
                    } label: {
                        Text("Start focus")
                            .font(.custom("Pixelify Sans", size: 20))
                            .foregroundStyle(colorScheme == .dark ? Color.white.opacity(0.85) : Color.white)
                            .fontWeight(.bold)
                            .frame(maxWidth: 200)
                            .padding(.vertical, 15)
                    }
                    .background(Color.sage)
                    .clipShape(PixelShape())
                    .buttonBorderShape(.automatic)
                    .shadow(color: Color.primary.opacity(0.25), radius: 18, x: 0, y: 4)
                    .padding(.bottom, 20)
                }
                
                blockAppsSection
                    .padding(.bottom, 30)
                
            }
            .padding(.horizontal, 44)
            .sheet(isPresented: $isAppPickerPresented, onDismiss: {
                focusBlockManager.updateSelection(pickerSelection) /// sync the apps picked back into the view when the sheet closes
            }) {
                NavigationStack {
                    FamilyActivityPicker(selection: $pickerSelection)
                        .navigationTitle("Choose Apps")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") {
                                    isAppPickerPresented = false /// this is the only way to close the picker since FamilyActivityPicker has no built-in dismiss chrome on its own
                                }
                                .font(.custom("Pixelify Sans", size: 16))
                                .foregroundStyle(Color.leaf)
                            }
                        }
                }
            } /// This pulls up the sheet of apps that can be blocked when the user presses on Choose App
            VStack {
                Spacer()
                tabBarButtons
                    .padding(.bottom, 40)
            }
            
            if showReminder {
                ReminderView()
                    .transition(.opacity)
                    .zIndex(100)
            }
        }
    }
    
    //MARK: - tabBarButton
    
    private var tabBarButtons: some View {
        HStack(spacing: 10) {
            
            Button {
                withAnimation(.easeInOut(duration: 0.35)) {
                    appState = .home /// now we just change the appstate here, you're logic was correct jody HOORAYYY
                }
            } label: {
                Image(colorScheme == .dark ? "home-inactive" : "home-active")
                    .padding(5)
            }
            .buttonStyle(.borderedProminent)
            .clipShape(.circle)
            .tint(homeTabTint)
            
            Button {
                withAnimation(.easeInOut(duration: 0.35)) {
                    appState = .petCollection /// same here correct again, GO JODYYY ----- quick note : if ur wondering why the buttons dw, cuz ur its not u, u just need to try it from rootview
                }
            } label: {
                Image(colorScheme == .dark ? "paw-active" : "paw-inactive")
                    .padding(10)
            }
            .buttonStyle(.borderedProminent)
            .clipShape(.circle)
            .tint(pawTabTint)
            
        }
    }

    //MARK: - progress Section
    /// real XP bar now -- the fill width is driven directly by selectedPet.progressToNextStage (0...1),
    /// so it visually tracks the pet's actual progress toward evolving, like an exp bar in a game.
    /// Since HomeView reads petStore.selectedPet and petStore is @ObservedObject, awarding XP when a
    /// focus session ends (RootView -> petStore.awardFocusXP) republishes the pet, which changes this
    /// value and the `.animation(value:)` below animates the bar filling up to match.
    private var progressSection: some View {
        VStack(spacing: 6) {
            HStack {
                Text(selectedPet.stage.label)
                    .foregroundStyle(foregroundTextColor)
                    .fontWeight(.semibold)
                Spacer()
                Text(selectedPet.stage.nextStage?.label ?? "max")
            }
            .font(.custom("Pixelify Sans", size: 16))
            .foregroundStyle(foregroundTextColor)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .foregroundStyle(Color.honey)
                        .clipShape(PixelShape())

                    Rectangle()
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.sky, Color.sage],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(12, geo.size.width * selectedPet.progressToNextStage))
                        .clipShape(PixelShape())
                        .padding(3)
                        .animation(.easeInOut(duration: 0.8), value: selectedPet.progressToNextStage)

                    Text(progressText) /// also reflects a pause that came from the Live Activity, not just ones started in-app
                        .font(.custom("Pixelify Sans", size: 16))
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.ink)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 32)
        }
    }

    private var progressText: String {
        if focusBlockManager.isSessionPaused {
            return "Paused \u{2013} \(focusBlockManager.formattedRemainingTime) left"
        }

        if focusBlockManager.isFocusSessionActive {
            return "𖡼.𖤣𖥧𖡼.𖤣𖥧 gaining EXP 𖡼.𖤣𖥧𖡼.𖤣𖥧"
        }

        if selectedPet.hasReachedFinalStage {
            return "\(selectedPet.stage.label) / max"
        }

        return selectedPet.xpProgressText
    }
    
    //MARK: - BlockApps Section
    private var blockAppsSection: some View {
        VStack(spacing: 18) {
            
            HStack {
                Image(systemName: "shield.fill")
                    .foregroundStyle(focusBlockManager.isBlockingAppsEnabled ? Color.leaf : Color.ink.opacity(0.35))
                    .animation(.easeOut(duration: 0.2), value: focusBlockManager.isBlockingAppsEnabled)
                
                Text("Block Apps")
                    .font(.custom("Pixelify Sans", size: 20))
                    .foregroundStyle(Color.ink)
                Spacer()
                
//                Toggle("", isOn: Binding(
//                    get: { focusBlockManager.isBlockingAppsEnabled }, /// the data that is being read here is isblockingappsenabled
//                    set: { newValue in
//                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { ///this is the animation of the toggle
//                            focusBlockManager.setBlockingAppsEnabled(newValue) /// when the toggle is clicked it sets a new data to isblockingappsenabled using the function setblockingappsenabled in focusblockmanager
//                        }
//                    }
//                ))
                
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        focusBlockManager.setBlockingAppsEnabled(!focusBlockManager.isBlockingAppsEnabled)
                    }
                } label: {
                    ZStack(alignment: focusBlockManager.isBlockingAppsEnabled ? .trailing : .leading) {
                        Capsule()
                            .fill(toggleTrackColor)
                            .frame(width: 52, height: 30)

                        Circle()
                            .fill(toggleKnobColor)
                            .frame(width: 24, height: 24)
                            .padding(3)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Block Apps")
                .accessibilityValue(focusBlockManager.isBlockingAppsEnabled ? "On" : "Off")
                
                    .labelsHidden()
                    .tint(colorScheme == .dark ? Color.gray.opacity(0.7) : Color.leaf)
            }
            
            if focusBlockManager.isBlockingAppsEnabled {
                VStack(spacing: 14) {
                    
                    if focusBlockManager.hasSelection {
                        selectedAppsPreview
                            .transition(.opacity.combined(with: .scale(scale: 0.9, anchor: .leading)))
                    } /// this makes it so that the app icon is only being shown when the user has selected apps or categories
                    
                    Button {
                        Task {
                            await focusBlockManager.requestAuthorization() /// must ask for Screen Time permission first, otherwise the picker opens but every category shows empty
                            pickerSelection = focusBlockManager.selection /// saves the previous packed things
                            isAppPickerPresented = true /// if this is true it shows the app picker sheet
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: focusBlockManager.hasSelection ? "pencil" : "plus.square.fill")
                            Text(focusBlockManager.hasSelection ? "Edit Apps" : "Choose Apps to Block")
                        }
                        .font(.custom("Pixelify Sans", size: 17))
                        .foregroundStyle(.white)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                    }
                    .background(Color.sage)
                    .clipShape(PixelShape())
                    .buttonStyle(RowPressStyle())
                    
                    if focusBlockManager.hasSelection { /// this if makes it so the clear only show when the user have selected apps or categories
                        Button(role: .destructive) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                                focusBlockManager.clearSelection() //calls the clearselection function in focusblockmanager to clear all selected
                            }
                        } label: {
                            Text("Clear Selection")
                                .font(.custom("Pixelify Sans", size: 13))
                                .foregroundStyle(Color.coral)
                        }
                        .buttonStyle(RowPressStyle())
                        .transition(.opacity)
                    }
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .top)).combined(with: .scale(scale: 0.96, anchor: .top)),
                    removal: .opacity.combined(with: .move(edge: .top))
                ))
            } /// this code stack just shows the blocking app options when blockingappsenabled == true
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 22)
        .background(Color.honey)
        .clipShape(PixelShape())
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: focusBlockManager.isBlockingAppsEnabled)
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: focusBlockManager.selectedAppCount)
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: focusBlockManager.selectedCategoryCount)
    }
    
    //MARK: - a picked item is either an individual app or a whole category (from tapping "select all" inside one)
    private enum SelectionItem: Hashable {
        case app(ApplicationToken)
        case category(ActivityCategoryToken)
    }
    
    private var previewItems: [SelectionItem] {
        let apps = focusBlockManager.selection.applicationTokens.map { SelectionItem.app($0) }
        let categories = focusBlockManager.selection.categoryTokens.map { SelectionItem.category($0) }
        return apps + categories
    } /// shows it as apps and categories so not just apps if all apps in the category is selected
    
    //MARK: - row of chosen app/category icons, only shown once something's picked
    private var selectedAppsPreview: some View {
        HStack(spacing: 12) {
            HStack(spacing: -10) {
                ForEach(Array(previewItems.prefix(5)), id: \.self) { item in
                    Group {
                        switch item {
                        case .app(let token):
                            Label(token)
                                .labelStyle(.iconOnly)
                        case .category(let token):
                            Label(token)
                                .labelStyle(.iconOnly) /// added a new case for category
                        }
                    }
                    .frame(width: 36, height: 36)
                    .background(Color.white, in: Circle())
                    .overlay(Circle().stroke(Color.honey.opacity(0.5), lineWidth: 2))
                } /// this shows the apps and categories -> prefix(5) means you only show the first 5 items in the combined list
                
                if previewItems.count > 5 {
                    Text("+\(previewItems.count - 5)")
                        .font(.custom("Pixelify Sans", size: 13))
                        .foregroundStyle(Color.ink)
                        .frame(width: 36, height: 36)
                        .background(Color.white, in: Circle())
                        .overlay(Circle().stroke(Color.honey.opacity(0.5), lineWidth: 2))
                } /// if apps is above 5 it shows +N -> +N means how many more, example : if user selected 10 apps it'll show the 5 apps icon and a text of "+5" at the end cuz there's 5 more apps
            }
            
            Text(focusBlockManager.selectionSummaryText) /// this is just something like how many apps/categories is selected, it's from a function in the focusblockmanager
                .font(.custom("Pixelify Sans", size: 14))
                .foregroundStyle(Color.ink.opacity(0.7))
            
            Spacer()
        }
    }
}

//MARK: - tactile press feedback for card rows
private struct RowPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.ink.opacity(configuration.isPressed ? 0.06 : 0))
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}



#Preview {
    HomeView(focusBlockManager: FocusBlockManager(), petStore: PetStore(), appState: .constant(.home)) ///this is just a preview, you can try out the different pets here, try changing cat1 to dog1 or to bird1
}
