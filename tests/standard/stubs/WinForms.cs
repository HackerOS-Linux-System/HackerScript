namespace System.Windows.Forms {
    public enum FlowDirection { TopDown, LeftToRight }
    public enum DockStyle { Fill }
    public enum PictureBoxSizeMode { Zoom }
    public class Control {
        public System.Collections.Generic.List<Control> Controls = new();
        public string Text { get; set; } = "";
        public int Width, Height; public bool AutoSize, AutoScroll; public DockStyle Dock;
        public event System.EventHandler? Click;
        public void PerformClick() => Click?.Invoke(this, System.EventArgs.Empty);
    }
    public class Form : Control { }
    public class FlowLayoutPanel : Control { public FlowDirection FlowDirection; public bool WrapContents; }
    public class Label : Control { }
    public class TextBox : Control { public string PlaceholderText = ""; }
    public class Button : Control { }
    public class CheckBox : Control { public bool Checked; }
    public class PictureBox : Control { public string ImageLocation = ""; public PictureBoxSizeMode SizeMode; }
    public class ListBox : Control { public System.Collections.Generic.List<object> Items = new(); public int SelectedIndex = -1; public event System.EventHandler? SelectedIndexChanged; public void Raise() => SelectedIndexChanged?.Invoke(this, System.EventArgs.Empty); }
    public static class Application { public static void Run(Form f) => Test.Run(f); }
    static class Test {
        static T Find<T>(Control c, string? text = null) where T : Control {
            if (c is T t && (text == null || t.Text == text)) return t;
            foreach (var k in c.Controls) { var r = Find<T>(k, text); if (r != null) return r; }
            return null!;
        }
        public static void Run(Form f) {
            Find<TextBox>(f).Text = "mleko";
            Find<Button>(f, "Dodaj").PerformClick();
            var l = Find<ListBox>(f); l.SelectedIndex = 1; l.Raise();
            Find<Button>(f, "O programie").PerformClick();
            System.Console.WriteLine(Find<Label>(f, "HackerScript") != null ? "ekran about" : "BRAK");
            Find<Button>(f, "Wroc").PerformClick();
            System.Console.WriteLine(Find<Button>(f, "Dodaj") != null ? "powrot" : "BRAK");
        }
    }
}
