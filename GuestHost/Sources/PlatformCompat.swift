// SPDX-License-Identifier: GPL-2.0-or-later

import SwiftUI
import UIKit

/// iOS 15-18 compatibility shims for the iOS 26 APIs the upstream
/// UbuntuiOS shell uses. On iOS 26+ each helper picks the original Liquid
/// Glass or geometry API; on iOS 15-18 it falls back to a material surface,
/// legacy NavigationView/onChange, or the scene's classic geometry.

extension View {
    @ViewBuilder
    func legacyGlass(cornerRadius: CGFloat) -> some View {
        if #available(iOS 26.0, *) {
            glassEffect(.regular, in: .rect(cornerRadius: cornerRadius))
        } else {
            background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(.white.opacity(0.16), lineWidth: 0.5)
            }
            .shadow(color: .black.opacity(0.22), radius: 14, y: 5)
        }
    }

    @ViewBuilder
    func legacyGlassCapsule() -> some View {
        if #available(iOS 26.0, *) {
            glassEffect(.regular, in: .capsule)
        } else {
            background(.ultraThinMaterial, in: Capsule())
                .overlay {
                    Capsule().strokeBorder(.white.opacity(0.16), lineWidth: 0.5)
                }
                .shadow(color: .black.opacity(0.22), radius: 10, y: 4)
        }
    }

    @ViewBuilder
    func legacyFloatingGlass(id: String, in namespace: Namespace.ID) -> some View {
        if #available(iOS 26.0, *) {
            glassEffect(.regular.interactive(), in: .circle)
                .glassEffectID(id, in: namespace)
        } else {
            background(.ultraThinMaterial, in: Circle())
                .overlay {
                    Circle().strokeBorder(.white.opacity(0.18), lineWidth: 0.5)
                }
                .shadow(color: .black.opacity(0.25), radius: 6, y: 2)
        }
    }

    @ViewBuilder
    func legacyContainerCornerOffset(_ edges: Edge.Set, sizeToFit: Bool) -> some View {
        if #available(iOS 26.0, *) {
            containerCornerOffset(edges, sizeToFit: sizeToFit)
        } else {
            self
        }
    }

    @ViewBuilder
    func legacyOnChange<Value: Equatable>(
        of value: Value,
        _ action: @escaping (Value) -> Void
    ) -> some View {
        if #available(iOS 17.0, *) {
            onChange(of: value) { _, newValue in action(newValue) }
        } else {
            onChange(of: value, perform: action)
        }
    }

    @ViewBuilder
    func legacyListSectionSpacing(_ spacing: CGFloat) -> some View {
        if #available(iOS 17.0, *) {
            listSectionSpacing(spacing)
        } else {
            self
        }
    }
}

/// `GlassEffectContainer` is iOS 26+; below it the floating controls are a
/// plain stack.
struct LegacyGlassContainer<Content: View>: View {
    let spacing: CGFloat
    @ViewBuilder let content: () -> Content

    var body: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) { content() }
        } else {
            content()
        }
    }
}

/// `NavigationStack` is iOS 16+; an iOS 15 device gets a stack-style
/// `NavigationView`, which behaves the same for a settings form.
struct LegacyNavigationStack<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        if #available(iOS 16.0, *) {
            NavigationStack { content() }
        } else {
            NavigationView { content() }
                .navigationViewStyle(.stack)
        }
    }
}