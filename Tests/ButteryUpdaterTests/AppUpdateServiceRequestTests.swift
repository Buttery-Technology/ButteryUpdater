//
//  AppUpdateServiceRequestTests.swift
//  ButteryUpdaterTests
//

import Foundation
import XCTest
@testable import ButteryUpdater

final class AppUpdateServiceRequestTests: XCTestCase {
	func test_checkRequest_sendsRunningOSVersion() async throws {
		let service = AppUpdateService(
			serverBaseURL: "https://example.invalid",
			appName: "butteryai",
			currentVersion: "1.2.0",
			platform: "macos-arm64",
			hostIdentifier: "test-host"
		)

		let request = try await service.makeCheckRequest()

		let os = ProcessInfo.processInfo.operatingSystemVersion
		XCTAssertEqual(
			request.value(forHTTPHeaderField: "X-OS-Version"),
			"\(os.majorVersion).\(os.minorVersion).\(os.patchVersion)"
		)
		XCTAssertEqual(request.value(forHTTPHeaderField: "X-App-Version"), "1.2.0")
		XCTAssertEqual(request.value(forHTTPHeaderField: "X-App-Platform"), "macos-arm64")
		XCTAssertEqual(request.value(forHTTPHeaderField: "X-Host-ID"), "test-host")
		XCTAssertEqual(request.url?.absoluteString, "https://example.invalid/api/releases/check/butteryai")
	}

	func test_osVersionString_alwaysHasThreeComponents() {
		XCTAssertEqual(
			AppUpdateService.osVersionString(OperatingSystemVersion(majorVersion: 26, minorVersion: 0, patchVersion: 0)),
			"26.0.0"
		)
		XCTAssertEqual(
			AppUpdateService.osVersionString(OperatingSystemVersion(majorVersion: 15, minorVersion: 6, patchVersion: 1)),
			"15.6.1"
		)
	}
}
