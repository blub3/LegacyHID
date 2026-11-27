#!/usr/bin/env python3
"""Compare PPC branch relocations with Jaguar kextload -n symbol images."""
import argparse
import re
from pathlib import Path


def text_instructions(path):
    instructions = {}
    in_text = False
    for line in path.read_text().splitlines():
        if line.endswith(" section"):
            in_text = line == "(__TEXT,__text) section"
        if in_text and (match := re.fullmatch(r"([0-9a-f]+)\s+(.+)", line)):
            instructions[int(match[1], 16)] = match[2].split()
    if not instructions:
        raise ValueError(f"No text instructions in {path}")
    return instructions


def branch_target(instruction):
    opcode, operand = instruction
    if opcode not in {"b", "bl"}:
        raise ValueError(f"Expected a relative branch, found {instruction}")
    return int(operand, 16)


def far_branch_target(instructions, target):
    # A GCC 3.3 PPC far-call stub loads the target into r12, then branches via CTR.
    if instructions.get(target + 8) != ["mtspr", "ctr,r12"] or (
        instructions.get(target + 12) != ["bctr"]
    ):
        return target
    high = re.fullmatch(r"r12,(0x[\da-f]+|-?\d+)", instructions[target][1])
    low = re.fullmatch(r"r12,r12,(0x[\da-f]+|\d+)", instructions[target + 4][1])
    if instructions[target][0] != "lis" or instructions[target + 4][0] != "ori" or not high or not low:
        raise ValueError(f"Unexpected far-call stub at {target:#010x}")
    return ((int(high[1], 0) & 0xffff) << 16) | int(low[1], 0)


def symbols(paths):
    values = {}
    for path in paths:
        for line in path.read_text().splitlines():
            match = re.fullmatch(r"([\da-fA-F]+)\s+[AT]\s+(\S+)", line.strip())
            if match:
                values.setdefault(match[2], set()).add(int(match[1], 16))
    return values


def verify(directory, placement):
    original = text_instructions(directory / "object.text")
    linked = text_instructions(directory / f"{placement}.text")
    slide = min(linked) - min(original)
    exports = symbols([directory / "kernel.symbols", directory / f"{placement}.symbols"])
    relocations = (directory / "object.reloc").read_text().splitlines()
    count = 0
    runtime_calls = set()
    for index, line in enumerate(relocations):
        if line.startswith("Relocation information") and "(__TEXT,__text)" not in line:
            if count:
                break
        match = re.fullmatch(r"([\da-f]+)\s+\w+\s+long\s+(True|False)\s+(JBSR|BR24)\s+False\s+(.+)", line)
        if not match:
            continue
        offset = int(match[1], 16)
        origin = slide + offset
        direct = branch_target(linked[origin])
        destination = far_branch_target(linked, direct)
        if match[2] == "True":
            name = match[4]
            expected = exports.get(name, set())
        elif match[3] == "JBSR":
            paired = re.search(r"other_part = (0x[\da-f]+)$", relocations[index + 1])
            if not paired:
                raise ValueError(f"Missing local JBSR pair at {offset:#x}")
            expected = {slide + int(paired[1], 16)}
            name = "local long branch"
        else:
            expected = {slide + branch_target(original[offset])}
            name = "local branch"
        if destination not in expected:
            raise ValueError(
                f"{placement} {origin:#010x}: {name} resolved to {destination:#010x}, "
                f"expected {', '.join(hex(address) for address in sorted(expected)) or 'a provider symbol'}"
            )
        if name in {"_OSRuntimeInitializeCPP", "_OSRuntimeFinalizeCPP"}:
            runtime_calls.add(name)
            print(f"{placement} {name}: {origin:#010x} -> {direct:#010x} -> {destination:#010x}")
        count += 1
    if runtime_calls != {"_OSRuntimeInitializeCPP", "_OSRuntimeFinalizeCPP"}:
        raise ValueError(f"{placement}: missing C++ runtime branch relocations")
    print(f"{placement}: verified {count} relocated branch targets")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("placements", nargs="+")
    args = parser.parse_args()
    for address in args.placements:
        verify(args.directory, address)
