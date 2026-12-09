using System;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text.Json;
using System.Text.Json.Serialization;
using Eto.Drawing;
using Eto.Forms;

namespace Hub75Emulator
{
    public record Configuration
    {
        [JsonPropertyName("width")]
        public int Width { get; set; }
        [JsonPropertyName("colors")]
        public int Colors { get; set; }
        [JsonPropertyName("brightness")]
        public int Brightness { get; set; }
    }
    
    class Program
    {
        public const int Height = 64;
        
        [STAThread]
        static void Main(string[] args)
        {
            if (args.Length != 2)
            {
                Console.WriteLine("Usage: Hub75Emulator config_file_name source_file_name");
                return;
            }
            var jsonString = File.ReadAllText(args[0]);
            var config = JsonSerializer.Deserialize<Configuration>(jsonString) ??
                   throw new Exception("Invalid configuration file");
            var data = File.ReadAllBytes(args[1]);
            var colors = args[1].EndsWith(".bin") ? ConvertBinary(data, config) : ConvertHub75(data, config);
            
            var app = new Application(Eto.Platform.Detect);
            // Wpf doesn't follow the system light/dark theme unless asked to
            if (app.Platform.IsWpf)
                app.Theme = Themes.System;
            app.Run(new MainForm(config, colors));
        }
        
        static Color[] ConvertBinary(byte[] data, Configuration config)
        {
            var shorts = MemoryMarshal.Cast<byte, short>(data).ToArray();
            var size = config.Width * Height;
            if (shorts.Length != size)
                throw new Exception("Invalid data size");
            var colors = shorts.Select(s => Color.FromRgb(ToRGB(s))).ToArray();
            return colors;
        }

        static Color[] ConvertHub75(byte[] data, Configuration config)
        {
            var shorts = MemoryMarshal.Cast<byte, short>(data).ToArray();
            var colors = new Color[config.Width * Height];
            return colors;
        }

        static int ToRGB(short rgb565)
        {
            var b = rgb565 & 0x1F;
            var g = (rgb565 >> 5) & 0x3F;
            var r = (rgb565 >> 11) & 0x1F;
            return (r << (16+3)) | (g << (8+2)) | (b << 3);
        }
    }
}