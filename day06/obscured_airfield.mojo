from std.collections.string import atol
from std.collections import Set
from std.sys import argv
from std.collections.binary_heap import BinaryHeap

comptime INFINITY: Int = Int.MAX_FINITE - (2**16)
comptime UNDEFINED = None
comptime Coord = Tuple[Int, Int]
comptime IdCoord = Tuple[Int, Coord]
comptime Grid = List[List[Int]]


def coord_sub(c1: Coord, c2: Coord) -> Coord:
    return (
        c1[0] - c2[0],
        c1[1] - c2[1],
    )


def coord_diff(c1: Coord, c2: Coord) -> Coord:
    return (
        abs(c1[0] - c2[0]),
        abs(c1[1] - c2[1]),
    )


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
        # print(edges)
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

    def get_nbr_with(
        self, src: Int, degree: Int, exclude: Int
    ) -> Optional[Int]:
        for nbr in self.edges[src]:
            if len(self.edges[nbr]) == degree and nbr != exclude:
                return nbr
        return None

    def side_starting_with(
        self, corner_node: Int, corner_nbr: Int
    ) raises -> List[Int]:
        var side_path = List[Int]()
        side_path.append(corner_node)
        var prev = corner_node
        var current = Optional(corner_nbr)
        while current:
            var current_v = current.value()
            side_path.append(current_v)
            current = self.get_nbr_with(current_v, 3, prev)
            prev = current_v
        var last = self.get_nbr_with(prev, 2, corner_node)
        side_path.append(last.value())
        return side_path^

    def get_nbr_of(self, a: Int, b: Int, exclude: Int) -> Optional[Int]:
        var common = self.edges[a] & self.edges[b]
        var bn = [x for x in common if x != a and x != b and x != exclude]
        # print("BN: ", a, b, bn)
        if len(bn) == 1:
            return bn[0]
        else:
            return None

    def path_next_to(self, in_path: List[Int], path_start: Int) -> List[Int]:
        var g_path = List[Int]()
        g_path.append(path_start)
        var prev = path_start
        var prev_above = in_path[0]
        for above in in_path[1:]:
            var current = self.get_nbr_of(above, prev, prev_above)
            if current:
                var current_v = current.value()
                g_path.append(current_v)
                # print(
                #    current_v, above, self.edges[current_v], self.edges[above]
                # )
                prev_above = above
                prev = current_v
        return g_path^

    def corner_sides(
        self, corner_node: Int
    ) raises -> Tuple[List[Int], List[Int]]:
        var corner_nbrs = List(self.edges[corner_node])
        assert len(corner_nbrs) == 2
        return (
            self.side_starting_with(corner_node, corner_nbrs[0]),
            self.side_starting_with(corner_node, corner_nbrs[1]),
        )

    def grid_at_corner(self, corner_node: Int) raises -> Grid:
        var cor_grid: Grid = Grid()
        var spaths = self.corner_sides(self.corners[0])
        print(
            "Corner Side A: ",
            spaths[0],
            [self.vertex_lst[ix] for ix in spaths[0]],
        )
        print(
            "Corner Side B: ",
            spaths[1],
            [self.vertex_lst[ix] for ix in spaths[1]],
        )
        var nxt_path = spaths[0].copy()
        cor_grid.append(nxt_path.copy())
        for vside_n in spaths[1][1:]:
            nxt_path = self.path_next_to(nxt_path, vside_n)
            cor_grid.append(nxt_path.copy())
        return cor_grid^

    def rotate_grid(self, cor_grid: Grid) raises -> Grid:
        var n: Int = len(cor_grid)
        var rotated_grid: Grid = [
            [INFINITY for _ in range(n)] for _ in range(n)
        ]
        for ix, rx in enumerate(reversed(range(n))):
            # last row  cor_grid[rx] goes to first column reversed
            for jx in reversed(range(n)):
                rotated_grid[jx][ix] = cor_grid[rx][jx]
        return rotated_grid^

    def mirror_grid(self, cor_grid: Grid) raises -> Grid:
        var n: Int = len(cor_grid)
        var mirrored_grid: Grid = [
            [INFINITY for _ in range(n)] for _ in range(n)
        ]
        for ix in range(n):
            for jx, rx in enumerate(reversed(range(n))):
                mirrored_grid[ix][jx] = cor_grid[ix][rx]
        return mirrored_grid^

    def get_pos_of_id(self, grid: Grid, nid: Int) raises -> Optional[Coord]:
        var node = self.vertex_lookup[nid]
        var n = len(grid)
        for ix in range(n):
            for jx in range(n):
                if grid[ix][jx] == node:
                    return (ix, jx)
        return None

    def map_grid_coord(
        self,
        grid: Grid,
        coords: Tuple[IdCoord, IdCoord, IdCoord],
        did: Int,
    ) raises -> Tuple[Bool, Bool, Coord, Coord]:
        var c1, c2, c3 = coords
        var c1id, c1pos = c1
        var c2id, c2pos = c2
        var c3id, c3pos = c3
        var s1_diff = coord_diff(c1pos, c2pos)
        var s2_diff = coord_diff(c2pos, c3pos)
        var s3_diff = coord_diff(c1pos, c3pos)
        var s1_sub = coord_sub(c1pos, c2pos)
        var s2_sub = coord_sub(c2pos, c3pos)
        var s3_sub = coord_sub(c1pos, c3pos)
        #
        var c1_gpos = self.get_pos_of_id(grid, c1id).value()
        var c2_gpos = self.get_pos_of_id(grid, c2id).value()
        var c3_gpos = self.get_pos_of_id(grid, c3id).value()
        var t1_diff = coord_diff(c1_gpos, c2_gpos)
        var t2_diff = coord_diff(c2_gpos, c3_gpos)
        var t3_diff = coord_diff(c1_gpos, c3_gpos)
        var t1_sub = coord_sub(c1_gpos, c2_gpos)
        var t2_sub = coord_sub(c2_gpos, c3_gpos)
        var t3_sub = coord_sub(c1_gpos, c3_gpos)
        #
        var vpos = self.get_pos_of_id(grid, did).value()
        var csub = coord_sub(vpos, c1_gpos)
        #
        # print(s1_diff, s2_diff, s3_diff, s1_sub, s2_sub, s3_sub)
        # print(t1_diff, t2_diff, t3_diff, t1_sub, t2_sub, t3_sub, vpos, csub)
        return (
            #
            # True if all distances match
            s1_diff == t1_diff and s2_diff == t2_diff and s3_diff == t3_diff,
            #
            # True if all distances match along with the directions
            s1_sub == t1_sub and s2_sub == t2_sub and s3_sub == t3_sub,
            #
            #
            csub,
            #
            # position for input
            (c1pos[0] + csub[0], c1pos[1] + csub[1]),
        )

    def print(self):
        print(self.vertex_lst, self.vertex_lookup)
        print(self.edges)
        print(self.n, self.m, self.corners)

    def print_row(self, prefix: String, gpath: List[Int]):
        print(prefix, gpath, [self.vertex_lst[ix] for ix in gpath])

    def print_grid(self, sgrid: Grid):
        for ix, gpath in enumerate(sgrid):
            self.print_row(String(t"R {ix}"), gpath)

    def middle_of_grid(self) raises -> Tuple[Int, Int]:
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
        # print(cequal)
        var mid = [ix for ix, eqf in enumerate(cequal) if eqf]
        return (mid[0], self.vertex_lst[mid[0]])

    def all_grid_orientations(self, grid: Grid) raises -> List[Grid]:
        var all_grids: List[Grid] = []
        var r_grids: List[Grid] = []
        r_grids.append(grid.copy())
        all_grids.append(grid.copy())
        var rot_grid: Grid = grid.copy()
        for _ix in range(3):
            rot_grid = self.rotate_grid(rot_grid)
            r_grids.append(rot_grid.copy())
            all_grids.append(rot_grid.copy())
        for gx in r_grids:
            var m_grid = self.mirror_grid(gx)
            all_grids.append(m_grid.copy())
        return all_grids^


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
    var id_coords: Tuple[IdCoord, IdCoord, IdCoord] = (
        (1, (11, 20)),
        (2, (10, 22)),
        (3, (12, 20)),
    )
    print("Test Input")
    var tgraph = UDGraph(test_input)
    tgraph.print()
    print("Mid: ", tgraph.middle_of_grid())
    var cor_grid = tgraph.grid_at_corner(tgraph.corners[0])
    var all_grids = tgraph.all_grid_orientations(cor_grid)
    print("-----")
    for gx in all_grids:
        tgraph.print_grid(gx)
        print(tgraph.map_grid_coord(gx, id_coords, 7))
        print("---")
    if in_file:
        var in_data = read_file(in_file.value())
        print("File Input :", in_data[0].byte_length(), len(in_data[1]))
        var ifgraph = UDGraph(in_data[1])
        print("Stats : ", ifgraph.m, ifgraph.n, ifgraph.corners)
        print("Middle : ", ifgraph.middle_of_grid())
        var file_id_coords: Tuple[IdCoord, IdCoord, IdCoord] = (
            (1, (47, 30)),
            (2, (29, 59)),
            (3, (56, 35)),
        )
        var fcorner_grid = ifgraph.grid_at_corner(ifgraph.corners[0])
        var f_grids = ifgraph.all_grid_orientations(fcorner_grid)
        print("---")
        for gx in f_grids:
            var rpx = ifgraph.map_grid_coord(gx, file_id_coords, 2026)
            print(rpx)
            print("---")


def main() raises -> None:
    var args = argv()
    var in_file: Optional[String] = String(args[1]) if len(args) > 1 else None
    grid_run(in_file)
