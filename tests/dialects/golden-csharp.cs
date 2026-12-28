#line 1 "<R>/docs/csharp-app/cmd/main.hcs"


using System.Linq;

// przyklad dialektu C#
enum Mode {Fast, Slow }

struct Point {
    public int x
;
    public int y

;

    public Point(int x, int y) {
        this.x = x;
        this.y = y;
    }
}

class Counter {
    private int hits = 0;
    public string Name { get; set; }

    public int Add(int n = 1) {
        hits += n;
        return hits;
    }
}

public static partial class HcsGlobals { static string describe(Mode m) {
    switch (m) {
        case Mode.Fast: { return "fast"; } break;
        default: { return "slow"; } break;
    }
} }

public static partial class HcsGlobals { async static System.Threading.Tasks.Task<int> later() {
    await Task.Delay(1);
    return 7;
} }

public static partial class HcsGlobals { [STAThread]
static void Main(string[] args) {
    var c = new Counter();
    var p = new Point(2, 3);
    List<int> xs = new List<int> { 1, 2, 3 };
    const int LIMIT = 2;
    var big = xs.Where(v => {
        return v >= LIMIT && ! (v > 100);
    }).ToList();
    foreach (var v in big) {
        c.Add(v);
    }
    var i = 0;
    while (i < 3) {
        i++;
    }
    if (c.Add() > 3 || p.x == 0) {
        System.Console.WriteLine($"ok {c.Add(0)} {describe(Mode.Fast)} {p.y}");
    } else if (i == 3) {
        System.Console.WriteLine("elif");
    } else {
        System.Console.Error.WriteLine(@"C:\none");
    }
    try {
        throw new Exception("boom");
    } catch (Exception e) {
        System.Console.WriteLine(e.Message);
    } finally {
        System.Console.WriteLine(later().Result);
    }
} }

