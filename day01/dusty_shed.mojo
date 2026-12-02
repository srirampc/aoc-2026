from std.sys import argv

comptime LENGTH = 1024

def main() raises -> None:
    var args = argv()
    with  open(args[1], "r") as file:
        var string = file.read().strip()
        var all_lines = string.splitlines()
        print(len(all_lines))
        var index = List[Int](length=LENGTH, fill=0)
        for line in all_lines:
            index[Int(line)] += 1
        var counts = [(vx, i) for i, vx in enumerate(index) if vx > 0]
        sort(counts)
        var nc = len(counts)
        var top3 = counts[nc-3:nc]
        print(top3)
        print(top3[0][1] * top3[1][1] * top3[2][1])
        var bottom3 = counts[:3]
        print(bottom3)
        print(bottom3[0][1] * bottom3[1][1] * bottom3[2][1])
