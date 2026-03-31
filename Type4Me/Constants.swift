import Foundation

// MARK: - Audio Constants

enum AudioConstants {
    /// Sample rate for all audio capture and ASR processing (Hz).
    static let sampleRate: Double = 16000

    /// Number of PCM samples in each audio chunk (200ms at 16kHz).
    static let samplesPerChunk: Int = 3200

    /// Byte size of each audio chunk (samplesPerChunk × 2 bytes per Int16 sample).
    static let bytesPerChunk: Int = 6400

    /// Number of initial samples to skip to avoid start-sound interference.
    /// 200ms delay + 150ms tone + 50ms margin = 400ms × 16 samples/ms = 6400 samples.
    static let skipInitialSamples: Int = 6400
}

// MARK: - Security Constants

enum SecurityConstants {
    /// POSIX file permission for credential and log files (owner read/write only).
    static let credentialFilePermissions: Int = 0o600
}

// MARK: - Timing Constants

enum TimingConstants {
    /// Default timeout for LLM HTTP requests (seconds).
    static let llmTimeoutSeconds: TimeInterval = 30

    /// Timeout for LLM connection warm-up requests (seconds).
    static let warmUpTimeoutSeconds: TimeInterval = 5
}

// MARK: - Logging Constants

enum LoggingConstants {
    /// Maximum debug log file size before rotation (bytes).
    static let maxLogFileSize: Int = 256 * 1024
}
