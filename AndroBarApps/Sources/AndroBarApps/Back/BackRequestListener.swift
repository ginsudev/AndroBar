//
//  BackRequestListener.swift
//  AndroBarApps
//

import notify
import UIKit

/// Waits for SpringBoard to say that the bar's back button was pressed, and tells it what happened.
///
/// `BackRequest` in the AndroBar tweak is the other side of this. Each app has its own notification name,
/// so only the app in front wakes up.
final class BackRequestListener {
    static let shared = BackRequestListener()

    /// SpringBoard goes Home after 500ms without a reply, so a slower app mustn't go back as well.
    private static let maximumAge: UInt64 = 400

    private var token = NOTIFY_TOKEN_INVALID
    private var isKeyboardVisible = false

    private init() { }

    func start() {
        NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillShowNotification, object: nil, queue: nil
        ) { [weak self] _ in self?.isKeyboardVisible = true }
        NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillHideNotification, object: nil, queue: nil
        ) { [weak self] _ in self?.isKeyboardVisible = false }

        let name = "com.ginsu.androbar.back.\(getpid())"
        notify_register_dispatch(name, &token, .main) { [weak self] token in
            self?.receive(token, replyName: name + ".reply")
        }
    }

    private func receive(_ token: Int32, replyName: String) {
        // The request is identified by the time it was sent.
        var request: UInt64 = 0
        guard notify_get_state(token, &request) == NOTIFY_STATUS_OK else { return }
        let now = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) / NSEC_PER_MSEC
        guard request <= now, now - request < Self.maximumAge else { return }

        let didUsePress = BackNavigator(isKeyboardVisible: isKeyboardVisible).goBack() != .nothingToClose

        var replyToken = NOTIFY_TOKEN_INVALID
        guard notify_register_check(replyName, &replyToken) == NOTIFY_STATUS_OK else { return }
        notify_set_state(replyToken, request << 1 | (didUsePress ? 1 : 0))
        notify_post(replyName)
        notify_cancel(replyToken)
    }
}
