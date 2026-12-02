# SPDX-License-Identifier: GPL-2.0-only

"""Motorola product name for this kernel tree.

Motorola's soc-repo staging writes this file per device before a kernel build,
so it is not part of the published kernel tree. qcom/opensource/audio-kernel in
sm8845-modules loads it from //soc-repo as mmi_product_name and branches on it
to choose the speaker-amp module set, so without it every canoe target fails
while loading, before analysis starts.

One checkout here serves both avr and vantage, so the value cannot be per
device. "avr" is the superset branch: it builds aw882xx_dlkm alongside
tfa98xx_dlkm, covering avr's aw882xx amp and vantage's tfa98xx amp from the
same kernel build. The other branches would leave one of the two without its
amplifier.
"""

mmi_product_name = "avr"
