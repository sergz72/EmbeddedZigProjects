namespace Hub75Emulator;

public record Hub75RawData1: RawData
{
    internal override int GetRgb0()
    {
        return Data & 7;
    }

    internal override bool GetR0()
    {
        return (Data & 1) != 0;
    }

    internal override bool GetG0()
    {
        return (Data & 2) != 0;
    }

    internal override bool GetB0()
    {
        return (Data & 4) != 0;
    }

    internal override int GetRgb1()
    {
        return (Data >> 3) & 7;
    }

    internal override bool GetR1()
    {
        return (Data & 8) != 0;
    }

    internal override bool GetG1()
    {
        return (Data & 16) != 0;
    }

    internal override bool GetB1()
    {
        return (Data & 32) != 0;
    }

    internal override int GetRowNumber()
    {
        return (Data >> 6) & 0x1F;
    }

    internal override bool GetClk()
    {
        return (Data & (1<<11)) != 0;
    }

    internal override bool GetOe()
    {
        return (Data & (1<<13)) != 0;
    }

    internal override bool GetLatch()
    {
        return (Data & (1<<12)) != 0;
    }
}