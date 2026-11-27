# Rosewood Tuner: iPhone app

Builds the tuner as a real iPhone app. Needs a Mac with Xcode 15 or newer.

1. Download this repository as a ZIP from GitHub (Code > Download ZIP) and unzip it.
2. In Xcode: File > New > Project > iOS > App. Name it "Rosewood Tuner", Interface: SwiftUI, Language: Swift. Pick your Team and keep the suggested Bundle Identifier (or use your own).
3. In the project, open `ContentView.swift` and replace everything in it with the contents of `ios/ContentView.swift` from this repository.
4. Drag `index.html` (from the repository root) into the Xcode project list. Tick "Copy items if needed" and make sure the app target is ticked.
5. Click the project, select the app target, open the Info tab and add a row: "Privacy - Microphone Usage Description" with the text:
   Rosewood Tuner listens to your guitar to find the pitch of each string.
6. General tab, Deployment Info: untick the landscape orientations so it stays upright (optional).
7. Plug in your iPhone, choose it at the top of Xcode and press Run. First time only: on the iPhone turn on Settings > Privacy & Security > Developer Mode, then trust your developer profile in Settings > General > VPN & Device Management.
8. For TestFlight: Product > Archive, then Distribute App.
