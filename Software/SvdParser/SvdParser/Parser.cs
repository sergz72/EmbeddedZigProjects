using System.Xml;
using System.Xml.Schema;
using System.Xml.Serialization;

namespace SvdParser;

public struct AddressBlock
{
    [XmlElement("offset")] public HexUInt? Offset;
    [XmlElement("size")] public HexUInt? Size;
}

public interface IPeripheral
{
    string GetName();
    string GetDescription();
    Register[]? GetRegisters();
}

public struct Peripheral: IPeripheral
{
    [XmlElement("name")] public string Name;
    [XmlElement("description")] public string Description;
    [XmlElement("baseAddress")] public HexUInt BaseAddress;
    [XmlElement("addressBlock")] public AddressBlock Addresses;
    [XmlElement("registers")] public RegisterList? Registers;
    
    public string GetName() => Name;
    public string GetDescription() => Description;
    public Register[]? GetRegisters() => Registers?.Registers;
}

public struct Cluster: IPeripheral
{
    [XmlElement("dim")] public HexUInt Dim;
    [XmlElement("dimIncrement")] public HexUInt DimIncrement;
    [XmlElement("name")] public string Name;
    [XmlElement("description")] public string Description;
    [XmlElement("addressOffset")] public HexUInt AddressOffset;
    [XmlElement("register")] public Register[] Registers;
    [XmlElement("cluster")] public Cluster[] Clusters;
    
    public string GetName() => Name;
    public string GetDescription() => Description;
    public Register[]? GetRegisters() => Registers;
}

public struct RegisterList
{
    [XmlElement("cluster")] public Cluster[] Clusters;
    [XmlElement("register")] public Register[] Registers;
}

public struct Register
{
    [XmlElement("name")] public string Name;
    [XmlElement("description")] public string Description;
    [XmlElement("addressOffset")] public HexUInt AddressOffset;
    [XmlElement("size")] public HexUInt Size;
    [XmlElement("access")] public string Access;
    [XmlElement("resetValue")] public HexUInt ResetValue;
    [XmlElement("fields")] public FieldList? Fields;
}

record FieldBitRange
{
    public uint Msb;
    public uint Lsb;
}

public struct Field
{
    [XmlElement("name")] public string Name;
    [XmlElement("description")] public string Description;
    [XmlElement("bitOffset")] public uint? BitOffset;
    [XmlElement("bitWidth")] public uint? BitWidth;
    [XmlElement("bitRange")] public string? BitRange;
    [XmlElement("lsb")] public uint? Lsb;
    [XmlElement("msb")] public uint? Msb;
    [XmlElement("access")] public string Access;
    [XmlElement("enumeratedValues")] public EnumeratedValuesList? EnumeratedValues;

    FieldBitRange? GetBitRange()
    {
        if (BitRange == null) return null;
        var range = BitRange.Substring(1, BitRange.Length - 2).Split(':');
        return new FieldBitRange
        {
            Msb = uint.Parse(range[0]),
            Lsb = uint.Parse(range[1])
        };
    }
    
    public uint GetBitWidth()
    {
        if (BitWidth != null)
            return BitWidth.Value;
        if (Lsb != null && Msb != null)
            return Msb.Value - Lsb.Value + 1;
        var range = GetBitRange();
        if (range == null)
            throw new InvalidDataException($"field {Name}: bitWidth or lsb and msb or bitRange must be specified");
        return range.Msb - range.Lsb + 1;
    }
    
    public uint GetBitOffset()
    {
        if (BitOffset != null)
            return BitOffset.Value;
        if (Lsb != null)
            return Lsb.Value;
        var range = GetBitRange();
        if (range == null)
            throw new InvalidDataException($"field {Name}: bitOffset or lsb or bitRange must be specified");
        return range.Lsb;
    }
}

public struct EnumeratedValue
{
    [XmlElement("name")] public string Name;
    [XmlElement("description")] public string Description;
    [XmlElement("value")] public HexUInt Value;
}

public struct EnumeratedValuesList
{
    [XmlElement("enumeratedValue")] public EnumeratedValue[] EnumeratedValues;
}

public struct FieldList
{
    [XmlElement("field")] public Field[] Fields;
}

public struct PeripheralList
{
    [XmlElement("peripheral")] public Peripheral[] Peripherals;
}

[XmlRoot("device")]
public struct Device
{
    [XmlElement("name")] public string Name;
    [XmlElement("peripherals")] public PeripheralList Peripherals;
}

public sealed class Parser
{
    public Device DeviceDescription { get; private set; }

    public Parser(string fileName)
    {
        var xmlSerializer = new XmlSerializer(typeof(Device));
        using var fileStream = File.OpenRead(fileName);
        DeviceDescription = (Device)(xmlSerializer.Deserialize(fileStream) ?? throw new ArgumentException("Failed to parse SVD file"));
    }
}

public sealed class HexUInt : IXmlSerializable
{
    public uint Value { get; private set; }
 
    public XmlSchema? GetSchema() => null;
 
    public void ReadXml(XmlReader reader)
    {
        var s = reader.ReadElementContentAsString();
        if (s.StartsWith('#'))
        {
            s = s.Replace("#", "");
            s = s.Replace("x", "");
            s = s.Replace("X", "");
            Value = Convert.ToUInt32(s, 16);
        }
        else if (s.StartsWith("0x") || s.StartsWith("0X"))
            Value = Convert.ToUInt32(s, 16);
        else if (s.StartsWith("0b") || s.StartsWith("0B"))
            Value = Convert.ToUInt32(s.Substring(2), 2);
        else
            Value = Convert.ToUInt32(s, 10);
    }
 
    public void WriteXml(XmlWriter writer) => throw new NotImplementedException();
 }

