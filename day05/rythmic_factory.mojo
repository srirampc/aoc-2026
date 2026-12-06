from std.collections.string import atol
from std.collections import Set, Deque
from std.itertools import product

comptime input_isa = [
    "[oct]",
    "[1->9]",
    "[*9]",
    "[*5]",
    "[/3]",
    "[6]",
    "[bksp]",
    "[9]",
    "[0->2]",
]

comptime test_isa = [
    "[9]",
    "[*9]",
    "[/2]",
    "[1->9]",
    "[oct]",
    "[bksp]",
]


def compute(instruction: String, input: Int64) -> Int64:
    match instruction:
        case "[oct]":
            try:
                var nst = atol(oct(input, prefix=""))
                return Int64(nst)
            except:
                return input
        case "[1->9]":
            try:
                var nst = atol(String(t"{input}").replace("1", "9"))
                return Int64(nst)
            except:
                return input
        case "[*9]":
            return input * 9
        case "[*5]":
            return input * 5
        case "[/3]":
            return input / 3
        case "[/2]":
            return input / 2
        case "[6]":
            return (input * 10) + 6
        case "[bksp]":
            return input / 10
        case "[9]":
            return (input * 10) + 9
        case "[0->2]":
            try:
                var nst = atol(String(t"{input}").replace("0", "2"))
                return Int64(nst)
            except:
                return input
        case _:
            print("Missing Instruction", instruction)
            return input


def out_going[n: Int](src: Int64, in_isa: Array[String, n]) -> Set[Int64]:
    return {compute(op, src) for op in in_isa} - {src}

def number_op_graph[n: Int](in_isa: Array[String, n], nmax: Int64) -> List[Set[Int64]]:
    return [out_going(vx, in_isa) for vx in range(nmax)]


def permute3[n: Int](in_isa: Array[String, n]):
    var prod2 = product(in_isa, in_isa)
    var prod3 = product(in_isa, prod2)
    var p3list = List(prod3)
    print(len(p3list), p3list[0])
    var nset = {
        compute(op3, compute(op2, compute(op1, 0)))
        for (op1, (op2, op3)) in p3list
    }
    var sorted_nset = List(nset)
    sort(sorted_nset)
    var sum = Int64(0)
    for vx in sorted_nset:
        sum += vx
    print(len(nset), sorted_nset, sum)


def permute4[n: Int](in_isa: Array[String, n]):
    var prod2 = product(in_isa, in_isa)
    var prod3 = product(in_isa, prod2)
    var prod4 = product(in_isa, prod3)
    var p4list = List(prod4)
    print(len(p4list), p4list[0])
    var nset = {
        compute(op4, compute(op3, compute(op2, compute(op1, 0))))
        for (op1, (op2, (op3, op4))) in p4list
    }
    var sorted_nset = List(nset)
    sort(sorted_nset)
    var sum = Int64(0)
    for vx in sorted_nset:
        sum += vx
    print(len(nset), sorted_nset, sum)

def graph_search[n: Int](in_isa: Array[String, n], nmax: Int64) raises -> Int64:
    var sum = Int64(0)
    var onum_graph = number_op_graph(in_isa, nmax)
    var nedges = Int(0)
    for oedges in onum_graph:
        nedges += len(oedges)
    print("GRAPH : ", len(onum_graph), nedges)
    var visited: Set[Int64] = {}
    var enqued: Deque[Int64] = {Int64(0)}
    while enqued:
        var cnode = enqued.popleft()
        visited.add(cnode)
        for nbr in onum_graph[cnode]:
            if nbr not in visited and nbr < nmax:
                enqued.append(nbr)

    var sorted_nset = List(visited)
    sort(sorted_nset)
    for vx in sorted_nset:
        sum += vx
    print("GS    : ", len(sorted_nset), sum)
    return sum


def main() raises -> None:
    permute3(materialize[test_isa]())
    permute3(materialize[input_isa]())
    _ = graph_search(materialize[test_isa](), 10000)
    _ = graph_search(materialize[input_isa](), 10000)
