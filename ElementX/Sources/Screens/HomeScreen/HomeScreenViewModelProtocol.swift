//
// Copyright 2025 Element Creations Ltd.
// Copyright 2022-2025 New Vector Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import Combine

protocol HomeScreenViewModelProtocol {
    var actions: AnyPublisher<HomeScreenViewModelAction, Never> { get }
    
    var context: HomeScreenViewModelType.Context { get }
<<<<<<< HEAD
    
    // periphery: ignore - used in release mode
    func presentCrashedLastRunAlert()

    // Tchap: Space default action is now conversation filtering
    func selectFilter(_ filter: SpaceServiceFilter?)
=======
>>>>>>> release/26.12.3
}
