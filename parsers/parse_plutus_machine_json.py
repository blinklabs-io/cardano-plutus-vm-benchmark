#!/usr/bin/env python3
"""Parse Harmonic Labs plutus-machine benchmark output into unified CSV."""

import json
import sys

DEFAULT_VM_NAME = "plutus-machine"
HEADER = "vm,script,mean_ns,median_ns,min_ns,max_ns,stddev_ns,iterations"


def parse(json_path: str, vm_name: str = DEFAULT_VM_NAME) -> None:
    print(HEADER)

    with open(json_path) as f:
        data = json.load(f)

    for bench in data.get("benchmarks", []):
        print(
            f"{vm_name},{bench['name']},"
            f"{bench['mean_ns']},"
            f"{bench['median_ns']},"
            f"{bench['min_ns']},"
            f"{bench['max_ns']},"
            f"{bench['stddev_ns']},"
            f"{bench['iterations']}"
        )


if __name__ == "__main__":
    if len(sys.argv) not in (2, 3):
        print(f"Usage: {sys.argv[0]} <plutus-machine-raw.json> [vm-name]", file=sys.stderr)
        sys.exit(1)
    parse(*sys.argv[1:])
