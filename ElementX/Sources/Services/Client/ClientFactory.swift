//
// Copyright 2025 Element Creations Ltd.
// Copyright 2024-2025 New Vector Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import Foundation
import MatrixRustSDK

/// A wrapper around `ClientBuilder` to allow for mocked clients to be injected into tests.
nonisolated struct ClientFactory: ClientFactoryProtocol {
    private let clientBuilderFactory: ClientBuilderFactoryProtocol
    
    init(clientBuilderFactory: ClientBuilderFactoryProtocol = ClientBuilderFactory()) {
        self.clientBuilderFactory = clientBuilderFactory
    }
    
    // MARK: Authentication
    
    #if IS_MAIN_APP
    func makeAuthenticationClient(serverNameOrBaseURL: String,
                                  sessionDirectories: SessionDirectories,
                                  passphrase: Data,
                                  clientSessionDelegate: ClientSessionDelegate,
                                  appSettings: AppSettings,
                                  appHooks: AppHooks) async throws -> ClientProtocol {
        let builder = makeBaseBuilder(httpProxy: appSettings.websiteURL.globalProxy,
                                      discoverSlidingSync: true,
                                      sessionDelegate: clientSessionDelegate,
                                      appHooks: appHooks,
                                      enableOnlySignedDeviceIsolationMode: appSettings.enableOnlySignedDeviceIsolationMode,
                                      threadsEnabled: appSettings.threadsEnabled)
            .enableAutomaticBackPagination(enableAutomaticBackPagination: true)
            .sqliteStore(config: .init(dataPath: sessionDirectories.dataPath, cachePath: sessionDirectories.cachePath)
                .highEntropyPassphrase(passphrase: passphrase, base64Variant: .padded))
            .withSearchIndexStore(path: sessionDirectories.dataPath,
                                  key: passphrase.base64EncodedString())
            .serverNameOrHomeserverUrl(serverNameOrUrl: serverNameOrBaseURL)
        
        return try await build(builder, for: .authentication, appHooks: appHooks)
    }
    
    func makeInMemoryClient(serverNameOrBaseURL: String,
                            clientSessionDelegate: ClientSessionDelegate,
                            appSettings: AppSettings,
                            appHooks: AppHooks) async throws -> ClientProtocol {
        let builder = makeBaseBuilder(httpProxy: appSettings.websiteURL.globalProxy,
                                      discoverSlidingSync: true,
                                      sessionDelegate: clientSessionDelegate,
                                      appHooks: appHooks,
                                      enableOnlySignedDeviceIsolationMode: appSettings.enableOnlySignedDeviceIsolationMode,
                                      threadsEnabled: appSettings.threadsEnabled)
            .inMemoryStore()
            .serverNameOrHomeserverUrl(serverNameOrUrl: serverNameOrBaseURL)
        
        return try await build(builder, for: .classicAppAccount, appHooks: appHooks)
    }
    
    // MARK: Restoration
    
    func makeAppClient(credentials: KeychainCredentials,
                       clientSessionDelegate: ClientSessionDelegate,
                       appSettings: AppSettings,
                       appHooks: AppHooks) async throws -> ClientProtocol {
        let homeserverURL = credentials.restorationToken.session.homeserverUrl
        
        let builder = makeBaseBuilder(httpProxy: URL(string: homeserverURL)?.globalProxy,
                                      discoverSlidingSync: false,
                                      sessionDelegate: clientSessionDelegate,
                                      appHooks: appHooks,
                                      enableOnlySignedDeviceIsolationMode: appSettings.enableOnlySignedDeviceIsolationMode,
                                      threadsEnabled: appSettings.threadsEnabled)
            .enableAutomaticBackPagination(enableAutomaticBackPagination: true)
            .sqliteStore(config: .init(dataPath: credentials.restorationToken.sessionDirectories.dataPath,
                                       cachePath: credentials.restorationToken.sessionDirectories.cachePath)
                    .highEntropyPassphrase(passphrase: credentials.restorationToken.passphrase, base64Variant: .padded))
            .withSearchIndexStore(path: credentials.restorationToken.sessionDirectories.dataPath,
                                  key: credentials.restorationToken.passphrase.base64EncodedString())
            .homeserverUrl(url: homeserverURL)
        
        return try await build(builder, for: .restoration(credentials.restorationToken.session, .all), appHooks: appHooks)
    }
    #endif
    
    func makeNSEClient(credentials: KeychainCredentials,
                       roomID: String,
                       clientSessionDelegate: ClientSessionDelegate,
                       userSettings: UserSettings,
                       appHooks: AppHooks) async throws -> ClientProtocol {
        let homeserverURL = credentials.restorationToken.session.homeserverUrl
        
        let builder = makeBaseBuilder(setupEncryption: false,
                                      httpProxy: URL(string: homeserverURL)?.globalProxy,
                                      discoverSlidingSync: false,
                                      sessionDelegate: clientSessionDelegate,
                                      appHooks: appHooks,
                                      enableOnlySignedDeviceIsolationMode: userSettings.app.enableOnlySignedDeviceIsolationMode,
                                      requestTimeout: 15000,
                                      maxRequestRetryTime: 5000,
                                      threadsEnabled: userSettings.app.threadsEnabled)
            .systemIsMemoryConstrained()
            .sqliteStore(config: .init(dataPath: credentials.restorationToken.sessionDirectories.dataPath,
                                       cachePath: credentials.restorationToken.sessionDirectories.cachePath)
                    .highEntropyPassphrase(passphrase: credentials.restorationToken.passphrase, base64Variant: .padded))
            .homeserverUrl(url: homeserverURL)
        
        return try await build(builder, for: .restoration(credentials.restorationToken.session, .one(roomId: roomID)), appHooks: appHooks)
    }
    
    // MARK: - Helpers
    
    /// A helper method that applies the common builder modifiers needed for the app.
    private func makeBaseBuilder(setupEncryption: Bool = true,
                                 httpProxy: String? = nil,
                                 discoverSlidingSync: Bool,
                                 sessionDelegate: ClientSessionDelegate,
                                 appHooks: AppHooks,
                                 enableOnlySignedDeviceIsolationMode: Bool,
                                 requestTimeout: UInt64? = 30000,
                                 maxRequestRetryTime: UInt64? = nil,
                                 threadsEnabled: Bool) -> ClientBuilder {
        // :tchap: certificate pinning
        let rootCertificates = ClientFactory.certificatePinningHTTPCertificates()
        // :tchap:end:
        var builder = clientBuilderFactory.makeBuilder()
            .crossProcessLockConfig(crossProcessLockConfig: .multiProcess(holderName: InfoPlistReader.main.bundleIdentifier))
            .setSessionDelegate(sessionDelegate: sessionDelegate)
            // :tchap: certificate pinning
//            .httpSettings(settings: .init(proxy: httpProxy, userAgent: UserAgentBuilder.makeASCIIUserAgent()))
            .httpSettings(settings: .init(proxy: httpProxy,
                                          userAgent: UserAgentBuilder.makeASCIIUserAgent(),
                                          additionalRootCertificates: rootCertificates,
                                          disableBuiltInRootCertificates: rootCertificates != nil)) // :tchap:end:
            // :tchap: Disable thread subscriptions (MSC4308)
            // The server response is missing the 'unsubscribed' field which causes infinite retry loops
//            .threadsEnabled(enabled: threadsEnabled, threadSubscriptions: threadsEnabled)
            .threadsEnabled(enabled: threadsEnabled, threadSubscriptions: false) // :tchap:end
            .requestConfig(config: .init(retryLimit: 3, // Must be non-zero for the SDK to retry API calls when rate-limited.
                                         timeout: requestTimeout,
                                         maxConcurrentRequests: nil,
                                         maxRetryTime: maxRequestRetryTime))
            .dmRoomDefinition(dmRoomDefinition: .twoMembers)
        
        if discoverSlidingSync {
            builder = builder.slidingSyncVersionBuilder(versionBuilder: .discoverUnstable)
        }
        
        if setupEncryption {
            builder = builder
                .autoEnableCrossSigning(autoEnableCrossSigning: true)
                .backupDownloadStrategy(backupDownloadStrategy: .afterDecryptionFailure)
                .enableShareHistoryOnInvite(enableShareHistoryOnInvite: true)
                .autoEnableBackups(autoEnableBackups: true)
        }
        
        // Set recipient strategy and trust requirement even if `setupEncryption` is false to ensure messages
        // from insecure devices aren't displayed in push notifications.
        // See https://github.com/element-hq/element-x-ios/issues/4702.
        if enableOnlySignedDeviceIsolationMode {
            builder = builder
                .roomKeyRecipientStrategy(strategy: .identityBasedStrategy)
                .decryptionSettings(decryptionSettings: .init(senderDeviceTrustRequirement: .crossSignedOrLegacy))
        } else {
            builder = builder
                .roomKeyRecipientStrategy(strategy: .errorOnVerifiedUserProblem)
                .decryptionSettings(decryptionSettings: .init(senderDeviceTrustRequirement: .untrusted))
        }

        return builder
    }
    
    private func build(_ builder: ClientBuilder,
                       for mode: BuildMode,
                       appHooks: AppHooks) async throws -> ClientProtocol {
        var client: ClientProtocol = try await appHooks.clientFactoryHook.configure(builder, toRestore: mode.session).build()
        
        switch mode {
        case .authentication:
            // The hook is run in the authentication service.
            break
        case .restoration(let session, let roomLoadSettings):
            try await client.restoreSessionWith(session: session, roomLoadSettings: roomLoadSettings)
            client = await appHooks.clientFactoryHook.updateRestoredClient(client)
        case .classicAppAccount:
            break
        }
        
        return client
    }
    
    private enum BuildMode {
        case authentication
        case restoration(Session, RoomLoadSettings)
        case classicAppAccount
        
        var session: Session? {
            switch self {
            case .authentication, .classicAppAccount: nil
            case .restoration(let session, _): session
            }
        }
    }

    // :tchap: Certificate pinning
    /// The pinned certificates wrapped for the SDK's `HttpSettings`, or `nil` when pinning is disabled.
    static func certificatePinningHTTPCertificates() -> [HttpCertificate]? {
        certificatePinningDERCertificates()?.enumerated().map { index, der in
            do {
                return try HttpCertificate.fromBytes(bytes: der)
            } catch {
                preconditionFailure("Invalid certificate pinning configuration: certificate \(index) rejected by the SDK: \(error)")
            }
        }
    }

    static func certificatePinningDERCertificates() -> [Data]? {
        guard TchapFeatureFlag.Configuration.certificatePinning.isActivated(for: .all) else {
            return nil
        }

        let pemCertificates = InfoPlistReader.app.embeddedPemCertificates

        guard !pemCertificates.isEmpty else {
            preconditionFailure("Certificate pinning is enabled but no certificates are configured.")
        }

        // `addRootCertificates(certificates: [Data])` awaits a list of Data type values containing Certificates in DER or PEM format.
        // Actually, Certificates in PEM format don't work in ElementX implementation (it works in Rust direct test).
        // But it works with Certificates in DER format.
        // As DER format is not practical to store in info.plist, we store the certificates in PEM format in info.plist,
        // and convert it in DER format in Swift to take the functional path of DER into Rust.

        // Try to convert String based PEM to DER Data and check if no Certificate conversion failed.
        // This step require the removal of header and footer and any newline.

        return pemCertificates.enumerated().map { index, pem in
            let base64 = pem
                .replacingOccurrences(of: "-----BEGIN CERTIFICATE-----", with: "")
                .replacingOccurrences(of: "-----END CERTIFICATE-----", with: "")
                .components(separatedBy: .whitespacesAndNewlines)
                .joined()

            guard let data = Data(base64Encoded: base64) else {
                preconditionFailure("Invalid certificate pinning configuration: PEM certificate \(index) cannot be decoded.")
            }

            return data
        }

        // If necessary, to get the real certificate format:
        //    let certificateData = SecCertificateCreateWithData(nil, derCertificates as CFData)
        // Then, if necessary to get the public key:
        //    let publicKey = SecCertificateCopyKey(certificateData)
    } // :tchap:end:
}
