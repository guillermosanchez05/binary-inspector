# BINARY-INSPECTOR

Small script I made as an assignment for the UC3M microcredential Linux Shell Programming.

It gets the information from a binary .ELF file (*Executable and Linkable Format*), it first
checkes if the file is really .ELF and then proceeds to get some information about it (architecture, endianness...).

## Usage

Give execution permissions to the script and run it passing the path to any binary:

```bash
chmod +x binary-inspector.sh
./binary-inspector.sh <path_to_executable>