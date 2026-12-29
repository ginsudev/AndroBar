//
//  BackRequest.swift
//  AndroBar
//

import Foundation
import notify

/// Asks the app in front to go back, as only the app knows what it has open.
///
/// `BackRequestListener` in AndroBarApps is the other side of this.
final class BackRequest {
    private static let timeout: TimeInterval = 0.5
    /// Waiting for a reply. Presses in the meantime are ignored.
    private static var current: BackRequest?

    private let completion: (Bool) -> Void
    /// The time it was sent, so that the app can tell if it's too old.
    private let identifier = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) / NSEC_PER_MSEC
    private var requestToken = NOTIFY_TOKEN_INVALID
    private var replyToken = NOTIFY_TOKEN_INVALID

    private init(completion: @escaping (Bool) -> Void) {
        self.completion = completion
    }

    /// - Parameter completion: Called with whether the app used the press. False if it's on its first screen, or
    ///   didn't reply.
    static func send(to processIdentifier: pid_t, completion: @escaping (Bool) -> Void) {
        guard current == nil else { return }
        let request = BackRequest(completion: completion)
        current = request
        request.send(name: "com.ginsu.androbar.back.\(processIdentifier)")
    }

    private func send(name: String) {
        notify_register_dispatch(name + ".reply", &replyToken, .main) { [weak self] token in
            var state: UInt64 = 0
            guard let self, notify_get_state(token, &state) == NOTIFY_STATUS_OK, state >> 1 == self.identifier else { return }
            self.finish(didUsePress: state & 1 == 1)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.timeout) { [weak self] in
            self?.finish(didUsePress: false)
        }

        // The app reads the state when it gets the notification, so keep the token until it has replied.
        notify_register_check(name, &requestToken)
        notify_set_state(requestToken, identifier)
        notify_post(name)
    }

    private func finish(didUsePress: Bool) {
        guard Self.current === self else { return }
        notify_cancel(requestToken)
        notify_cancel(replyToken)
        Self.current = nil
        completion(didUsePress)
    }
}
