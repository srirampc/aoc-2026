from std.sys import argv


struct ForestGrid:
    var grid: List[List[String]]
    var tree_rep: String
    var tree_cols: List[List[Int]]
    var nrows: Int
    var ncols: Int

    def __init__(ref in_grid: List[String], tree_rep: String, out self):
        self.grid = [[String(rx) for rx in row] for row in in_grid]
        self.tree_rep = tree_rep
        self.tree_cols = [
            [i for i, rx in enumerate(row) if rx == self.tree_rep]
            for row in self.grid
        ]
        self.nrows = len(self.grid)
        self.ncols = len(self.grid[0])

    def check_square(self, top: Int, left: Int, right: Int) -> Bool:
        if self.valid_coord(top, left) == False or self.valid_coord(top, right) == False:
            return False
        var delta = right - left
        if delta <= 0:
            return False
        var bot = top + delta
        if self.valid_coord(bot, left) == False or self.valid_coord(bot, right) == False:
            return False
        if all(
            [
                x == self.tree_rep
                for x in [
                    self.grid[top][left],
                    self.grid[top][left],
                    self.grid[bot][left],
                    self.grid[bot][right],
                ]
            ]
        ):
            return True
        return False

    def valid_coord(self, row: Int, col: Int) -> Bool:
        return (0 <= row < self.nrows) and (0 <= col < self.ncols)

    def check_rotated_square(
        self, top_left: Tuple[Int, Int], top_right: Tuple[Int, Int]
    ) -> Bool:
        var ltop, tleft = top_left
        var rtop, tright = top_right
        if (
            self.valid_coord(ltop, tleft) == False
            or self.valid_coord(rtop, tright) == False
        ):
            return False
        var w_offset = rtop - ltop
        var h_offset = tright - tleft
        if w_offset <= 0 or h_offset <= 0:
            return False
        var rbot, bright = rtop + h_offset, tright - w_offset
        var lbot, bleft = ltop + h_offset, tleft - w_offset
        # print(
        #    top_left,
        #    top_right,
        #    (w_offset, h_offset),
        #    (rbot, bright),
        #    (lbot, bleft),
        # )
        if (
            self.valid_coord(rbot, bright) == False
            or self.valid_coord(lbot, bleft) == False
        ):
            return False
        var grid_points = [
            x
            for x in [
                self.grid[ltop][tleft],
                self.grid[rtop][tright],
                self.grid[lbot][bleft],
                self.grid[rbot][bright],
            ]
        ]
        # print(grid_points)

        if all([x == self.tree_rep for x in grid_points]):
            return True
        return False

    def count_squares(self) -> Int:
        var nsquares = 0
        for top, row_trees in enumerate(self.tree_cols):
            var nr = len(row_trees)
            if nr == 1:
                continue
            for il in range(nr - 1):
                for ir in range(1, nr):
                    var left = row_trees[il]
                    var right = row_trees[ir]
                    if self.check_square(top, left, right):
                        nsquares += 1
        return nsquares

    def count_rotated_squares(self) -> Int:
        var nsquares = 0
        for ltop, row_trees in enumerate(self.tree_cols):
            for tleft in row_trees:
                for rtop in range(ltop + 1, self.nrows):
                    for tright in self.tree_cols[rtop]:
                        if self.check_rotated_square(
                            (ltop, tleft), (rtop, tright)
                        ):
                            nsquares += 1
        return nsquares


def straight_squares(in_file: Optional[String]) raises -> None:
    var tree_rep: String = "#"
    var test_inputs: List[List[String]] = [
        [
            "#...#",
            ".....",
            ".....",
            ".....",
            "#...#",
        ],
        [
            ".#..#",
            ".....",
            ".....",
            ".#..#",
            ".....",
        ],
        [
            ".....",
            ".....",
            ".##..",
            ".##..",
            ".....",
        ],
        [
            "#.###",
            ".##.#",
            "##.##",
            ".#.#.",
            ".##.#",
        ],
        [
            "#.#.#",
            ".....",
            "#.#.#",
            ".....",
            "#.#.#",
        ],
        [
            "#####",
            "#####",
            "#####",
            "#####",
            "#####",
        ],
    ]
    for i, tx in enumerate(test_inputs):
        var fgrid = ForestGrid(tx, tree_rep)
        print("T", i, fgrid.count_squares())

    if in_file:
        with open(in_file.value(), "r") as file:
            var string = file.read().strip()
            var in_grid = [String(sx) for sx in string.splitlines()]
            var fgrid = ForestGrid(in_grid, tree_rep)
            print(fgrid.count_squares())


def rotated_squares(in_file: Optional[String]) raises -> None:
    var tree_rep: String = "#"
    var test_inputs: List[List[String]] = [
        [
            "#...#",
            ".....",
            ".....",
            ".....",
            "#...#",
        ],
        [
            ".#...",
            "....#",
            ".....",
            "#....",
            "...#.",
        ],
        [
            "..#..",
            ".....",
            "#...#",
            ".....",
            "..#..",
        ],
        [
            "....#..",
            ".......",
            "#......",
            ".......",
            "......#",
            ".......",
            "..#....",
        ],
        [
            "#..#..#",
            ".......",
            ".......",
            "#..#..#",
            ".......",
            ".......",
            "#..#..#",
        ],
        [
            "..#....",
            "....#..",
            ".#....#",
            "...#...",
            "#....#.",
            "..#....",
            "....#..",
        ],
        [
            "#.###",
            ".##.#",
            "##.##",
            ".#.#.",
            ".##.#",
        ],
        [
            "#######",
            "#######",
            "#######",
            "#######",
            "#######",
            "#######",
            "#######",
        ],
    ]
    for i, tx in enumerate(test_inputs):
        var fgrid = ForestGrid(tx, tree_rep)
        var csq = fgrid.count_squares()
        var rsq = fgrid.count_rotated_squares()
        print("T", i, csq, rsq, csq + rsq)

    if in_file:
        with open(in_file.value(), "r") as file:
            var string = file.read().strip()
            var in_grid = [String(sx) for sx in string.splitlines()]
            var fgrid = ForestGrid(in_grid, tree_rep)
            var csq = fgrid.count_squares()
            var rsq = fgrid.count_rotated_squares()
            print("F", csq, rsq, csq + rsq)


def main() raises -> None:
    var args = argv()
    var in_file: Optional[String] = String(args[1]) if len(args) > 1 else None
    straight_squares(in_file)
    rotated_squares(in_file)
