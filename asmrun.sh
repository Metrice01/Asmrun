# Made In: 03/12/2026
# Last Updated: 03/12/2026
#
# Usage: asmrun [options] file.asm|file.s|file.S
#   -r   run the program after building
#   -c   force linking with gcc (C library, entry point is main)
#   -i   GNU as only: source uses Intel syntax (without needing
#        .intel_syntax noprefix at the top of the file)
#
# Extensions:
#   .asm   NASM
#   .s     GNU as (AT&T syntax by default)
#   .S     GNU as, run through the C preprocessor first (via gcc)
#
# Linker choice: if the source mentions _start it is linked with ld,
# otherwise with gcc. -c overrides this and always uses gcc.

set -e

src=""
run=false
force_gcc=false
intel=false

for arg in "$@"; do
    case "$arg" in
        -r) run=true ;;
        -c) force_gcc=true ;;
        -i) intel=true ;;
        -*) echo "Unknown option: $arg"; exit 1 ;;
        *)  src="$arg" ;;
    esac
done

if [ -z "$src" ]; then
    sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'
    exit 1
fi

if [ ! -f "$src" ]; then
    echo "Error: $src not found"
    exit 1
fi

ext="${src##*.}"
name="${src%.*}"

echo "Assembling $src..."
case "$ext" in
    asm)
        nasm -f elf64 -g -F dwarf "$src" -o "$name.o"
        ;;
    s)
        if $intel; then
            as --64 -g -msyntax=intel -mnaked-reg "$src" -o "$name.o"
        else
            as --64 -g "$src" -o "$name.o"
        fi
        ;;
    S)
        gcc -c -g -x assembler-with-cpp "$src" -o "$name.o"
        ;;
    *)
        echo "Error: unknown extension .$ext (use .asm, .s or .S)"
        exit 1
        ;;
esac

if ! $force_gcc && grep -Eq '\b_start\b' "$src"; then
    echo "Linking with ld..."
    ld -o "$name" "$name.o"
else
    echo "Linking with gcc..."
    gcc -o "$name" "$name.o" -no-pie
fi

echo "Built ./$name"

if $run; then
    echo "--- running ---"
    ./"$name"
fi
