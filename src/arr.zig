const std = @import("std");
const testing = std.testing;

test "grow_and_deinit" {
    const alloc = testing.allocator;
    const myArrType = DynArr(f16);
    var myArr: myArrType = .{};
    defer myArr.deinit(alloc);
    try myArr.grow(alloc);
    try myArr.grow(alloc);
}

pub fn DynArr(comptime T: type) type {
    return struct {
        const Self = @This(); // Self is uppercase S because shadowing is disallowed

        data: [*]T = undefined,
        capacity: usize = 0, // maximum number allowable units stored in the array, we set 0 here to not assume the user needs to store anything until it's requested
        len: usize = 0, // the amount of units currently stored in the array

        pub fn isEmpty(self: Self) bool {
            return self.len == 0;
        }

        pub fn clear(self: *Self) void {
            self.len = 0;
        }

        pub fn grow(self: *Self, allocator: std.mem.Allocator) !void {
            // adjust new capacity value if it's not 0, otherwise default to 8
            const new_capacity = if (self.capacity != 0) self.capacity * 2 else 8;
            // get new block of data using the new capacity
            const new_block = try allocator.alloc(T, new_capacity);
            // only free and copy data if data is stored
            if (self.capacity != 0) {
                // move old data into new block in the same slots as before
                @memcpy(new_block[0..self.len], self.data[0..self.len]);
                // free old block
                allocator.free(self.data[0..self.capacity]);
            }
            // assign updated properties
            self.capacity = new_capacity;
            self.data = new_block.ptr;
        }

        pub fn deinit(self: *Self, allocator: std.mem.Allocator) void {
            // ensure there is data stored
            if (self.capacity == 0) return;
            // free memory and deinit remaining properties
            allocator.free(self.data[0..self.capacity]);
            self.* = .{};
        }
    };
}
