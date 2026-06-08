pub const Config = struct {
    // --- Jaringan & Port
    host: []const u8,
    port: u16,
    timeout_seconds: u32,

    // Keamanan (TLS/SSL)
    enable_tls: bool,
    cert_path: ?[]const u8,
    key_path: ?[]const u8,

    //  Manajemen File & Routing
    public_dir: []const u8,
    max_body_size_bytes: usize,
    enable_compression: bool,

    //  Logging & Debugging
    log_level: LogLevel,
    log_file_path: ?[]const u8,

    //  Performa & Worker
    max_connections: u32,
    worker_threads: u8,

    // Enums pendukung untuk tipe data di atas
    pub const LogLevel = enum {
        debug,
        info,
        warn,
        err,
    };
};
