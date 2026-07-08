# Assembly # hex_string_and_decimal_markers

A minimal x86-64 assembly formatter that handles:
- `%d` – decimal integers (via `itoa`)
- `%s` – raw strings
- `\n`, `\t`, `\\` escapes
- `\x41` – hex byte escapes (converts to actual byte)

Built without libc. Uses only Linux syscalls (`write`, `exit`).  
Designed to be linked with `itoa_atoi.s`.

## Usage

```bash
as -o itoa_atoi.o itoa_atoi.s
as -o hex_string_and_decimal_markers.o hex_string_and_decimal_markers.s
ld -o hex_formatter itoa_atoi.o hex_string_and_decimal_markers.o
./hex_formatter "%s has %d flags\x0A" "hacker" 3
# prints: hacker has 3 flags 
