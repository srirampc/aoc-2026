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
        if top >= self.nrows or left >= self.ncols or right >= self.ncols:
            return False
        var delta = right - left
        if delta <= 0:
            return False
        var bot = top + delta
        if bot >= self.nrows:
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


def main() raises -> None:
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

    var args = argv()
    if len(args) > 1:
        with open(args[1], "r") as file:
            var string = file.read().strip()
            var in_grid = [String(sx) for sx in string.splitlines()]
            var fgrid = ForestGrid(in_grid, tree_rep)
            print(fgrid.count_squares())
