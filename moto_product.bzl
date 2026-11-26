# SPDX-License-Identifier: GPL-2.0-only

"""Motorola product name for this kernel tree.

Motorola's soc-repo staging writes this file per device before a kernel build,
so it is not part of the published kernel tree. qcom/opensource/audio-kernel in
sm8845-modules loads it as mmi_product_name and branches on it
to choose the speaker-amp module set, so without it every canoe target fails
while loading, before analysis starts.

One checkout here serves both avr and vantage, so the value cannot be per
device. "avr" is the superset branch: it builds aw882xx_dlkm alongside
tfa98xx_dlkm, covering avr's aw882xx amp and vantage's tfa98xx amp from the
same kernel build. The other branches would leave one of the two without its
amplifier.
"""

# The moto_ddk_module() wrapper in kleaf-scripts/moto/moto_modules_define.bzl
# derives its target names and kernel_build from these two: canoe_perf_<module>
# modules built against //vendor/motorola/sm8845:canoe_perf_base_kernel. Motorola's
# staging writes them per build; one checkout here serves both products, and both
# use the canoe_perf kernel, so they are fixed.
build_target = "canoe"
build_variant = "perf"

mmi_product_name = "avr"
