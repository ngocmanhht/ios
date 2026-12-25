// SPDX-FileCopyrightText: Nextcloud GmbH
// SPDX-FileCopyrightText: 2026 Viettel IDC
// SPDX-License-Identifier: GPL-3.0-or-later

import SwiftUI

struct NCAboutViettelWorkspaceView: View {
    @Environment(\.dismiss) private var dismiss

    private var appVersion: String {
        NCUtility().getVersionBuild()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 12) {
                        Image("logo")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 88)
                            .padding(.horizontal, 24)

                        Text(NCBrandOptions.shared.brand)
                            .font(.title2.bold())
                            .foregroundStyle(.white)

                        Text("v\(appVersion)")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 36)
                    .background(Color(NCBrandColor.shared.customer))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    VStack(alignment: .leading, spacing: 12) {
                        Text(NSLocalizedString("_about_viettel_workspace_", comment: ""))
                            .font(.headline)

                        Text(NSLocalizedString("_about_viettel_workspace_description_", comment: ""))
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    Text("© 2026 Viettel IDC")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(NSLocalizedString("_about_viettel_workspace_", comment: ""))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(NSLocalizedString("_done_", comment: "")) {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NCAboutViettelWorkspaceView()
}
