// NetHack 5.0 build.zig $NHDT-Date: 1798144142 2026/12/24 15:29:02 $ $NHDT-Branch: NetHack-5.0 $:$NHDT-Revision: 1.26 $
// Copyright (c) Sam Bossley
// NetHack may be freely redistributed.  See license for details.

const std = @import("std");

pub fn main() void {
    std.log.debug("Hello, world!", .{});
}

test "does something" {
    try std.testing.expectEqual(4, 4);
}
