from std.sys import argv

def left_shift_circular[T: Copyable](in_list: List[T]) -> List[T]:
    if in_list and len(in_list) > 1:
        var cl =  [x.copy() for x in in_list[1:]]
        cl.append(in_list[0].copy())
        return cl^
    return in_list.copy()


struct Waypoints:
    var wps: List[String]
    var farthest_wps: List[String]
    var n: Int
    var wp_index: Dict[String, Int]
    var wp_dist: List[List[Int]]

    def __init__(wpoints: List[String], out self):
        self.wps = [x for x in wpoints]
        self.wp_index = {v:i  for i, v in enumerate(self.wps)}
        self.n = len(self.wps)
        # Distace Matrix for way points
        # [
        #       r, o, y, g, b, v
        #   r  [6, 1, 2, 3, 4, 5],
        #   o  [5, 6, 1, 2, 3, 4],
        #   y  [4, 5, 6, 1, 2, 3],
        #   g  [3, 4, 5, 6, 1, 2],
        #   v  [2, 3, 4, 5, 6, 1],
        #   b  [1, 2, 3, 4, 5, 6],
        # ]
        self.wp_dist = List[List[Int]](capacity=self.n)
        var ldist = List[Int](range(1, self.n+1))
        for _x in range(self.n):
            self.wp_dist.append(ldist.copy())
            ldist = left_shift_circular(ldist)
        self.wp_dist.reverse()
        # List of waypoints orderd by the farthest distance betweeen them
        self.farthest_wps = List[String](
             [x for x in wpoints[1:]]
        )
        self.farthest_wps.reverse()
        self.farthest_wps.insert(0, wpoints[0])

    def get_distance(self, source:String, dest:String) raises -> Int:
        var u = self.wp_index[source]
        var v = self.wp_index[dest]
        return self.wp_dist[u][v]

    def first(self, ref program: String) raises -> Int:
        if program.byte_length() > 0:
            return self.get_distance(self.wps[0], String(program[byte=0:1]))
        return Int(0)

    def run_program(self, ref program: String) raises -> Int:
        var pn = program.byte_length()
        var distance = self.first(program)
        for x,y in zip(range(pn-1), range(1,pn)):
            var source = program[byte=x:x+1]
            var dest = program[byte=y:y+1]
            distance += self.get_distance(String(source), String(dest))
        return distance

    def count_waypoints(self, ref program: String) raises -> Dict[String, Int]:
        var counts = {vx: Int(0) for vx in self.wps}
        for cx in program:
            if String(cx) in self.wp_index:
                counts[String(cx)] += 1
        return counts.copy()


    def run_opt_program(self, ref program: String) raises -> Int:
        var counts = self.count_waypoints(program)
        #
        #print(self.farthest_wps)
        #
        var now_at = self.farthest_wps[0]
        var distance = Int(0)
        for wx in self.farthest_wps:
            if counts[wx] == 0:
                continue
            distance += self.get_distance(now_at, wx)
            distance += (counts[String(wx)] - 1) * self.get_distance(wx, wx)
            now_at = wx
        return distance

def main() raises -> None:
    var wpd = Waypoints(
        ["r", "o", "y", "g", "b", "v"]
    )
    print("Distance Matrix : ", wpd.wp_dist)
    var test_programs = [
        "roygbv",
        "vbgyor",
        "vvvvvv",
        "obbvb",
        "rybryb",
        "vrvbvg",
       "groovyyoyo",
       "roygbvroygbvroygbv"
    ]
    for program in test_programs:
        print(
            program,
            wpd.run_program(program),
            wpd.count_waypoints(program),
            wpd.run_opt_program(program)
        )
    var args = argv()
    with  open(args[1], "r") as file:
        var in_program = String(file.read().strip())
        print(wpd.run_program(in_program))
        print(wpd.run_opt_program(in_program))
