#!/usr/bin/env bash

# Comprueba si el archivo pasado como primer parámetro ($1) existe o no es un archivo regular (-f)
BINARIO=$1
if [ ! -f "$BINARIO" ]; then
    echo "Uso: $0 <binario_elf>"
    exit 1
fi

# Función para leer bytes específicos
# Parámetros: offset_decimal, num_bytes
leer_bytes() {
    od -An -tx1 -j "$1" -N "$2" "$BINARIO" | tr -d '[:space:]'
}

echo ""
echo "   ELF HEADER PARSER   "
echo ""

# 1. Validar si es ELF
MAGIC=$(leer_bytes 0 4)
if [ "$MAGIC" != "7f454c46" ]; then
    echo "Error: El archivo no es un binario ELF válido."
    exit 1
fi
echo "Archivo verificado: Formato ELF nativo."

# 2. Leer Arquitectura (Offset 4, 1 byte)
BIT_CLASS=$(leer_bytes 4 1)
echo -n "Clase: "
[ "$BIT_CLASS" = "02" ] && echo "64 bits" || echo "32 bits"

# 3. Leer Endianness (Offset 5, 1 byte)
ENDIAN=$(leer_bytes 5 1)
echo -n "Orden de Bytes (Endianness): "
[ "$ENDIAN" = "01" ] && echo "Little Endian (X86 / ARM común)" || echo "Big Endian (Network / MIPS / SPARC)"

# 4. Leer Tipo de Objeto (Offset 16, 2 bytes)
TIPO=$(leer_bytes 16 2)
echo -n "Tipo de Binario: "
case "$TIPO" in
    "0200"|"0002") echo "Ejecutable directo (Executable file)" ;;
    "0300"|"0003") echo "Librería dinámica o Posición Independiente (Shared object / PIE)" ;;
    "0100"|"0001") echo "Objeto reubicable (Código fuente compilado sin enlazar .o)" ;;
    *) echo "Desconocido ($TIPO)" ;;
esac

# 5. Leer Arquitectura de CPU (Offset 18, 26 bytes)
ARQ=$(leer_bytes 18 2)
echo -n "Arquitectura CPU: "
case "$ARQ" in
    "3e00"|"003e") echo "Advanced Micro Devices X86-64" ;;
    "2800"|"0028") echo "ARM (Advanced RISC Machines)" ;;
    "f300"|"00f3") echo "RISC-V" ;;
    "0300"|"0003") echo "Intel 80386 (Sistemas antiguos de 32 bits)" ;;
    *) echo "Otra arquitectura de hardware ($ARQ)" ;;
esac

# 6. Dirección del Entry Point (Offset 24, leemos 8 bytes para 64-bit)
ENTRY=$(leer_bytes 24 8)
echo "Dirección del punto de entrada (Entry Point Hex): 0x$ENTRY"

echo ""