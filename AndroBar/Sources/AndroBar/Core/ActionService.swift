//
//  ActionService.swift
//  AndroBar
//

struct ActionService {
    func perform(_ action: Settings.ButtonAction, for item: Settings.BarItem) {
        switch action {
        case .none: break
        case .playPauseMusic: TogglePlayPauseUseCase()()
        case .previousTrack: PreviousTrackUseCase()()
        case .nextTrack: NextTrackUseCase()()
        case .appLibrary: OpenAppLibraryUseCase()()
        case .todayView: OpenTodayViewUseCase()()
        case .spotlight: OpenSpotlightUseCase()()
        case .controlCentre: OpenControlCentreUseCase()()
        case .toggleOrientationLock: ToggleOrientationLockUseCase()()
        case .toggleFlashlight: ToggleFlashlightUseCase()()
        case .toggleReachability: ToggleReachabilityUseCase()()
        case .openApplication: OpenApplicationUseCase()(for: item)
        case .back: BackUseCase()()
        case .home: HomeUseCase()()
        case .switcher: ToggleAppSwitcherUseCase()()
        }
    }
}
