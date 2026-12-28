//
//  Created by Marko Justinek on 9/8/2022.
//  Copyright © 2022 Marko Justinek. All rights reserved.
//
//  Permission to use, copy, modify, and/or distribute this software for any
//  purpose with or without fee is hereby granted, provided that the above
//  copyright notice and this permission notice appear in all copies.
//
//  THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
//  WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
//  MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY
//  SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
//  WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
//  ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF OR
//  IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
//

import Foundation
import os.log

enum Logger {

	/// Logs a warning that `PactSwift` has moved to a new repository.
	///
	/// Logged once per process and regardless of the `PACT_ENABLE_LOGGING` environment variable.
	///
	static func logRepositoryMovedWarning() {
		_ = repositoryMovedWarning
	}

	/// Logs Pact related messages.
	///
	/// Looks for environment variable `PACT_ENABLE_LOGGING = "all"`. Can be set in project's scheme. Uses `os_log` on Apple platforms.
	///
	/// - Parameters:
	///    - message: The message to log
	///    - data: Data to log
	///
	static func log(message: String, data: Data? = nil) {
		guard case .all = PactLoggingLevel(value: ProcessInfo.processInfo.environment["PACT_ENABLE_LOGGING"]) else {
			return
		}

		let stringData = data.flatMap { String(data: $0, encoding: .utf8) } ?? ""

		if #available(iOS 10, OSX 10.14, *) {
			os_log(
				"PactSwift: %{private}s",
				log: .default,
				type: .default,
				"\(message): \(stringData)"
			)
		} else {
			print(message: "PactSwift: \(message)\n\(stringData)")
		}
	}

}

// MARK: - Private

private extension Logger {

	/// Static properties are lazily initialized exactly once, so the warning is not repeated for every test.
	static let repositoryMovedWarning: Void = os_log(
		"%{public}s",
		log: .default,
		type: .default,
		"""
		⚠️ PactSwift has moved to https://github.com/pact-foundation/pact-swift. \
		The surpher/PactSwift repository is being archived due to the size of its git history and will receive no further updates or fixes. \
		Please update your package URL to https://github.com/pact-foundation/pact-swift.git
		"""
	)

	static func print(message: String) {
		debugPrint(message)
	}

	enum PactLoggingLevel: String {
		case all
		case disabled

		init(value: String?) {
			switch value {
			case "all": self = .all
			default: self = .disabled
			}
		}
	}

}
