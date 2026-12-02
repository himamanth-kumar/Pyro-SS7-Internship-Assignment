# Question 14 – TBCD Encoding and Decoding Using Python

## 1. Objective

Implement two Python functions:

- `decode_tbcd(hex_string)` – Converts TBCD hexadecimal data into a decimal digit string.
- `encode_tbcd(imsi)` – Converts a decimal digit string into TBCD hexadecimal format.

TBCD (Telephony Binary Coded Decimal) is used in telecom signalling protocols to represent decimal digits efficiently.

## 2. TBCD Encoding Concept

In TBCD encoding, two decimal digits are stored in one byte.

- The first digit is stored in the lower nibble (4 bits).
- The second digit is stored in the upper nibble (4 bits).
- Digits are stored in reverse nibble order within each byte.
- If the number of digits is odd, the final upper nibble is filled with `F`.

### Example

Decimal digits:

`1234`

TBCD bytes:

`21 43`

Explanation:

| Byte | Lower nibble | Upper nibble | Digits |
|---|---|---|---|
| 21 | 1 | 2 | 12 |
| 43 | 3 | 4 | 34 |

## 3. Python Implementation

### Decode Function

```python
def decode_tbcd(hex_string):
    hex_string = hex_string.replace(" ", "").upper()
    digits = ""

    for i in range(0, len(hex_string), 2):
        byte = int(hex_string[i:i+2], 16)

        low = byte & 0x0F
        high = (byte >> 4) & 0x0F

        if low > 9:
            raise ValueError("Invalid TBCD digit")

        digits += str(low)

        if high == 0x0F:
            if i + 2 != len(hex_string):
                raise ValueError("F filler must be in the final nibble")
            continue

        if high > 9:
            raise ValueError("Invalid TBCD digit")

        digits += str(high)

    return digits
```

### Encode Function

```python
def encode_tbcd(imsi):
    if not imsi.isdigit():
        raise ValueError("Input must contain only decimal digits")

    result = []

    for i in range(0, len(imsi), 2):
        first = int(imsi[i])
        
        if i + 1 < len(imsi):
            second = int(imsi[i + 1])
        else:
            second = 0x0F

        byte = (second << 4) | first
        result.append(f"{byte:02X}")

    return " ".join(result)
```

## 4. Testing and Expected Output

### Decode Example

```python
decoded = decode_tbcd("00 01 01 21 43 65 87 F9")
print(decoded)
```

Expected output:

```text
001010123456789
```

### Encode Example

```python
encoded = encode_tbcd("001010123456789")
print(encoded)
```

Expected output:

```text
00 01 01 21 43 65 87 F9
```

## 5. Encoding and Decoding Flow

1. Read two decimal digits.
2. Place the first digit in the lower nibble.
3. Place the second digit in the upper nibble.
4. Convert the byte into hexadecimal.
5. During decoding, extract the lower and upper nibbles.
6. If the final upper nibble is `F`, ignore it as padding.

## 6. Conclusion

TBCD encoding stores two decimal digits in one byte, reducing the space required to represent subscriber numbers and other telecom identifiers. The encode and decode functions convert between readable decimal strings and TBCD hexadecimal representation.