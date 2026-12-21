#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
"""Check the hand-maintained ext_config modules against their fragments.

kleaf-scripts/targets/canoe.bzl loads moto_perf_config.bzl and
moto_consolidate_config.bzl from this directory. Neither is published in
Motorola's kernel tree, so both are hand-written copies of the
moto-canoe*.config fragments next to them. Nothing in this tree generates the
modules or consumes the fragments, which means a Motorola merge can change a
fragment while the kernel silently keeps building with the stale copy.

Run this after merging Motorola configs:

    configs/ext_config/check_ext_config.py

It fails when a module and its fragments disagree. It does not rewrite the
modules: whether a newly merged option should be enabled is a review decision,
not something a merge should flip on its own.

A module is checked entry by entry against its fragments, so a changed value or
a dropped symbol is an error. The module that mirrors a fragment completely is
also checked for coverage. Symbols a fragment sets but the module does not carry
are always listed. Symbols with no Kconfig entry in the tree are only counted,
because the config merge drops them; --verbose names them.

A symbol in MODULE_ONLY is a deliberate exception: the module enables it while
no fragment does, so it is not drift and not reported.
"""

import argparse
import os
import re
import sys
import textwrap

HERE = os.path.dirname(os.path.abspath(__file__))

# module file, dict name, fragments it mirrors, whether it mirrors them fully
MODULES = (
    ("moto_consolidate_config.bzl", "moto_consolidate_config",
     ("moto-canoe.config",), True),
    # moto_perf_config carries the shared perf overrides; vantage-only symbols
    # live in moto_perf_vantage_config and are checked against the vantage
    # fragment below.
    ("moto_perf_config.bzl", "moto_perf_config",
     ("moto-canoe.config", "moto-canoe-perf.config",
      "moto-canoe-vantage.config", "moto-canoe-avr.config"), False),
    ("moto_perf_config.bzl", "moto_perf_vantage_config",
     ("moto-canoe-vantage.config",), False),
)

# (module file, symbol) pairs a module carries on purpose while its mirrored
# fragment does not set them. Consolidate builds include the vantage and avr
# DTB symbols so canoe_consolidate_dtb_build can produce both products' trees.
MODULE_ONLY = {
    ("moto_consolidate_config.bzl", "CONFIG_VANTAGE_DTB"),
    ("moto_consolidate_config.bzl", "CONFIG_AVR_DTB"),
}

#     "CONFIG_FOO":"y",
FRAGMENT_LINE = re.compile(r'^\s*"?(CONFIG_[A-Za-z0-9_]+)"?\s*:\s*"([^"]*)"')
KCONFIG_LINE = re.compile(r'^\s*(?:menu)?config\s+([A-Za-z0-9_]+)\b')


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
    try:
        with open(path) as module:
            exec(compile(module.read(), path, "exec"), namespace)
    except (SyntaxError, NameError) as error:
        # e.g. a load() the bzl evaluator understands but Python does not
        sys.exit("{}: not a plain config module ({})".format(path, error))
    if name not in namespace:
        sys.exit("{} does not define {}".format(path, name))
    return namespace[name]


def kconfig_symbols(trees):
    """Every symbol a Kconfig file below @trees declares (no CONFIG_ prefix)."""
    found = set()
    for tree in trees:
        for root, dirs, files in os.walk(tree):
            dirs[:] = [d for d in dirs if d not in (".git", "__pycache__")]
            for name in files:
                if not name.startswith("Kconfig"):
                    continue
                try:
                    with open(os.path.join(root, name),
                              errors="replace") as kconfig:
                        for line in kconfig:
                            match = KCONFIG_LINE.match(line)
                            if match:
                                found.add(match.group(1))
                except OSError:
                    continue
    return found


def names(symbols):
    """The symbols without their CONFIG_ prefix, wrapped to a block."""
    return textwrap.fill(
        ", ".join(sorted(symbol[len("CONFIG_"):] for symbol in symbols)),
        width=78, initial_indent="    ", subsequent_indent="    ")


def check(module_file, dict_name, fragments, mirrors_fully, declared):
    errors = []  # (symbol or None, message)

    module_path = os.path.join(HERE, module_file)
    actual = read_module(module_path, dict_name)

    expected = {}
    for fragment in fragments:
        fragment_path = os.path.join(HERE, fragment)
        if not os.path.exists(fragment_path):
            errors.append((None, "{} is missing".format(fragment)))
            continue
        for symbol, value in read_fragment(fragment_path).items():
            if symbol in expected and expected[symbol] != value:
                errors.append((symbol,
                               "the fragments set {} to both {} and {} "
                               "(see {})".format(symbol, expected[symbol],
                                                 value, fragment)))
            expected[symbol] = value

    for symbol, value in sorted(actual.items()):
        if symbol not in expected and (module_file, symbol) in MODULE_ONLY:
            continue
        if symbol not in expected:
            errors.append((symbol, "{} sets {}, which no fragment sets".format(
                module_file, symbol)))
        elif expected[symbol] != value:
            errors.append((symbol, "{} sets {}={}, the fragments say {}".format(
                module_file, symbol, value, expected[symbol])))

    if mirrors_fully:
        for symbol, value in sorted(expected.items()):
            if symbol not in actual and symbol[7:] in declared:
                errors.append((symbol,
                               "the fragments set {}={}, {} misses it".format(
                                   symbol, value, module_file)))

    # Symbols the errors already name are not repeated in the listings below.
    reported = {symbol for symbol, _ in errors if symbol}

    not_carried = {
        symbol for symbol in expected
        if symbol not in actual and symbol[7:] in declared
    }
    inert = {symbol for symbol in expected
             if symbol[7:] not in declared and symbol not in reported}

    return [message for _, message in errors], not_carried - reported, inert


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--tree",
        default=os.path.normpath(os.path.join(HERE, "..", "..")),
        help="kernel tree to scan for Kconfig files (default: %(default)s)")
    parser.add_argument(
        "--verbose", action="store_true",
        help="also name the symbols that have no Kconfig entry")
    args = parser.parse_args()

    # Symbols a fragment sets can be declared by the common kernel or the
    # external modules repo instead.
    trees = [args.tree]
    common = os.path.normpath(os.path.join(args.tree, "..", "..", "..", "common"))
    if os.path.isdir(common):
        trees.append(common)
    modules = os.path.normpath(os.path.join(args.tree, "..", "sm8845-modules"))
    if os.path.isdir(modules):
        trees.append(modules)

    declared = kconfig_symbols(trees)
    if not declared:
        print("no Kconfig files found under {}".format(", ".join(trees)),
              file=sys.stderr)
        return 2

    results = [("{}:{}".format(module_file, dict_name),
                check(module_file, dict_name, fragments,
                      mirrors_fully, declared))
               for module_file, dict_name, fragments, mirrors_fully in MODULES]


    failed = any(errors for _, (errors, _, _) in results)
    fragments = {fragment for _, _, files, _ in MODULES for fragment in files}

    print("ext_config: {} ({} modules, {} fragments)".format(
        "out of sync" if failed else "in sync", len(MODULES),
        len(fragments)))

    for module_file, (errors, missing, skipped) in results:
        for error in errors:
            print("  error: {}".format(error))
        if missing:
            print("  {} does not carry {}:".format(module_file, len(missing)))
            print(names(missing))
        if skipped and args.verbose:
            print("  {} without a Kconfig entry here:".format(len(skipped)))
            print(names(skipped))

    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
