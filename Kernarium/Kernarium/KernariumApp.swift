// SPDX-License-Identifier: GPL-2.0-or-later

import SwiftUI

@main
struct KernariumApp: App {
    init() {
        // Before any view: install the bundled Ubuntu guest disk into
        // Documents on first launch, before the launcher looks for it.
        RootfsImage.installBundledImageIfNeeded()
        // Before any view: the display and the terminal compile Metal
        // pipelines as they are created, and that reads the shader cache.
        MetalShaderCache.removeIfBloatedBeforeFirstUse()
        // Mesa would otherwise keep a disk cache of its own below
        // $HOME/.cache, which a device container does not let it create.
        // Give it a bounded home in the application's cache directory, here
        // and on a Mac alike.
        MesaShaderCache.configureBeforeFirstUse()
        // The host GL provider selects its driver through the environment
        // when it creates its display, on a runtime thread during boot. The
        // terminal's libghostty copied the environment at its first
        // initialization, so a variable added after that leaves its copy
        // pointing at freed memory and the next terminal configuration
        // crashes. Every process variable is set here, before any view.
        // This legacy fork targets iOS 15-18, which have no Metal 4 device
        // for KosmicKrisp, so its provider is Mesa's llvmpipe rasterizer;
        // Mesa selects it when software rendering is forced.
        setenv("LIBGL_ALWAYS_SOFTWARE", "true", 1)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
