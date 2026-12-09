import SwiftUI
import Playgrounds

struct ContentView: View {
    private let primitives = [
        "Class",
        "GCD",
        "Actor",
        "NSLock",
        "osUnfairAllocatedLock",
        "Mutex",
        "Atomic"
    ]

    private let accent = Color(red: 0.25, green: 0.49, blue: 0.53)

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Race Conditions")
                .font(.largeTitle.weight(.semibold))
                .accessibilityAddTraits(.isHeader)

            VStack(alignment: .leading, spacing: 12) {
                Text("Concurrency primitives")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)

                VStack(alignment: .leading, spacing: 0) {
                    ForEach(primitives, id: \.self) { primitive in
                        if primitive != primitives.first {
                            Divider()
                        }

                        HStack(spacing: 12) {
                            Button {
                                // The demonstration will be wired up here.
                            } label: {
                                Text(primitive)
                                    .font(.body.weight(.medium))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 5)
                                    .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 8)
                                            .strokeBorder(accent.opacity(0.35))
                                    }
                            }
                            .buttonStyle(.plain)

                            Spacer(minLength: 0)

                            Text("—")
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.trailing)
                                .accessibilityLabel("No result for \(primitive) yet")
                        }
                        .padding(.vertical, 3)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 4)
                .background(.background, in: RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(.quaternary)
                }
            }
        }
        .frame(maxWidth: 540, alignment: .leading)
        .padding(24)
        .frame(maxWidth: .infinity)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(accent.opacity(0.07).ignoresSafeArea())
    }
}

#if os(macOS)
#Preview(traits: .sizeThatFitsLayout) {
    ContentView()
        .frame(width: 440, height: 380)
}
#else
#Preview {
    ContentView()
}
#endif

#Playground {
    _ = 1 + 2
}
