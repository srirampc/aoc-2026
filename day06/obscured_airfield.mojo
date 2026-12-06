from std.collections.string import atol
from std.collections import Set
from std.sys import argv
from std.collections.binary_heap import BinaryHeap

comptime INFINITY: Int = Int.MAX_FINITE - (2**16)
comptime UNDEFINED = None


struct UDGraph:
    var vertex_lst: List[Int]
    var vertex_lookup: Dict[Int, Int]
    var edges: List[Set[Int]]
    var corners: List[Int]
    var n: Int
    var m: Int

    def __init__(edge_data: List[String], out self) raises:
        var vertex_set: Set[Int] = {}
        var edges: Dict[Int, Set[Int]] = {}
        for eline in edge_data:
            var node_edges = eline.split("-")
            var node_id = atol(node_edges[0])
            vertex_set.add(node_id)
            var edge_list = node_edges[1].split(",")
            for eid in edge_list:
                var nbr_id = atol(eid)
                vertex_set.add(nbr_id)
                if nbr_id in edges:
                    edges[nbr_id].add(node_id)
                else:
                    edges[nbr_id] = {node_id}
                if node_id in edges:
                    edges[node_id].add(nbr_id)
                else:
                    edges[node_id] = {nbr_id}
        print(edges)
        # initialize vertices
        self.vertex_lst = List(length=len(vertex_set), fill=0)
        self.vertex_lookup = {}
        for ix, vx in enumerate(vertex_set):
            self.vertex_lst[ix] = vx
            self.vertex_lookup[vx] = ix
        # initialize edges
        self.edges = List(length=len(vertex_set), fill=Set[Int]())
        self.m = 0
        for ix, vx in enumerate(self.vertex_lst):
            self.edges[ix] = {self.vertex_lookup[nbx] for nbx in edges[vx]}
            self.m += len(edges[vx])
        self.n = len(self.vertex_lst)
        self.corners = [
            ix for ix, eset in enumerate(self.edges) if len(eset) == 2
        ]

    def dijkstra(self, src: Int, tgt: Int) raises -> Int:
        assert src < self.n
        assert tgt < self.n
        var dist = self.dijkstra(src)
        return dist[tgt]

    def dijkstra(self, src: Int) raises -> List[Int]:
        assert src < self.n
        var qset: Set[Int] = {i for i in range(self.n)}
        var dist: List[Int] = [INFINITY for _ in range(self.n)]
        var prev: List[Optional[Int]] = [UNDEFINED for _ in range(self.n)]
        dist[src] = 0
        while qset:
            # Find the closest
            var dist_pairs = [(dist[i], i) for i in qset]
            sort(dist_pairs)
            var _, u = dist_pairs[0]
            qset.remove(u)

            # Update its neighbors
            for v in self.edges[u]:
                var alt = dist[u] + 1
                if alt < dist[v]:
                    prev[u] = v
                    dist[v] = alt
        return dist^

    def print(self):
        print(self.vertex_lst, self.vertex_lookup)
        print(self.edges)
        print(self.n, self.m, self.corners)

    def middle_of_grid(self) raises -> None:
        var cdist = [self.dijkstra(cx) for cx in self.corners]
        # for cx in cdist:
        #    print(cx)
        var cdist_t = [
            [cdist[jx][ix] for jx in range(len(self.corners))]
            for ix in range(self.n)
        ]
        # for cx in cdist_t:
        #    print(cx)
        var cequal = [all([dx == dlst[0] for dx in dlst]) for dlst in cdist_t]
        print(cequal)
        var mid = [ix for ix, eqf in enumerate(cequal) if eqf]
        print(mid, self.vertex_lst[mid[0]])


def read_file(in_file: String) raises -> Tuple[String, List[String]]:
    with open(in_file, "r") as file:
        var in_string = file.read().strip()
        var str_list = [String(sx.strip()) for sx in in_string.splitlines()]
        var jn_string = String("").join(str_list)
        return jn_string^, str_list^


def grid_run(in_file: Optional[String]) raises:
    var test_input: List[String] = [
        "7-8",
        "6-9,8",
        "1-4,6",
        "5-7,6,2",
        "9-2,4",
        "3-1",
        "8-3",
    ]
    var ugraph = UDGraph(test_input)
    ugraph.print()
    ugraph.middle_of_grid()
    if in_file:
        var in_data = read_file(in_file.value())
        print("File Input :", in_data[0].byte_length(), len(in_data[1]))
        var ifgraph = UDGraph(in_data[1])
        print("Stats : ", ifgraph.m, ifgraph.n, ifgraph.corners)
        ifgraph.middle_of_grid()


def main() raises -> None:
    var args = argv()
    var in_file: Optional[String] = String(args[1]) if len(args) > 1 else None
    grid_run(in_file)
