//
// Copyright 2025 Element Creations Ltd.
// Copyright 2022-2025 New Vector Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import Combine

// Tchap: specify target for unit tests
// @testable import ElementX
#if IS_TCHAP_UNIT_TESTS
@testable import TchapX_Production
#else
@testable import ElementX
#endif
import Testing

@MainActor
final class CreateRoomScreenViewModelTests {
    var viewModel: CreateRoomScreenViewModelProtocol!
    var clientProxy: ClientProxyMock!
    var spaceService: SpaceServiceProxyMock!
    var userSession: UserSessionMock!
    var appMediator: AppMediatorMock!
    var userIndicatorController: UserIndicatorControllerMock!
    
    private let userSettings: UserSettings
    
    var context: CreateRoomScreenViewModel.Context {
        viewModel.context
    }
    
    init() {
        userSettings = UserSettings.mock()
    }
    
    isolated deinit {
        viewModel = nil
        clientProxy = nil
        spaceService = nil
        userSession = nil
        userIndicatorController = nil
        appMediator = nil
    }
    
    @Test
    func defaultState() {
        setup()
        #expect(context.viewState.bindings.selectedAccessType == .private)
        #expect(context.selectedSpace == nil)
        // :tchap: create room
//        #expect(context.viewState.availableAccessTypes == [.public(federated: true), .public(federated: false), .askToJoin, .private])
        #expect(context.viewState.availableAccessTypes == [.public(federated: true), .public(federated: false), .askToJoin, .privateUnencrypted, .private]) // :tchap:end
        #expect(context.viewState.canSelectSpace)
    }
    
    @Test
    func createRoomRequirements() {
        setup()
        #expect(!context.viewState.canCreateRoom)
        context.send(viewAction: .updateRoomName("A"))
        #expect(context.viewState.canCreateRoom)
    }
    
    @Test
    func createRoom() async throws {
        setup()
        // Given a form with a blank topic.
        context.send(viewAction: .updateRoomName("A"))
        context.roomTopic = ""
        context.selectedAccessType = .private
        #expect(context.viewState.canCreateRoom)
        
        // When creating the room.
<<<<<<< HEAD
        // :tchap: create room
//        clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReturnValue = .success("1")
        clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReturnValue = .success("1") // :tchap:end
=======
        clientProxy.createRoomReturnValue = .success("1")
>>>>>>> release/26.12.0
        let deferred = deferFulfillment(viewModel.actions) { action in
            guard case .createdRoom(let roomProxy, nil) = action, roomProxy.id == "1" else { return false }
            return true
        }
        context.send(viewAction: .createRoom)
        try await deferred.fulfill()
        
        // Then the room should be created and a topic should not be set.
<<<<<<< HEAD
        // :tchap: create room
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartCalled)
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReceivedArguments?.name == "A")
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReceivedArguments?.topic == nil,
//        "The topic should be sent as nil when it is empty.")
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReceivedArguments?.accessType == .private)
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledCalled)
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReceivedArguments?.name == "A")
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReceivedArguments?.topic == nil,
                "The topic should be sent as nil when it is empty.")
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReceivedArguments?.accessType == .private) // :tchap:end:
=======
        #expect(clientProxy.createRoomCalled)
        #expect(clientProxy.createRoomReceivedParameters?.name == "A")
        #expect(clientProxy.createRoomReceivedParameters?.topic == nil,
                "The topic should be sent as nil when it is empty.")
        #expect(clientProxy.createRoomReceivedParameters?.preset == .privateChat)
        #expect(clientProxy.createRoomReceivedParameters?.joinRuleOverride == nil)
>>>>>>> release/26.12.0
    }
    
    @Test
    func createSpace() async throws {
        setup(isSpace: true)
        clientProxy = ClientProxyMock(.init(userIDServerName: "matrix.org",
                                            userID: "@a:b.com",
                                            spaceServiceConfiguration: .init(spaceRoomLists: ["1": .init()])))
        clientProxy.roomForIdentifierClosure = { roomID in .joined(JoinedRoomProxyMock(.init(id: roomID))) }
        userSession = UserSessionMock(.init(clientProxy: clientProxy, userSettings: userSettings))
        userSettings.app.knockingEnabled = true
        let viewModel = CreateRoomScreenViewModel(isSpace: true,
                                                  spaceSelectionMode: .none,
                                                  shouldShowCancelButton: false,
                                                  userSession: userSession,
                                                  appMediator: AppMediatorMock(.init()),
                                                  analytics: AnalyticsServiceMock(.init()),
                                                  userIndicatorController: UserIndicatorControllerMock())
        self.viewModel = viewModel
        
        // Given a form with a blank topic.
        context.send(viewAction: .updateRoomName("A"))
        context.roomTopic = ""
        context.selectedAccessType = .private
        #expect(context.viewState.canCreateRoom)
        
        // When creating the room.
<<<<<<< HEAD
        // :tchap: create room
//        clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReturnValue = .success("1")
        clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReturnValue = .success("1") // :tchap:end
=======
        clientProxy.createRoomReturnValue = .success("1")
>>>>>>> release/26.12.0
        let deferred = deferFulfillment(viewModel.actions) { action in
            guard case .createdRoom(let roomProxy, let spaceRoomListProxy) = action,
                  spaceRoomListProxy != nil,
                  roomProxy.id == "1" else { return false }
            return true
        }
        context.send(viewAction: .createRoom)
        try await deferred.fulfill()
        
        // Then the room should be created and a topic should not be set.
<<<<<<< HEAD
        // :tchap: create room
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartCalled)
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReceivedArguments?.name == "A")
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReceivedArguments?.topic == nil,
//                "The topic should be sent as nil when it is empty.")
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReceivedArguments?.accessType == .private)
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledCalled)
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReceivedArguments?.name == "A")
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReceivedArguments?.topic == nil,
                "The topic should be sent as nil when it is empty.")
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReceivedArguments?.accessType == .private) // :tchap:end
=======
        #expect(clientProxy.createRoomCalled)
        #expect(clientProxy.createRoomReceivedParameters?.name == "A")
        #expect(clientProxy.createRoomReceivedParameters?.topic == nil,
                "The topic should be sent as nil when it is empty.")
        #expect(clientProxy.createRoomReceivedParameters?.preset == .privateChat)
        #expect(clientProxy.createRoomReceivedParameters?.joinRuleOverride == nil)
>>>>>>> release/26.12.0
    }
    
    @Test
    func createKnockingRoom() async {
        setup()
        context.send(viewAction: .updateRoomName("A"))
        context.roomTopic = "B"
        context.selectedAccessType = .askToJoin
        // When setting the room as private we always reset the knocking state to the default value of false
        // so we need to wait a main actor cycle to ensure the view state is updated
        await Task.yield()
        #expect(context.viewState.canCreateRoom)
        
        await waitForConfirmation("Wait for the room to be created") { confirmation in
<<<<<<< HEAD
            // :tchap: create room
//            clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartClosure = { _, _, accessType, _, _, _, localAliasPart in
            clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledClosure = { _, _, accessType, _, _, _, localAliasPart, _ in // :tchap:end
                #expect(accessType == .askToJoin)
                #expect(localAliasPart == "a")
=======
            clientProxy.createRoomClosure = { parameters in
                #expect(parameters.joinRuleOverride == .knock)
                #expect(parameters.aliasLocalPart == "a")
>>>>>>> release/26.12.0
                defer { confirmation() }
                return .success("")
            }
            context.send(viewAction: .createRoom)
        }
    }
    
    @Test
    func createPublicRoomFailsForInvalidAlias() async throws {
        setup()
        context.send(viewAction: .updateRoomName("A"))
        context.roomTopic = "B"
        context.selectedAccessType = .public(federated: true)
        // When setting the room as private we always reset the alias
        // so we need to wait a main actor cycle to ensure the view state is updated
        await Task.yield()
        
        // we wait for the debounce to show the error
        let deferred = deferFulfillment(context.$viewState) { viewState in
            viewState.aliasErrors.contains(.invalidSymbols) && !viewState.canCreateRoom
        }
        context.send(viewAction: .updateAliasLocalPart("#:"))
        try await deferred.fulfill()
        
        // We also want to force the room creation in case the user may tap the button before the debounce
        // blocked it
        context.send(viewAction: .createRoom)
        await Task.yield()
<<<<<<< HEAD
        // :tchap: create room
//        #expect(!clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartCalled)
        #expect(!clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledCalled) // :tchap:end
=======
        #expect(!clientProxy.createRoomCalled)
>>>>>>> release/26.12.0
    }
    
    @Test
    func createPublicRoomFailsForExistingAlias() async throws {
        setup()
        clientProxy.isAliasAvailableReturnValue = .success(false)
        context.send(viewAction: .updateRoomName("A"))
        context.roomTopic = "B"
        context.selectedAccessType = .public(federated: true)
        // When setting the room as private we always reset the alias
        // so we need to wait a main actor cycle to ensure the view state is updated
        await Task.yield()
        
        // we wait for the debounce to show the error
        let deferred = deferFulfillment(context.$viewState) { viewState in
            viewState.aliasErrors.contains(.alreadyExists) && !viewState.canCreateRoom
        }
        context.send(viewAction: .updateAliasLocalPart("abc"))
        try await deferred.fulfill()
        
        // We also want to force the room creation in case the user may tap the button before the debounce
        // blocked it
        await waitForConfirmation("Wait for the alias to be checked again") { confirmation in
            clientProxy.isAliasAvailableClosure = { _ in
                defer { confirmation() }
                return .success(false)
            }
            context.send(viewAction: .createRoom)
        }
        #expect(clientProxy.isAliasAvailableCallsCount == 2)
<<<<<<< HEAD
        // :tchap: create room
//        #expect(!clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartCalled)
        #expect(!clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledCalled) // :tchap:end
=======
        #expect(!clientProxy.createRoomCalled)
>>>>>>> release/26.12.0
    }
    
    @Test
    func nameAndAddressSync() async {
        setup()
        context.selectedAccessType = .private
        await Task.yield()
        context.send(viewAction: .updateRoomName("abc"))
        #expect(context.viewState.aliasLocalPart == "abc")
        #expect(context.viewState.roomName == "abc")
        context.send(viewAction: .updateRoomName("DEF"))
        #expect(context.viewState.roomName == "DEF")
        #expect(context.viewState.aliasLocalPart == "def")
        context.send(viewAction: .updateRoomName("a  b c"))
        #expect(context.viewState.aliasLocalPart == "a-b-c")
        #expect(context.viewState.roomName == "a  b c")
        context.send(viewAction: .updateAliasLocalPart("hello-world"))
        // This removes the sync
        #expect(context.viewState.aliasLocalPart == "hello-world")
        #expect(context.viewState.roomName == "a  b c")
        
        context.send(viewAction: .updateRoomName("Hello Matrix!"))
        #expect(context.viewState.aliasLocalPart == "hello-world")
        #expect(context.viewState.roomName == "Hello Matrix!")
        
        // Deleting the whole name will restore the sync
        context.send(viewAction: .updateRoomName(""))
        #expect(context.viewState.aliasLocalPart == "")
        #expect(context.viewState.roomName == "")
        
        context.send(viewAction: .updateRoomName("Hello# Matrix!"))
        #expect(context.viewState.aliasLocalPart == "hello-matrix!")
        #expect(context.viewState.roomName == "Hello# Matrix!")
    }
    
    @Test
    func createRoomInASelectedSpaceFromTheList() async throws {
        let spaces = [SpaceServiceRoom].mockJoinedSpaces2
        setup()
        
        context.send(viewAction: .updateRoomName("A"))
        context.selectedAccessType = .public(federated: true)
        #expect(context.viewState.canCreateRoom)
        #expect(context.selectedSpace == nil)
        // :tchap: create room
//        #expect(context.viewState.availableAccessTypes == [.public(federated: true), .public(federated: false), .askToJoin, .private])
        #expect(context.viewState.availableAccessTypes == [.public(federated: true), .public(federated: false), .askToJoin, .privateUnencrypted, .private]) // :tchap:end
        #expect(context.viewState.canSelectSpace)
        
        var deferred = deferFulfillment(context.$viewState) { viewState in
            viewState.editableSpaces.map(\.id) == spaces.map(\.id)
        }
        try await deferred.fulfill()
        
        context.selectedSpace = spaces[0]
        deferred = deferFulfillment(context.$viewState) { viewState in
            viewState.bindings.selectedSpace?.id == spaces[0].id &&
                viewState.availableAccessTypes == [.spaceMembers, .askToJoinWithSpaceMembers, .private] &&
                // The value should reset since the original one is not available anymore
                viewState.bindings.selectedAccessType == .private
        }
        try await deferred.fulfill()
        
        // When creating the room.
<<<<<<< HEAD
        // :tchap: create room
//        clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReturnValue = .success("1")
        clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReturnValue = .success("1") // :tchap:end
=======
        clientProxy.createRoomReturnValue = .success("1")
>>>>>>> release/26.12.0
        try await confirmation("Wait for the addChild function to be called") { confirm in
            let deferredAction = deferFulfillment(viewModel.actions) { action in
                guard case .createdRoom(let roomProxy, nil) = action, roomProxy.id == "1" else { return false }
                return true
            }
            spaceService.addChildToClosure = { roomID, spaceID in
                defer { confirm() }
                #expect(roomID == "1")
                #expect(spaceID == spaces[0].id)
                return .success(())
            }
            context.send(viewAction: .createRoom)
            try await deferredAction.fulfill()
        }
        
<<<<<<< HEAD
        // :tchap: create room
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartCalled)
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReceivedArguments?.name == "A")
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReceivedArguments?.accessType == .private)
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledCalled)
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReceivedArguments?.name == "A")
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReceivedArguments?.accessType == .private) // :tchap:end
=======
        #expect(clientProxy.createRoomCalled)
        #expect(clientProxy.createRoomReceivedParameters?.name == "A")
        #expect(clientProxy.createRoomReceivedParameters?.preset == .privateChat)
        #expect(clientProxy.createRoomReceivedParameters?.joinRuleOverride == nil)
>>>>>>> release/26.12.0
    }
    
    @Test
    func createRoomInAnAlreadySelectedSpace() async throws {
        let space = SpaceServiceRoom.mock(isSpace: true, joinRule: .invite)
        setup(spacesSelectionMode: .editableSpacesList(preSelectedSpace: space))
        
        context.send(viewAction: .updateRoomName("A"))
        context.selectedAccessType = .spaceMembers
        #expect(context.viewState.canCreateRoom)
        #expect(context.selectedSpace?.id == space.id)
        #expect(context.viewState.availableAccessTypes == [.spaceMembers, .askToJoinWithSpaceMembers, .private])
        #expect(context.viewState.canSelectSpace)
        
        // When creating the room.
<<<<<<< HEAD
        // :tchap: create room
//        clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReturnValue = .success("1")
        clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReturnValue = .success("1") // :tchap:end
=======
        clientProxy.createRoomReturnValue = .success("1")
>>>>>>> release/26.12.0
        try await confirmation("Wait for the addChild function to be called") { confirm in
            let deferredAction = deferFulfillment(viewModel.actions) { action in
                guard case .createdRoom(let roomProxy, nil) = action, roomProxy.id == "1" else { return false }
                return true
            }
            spaceService.addChildToClosure = { roomID, spaceID in
                defer { confirm() }
                #expect(roomID == "1")
                #expect(spaceID == space.id)
                return .success(())
            }
            context.send(viewAction: .createRoom)
            try await deferredAction.fulfill()
        }
<<<<<<< HEAD
        // :tchap: create room
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartCalled)
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReceivedArguments?.name == "A")
//        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartReceivedArguments?.accessType == .spaceMembers(spaceID: space.id))
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledCalled)
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReceivedArguments?.name == "A")
        #expect(clientProxy.createRoomNameTopicAccessTypeIsSpaceUserIDsAvatarURLAliasLocalPartIsAccessViaLinkEnabledReceivedArguments?.accessType == .spaceMembers(spaceID: space.id)) // :tchap:end
=======
        
        #expect(clientProxy.createRoomCalled)
        #expect(clientProxy.createRoomReceivedParameters?.name == "A")
        #expect(clientProxy.createRoomReceivedParameters?.joinRuleOverride == .restricted(rules: [.roomMembership(roomID: space.id)]))
>>>>>>> release/26.12.0
    }
    
    @Test
    func createRoomInAnPublicSpaceAvailableTypes() {
        let space = SpaceServiceRoom.mock(isSpace: true, joinRule: .public)
        setup(spacesSelectionMode: .editableSpacesList(preSelectedSpace: space))
        
        // Given a form with a blank topic.
        context.send(viewAction: .updateRoomName("A"))
        context.roomTopic = ""
        context.selectedAccessType = .spaceMembers
        #expect(context.viewState.canCreateRoom)
        #expect(context.selectedSpace?.id == space.id)
        // :tchap: create room
//        #expect(context.viewState.availableAccessTypes == [.public(federated: true), .public(federated: false), .askToJoin, .private])
        #expect(context.viewState.availableAccessTypes == [.public(federated: true), .public(federated: false), .askToJoin, .privateUnencrypted, .private]) // :tchap:end
        #expect(context.viewState.canSelectSpace)
    }
    
    @Test
    func cameraPickerOpensWhenTheCameraIsAvailable() async throws {
        setup()
        
        let deferred = deferFulfillment(viewModel.actions) { action in
            guard case .displayCameraPicker = action else { return false }
            return true
        }
        context.send(viewAction: .displayCameraPicker)
        try await deferred.fulfill()
    }
    
    @Test
    func cameraPickerShowsAnErrorWhenTheCameraIsUnavailable() async throws {
        setup()
        appMediator.isCameraAvailable = false
        
        let deferredFailure = deferFailure(viewModel.actions, timeout: .milliseconds(300)) { action in
            guard case .displayCameraPicker = action else { return false }
            return true
        }
        context.send(viewAction: .displayCameraPicker)
        try await deferredFailure.fulfill()
        
        #expect(userIndicatorController.submitIndicatorDelayReceivedArguments?.indicator.title == L10n.errorCameraUnavailable)
    }
    
    private func setup(isSpace: Bool = false, spacesSelectionMode: CreateRoomScreenSpaceSelectionMode = .editableSpacesList(preSelectedSpace: nil)) {
        spaceService = SpaceServiceProxyMock(.init(editableSpaces: .mockJoinedSpaces2,
                                                   spaceRoomLists: ["1": .init()]))
        clientProxy = ClientProxyMock(.init(userIDServerName: "matrix.org",
                                            userID: "@a:b.com"))
        clientProxy.spaceService = spaceService
        clientProxy.roomForIdentifierClosure = { roomID in .joined(JoinedRoomProxyMock(.init(id: roomID))) }
        userSession = UserSessionMock(.init(clientProxy: clientProxy, userSettings: userSettings))
        userSettings.app.knockingEnabled = true
        userIndicatorController = UserIndicatorControllerMock()
        appMediator = AppMediatorMock(.init())
        let viewModel = CreateRoomScreenViewModel(isSpace: isSpace,
                                                  spaceSelectionMode: spacesSelectionMode,
                                                  shouldShowCancelButton: false,
                                                  userSession: userSession,
                                                  appMediator: appMediator,
                                                  analytics: AnalyticsServiceMock(.init()),
                                                  userIndicatorController: userIndicatorController)
        self.viewModel = viewModel
    }
}
