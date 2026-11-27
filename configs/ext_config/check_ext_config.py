#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
"""Check the hand-maintained ext_config modules against their fragments.

kleaf-scripts/targets/canoe.bzl loads moto_perf_config.bzl and
moto_consolidate_config.bzl from this directory. Neither is published in
Motorola's kernel tree, so both are hand-written copies of the moto-canoe*.config
fragments next to them. Nothing in this tree generates the modules or consumes
the fragments, which means a Motorola merge can change a fragment while the
kernel silently keeps building with the stale copy.

Run this after merging Motorola configs:

    configs/ext_config/check_ext_config.py

It fails when a module and its fragments disagree. It does not rewrite the
modules: whether a newly merged option should be enabled is a review decision,
not something a merge should flip on its own.

Two classes of finding:

  errors  a module entry no fragment sets, or a value the fragment changed;
          and, for modules that mirror a fragment completely, a symbol the
          fragment sets that the module dropped.
  notes   fragment symbols the module does not carry, and symbols without a
          Kconfig entry in this tree (merge_config drops those).
"""

import argparse
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))

# module file, dict name, fragments it mirrors, whether it mirrors them fully
MODULES = (
    ("moto_consolidate_config.bzl", "moto_consolidate_config",
     ("moto-canoe.config",), True),
    # moto_perf_config.bzl deliberately carries only what the DTB selection
    # needs, so it is checked value-by-value instead of for coverage.
    ("moto_perf_config.bzl", "moto_perf_config",
     ("moto-canoe.config", "moto-canoe-perf.config",
      "moto-canoe-vantage.config"), False),
)

#     "CONFIG_FOO":"y",
FRAGMENT_LINE = re.compile(r'^\s*"?(CONFIG_[A-Za-z0-9_]+)"?\s*:\s*"([ymn])"')
KCONFIG_LINE = re.compile(r'^\s*(?:menu)?config\s+([A-Za-z0-9_]+)\s*$')


def read_fragment(path):
    entries = {}
    with open(path) as fragment:
        for line in fragment:
            match = FRAGMENT_LINE.match(line)
            if match:
                entries[match.group(1)] = match.group(2)
    return entries


def read_module(path, name):
    namespace = {}
    with open(path) as module:
        exec(compile(module.read(), path, "exec"), namespace)
    if name not in namespace:
        raise KeyError("{} does not define {}".format(path, name))
    return namespace[name]


def kconfig_symbols(tree):
    """Every symbol declared by a Kconfig file below @tree, without CONFIG_."""
    found = set()
    for root, dirs, files in os.walk(tree):
        dirs[:] = [d for d in dirs if d not in (".git", "__pycache__")]
        for name in files:
            if not name.startswith("Kconfig"):
                continue
            try:
                with open(os.path.join(root, name), errors="replace") as kconfig:
                    for line in kconfig:
                        match = KCONFIG_LINE.match(line)
                        if match:
                            found.add(match.group(1))
            except OSError:
                continue
    return found


def summarize(symbols):
    return "{}: {}".format(len(symbols), ", ".join(sorted(symbols)))


def check(module_file, dict_name, fragments, mirrors_fully, declared):
    errors = []
    notes = []

    module_path = os.path.join(HERE, module_file)
    actual = read_module(module_path, dict_name)

    expected = {}
    for fragment in fragments:
        fragment_path = os.path.join(HERE, fragment)
        if not os.path.exists(fragment_path):
            errors.append("{} is missing".format(fragment))
            continue
        for symbol, value in read_fragment(fragment_path).items():
            if symbol in expected and expected[symbol] != value:
                errors.append("{} is set to both {} and {} by the fragments".format(
                    symbol, expected[symbol], value))
            expected[symbol] = value

    for symbol, value in sorted(actual.items()):
        if symbol not in expected:
            errors.append("{} sets {}, which no fragment sets".format(
                module_file, symbol))
        elif expected[symbol] != value:
            errors.append("{} sets {}={}, the fragments say {}".format(
                module_file, symbol, value, expected[symbol]))

    if mirrors_fully:
        for symbol, value in sorted(expected.items()):
            if symbol not in actual and symbol[7:] in declared:
                errors.append("the fragments set {}={}, {} misses it".format(
                    symbol, value, module_file))

    not_carried_with_kconfig = {
        symbol for symbol in expected
        if symbol not in actual and symbol[7:] in declared
    }
    if not_carried_with_kconfig:
        notes.append("fragment symbols not carried by {}: {}".format(
            module_file, summarize(not_carried_with_kconfig)))
    without_kconfig = {
        symbol for symbol in expected if symbol[7:] not in declared
    }
    if without_kconfig:
        notes.append("fragment symbols without a Kconfig entry, dropped by the "
                     "config merge: {}".format(summarize(without_kconfig)))

    return errors, notes


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--tree",
        default=os.path.normpath(os.path.join(HERE, "..", "..")),
        help="kernel tree to scan for Kconfig files (default: %(default)s)")
    args = parser.parse_args()

    declared = kconfig_symbols(args.tree)
    if not declared:
        print("no Kconfig files found under {}".format(args.tree),
              file=sys.stderr)
        return 2

    failed = False
    for module_file, dict_name, fragments, mirrors_fully in MODULES:
        errors, notes = check(module_file, dict_name, fragments,
                              mirrors_fully, declared)
        print("{}: {}".format(module_file,
                              "out of sync" if errors else "in sync"))
        for error in errors:
            print("  error: {}".format(error))
        for note in notes:
            print("  note: {}".format(note))
        failed = failed or bool(errors)

    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
