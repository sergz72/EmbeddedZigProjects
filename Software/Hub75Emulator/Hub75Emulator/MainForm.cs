using Eto.Forms;
using Eto.Drawing;

namespace Hub75Emulator
{
    public partial class MainForm : Form
    {
        private const int Zoom = 8;

        private readonly Drawable _drawable;
        private readonly Color[] _colors;
        private readonly Configuration _config;
        
        public MainForm(Configuration config, Color[] colors)
        {
            _config = config;
            _colors = colors;
            
            Title = "HUB75 Emulator";
            Size = new Size(_config.Width * Zoom, Hub75Constants.Height * Zoom);
            Resizable = false;

            _drawable = new Drawable();
            _drawable.Paint += (sender, e) =>
            {
                var g = e.Graphics;
                var colorIdx = 0;
                for (var y = 0; y < Hub75Constants.Height; y++)
                {
                    for (var x = 0; x < _config.Width; x++)
                    {
                        var r = new RectangleF(x * Zoom, y * Zoom, Zoom, Zoom);
                        g.FillRectangle(new SolidBrush(_colors[colorIdx]), r);
                        colorIdx++;
                    }
                }
            };

            Content = _drawable;
        }

        public MainForm()
        {
        }
    }
}