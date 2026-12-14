/*
 * MIT License
 *
 * Copyright (c) 2026. DINUM
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all
 * copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
 * EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
 * MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
 * IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
 * DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
 * OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE
 * OR OTHER DEALINGS IN THE SOFTWARE.
 */

import Foundation
import MatrixRustSDK

nonisolated struct TchapClientFactoryHook: ClientFactoryHookProtocol {
    private let defaultHook = DefaultClientFactoryHook()

    func configure(_ builder: ClientBuilder, toRestore session: Session?) -> ClientBuilder {
        defaultHook.configure(builder, toRestore: session)
    }

    #if IS_MAIN_APP
    func validateAuthenticationHomeserver(for client: ClientProtocol) async throws(ClientFactoryError) {
        try await defaultHook.validateAuthenticationHomeserver(for: client)
    }

    func updateAuthenticationClient(_ client: ClientProtocol) async -> ClientProtocol {
        await applyContentScanner(to: defaultHook.updateAuthenticationClient(client))
    }
    #endif

    func updateRestoredClient(_ client: ClientProtocol) async -> ClientProtocol {
        await applyContentScanner(to: defaultHook.updateRestoredClient(client))
    }

    // Tchap uses the homeserver itself as the content scanner.
    private func applyContentScanner(to client: ClientProtocol) async -> ClientProtocol {
        await client.setContentScanner(contentScanner: ContentScanner(scannerUrl: client.homeserver()))
        return client
    }
}

extension AppHooks {
    func setUp() {
        registerClientFactoryHook(TchapClientFactoryHook())
        registerUserSessionHook(TchapUserSessionHook())
    }
}
