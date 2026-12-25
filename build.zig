//! NetHack 5.0 build.zig $NHDT-Date: 1798144142 2026/12/24 15:29:02 $ $NHDT-Branch: NetHack-5.0 $:$NHDT-Revision: 1.26 $
//! Copyright (c) Sam Bossley
//! NetHack may be freely redistributed.  See license for details.

const std = @import("std");
const Translator = @import("translate_c").Translator;

const Build = std.Build;

pub fn build(b: *Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // install
    const mod = b.createModule(.{
        .root_source_file = b.path("./main.zig"),
        .target = target,
        .optimize = optimize,
    });
    const exe = b.addExecutable(.{
        .name = "nethack",
        .root_module = mod,
    });
    b.installArtifact(exe);
    add_external_sources(b, .{
        .root_module = mod,
        .target = target,
        .optimize = optimize,
    });

    // run
    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();

    // test
    const exe_tests = b.addTest(.{
        .root_module = mod,
    });
    const run_exe_tests = b.addRunArtifact(exe_tests);
    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_exe_tests.step);
}

fn add_external_sources(b: *Build, opts: struct {
    root_module: *Build.Module,
    target: Build.ResolvedTarget,
    optimize: std.builtin.Optimize,
}) void {
    const mod = opts.root_module;
    const translate_c = b.dependency("translate_c", .{});

    const time_c: Translator = .init(translate_c, .{
        .c_source_file = b.path("./src/time.h"),
        .target = opts.target,
        .optimize = opts.optimize,
    });
    const calendar = b.addObject(.{
        .name = "calendar",
        .root_module = b.createModule(.{
            .root_source_file = b.path("./src/calendar.zig"),
            .target = opts.target,
            .optimize = opts.optimize,
            .imports = &.{
                .{ .name = "time_c", .module = time_c.mod },
            },
        }),
    });

    const nethack_c: Translator = .init(translate_c, .{
        .c_source_file = b.path("./sys/unix/unixmain.h"),
        .target = opts.target,
        .optimize = opts.optimize,
    });
    mod.addImport("nethack_c", nethack_c.mod);
    mod.addObjectFile(b.path("./src/allmain.o"));
    mod.addObjectFile(b.path("./src/alloc.o"));
    mod.addObjectFile(b.path("./src/apply.o"));
    mod.addObjectFile(b.path("./src/artifact.o"));
    mod.addObjectFile(b.path("./src/attrib.o"));
    mod.addObjectFile(b.path("./src/ball.o"));
    mod.addObjectFile(b.path("./src/bones.o"));
    mod.addObjectFile(b.path("./src/botl.o"));
    mod.addObject(calendar);
    mod.addObjectFile(b.path("./src/cfgfiles.o"));
    mod.addObjectFile(b.path("./src/cmd.o"));
    mod.addObjectFile(b.path("./src/coloratt.o"));
    mod.addObjectFile(b.path("./src/dbridge.o"));
    mod.addObjectFile(b.path("./src/decl.o"));
    mod.addObjectFile(b.path("./src/detect.o"));
    mod.addObjectFile(b.path("./src/dig.o"));
    mod.addObjectFile(b.path("./src/display.o"));
    mod.addObjectFile(b.path("./src/dlb.o"));
    mod.addObjectFile(b.path("./src/do.o"));
    mod.addObjectFile(b.path("./src/do_name.o"));
    mod.addObjectFile(b.path("./src/do_wear.o"));
    mod.addObjectFile(b.path("./src/dog.o"));
    mod.addObjectFile(b.path("./src/dogmove.o"));
    mod.addObjectFile(b.path("./src/dokick.o"));
    mod.addObjectFile(b.path("./src/dothrow.o"));
    mod.addObjectFile(b.path("./src/drawing.o"));
    mod.addObjectFile(b.path("./src/dungeon.o"));
    mod.addObjectFile(b.path("./src/earlyarg.o"));
    mod.addObjectFile(b.path("./src/eat.o"));
    mod.addObjectFile(b.path("./src/end.o"));
    mod.addObjectFile(b.path("./src/engrave.o"));
    mod.addObjectFile(b.path("./src/exper.o"));
    mod.addObjectFile(b.path("./src/explode.o"));
    mod.addObjectFile(b.path("./src/extralev.o"));
    mod.addObjectFile(b.path("./src/files.o"));
    mod.addObjectFile(b.path("./src/fountain.o"));
    mod.addObjectFile(b.path("./src/getpos.o"));
    mod.addObjectFile(b.path("./src/glyphs.o"));
    mod.addObjectFile(b.path("./src/hack.o"));
    mod.addObjectFile(b.path("./src/iactions.o"));
    mod.addObjectFile(b.path("./src/insight.o"));
    mod.addObjectFile(b.path("./src/invent.o"));
    mod.addObjectFile(b.path("./src/isaac64.o"));
    mod.addObjectFile(b.path("./src/light.o"));
    mod.addObjectFile(b.path("./src/lock.o"));
    mod.addObjectFile(b.path("./src/mail.o"));
    mod.addObjectFile(b.path("./src/makemon.o"));
    mod.addObjectFile(b.path("./src/mcastu.o"));
    mod.addObjectFile(b.path("./src/mdlib.o"));
    mod.addObjectFile(b.path("./src/mhitm.o"));
    mod.addObjectFile(b.path("./src/mhitu.o"));
    mod.addObjectFile(b.path("./src/minion.o"));
    mod.addObjectFile(b.path("./src/mklev.o"));
    mod.addObjectFile(b.path("./src/mkmap.o"));
    mod.addObjectFile(b.path("./src/mkmaze.o"));
    mod.addObjectFile(b.path("./src/mkobj.o"));
    mod.addObjectFile(b.path("./src/mkroom.o"));
    mod.addObjectFile(b.path("./src/mon.o"));
    mod.addObjectFile(b.path("./src/mondata.o"));
    mod.addObjectFile(b.path("./src/monmove.o"));
    mod.addObjectFile(b.path("./src/monst.o"));
    mod.addObjectFile(b.path("./src/mplayer.o"));
    mod.addObjectFile(b.path("./src/mthrowu.o"));
    mod.addObjectFile(b.path("./src/muse.o"));
    mod.addObjectFile(b.path("./src/music.o"));
    mod.addObjectFile(b.path("./src/nhlua.o"));
    mod.addObjectFile(b.path("./src/nhlsel.o"));
    mod.addObjectFile(b.path("./src/nhlobj.o"));
    mod.addObjectFile(b.path("./src/nhmd4.o"));
    mod.addObjectFile(b.path("./src/objects.o"));
    mod.addObjectFile(b.path("./src/o_init.o"));
    mod.addObjectFile(b.path("./src/objnam.o"));
    mod.addObjectFile(b.path("./src/options.o"));
    mod.addObjectFile(b.path("./src/pager.o"));
    mod.addObjectFile(b.path("./src/pickup.o"));
    mod.addObjectFile(b.path("./src/pline.o"));
    mod.addObjectFile(b.path("./src/polyself.o"));
    mod.addObjectFile(b.path("./src/potion.o"));
    mod.addObjectFile(b.path("./src/pray.o"));
    mod.addObjectFile(b.path("./src/priest.o"));
    mod.addObjectFile(b.path("./src/quest.o"));
    mod.addObjectFile(b.path("./src/questpgr.o"));
    mod.addObjectFile(b.path("./src/read.o"));
    mod.addObjectFile(b.path("./src/rect.o"));
    mod.addObjectFile(b.path("./src/region.o"));
    mod.addObjectFile(b.path("./src/report.o"));
    mod.addObjectFile(b.path("./src/restore.o"));
    mod.addObjectFile(b.path("./src/rip.o"));
    mod.addObjectFile(b.path("./src/rnd.o"));
    mod.addObjectFile(b.path("./src/role.o"));
    mod.addObjectFile(b.path("./src/rumors.o"));
    mod.addObjectFile(b.path("./src/save.o"));
    mod.addObjectFile(b.path("./src/selvar.o"));
    mod.addObjectFile(b.path("./src/sfbase.o"));
    mod.addObjectFile(b.path("./src/sfstruct.o"));
    mod.addObjectFile(b.path("./src/shk.o"));
    mod.addObjectFile(b.path("./src/shknam.o"));
    mod.addObjectFile(b.path("./src/sit.o"));
    mod.addObjectFile(b.path("./src/sounds.o"));
    mod.addObjectFile(b.path("./src/sp_lev.o"));
    mod.addObjectFile(b.path("./src/spell.o"));
    mod.addObjectFile(b.path("./src/stairs.o"));
    mod.addObjectFile(b.path("./src/symbols.o"));
    mod.addObjectFile(b.path("./src/sys.o"));
    mod.addObjectFile(b.path("./src/steal.o"));
    mod.addObjectFile(b.path("./src/steed.o"));
    mod.addObjectFile(b.path("./src/strutil.o"));
    mod.addObjectFile(b.path("./src/teleport.o"));
    mod.addObjectFile(b.path("./src/timeout.o"));
    mod.addObjectFile(b.path("./src/topten.o"));
    mod.addObjectFile(b.path("./src/track.o"));
    mod.addObjectFile(b.path("./src/trap.o"));
    mod.addObjectFile(b.path("./src/u_init.o"));
    mod.addObjectFile(b.path("./src/uhitm.o"));
    mod.addObjectFile(b.path("./src/utf8map.o"));
    mod.addObjectFile(b.path("./src/vault.o"));
    mod.addObjectFile(b.path("./src/vision.o"));
    mod.addObjectFile(b.path("./src/weapon.o"));
    mod.addObjectFile(b.path("./src/were.o"));
    mod.addObjectFile(b.path("./src/wield.o"));
    mod.addObjectFile(b.path("./src/windows.o"));
    mod.addObjectFile(b.path("./src/wizard.o"));
    mod.addObjectFile(b.path("./src/wizcmds.o"));
    mod.addObjectFile(b.path("./src/worm.o"));
    mod.addObjectFile(b.path("./src/worn.o"));
    mod.addObjectFile(b.path("./src/write.o"));
    mod.addObjectFile(b.path("./src/zap.o"));
    mod.addObjectFile(b.path("./src/posixregex.o"));
    mod.addObjectFile(b.path("./src/ioctl.o"));
    mod.addObjectFile(b.path("./src/unixmain.o"));
    mod.addObjectFile(b.path("./src/unixtty.o"));
    mod.addObjectFile(b.path("./src/unixunix.o"));
    mod.addObjectFile(b.path("./src/unixres.o"));
    mod.addObjectFile(b.path("./src/getline.o"));
    mod.addObjectFile(b.path("./src/termcap.o"));
    mod.addObjectFile(b.path("./src/topl.o"));
    mod.addObjectFile(b.path("./src/wintty.o"));
    mod.addObjectFile(b.path("./src/version.o"));
    mod.addObjectFile(b.path("./src/date.o"));
    mod.addObjectFile(b.path("./src/hacklib.a"));
    mod.linkSystemLibrary("ncursesw", .{});
    mod.linkSystemLibrary("uuid", .{});
    mod.addObjectFile(b.path("./lib/lua/liblua-5.4.8.a"));
    mod.linkSystemLibrary("m", .{});
    mod.linkSystemLibrary("dl", .{});
}
