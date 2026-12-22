# Hand-maintained, not generated: nothing in this tree turns the .config
# fragments in this directory into .bzl modules, and the modules are what
# kleaf-scripts/targets/canoe.bzl actually loads. After merging Motorola
# configs, check this file against its fragment with
#
#     configs/ext_config/check_ext_config.py
#
# Mirrors configs/ext_config/moto-canoe.config.
moto_consolidate_config = {
    "CONFIG_MMI_DEVICE_DTBS": "y",
    "CONFIG_VANTAGE_DTB": "y",
    "CONFIG_AVR_DTB": "y",
    # HYBRIDSWAP_ZRAM depends on !ZRAM; the GKI defconfig enables ZRAM=m,
    # which silently drops the hybridswap zram driver unless it is turned off.
    "CONFIG_ZRAM": "n",
    "CONFIG_HYBRIDSWAP_ZRAM": "m",

    "CONFIG_HYBRIDSWAP": "y",
    "CONFIG_HYBRIDSWAP_SWAPD": "y",
    "CONFIG_HYBRIDSWAP_CORE": "y",
    "CONFIG_MOTO_SWAP_KERNEL_FLAG": "y",
    "CONFIG_SCHED_MOTO_UNFAIR": "m",
    "CONFIG_MOTO_MUTEX_INHERIT": "y",
    "CONFIG_MOTO_RWSEM_INHERIT": "y",
    "CONFIG_MOTO_ENABLE_MDPF": "y",
    "CONFIG_MOTO_LOCKING_2": "y",
}
