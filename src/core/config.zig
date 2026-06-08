const std = @import("std");
const types = @import("types.zig");

pub const Configs = struct {
    arena_alocator: std.mem.Allocator,
    cwd: std.Io.Dir,
    config_path: []const u8,

    pub fn read_config(self: @This(), io: std.Io) !types.Config {
        const limit = std.Io.Limit.limited(10 * 1024 * 1024);

        const file_config = self.cwd.readFileAlloc(io, self.config_path, self.arena_alocator, limit) catch |err| {
            std.debug.print("terjadi error saat membaca file config : {any}  \n", .{err});
            // sementara aja
            std.process.exit(0);
        };
        std.debug.print("hasil : {s}", .{file_config});

        const json_option = std.json.ParseOptions{
            .ignore_unknown_fields = true,
        }; //
        // page_allocator : saya berikan blok memori yg membuat config_data data berdiri sendiri
        const config_data = try std.json.parseFromSlice(types.Config, std.heap.page_allocator, file_config, json_option);
        defer config_data.deinit();

        std.debug.print("data {any}\\n", .{config_data.value});

        return config_data.value;
    }
};
