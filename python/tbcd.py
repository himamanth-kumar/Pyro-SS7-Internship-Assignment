"""TBCD (Telephony Binary Coded Decimal) encode/decode helpers."""


def decode_tbcd(hex_string: str) -> str:
    """Decode a TBCD hex string (e.g. '00 01 01 21 43 65 87 F9') to digits."""
    result = ""
    hex_string = hex_string.replace(" ", "").upper()

    if len(hex_string) % 2 != 0:
        raise ValueError("Invalid TBCD hex string")

    for i in range(0, len(hex_string), 2):
        byte = int(hex_string[i:i + 2], 16)
        low = byte & 0x0F
        high = (byte >> 4) & 0x0F

        if low > 9:
            raise ValueError("Invalid TBCD digit")
        result += str(low)

        if high == 0x0F:
            if i != len(hex_string) - 2:
                raise ValueError("Invalid filler position")
        elif high <= 9:
            result += str(high)
        else:
            raise ValueError("Invalid TBCD digit")

    return result


def encode_tbcd(digits: str) -> str:
    """Encode a digit string (e.g. IMSI) to a TBCD hex string."""
    if not digits or not digits.isdigit():
        raise ValueError("Input must contain only digits")

    result = []
    for i in range(0, len(digits), 2):
        first = int(digits[i])
        second = int(digits[i + 1]) if i + 1 < len(digits) else 0x0F
        byte = (second << 4) | first  # swap nibbles
        result.append(f"{byte:02X}")

    return " ".join(result)