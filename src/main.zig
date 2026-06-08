const std = @import("std");
const net = std.Io.net;
const fs = std.fs;

const types = @import("core/types.zig");
const config = @import("core/config.zig");
const server = @import("core/server.zig");

const HTTP_server = @import("HTTP_server");

const config_path: []const u8 = "./src/config/http.config.json";

pub fn main(init: std.process.Init) !void {

    // pub fn main() !void {

    // ------------Section COntog--------------
    const arena: std.mem.Allocator = init.arena.allocator(); // gal cocok alokasi memori pada 1 bloak

    const conf = config.Configs{
        .config_path = config_path,
        .cwd = std.Io.Dir.cwd(),
        .arena_alocator = arena,
    };

    const config_data = try conf.read_config(init.io);

    // ------------Section Server--------------

    const http_server = server.Server.new(init.io, config_data.host, config_data.port);

    // kalau jalan sesui mutext , konfigurasi keren juga nantik
    try http_server.start();
}

// test "simple test" {
//     const gpa = std.testing.allocator;
//     var list: std.ArrayList(i32) = .empty;
//     defer list.deinit(gpa); // Try commenting this out and see if zig detects the memory leak!
//     try list.append(gpa, 42);
//     try std.testing.expectEqual(@as(i32, 42), list.pop());
// }
//
// test "fuzz example" {
//     try std.testing.fuzz({}, testOne, .{});
// }
//
// fn testOne(context: void, smith: *std.testing.Smith) !void {
//     _ = context;
//     // Try passing `--fuzz` to `zig build test` and see if it manages to fail this test case!
//
//     const gpa = std.testing.allocator;
//     var list: std.ArrayList(u8) = .empty;
//     defer list.deinit(gpa);
//     while (!smith.eos()) switch (smith.value(enum { add_data, dup_data })) {
//         .add_data => {
//             const slice = try list.addManyAsSlice(gpa, smith.value(u4));
//             smith.bytes(slice);
//         },
//         .dup_data => {
//             if (list.items.len == 0) continue;
//             if (list.items.len > std.math.maxInt(u32)) return error.SkipZigTest;
//             const len = smith.valueRangeAtMost(u32, 1, @min(32, list.items.len));
//             const off = smith.valueRangeAtMost(u32, 0, @intCast(list.items.len - len));
//             try list.appendSlice(gpa, list.items[off..][0..len]);
//             try std.testing.expectEqualSlices(
//                 u8,
//                 list.items[off..][0..len],
//                 list.items[list.items.len - len ..],
//             );
//         },
//     };
// }
