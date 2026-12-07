import SwiftUI

struct ContentView: View {
  var body: some View {
    VStack(spacing: 16) {
      Image(systemName: "music.note.list")
        .font(.largeTitle)
        .accessibilityHidden(true)
      Text("Mixtape")
        .font(.largeTitle.bold())
      Text("Your music, shaped by a few words.")
        .foregroundStyle(.secondary)
      Text("Playlist creation is coming soon.")
        .font(.callout)
        .foregroundStyle(.secondary)
    }
    .padding(32)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}
