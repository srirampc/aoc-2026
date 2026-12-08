from std.collections.string import atol
from std.collections import Set
from std.sys import argv
from std.collections.binary_heap import BinaryHeap
from std.memory.alloc import dealloc, ThinAllocation

comptime INFINITY: Int = Int.MAX_FINITE
comptime UNDEFINED = None
comptime Coord = Tuple[Int, Int]
comptime IdCoord = Tuple[Int, Coord]
comptime Grid = List[List[Int]]
comptime DEFAULT_COORD = (INFINITY, INFINITY)


def parse_coord(cstring: String) raises -> Coord:
    var csp = cstring.split(",")
    return (atol(csp[0]), atol(csp[1]))


@fieldwise_init
struct NodeType(EnumLike, Equatable, ImplicitlyCopyable, Writable):
    """Note type."""

    var _value: Int

    comptime CONSTANT = Self(0)
    """Constant."""

    comptime VARIABLE = Self(1)
    """Variable."""

    comptime BETWEEN = Self(2)
    """Between a and b."""

    comptime IS_AT = Self(3)
    """Is at/Equals."""

    comptime FROM = Self(4)
    """From offset."""

    comptime _enum_case_names = ParameterList.of[
        "CONSTANT".value,
        "VARIABLE".value,
        "BETWEEN".value,
        "IS_AT".value,
        "FROM".value,
    ].values

    comptime _enum_case_types = TypeList.splat[
        ParameterList[Self._enum_case_names].size, NoneType
    ].values

    @inline(.always)
    def _get_enum_discriminant(self) -> Int:
        return Int(self._value)

    @inline(.always)
    def _unsafe_get_enum_payload[
        id: Int
    ](ref self) -> ref[self] TypeList[Trait=AnyType, Self._enum_case_types]()[
        id
    ]:
        comptime assert False, "NodeType has no payload"

    def __eq__(self, rhs: Self) -> Bool:
        """Compare two test result codes for equality."""
        return self._value == rhs._value


trait CoordComputable:
    def compute(self) -> Coord:
        "Compute with no left/right."
        return DEFAULT_COORD

    def compute(self, left: Coord, right: Coord) -> Coord:
        "Compute with only left and no right."
        return self.compute(left)

    def compute(self, left: Coord) -> Coord:
        "Compute with both left and no right."
        return self.compute()

    def expr_type(self) -> NodeType:
        ...


struct Node[T: ImplicitlyCopyable & Writable & Deinitable & CoordComputable](
    Movable
):
    comptime NodePointer = Pointer[Self, MutUntrackedOrigin]

    var value: Optional[Self.T]  # The `Node`'s value
    var left: Optional[Self.NodePointer]  # Pointer to the left `Node`
    var right: Optional[Self.NodePointer]  # Pointer to the right `Node`

    # Uses an `Optional` value to allow 'empty' Node construction
    # that can be moved into newly allocated memory
    def __init__(out self, value: Optional[Self.T] = None):
        self.value = value
        self.left = {}
        self.right = {}

    def compute(self) -> Coord:
        """Node's compute."""
        if self.left and self.right:
            var leval = (self.left.value())[].compute()
            var reval = (self.right.value())[].compute()
            return self.value.value().compute(leval, reval)
        if self.left:
            var leval = (self.left.value())[].compute()
            return self.value.value().compute(leval)
        return self.value.value().compute()

    @staticmethod
    def make_node(value: Self.T) -> Self.NodePointer:
        var node_ptr = alloc[Self]({count = 1}).unsafe_leak()
        node_ptr.unsafe_write(Self(value))
        return node_ptr

    @staticmethod
    def free_node(var node_ptr: Self.NodePointer):
        node_ptr.unsafe_deinit_pointee()
        dealloc(
            ThinAllocation(unsafe_owned_ptr=node_ptr).unsafe_with_layout(
                {count = 1}
            )
        )


@fieldwise_init
struct Expr(CoordComputable, ImplicitlyCopyable, Writable):
    var name: String
    var value: Coord
    var ntype: NodeType

    def __init__(out self, *, copy: Self):
        self.value = copy.value
        self.name = copy.name
        self.ntype = copy.ntype

    def compute(self) -> Coord:
        "Compute with no left/right."
        print("None", self.ntype, self.value)
        match self.ntype:
            case NodeType.CONSTANT:
                return self.value
            case _:
                return DEFAULT_COORD

    def compute(self, left: Coord) -> Coord:
        "Compute with only left and no right."
        #print("Left", self.ntype, left)
        match self.ntype:
            case NodeType.VARIABLE:
                return left
            case NodeType.IS_AT:
                return left
            case NodeType.FROM:
                return (left[0] + self.value[0], left[1] + self.value[1])
            case _:
                return DEFAULT_COORD

    def compute(self, left: Coord, right: Coord) -> Coord:
        "Compute with both left and no right."
        #print("Left and Right", self.ntype, left, right)
        match self.ntype:
            case NodeType.BETWEEN:
                return (left[0] + right[0]) / 2, (left[1] + right[1]) / 2
            case _:
                return DEFAULT_COORD

    def expr_type(self) -> NodeType:
        return self.ntype


struct ExprTrees:
    var nodes: List[Node[Expr].NodePointer]
    var var_lookup: Dict[String, Int]
    var nvars: Int

    def lookup(self, vname: String) raises -> Optional[Int]:
        if vname not in self.var_lookup:
            return None
        return self.var_lookup[vname]

    def __init__(in_data: List[String], out self) raises:
        self.var_lookup = {}
        self.nodes = []
        self.nvars = 0
        for str in in_data:
            var est = str.split()
            var vname = String(est[0].strip())
            if vname in self.var_lookup:
                continue
            var nptr = Node[Expr].make_node(
                Expr(name=vname, value=DEFAULT_COORD, ntype=NodeType.VARIABLE)
            )
            self.nodes.append(nptr)
            self.var_lookup[vname] = self.nvars
            self.nvars += 1
        print(self.var_lookup)
        #
        #
        for str in in_data:
            var est = str.split()
            var vid = self.lookup(String(est[0].strip()))
            if vid is None:
                continue
            var vptr = self.nodes[vid.value()]
            if est[1] == "is" and est[2] == "at":
                var cdx =  parse_coord(String(est[3]))
                var cptr = Node[Expr].make_node(
                    Expr(name="", value=cdx, ntype=NodeType.CONSTANT)
                )
                var isptr = Node[Expr].make_node(
                    Expr(name="", value=cdx, ntype=NodeType.IS_AT)
                )
                isptr[].left = cptr
                vptr[].left = isptr
                self.nodes.append(cptr)
                self.nodes.append(isptr)
                continue
            if est[1] == "is" and est[3] == "from":
                var fid = self.lookup(String(est[4].strip()))
                if fid is None:
                    continue
                var fptr = self.nodes[fid.value()]
                var offset =  parse_coord(String(est[2]))
                var fromptr = Node[Expr].make_node(
                    Expr(name="", value=offset, ntype=NodeType.FROM)
                )
                fromptr[].left = fptr
                vptr[].left = fromptr
                self.nodes.append(fromptr)
                continue
            if est[1] == "is" and est[2] == "between":
                var lid = self.lookup(String(est[3].strip()))
                var rid = self.lookup(String(est[5].strip()))
                if lid is None or rid is None:
                    continue
                var lptr = self.nodes[lid.value()]
                var rptr = self.nodes[rid.value()]
                var betwptr = Node[Expr].make_node(
                    Expr(name="", value=DEFAULT_COORD, ntype=NodeType.BETWEEN)
                )
                betwptr[].left = lptr
                betwptr[].right = rptr
                vptr[].left = betwptr
                self.nodes.append(betwptr)


    def __deinit__(deinit self):
        for nptr in self.nodes:
            Node[Expr].free_node(nptr)


def read_file(in_file: String) raises -> Tuple[String, List[String]]:
    with open(in_file, "r") as file:
        var in_string = file.read().strip()
        var str_list = [String(sx.strip()) for sx in in_string.splitlines()]
        var jn_string = String("").join(str_list)
        return jn_string^, str_list^


def find_shovel_pos(in_file: Optional[String]) raises:
    var test_input = [
        "A is at 10606,13707",
        "B is +17,-161 from A",
        "C is -91,+60 from D",
        "E is at 10379,13888",
        "G is +0,-0 from H",
        "SHOVEL is between F and C",
        "F is at 9960,13817",
        "D is between E and B",
    ]
    var expr_tree = ExprTrees([String(x) for x in test_input])
    var shovel = expr_tree.lookup("SHOVEL")
    print(expr_tree.nodes[shovel.value()][].compute())

    if in_file:
        var in_data = read_file(in_file.value())
        print("Input Data", in_data[0].byte_length(), len(in_data[1]))
        var in_expr_tree =  ExprTrees(in_data[1])
        #var in_shovel = in_expr_tree.lookup("SHOVEL")
        #print(in_expr_tree.nodes[in_shovel.value()][].compute())
        var in_x = in_expr_tree.lookup("X")
        var in_q = in_expr_tree.lookup("QGKM")
        var in_qm = in_expr_tree.lookup("JWJGRS")
        print("In X", in_x, in_q)
        print(in_expr_tree.nodes[in_x.value()][].compute())
        print(in_expr_tree.nodes[in_q.value()][].compute())
        print(in_expr_tree.nodes[in_qm.value()][].compute())


def main() raises -> None:
    var args = argv()
    var in_file: Optional[String] = String(args[1]) if len(args) > 1 else None
    find_shovel_pos(in_file)
