from std.itertools import cycle, take
from std.collections import Set
from std.iter import zip
from std.sys import argv

comptime WC_STR: String = "?"
comptime WC_BYTE = Byte(ord("?"))


def contains_wildcard(s: String) -> Bool:
    return any([c == WC_STR for c in s])


def enumerate_wcs(s: String) -> List[Int]:
    return [i for i, c in enumerate(s.bytes()) if c == WC_BYTE]


def enumerate_chars(s: String) -> List[Tuple[Int, UInt8]]:
    return [(i, c) for i, c in enumerate(s.bytes()) if c != WC_BYTE]


def is_valid_match(target: String, pattern: String) -> Bool:
    """Check if the target matches with a repeated pattern match."""
    assert target.byte_length() <= pattern.byte_length()
    return all(
        [
            x == WC_BYTE or x == y
            for x, y in zip(target.bytes(), cycle(pattern.bytes()))
        ]
    )


def score_for(target: String) -> Int:
    "Check if any prefix of target matches."
    for px in range(1, target.byte_length()):
        if is_valid_match(target, String(target[byte=:px])):
            return px
    return target.byte_length()


def replace_at(in_string: String, pos: Int, ascii: UInt8) -> String:
    return (
        String(in_string[byte=:pos])
        + chr(Int(ascii))
        + String(in_string[byte = pos + 1 :])
    )


def recursive_search(
    in_barcode: String, ref barcode_chars: List[Tuple[Int, UInt8]]
) -> Int:
    if not barcode_chars:
        return 0
    var scores: List[Int] = List(
        length=len(barcode_chars), fill=in_barcode.byte_length()
    )
    for ix, (chr_pos, chr) in enumerate(barcode_chars):
        var inst_wcs: List[Int] = [
            wx for wx in enumerate_wcs(in_barcode) if wx < chr_pos
        ]
        if not inst_wcs:
            continue
        var w_scores: List[Int] = List(
            length=len(inst_wcs), fill=in_barcode.byte_length()
        )
        for windex, wpos in enumerate(inst_wcs):
            var out_barcode = replace_at(in_barcode, wpos, chr)
            w_scores[windex] = score_for(out_barcode) + recursive_search(
                out_barcode, List(barcode_chars[ix + 1 :])
            )
        sort(w_scores)
        scores[ix] = w_scores[0]
    sort(scores)
    # for w_score, wpos, cx in w_scores:
    #    print(ix, cx, replace_at(repl_barcode, wpos, cx), wpos, w_score)
    return scores[0]


def tsearch_min_instructions(barcode: String) -> Int:
    "Exhaustive Search - Doesn't work (Something wrong in recursion)."
    var barcode_chars: List[Tuple[Int, UInt8]] = enumerate_chars(barcode)
    if not contains_wildcard(barcode):
        return score_for(barcode)
    if not barcode_chars:
        return 1
    # print("FX : ", repl_barcode, score, arg_score)
    return recursive_search(barcode.copy(), barcode_chars)


def valid_column(col_set: Set[UInt8]) -> Bool:
    return (len(col_set) == 1) or (len(col_set) == 2 and WC_BYTE in col_set)


def column_set(score_mat: List[List[UInt8]], col_index: Int) -> Set[UInt8]:
    return {srow[col_index] for srow in score_mat if len(srow) > col_index}


def stack_min_instructions(barcode: String) -> Int:
    "Try each possible substring size."
    if not contains_wildcard(barcode):
        return score_for(barcode)
    var nbar = barcode.byte_length()
    var byte_list: List[UInt8] = List(barcode.bytes())
    var opt_score = nbar
    for score in range(1, nbar):
        var score_matrix = [
            List(byte_list[ix : min(ix + score, nbar)])
            for ix in range(0, nbar, score)
        ]
        var col_ind = [
            valid_column(column_set(score_matrix, cx)) for cx in range(score)
        ]
        # print(score_matrix, col_ind)
        if all(col_ind):
            opt_score = score
            break
    return opt_score


def read_file(in_file: String) raises -> Tuple[String, List[String]]:
    with open(in_file, "r") as file:
        var in_string = file.read().strip()
        var str_list = [String(sx.strip()) for sx in in_string.splitlines()]
        var jn_string = String("").join(str_list)
        return jn_string^, str_list^


def print_instructions(in_file: Optional[String]) raises:
    var test_barcodes = [
        "rgbrgbrgbr",
        "?rv",
        "o??v???y",
        "??bg?v??",
        "??b?????",
        "???",
        "???rv?b",
        "v???y???",
    ]
    for ix, tstr in enumerate(test_barcodes):
        print("T", ix, tstr, stack_min_instructions(tstr))
        print("T", ix, tstr, tsearch_min_instructions(tstr))
    if in_file:
        var in_data = read_file(in_file.value())
        print("File Input :", in_data[0].byte_length(), len(in_data[1]))
        var total_mscore = 0
        var tsscore = 0
        for _ix, bc in enumerate(in_data[1]):
            var mscore = tsearch_min_instructions(String(bc))
            var sscore = stack_min_instructions(String(bc))
            total_mscore += mscore
            tsscore += sscore
            # print(_ix, bc, mscore, sscore)
            # if _ix == 20:
            #    break
        print("Scores ", total_mscore, tsscore)
        var long_score = stack_min_instructions(String(in_data[0]))
        print("Long Scores ", long_score)


def main() raises:
    var args = argv()
    var in_file: Optional[String] = String(args[1]) if len(args) > 1 else None
    print_instructions(in_file)
