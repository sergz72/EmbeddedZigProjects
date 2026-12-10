using System;
using System.Linq;
using System.Runtime.InteropServices;
using Eto.Drawing;

namespace Hub75Emulator;

public abstract record RawData
{
    protected short Data;

    internal abstract int GetRgb0();
    internal abstract bool GetR0();
    internal abstract bool GetG0();
    internal abstract bool GetB0();
    internal abstract int GetRgb1();
    internal abstract bool GetR1();
    internal abstract bool GetG1();
    internal abstract bool GetB1();
    internal abstract int GetRowNumber();
    internal abstract bool GetClk();
    internal abstract bool GetOe();
    internal abstract bool GetLatch();
    internal void SetValue(short d) => Data = d;
}

internal class ShiftLatch
{
    private UInt128 _shiftRegister;
    private UInt128 _latchRegister;
    
    internal ShiftLatch()
    {
        _shiftRegister = 0;
        _latchRegister = 0;
    }
    
    internal void Shift(bool value)
    {
        _shiftRegister <<= 1;
        _shiftRegister += (UInt128)(value ? 1 : 0);
    }
    
    internal void Latch()
    {
        _latchRegister = _shiftRegister;
    }
    
    internal int GetBit(int bit)
    {
        return (int)((_latchRegister >> bit) & 1);
    }
}

internal struct Color32(int r, int g, int b)
{
    private int _r = r;
    private int _g = g;
    private int _b = b;

    public Color32(): this(0, 0, 0)
    {
    }
    
    public Color32(Color32 c): this(c._r, c._g, c._b)
    {
    }
    
    internal void IncrementR(int n)
    {
        _r += n;
    }
    
    internal void IncrementG(int n)
    {
        _g += n;
    }
    
    internal void IncrementB(int n)
    {
        _b += n;
    }

    internal static Color Normalize(Color32 c, int numValues)
    {
        var r = Math.Clamp(c._r * 255 / numValues, 0, 255);
        var g = Math.Clamp(c._g * 255 / numValues, 0, 255);
        var b = Math.Clamp(c._b * 255 / numValues, 0, 255);
        return Color.FromArgb(r, g, b);
    }

    public override string ToString()
    {
        return $"({_r}, {_g}, {_b})";
    }
}

internal class ShiftLatchTripple
{
    private readonly ShiftLatch _r;
    private readonly ShiftLatch _g;
    private readonly ShiftLatch _b;

    internal ShiftLatchTripple()
    {
        _r = new ShiftLatch();
        _g = new ShiftLatch();
        _b = new ShiftLatch();
    }

    internal void Shift(bool r, bool g, bool b)
    {
        _r.Shift(r);
        _g.Shift(g);
        _b.Shift(b);
    }

    internal void Latch()
    {
        _r.Latch();
        _g.Latch();
        _b.Latch();
    }

    internal Color32 ModifyColor(int bit, Color32 c, int n)
    {
        var r = _r.GetBit(bit);
        var g = _g.GetBit(bit);
        var b = _b.GetBit(bit);
        if (r != 0) c.IncrementR(n);
        if (g != 0) c.IncrementG(n);
        if (b != 0) c.IncrementB(n);
        return c;
    }
}

public static class Hub75Constants
{
    public const int Height = 64;
}

public class Hub75<T>(Configuration config) where T: RawData, new()
{
    public Color[] Convert(byte[] data, int coefficient = 100)
    {
        var rgb0 = new ShiftLatchTripple();
        var rgb1 = new ShiftLatchTripple();
        var shorts = MemoryMarshal.Cast<byte, short>(data).ToArray();
        var colors = new Color32[config.Width * Hub75Constants.Height];
        for (var i = 0; i < colors.Length; i++)
            colors[i] = new Color32();
        var prevClk = false;
        var prevLatch = false;
        var prevData = new T();
        prevData.SetValue(0);
        var rawData = new T();
        var numClocks = 0;
        foreach (var s in shorts)
        {
            rawData.SetValue(s);
            var clk = rawData.GetClk();
            var latch = rawData.GetLatch();
            if (clk && !prevClk)
            {
                if (prevData.GetRgb0() != rawData.GetRgb0() || prevData.GetRgb1() != rawData.GetRgb1())
                    throw new Exception("Data changed on clock rising edge");
                rgb0.Shift(rawData.GetR0(), rawData.GetG0(), rawData.GetB0());
                rgb1.Shift(rawData.GetR1(), rawData.GetG1(), rawData.GetB1());
                numClocks++;
            }
            if (latch && !prevLatch)
            {
                if (numClocks != config.Width)
                    throw new Exception("Invalid number of clocks before latch");
                rgb0.Latch();
                rgb1.Latch();
                numClocks = 0;
            }
            if (!rawData.GetOe())
            {
                var rowNumber = rawData.GetRowNumber();
                for (var x = 0; x < config.Width; x++)
                {
                    var colorIdx = rowNumber * config.Width + x;
                    var c = colors[colorIdx];
                    var xx = config.Width - x - 1;
                    colors[colorIdx] = rgb0.ModifyColor(xx, c, coefficient);
                    colorIdx = (rowNumber + 32) * config.Width + x;
                    c = colors[colorIdx];
                    colors[colorIdx] = rgb1.ModifyColor(xx, c, coefficient);
                }
            }
            prevClk = clk;
            prevLatch = latch;
            prevData = rawData;
        }
        return colors.Select(c => Color32.Normalize(c, shorts.Length)).ToArray();
    }
}