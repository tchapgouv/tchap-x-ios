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

nonisolated struct TchapUserSessionHook: UserSessionHookProtocol {
    private let defaultHook = DefaultUserSessionHook()

    #if IS_MAIN_APP
    @MainActor func makeUserHooks(for clientProxy: ClientProxyProtocol) -> UserHooks {
        defaultHook.makeUserHooks(for: clientProxy)
    }

    func updateRestoredClient(_ client: ClientProtocol) async {
        await defaultHook.updateRestoredClient(client)
    }
    #endif

    func configure(_ userSettings: UserSettings, forHomeserver homeserver: String) -> UserSettings {
        let userSettings = defaultHook.configure(userSettings, forHomeserver: homeserver)
        applyBugReportRageshakeConfiguration(homeserver, to: userSettings.account)
        return userSettings
    }

    // Tchap sends each account's bug reports to its own homeserver.
    private func applyBugReportRageshakeConfiguration(_ homeserver: String, to accountSettings: AccountSettings) {
        guard let homeserverURL = URL(string: homeserver) else {
            return
        }

        accountSettings.bugReportRageshakeConfiguration.applyRemoteValue(.url(homeserverURL.appending(path: "bugreports/submit")))
    }
}
