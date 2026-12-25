pub fn c_strlen(buf: [*c]u8) usize {
    var i: usize = 0;
    while (buf[i] != 0) : (i += 1) {}
    return i;
}
