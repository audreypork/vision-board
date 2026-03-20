import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        HomeView()
            .onAppear {
                QuarterUtilities.ensureCurrentAndNextQuarterExist(context: modelContext)
            }
    }
}
