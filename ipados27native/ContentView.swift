import SwiftUI

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var isShowingPicker = false
    @State private var selectedPDFURL: URL?
    
    var body: some View {
        NavigationStack {
            Group {
                // Inside your ContentView.swift where you handle states:
                if let pdfURL = selectedPDFURL {
                    // Display our custom SwiftUI PDF View
                    PDFKitView(url: pdfURL)
                        .edgesIgnoringSafeArea(.bottom)
                } else {
                    // Modern SwiftUI "Empty State" container
                    ContentUnavailableView {
                        Label("No PDF Selected", systemImage: "doc.text.magnifyingglass")
                    } description: {
                        Text("Tap the button below to pick a PDF from the Files app.")
                    } actions: {
                        Button("Open Files") {
                            isShowingPicker = true
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    }
                }
            }
            .navigationTitle("PDF Viewer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // If a PDF is open, show a button in the top right to switch files
                if selectedPDFURL != nil {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { isShowingPicker = true }) {
                            Image(systemName: "folder.badge.plus")
                        }
                    }
                }
            }
        }
        // FIX: The .sheet belongs here, outside the toolbar scope where
        // the compiler can read the '$' binding cleanly.
        .sheet(isPresented: $isShowingPicker) {
            DocumentPickerView(selectedURL: $selectedPDFURL)
        }
    }
}
