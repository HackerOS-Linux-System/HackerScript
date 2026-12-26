var all = HcsGlobals.parseReleases(System.IO.File.ReadAllText(args[0]), "en");
System.Console.WriteLine(all.Count);
foreach (var r in all) System.Console.WriteLine(HcsGlobals.describe(r));
