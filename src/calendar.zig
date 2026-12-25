//! NetHack 5.0 calendar.c $NHDT-Date: 1706213796 2024/01/25 20:16:36 $  $NHDT-Branch: NetHack-3.7 $:$NHDT-Revision: 1.116 $
//! Copyright (c) Stichting Mathematisch Centrum, Amsterdam, 1985.
//!-Copyright (c) Michael Allison, 2007.
//! Copyright (c) Robert Patrick Rankin, 1991
//! Copyright (c) Sam Bossley, 2026
//! NetHack may be freely redistributed.  See license for details.
//!
//! Time routines
//!
//! The time is used for:
//!  - seed for rand()
//!  - year on tombstone and yyyymmdd in record file
//!  - phase of the moon (various monsters react to NEW_MOON or FULL_MOON)
//!  - night and midnight (the undead are dangerous at midnight)
//!  - determination of what files are "very old"

const std = @import("std");
const time_c = @import("time_c");

const utils = @import("./utils.zig");

pub export fn getnow() time_c.time_t {
    var datetime: time_c.time_t = 0;

    _ = time_c.time(&datetime);
    return datetime;
}

fn getlt() *time_c.tm {
    var date: time_c.time_t = getnow();

    return time_c.localtime(&date);
}

pub export fn getyear() i32 {
    return (1900 + getlt().tm_year);
}

pub export fn yyyymmdd(date: time_c.time_t) i64 {
    var datenum: i64 = 0;
    var lt: *time_c.tm = undefined;

    if (date == 0)
        lt = getlt()
    else
        lt = time_c.localtime(&date);

    // just in case somebody's localtime supplies (year % 100)
    // rather than the expected (year - 1900)
    if (lt.tm_year < 70)
        datenum = lt.tm_year + 2000
    else
        datenum = lt.tm_year + 1900;
    // yyyy --> yyyymm
    datenum = datenum * 100 + (lt.tm_mon + 1);
    // yyyymm --> yyyymmdd
    datenum = datenum * 100 + lt.tm_mday;
    return datenum;
}

pub export fn hhmmss(date: time_c.time_t) i64 {
    var timenum: i64 = 0;
    var lt: *time_c.tm = undefined;

    if (date == 0)
        lt = getlt()
    else
        lt = time_c.localtime(&date);

    timenum = lt.tm_hour * 10000 + lt.tm_min * 100 + lt.tm_sec;
    return timenum;
}

var datestr: [15]u8 = undefined;
pub export fn yyyymmddhhmmss(date: time_c.time_t) [*c]u8 {
    var datenum: i64 = 0;
    var lt: *time_c.tm = undefined;

    if (date == 0)
        lt = getlt()
    else
        lt = time_c.localtime(&date);

    // just in case somebody's localtime supplies (year % 100)
    // rather than the expected (year - 1900)
    if (lt.tm_year < 70)
        datenum = lt.tm_year + 2000
    else
        datenum = lt.tm_year + 1900;
    _ = std.mem.print(&datestr, "{d:04}{d:02}{d:02}{d:02}{d:02}{d:02}", .{
        datenum,    lt.tm_mon + 1,
        lt.tm_mday, lt.tm_hour,
        lt.tm_min,  lt.tm_sec,
    }) catch {};
    return &datestr;
}

pub export fn time_from_yyyymmddhhmmss(buf: [*c]u8) time_c.time_t {
    var timeresult: time_c.time_t = 0;

    if (utils.c_strlen(buf) == 14) {
        const y = (std.fmt.parseInt(i32, buf[0..4], 10) catch 0);
        const mo = (std.fmt.parseInt(i32, buf[4..6], 10) catch 0);
        const md = (std.fmt.parseInt(i32, buf[6..8], 10) catch 0);
        const h = (std.fmt.parseInt(i32, buf[8..10], 10) catch 0);
        const mi = (std.fmt.parseInt(i32, buf[10..12], 10) catch 0);
        const s = (std.fmt.parseInt(i32, buf[12..14], 10) catch 0);

        var lt = getlt();
        lt.tm_year = y - 1900;
        lt.tm_mon = mo - 1;
        lt.tm_mday = md;
        lt.tm_hour = h;
        lt.tm_min = mi;
        lt.tm_sec = s;
        timeresult = time_c.mktime(lt);
        if (timeresult != -1)
            return timeresult;
    }
    return 0;
}

/// moon period = 29.53058 days \~= 30, year = 365.2422 days
/// days moon phase advances on first day of year compared to preceding year
///      = 365.2422 - 12*29.53058 \~= 11
/// years in Metonic cycle (time until same phases fall on the same days of
///      the month) = 18.6 \~= 19
/// moon phase on first day of year (epact) \~= (11*(year%19) + 29) % 30
///      (29 as initial condition)
/// current phase in days = first day phase + days elapsed in year
/// 6 moons \~= 177 days
/// 177 \~= 8 reported phases * 22
/// \+ 11/22 for rounding
pub export fn phase_of_the_moon() i32 { // 0-7, with 0: new, 4: full
    const lt = getlt();
    var epact: i32 = 0;
    var diy: i32 = 0;
    var goldn: i32 = 0;

    diy = lt.tm_yday;
    goldn = @rem(lt.tm_year, 19) + 1;
    epact = @rem((11 * goldn + 18), 30);
    if ((epact == 25 and goldn > 11) or epact == 24)
        epact += 1;

    return (@divFloor(@rem((((diy + epact) * 6) + 11), 177), 22) & 7);
}

pub export fn friday_13th() bool {
    const lt = getlt();

    // tm_wday (day of week; 0==Sunday) == 5 => Friday
    return (lt.tm_wday == 5 and lt.tm_mday == 13);
}

pub export fn night() i32 {
    const hour = getlt().tm_hour;

    return if (hour < 6 or hour > 21) 1 else 0;
}

pub export fn midnight() i32 {
    return if (getlt().tm_hour == 0) 1 else 0;
}
