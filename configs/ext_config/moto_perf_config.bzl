# Hand-maintained, not generated: nothing in this tree turns the .config
# fragments in this directory into .bzl modules, and the modules are what
# kleaf-scripts/targets/canoe.bzl actually loads. After merging Motorola
# configs, check this file against its fragments with
#
#     configs/ext_config/check_ext_config.py
#
# The entries below are the ones moto-canoe-vantage.config sets that have a
# Kconfig entry here (moto-canoe-perf.config is comment-only). VANTAGE_DTB
# depends on MMI_DEVICE_DTBS, so both are needed for CONFIG_VANTAGE_DTB to stay
# enabled.
#
# The rest of moto-canoe-vantage.config is not carried over: that fragment also
# lists camera/capsense/charger features whose Kconfig symbols
# (CAPSENSE_USB_CAL, CAPSENSE_HALL_CAL, USE_POWER_SUPPLY_ONLINE,
# MMI_PHONE_CASE_SUPPORT, MSC_BQ_PIN_SHORT_PANIC, WONDER_SUPPORT,
# WLC_OVERHEAT_PROTECT) do not exist in this tree, so they are skipped by the
# checker and would be dropped by the config merge anyway.
moto_perf_config = {
    "CONFIG_MMI_DEVICE_DTBS": "y",
    "CONFIG_VANTAGE_DTB": "y",
}
