const std = @import("std");
const net = std.Io.net;

pub const Method = enum { GET, POST, PUT, DELETE, NONE };

pub const Server = struct {
    io: std.Io,
    running: bool,
    host: []const u8,
    port: u16,

    // gunakan konsep dari rust ada new kwww
    pub fn new(io: std.Io, host: []const u8, port: u16) @This() {
        return Server{
            .io = io,
            .running = true,
            .host = host,
            .port = port,
        };
    }

    // jalanakn server utama
    // tangani berdasarkan /url
    pub fn start(srv: @This()) !void {
        if (!srv.running) {
            std.debug.print("server running di matikan {}", .{srv.running});
        }
        const ip4 = try net.Ip4Address.parse(srv.host, srv.port);
        const addr = net.IpAddress{
            .ip4 = ip4,
        };

        // server socket untuk handle berdasarkan OS
        var server = try addr.listen(srv.io, .{
            .protocol = net.Protocol.tcp, // karena http server berdiri di atas tcp
            .mode = net.Socket.Mode.stream, // untuk mendengarkan koneksi TCP  masuk
        });
        defer server.deinit(srv.io);

        while (srv.running) {
            const client = server.accept(srv.io) catch |err| {
                std.debug.print("error mmembuka stream {}\n", .{err});
                continue;
            };
            // data per request client
            // var rx_buffer_client: [1024]u8 = undefined;
            var rx_buffer_request: [1024]u8 = undefined;
            var tx_buffer_request: [1024]u8 = undefined;

            // Buffer tujuan untuk menampung HTTP request teks asli
            var payload_buffer: [1048]u8 = undefined;
            // Bungkus payload_buffer ke dalam format array untuk readVec
            var vec_buffers = [_][]u8{&payload_buffer};

            // kirim response ke client
            var client_render = client.reader(srv.io, &rx_buffer_request);
            var client_writer = client.writer(srv.io, &tx_buffer_request);

            // Menggunakan .read() untuk mengambil data yang masuk
            // const bytes_read = client_render.interface.readSliceShort(&payload_buffer) catch |err| {
            //     std.debug.print("Gagal membaca data dari browser: {}\n", .{err});
            //     continue;

            //Gunakan readVec melalui interface reader
            //    Fungsi ini akan langsung kembali (lolos) begitu browser selesai mengirim teks request-nya!
            const bytes_read = client_render.interface.readVec(&vec_buffers) catch |err| {
                std.debug.print("Gagal membaca data dari browser: {}\n", .{err});
                continue;
            };

            // if (bytes_read == 0 | msg_clinnt.data.len == 0 ) {
            if (bytes_read == 0) {
                client.close(srv.io);
                continue;
            }

            // Mengambil teks request yang masuk
            const http_request_raw = payload_buffer[0..bytes_read];
            std.debug.print("Mendapat HTTP Request:\n{s}\n", .{http_request_raw});

            var lines = std.mem.tokenizeSequence(u8, http_request_raw, "\r\n");
            const first_line = lines.next() orelse ""; // Berisi "GET / HTTP/1.1"

            var first_line_tokens = std.mem.tokenizeAny(u8, first_line, " ");
            const method = first_line_tokens.next() orelse ""; // Berisi "GET"
            // const path = first_line_tokens.next() orelse ""; // Berisi "/"        // 1. Definisikan isi teks/HTML yang mau dikirim ke browser

            const html_exmp_body = "<h1>Koneksi Sukses! Browser Tidak Loop Lagi.</h1>";
            //  Hitung jumlah byte dari body tersebut secara dinamis
            // const body_length = html_body.len;

            switch (srv.get_method(method)) {
                .GET => {
                    try srv.GET(&client_writer, html_exmp_body);
                },
                .POST => {
                    std.debug.print("Post", .{});
                },
                .PUT => {
                    std.debug.print("Put", .{});
                },
                .DELETE => {
                    std.debug.print("delete", .{});
                },
                .NONE => {
                    std.debug.print("Node", .{});
                },
            }

            // Tutup socket client setelah selesai digunakan agar tidak bocor
            client.close(srv.io);
        }
    }

    // untuk pengecekan Method yang di dpatkan
    pub fn get_method(_: @This(), method: []const u8) Method {
        if (std.mem.eql(u8, method, "GET")) {
            return Method.GET;
        } else if (std.mem.eql(u8, method, "POST")) {
            return Method.POST;
        }

        std.debug.print("CLint Close", .{});
        return Method.NONE;
    }

    // method untuk get response
    pub fn GET(_: @This(), client_writer: *std.Io.net.Stream.Writer, body: []const u8) !void {
        const len_body = body.len;
        // Mengirim HTTP Header standar ke browser
        try client_writer.interface.writeAll("HTTP/1.1 200 OK\r\n");
        try client_writer.interface.writeAll("Content-Type: text/html\r\n");

        //  Beritahu browser jumlah byte dengan tepat agar browser tahu kapan harus stop loading!
        try client_writer.interface.print("Content-Length: {}\r\n", .{len_body});

        try client_writer.interface.writeAll("Connection: close\r\n");
        try client_writer.interface.writeAll("\r\n"); // Batas header dan body

        try client_writer.interface.writeAll(body);

        // Kirim balik response HTTP ke browser (Contoh response hello world)
        // const http_response =
        //     "HTTP/1.1 200 OK\r\n" ++
        //     "Content-Type: text/plain\r\n" ++
        //     "Content-Length: 12\r\n" ++
        //     "Connection: close\r\n" ++
        //     "\r\n" ++
        // _ = client_writer.interface.print() catch |err| {
        //     std.debug.print("Gagal mengirim response ke browser: {}\n", .{err});
        // };

        try client_writer.interface.flush();
    }

    // pub fn Post(client_render : std.Io.Reader , client_write: std.Io.Writer) void{
    //
    // }
};
