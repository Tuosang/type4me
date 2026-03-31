import XCTest
@testable import Type4Me

final class ConstantsTests: XCTestCase {

    // MARK: - Audio Constants Consistency

    func testBytesPerChunk_equalsSamplesPerChunkTimesTwo() {
        // Each Int16 sample is 2 bytes
        XCTAssertEqual(AudioConstants.bytesPerChunk, AudioConstants.samplesPerChunk * 2)
    }

    func testSamplesPerChunk_consistent200ms() {
        // 200ms at 16kHz = 3200 samples
        let expected = Int(AudioConstants.sampleRate * 0.2)
        XCTAssertEqual(AudioConstants.samplesPerChunk, expected)
    }

    func testSkipInitialSamples_equals400ms() {
        // 400ms at 16kHz = 6400 samples
        let expected = Int(AudioConstants.sampleRate * 0.4)
        XCTAssertEqual(AudioConstants.skipInitialSamples, expected)
    }

    // MARK: - Security Constants

    func testCredentialFilePermissions_isOwnerReadWrite() {
        // 0o600 = owner read/write, no group/other access
        XCTAssertEqual(SecurityConstants.credentialFilePermissions, 0o600)
    }

    // MARK: - Timing Constants

    func testLLMTimeout_isReasonable() {
        XCTAssertGreaterThan(TimingConstants.llmTimeoutSeconds, 0)
        XCTAssertLessThanOrEqual(TimingConstants.llmTimeoutSeconds, 120)
    }

    func testWarmUpTimeout_lessThanLLMTimeout() {
        XCTAssertLessThan(TimingConstants.warmUpTimeoutSeconds, TimingConstants.llmTimeoutSeconds)
    }

    // MARK: - Logging Constants

    func testMaxLogFileSize_isPositive() {
        XCTAssertGreaterThan(LoggingConstants.maxLogFileSize, 0)
    }

    func testMaxLogFileSize_is256KB() {
        XCTAssertEqual(LoggingConstants.maxLogFileSize, 256 * 1024)
    }
}
