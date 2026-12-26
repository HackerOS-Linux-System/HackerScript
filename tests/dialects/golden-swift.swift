#sourceLocation(file: "<R>/docs/swift-app/cmd/main.hcs", line: 1)


import Foundation

enum Mode {
    case fast, slow
}

struct Point {
    var x: Int
    let id: String = "p"

    func sum(_ k: Int) -> Int {
        return x + k
    }
}

func load(url: String) async throws -> List<String> {
    return [url]
}

func main() {
    var p = Point(x: 2)
    var xs = [1, 2, 3].map { $0 * 2 }
    guard let first = xs.first else {
        return
    }
    for v in xs { print(v) }
    if p.sum(1) > 2 && first > 0 {
        print("x=\(p.x)")
    } else if first == 0 {
        print("zero")
    } else {
        print(xs[0])
    }
    switch first {
        case 2: print("two")
        default: break
    }
    do {
        risky()
    } catch  {
        print(error)
    }
}

main()

