//
//  TopBar.swift  (watchOS)
//  The small status line at the top of each screen.
//

import SwiftUI

struct TopBar: View {
    var leading: String
    var leadingColor: Color = WatchTheme.orange
    var leadingIcon: String? = nil
    var trailing: String? = nil
    var trailingIcon: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            HStack(spacing: 2) {
                if let leadingIcon { Image(systemName: leadingIcon) }
                Text(leading)
            }
            .foregroundStyle(leadingColor)
            Spacer(minLength: 4)
            if let trailing {
                HStack(spacing: 2) {
                    Text(trailing)
                    if let trailingIcon { Image(systemName: trailingIcon) }
                }
                .foregroundStyle(.secondary)
            }
        }
        .font(.caption2.bold())
        .lineLimit(1)
    }
}
