// NetHack 5.0 build.zig $NHDT-Date: 1798144142 2026/12/24 15:29:02 $ $NHDT-Branch: NetHack-5.0 $:$NHDT-Revision: 1.26 $
// Copyright (c) Sam Bossley
// NetHack may be freely redistributed.  See license for details.

const std = @import("std");
const nethack_c = @import("nethack_c");

pub fn main(init: std.process.Init) void {
    const argc: i32 = @intCast(init.minimal.args.vector.len);
    const argv: [*c][*c]u8 = @ptrCast(@constCast(init.minimal.args.vector));
    _ = nethack_c.main_wrapper(argc, argv);
}

test "does something" {
    try std.testing.expectEqual(4, 4);
}
