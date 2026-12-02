# Hand-maintained, not generated: nothing in this tree turns the .config
# fragments in this directory into .bzl modules, and the modules are what
# kleaf-scripts/targets/canoe.bzl actually loads. After merging Motorola
# configs, check this file against its fragments with
#
#     configs/ext_config/check_ext_config.py
#
# The entries below are the ones moto-canoe-vantage.config and
# moto-canoe-avr.config set that have a Kconfig entry here
# (moto-canoe-perf.config is comment-only). Both DTB symbols depend on
# MMI_DEVICE_DTBS, so all three are needed for CONFIG_VANTAGE_DTB and
# CONFIG_AVR_DTB to stay enabled. One canoe_perf build serves every sm8845
# product, so this module is a union and not a per-device choice; both symbols
# have to be set for either device to build at all:
#
#  - sm8845-devicetrees/qcom/Makefile adds alor-vantage-base.dtb and the
#    alor-vantage-*-overlay.dtbo files for CONFIG_VANTAGE_DTB, and
#    alor-avr-base.dtb plus alor-avr-evb-overlay.dtbo for CONFIG_AVR_DTB, so
#    the one build carries both products' trees. Which of them a device boots
#    is not a kernel decision: avr and vantage each narrow the dtb and dtbo
#    images they pack with TARGET_MERGE_DTBS_WILDCARD /
#    TARGET_MERGE_DTBOS_WILDCARD, and the bootloader matches what it is given
#    by platform id.
#
#  - Both symbols also guard the same single-MPSS-region assignment in
#    drivers/remoteproc/qcom_q6v5_pas.c, so dropping either one would give the
#    other device's modem two MPSS regions.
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
    "CONFIG_AVR_DTB": "y",
}
