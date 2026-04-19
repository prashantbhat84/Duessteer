import SwiftUI

struct ArchiveConfirmationView: View {
    @Binding var isPresented: Bool
    var onConfirm: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                Image(systemName: "archivebox.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.red)
                    .padding(.top, 10)

                Text("Archive Invoice")
                    .font(.system(size: 20, weight: .bold, design: .rounded))

                Text("Are you sure you want to archive this invoice? This action can be undone later from the settings.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            .padding(.vertical, 24)

            VStack(spacing: 12) {
                // Confirm Action
                Button {
                    onConfirm()
                    withAnimation { isPresented = false }
                } label: {
                    Text("Archive Invoice")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.red)
                        .cornerRadius(14)
                }

                // Cancel Action
                Button {
                    withAnimation { isPresented = false }
                } label: {
                    Text("Cancel")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding(.vertical, 8)
                }
            }
            .padding([.horizontal, .bottom], 20)
        }
        .background(Color(UIColor.systemBackground))
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.2), radius: 20)
        .padding(.horizontal, 35)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}